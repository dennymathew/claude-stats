//
//  ClaudeCodeLocalService.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//
import Foundation

struct ClaudeCodeLocalService {
    private static nonisolated let claudeDir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".claude/projects")

    func fetchTodayUsage() async -> TokenUsage {
        await Task.detached(priority: .utility) {
            Self.parseTodayUsage()
        }.value
    }

    private static nonisolated func parseTodayUsage() -> TokenUsage {
        let fm = FileManager.default

        guard let projectDirs = try? fm.contentsOfDirectory(
            at: claudeDir,
            includingPropertiesForKeys: nil
        ) else {
            return .zero
        }

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())

        var total = TokenUsage.zero

        for projectDir in projectDirs {
            guard let sessionFiles = try? fm.contentsOfDirectory(
                at: projectDir,
                includingPropertiesForKeys: [.contentModificationDateKey]
            ) else {
                continue
            }

            for sessionFile in sessionFiles where sessionFile.pathExtension == "json" {
                if
                    let modDate = try? sessionFile.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate,
                    modDate < todayStart {
                    continue
                }

                total = total + parseUsage(from: sessionFile, since: todayStart)
            }
        }

        return total
    }

    private static nonisolated func parseUsage(from url: URL, since startDate: Date) -> TokenUsage {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return .zero }

        var input = 0, output = 0, cacheCreate = 0, cacheRead = 0
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        for line in content.split(separator: "\n", omittingEmptySubsequences: true) {
            guard let data = line.data(using: .utf8),
                  let entry = try? decoder.decode(SessionEntry.self, from: data),
                  entry.type == "assistant",
                  let ts = entry.timeStamp,
                  ts >= startDate,
                  let usage = entry.message?.usage else { continue }

            input += usage.inputTokens ?? 0
            output += usage.outputTokens ?? 0
            cacheCreate += usage.cacheCreationInputTokens ?? 0
            cacheRead += usage.cacheReadInputTokens ?? 0
        }

        return TokenUsage(
            inputTokens: input,
            outputTokens: output,
            cacheCreationTokens: cacheCreate,
            cacheReadTokens: cacheRead
        )
    }
}

private struct SessionEntry: Decodable {
    let type: String?
    let timeStamp: Date?
    let message: MessageEntry?

    enum CodingKeys: String, CodingKey {
        case type, timestamp, message
    }

    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decodeIfPresent(String.self, forKey: .type)
        message = try container.decodeIfPresent(MessageEntry.self, forKey: .message)

        if let tsString = try container.decodeIfPresent(String.self, forKey: .timestamp) {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            timeStamp = formatter.date(from: tsString) ?? ISO8601DateFormatter().date(from: tsString)
        } else {
            timeStamp = nil
        }
    }
}

private struct MessageEntry: Decodable {
    let usage: UsageEntry?

    enum CodingKeys: String, CodingKey { case usage }

    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        usage = try c.decodeIfPresent(UsageEntry.self, forKey: .usage)
    }
}

private struct UsageEntry: Decodable {
    let inputTokens: Int?
    let outputTokens: Int?
    let cacheCreationInputTokens: Int?
    let cacheReadInputTokens: Int?

    enum CodingKeys: String, CodingKey {
        case inputTokens, outputTokens, cacheCreationInputTokens, cacheReadInputTokens
    }

    nonisolated init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        inputTokens = try c.decodeIfPresent(Int.self, forKey: .inputTokens)
        outputTokens = try c.decodeIfPresent(Int.self, forKey: .outputTokens)
        cacheCreationInputTokens = try c.decodeIfPresent(Int.self, forKey: .cacheCreationInputTokens)
        cacheReadInputTokens = try c.decodeIfPresent(Int.self, forKey: .cacheReadInputTokens)
    }
}
