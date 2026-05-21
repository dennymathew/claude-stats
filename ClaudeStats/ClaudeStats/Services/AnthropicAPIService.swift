//
//  AnthropicAPIService.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//
import Foundation

struct AnthropicAPIService {
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func fetchTodayUsage() async -> TokenUsage {
        guard !apiKey.isEmpty else { return .zero }

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: todayStart)!

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let startDate = formatter.string(from: todayStart)
        let endDate = formatter.string(from: tomorrow)

        // Anthropic usage API endpoint
        var components = URLComponents(string: "\(baseURL)/v1/usage")!
        components.queryItems = [
            URLQueryItem(name: "start_date", value: startDate),
            URLQueryItem(name: "end_date", value: endDate)
        ]

        guard let url = components.url else { return .zero }

        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "x-api-Key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let(data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return .zero
            }

            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let result = try decoder.decode(UsageResponse.self, from: data)
            return result.asTokenUsage
        } catch {
            return .zero
        }
    }
}

private struct UsageResponse: Decodable {
    let data: [UsageBucket]?
    let inputTokens: Int?
    let outputTokens: Int?
    let cacheCreationInputTokens: Int?
    let cacheReadInputTokens: Int?

    var asTokenUsage: TokenUsage {
        if let buckets = data {
            return buckets.reduce(.zero) { acc, bucket in
                acc + TokenUsage(
                    inputTokens: bucket.inputTokens ?? 0,
                    outputTokens: bucket.outputTokens ?? 0,
                    cacheCreationTokens: bucket.cacheCreationInputTokens ?? 0,
                    cacheReadTokens: bucket.cacheReadInputTokens ?? 0
                )
            }
        }

        return TokenUsage(
            inputTokens: inputTokens ?? 0,
            outputTokens: outputTokens ?? 0,
            cacheCreationTokens: cacheCreationInputTokens ?? 0,
            cacheReadTokens: cacheReadInputTokens ?? 0
        )
    }
}

private struct UsageBucket: Decodable {
    let inputTokens: Int?
    let outputTokens: Int?
    let cacheCreationInputTokens: Int?
    let cacheReadInputTokens: Int?
}
