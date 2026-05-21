//
//  AppSettings.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import Foundation
import Combine

class AppSettings: ObservableObject {
    enum Key: String {
        case dailyTokenTarget
        case dailyCostTargetUSD
        case refreshIntervalSeconds
        case anthropicAPIKey
        case primaryMetric
    }

    enum Metric: String, CaseIterable {
        case tokens
        case cost
    }

    @Published var dailyTokenTarget: Int {
        didSet {
            UserDefaults.standard.set(dailyTokenTarget, forKey: Key.dailyTokenTarget.rawValue)
        }
    }

    @Published var dailyCostTargetUSD: Double {
        didSet {
            UserDefaults.standard.set(dailyCostTargetUSD, forKey: Key.dailyCostTargetUSD.rawValue)
        }
    }

    @Published var refreshIntervalSeconds: Int {
        didSet {
            UserDefaults.standard.set(refreshIntervalSeconds, forKey: Key.refreshIntervalSeconds.rawValue)
        }
    }

    @Published var anthropicAPIKey: String {
        didSet {
            KeychainHelper.save(key: Key.anthropicAPIKey.rawValue, value: anthropicAPIKey)
        }
    }

    @Published var primaryMetric: Metric {
        didSet {
            UserDefaults.standard.set(primaryMetric.rawValue, forKey: Key.primaryMetric.rawValue)
        }
    }

    init() {
        let storedTokenTarget = UserDefaults.standard.integer(forKey: Key.dailyTokenTarget.rawValue)
        dailyTokenTarget = storedTokenTarget > 0 ? storedTokenTarget : 500_000

        let storedCostTarget = UserDefaults.standard.double(forKey: Key.dailyCostTargetUSD.rawValue)
        dailyCostTargetUSD = storedCostTarget > 0 ? storedCostTarget : 10

        let storedRefreshInterval = UserDefaults.standard.integer(forKey: Key.refreshIntervalSeconds.rawValue)
        refreshIntervalSeconds = storedRefreshInterval > 0 ? storedRefreshInterval : 60

        anthropicAPIKey = KeychainHelper.load(key: Key.anthropicAPIKey.rawValue) ?? ""

        let metricRaw = UserDefaults.standard.string(forKey: Key.primaryMetric.rawValue) ?? ""
        primaryMetric = Metric(rawValue: metricRaw) ?? .tokens
    }
}
