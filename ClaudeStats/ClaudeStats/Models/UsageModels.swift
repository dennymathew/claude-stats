//
//  UsageModels.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import Foundation

struct TokenUsage: Codable {
    let inputTokens: Int
    let outputTokens: Int
    let cacheCreationTokens: Int
    let cacheReadTokens: Int

    var totalTokens: Int {
        inputTokens + outputTokens + cacheCreationTokens + cacheReadTokens
    }

    var estimatedCostUSD: Double {
        let inputCost = Double(inputTokens) * 3.0 / 1_000_000
        let outputCost = Double(outputTokens) * 15.0 / 1_000_000
        let cacheCreateCost = Double(cacheCreationTokens) * 3.75 / 1_000_000
        let cacheReadCost = Double(cacheReadTokens) * 0.3 / 1_000_000
        return inputCost + outputCost + cacheCreateCost + cacheReadCost
    }

    nonisolated static let zero = TokenUsage(inputTokens: 0, outputTokens: 0, cacheCreationTokens: 0, cacheReadTokens: 0)

    nonisolated static func + (lhs: TokenUsage, rhs: TokenUsage) -> TokenUsage {
        return TokenUsage(
            inputTokens: lhs.inputTokens + rhs.inputTokens,
            outputTokens: lhs.outputTokens + rhs.outputTokens,
            cacheCreationTokens: lhs.cacheCreationTokens + rhs.cacheCreationTokens,
            cacheReadTokens: lhs.cacheReadTokens + rhs.cacheReadTokens
        )
    }
}

struct DailyUsage: Identifiable {
    let id = UUID()
    let date: Date
    var claudeCode: TokenUsage
    var api: TokenUsage

    var total: TokenUsage {
        return claudeCode + api
    }
}

struct UsageSnapshot {
    let today: DailyUsage
    let lastUpdated: Date
}

enum UsageSource: String, CaseIterable {
    case claudeCode
    case api
}
