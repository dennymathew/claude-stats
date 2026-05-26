//
//  ClaudeStatsApp.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import SwiftUI

@Observable
final class AppCoordinator {
    let settings = AppSettings()
    let store = UsageStore()

    init() {
        store.attach(settings: settings)
        store.startAutoRefreshIfNeeded()
    }
}

@main
struct ClaudeStatsApp: App {
    @State private var coordinator = AppCoordinator()

    var body: some Scene {
        MenuBarExtra {
            MenuBarPopoverView(settings: coordinator.settings, store: coordinator.store)
        } label: {
            MenuBarLabel(store: coordinator.store, settings: coordinator.settings)
        }
        .menuBarExtraStyle(.window)
    }
}

private struct MenuBarLabel: View {
    @ObservedObject var store: UsageStore
    @ObservedObject var settings: AppSettings

    private var percentText: String? {
        guard let snapshot = store.snapshot else { return nil }
        let usage = snapshot.today.total
        let used: Double = settings.primaryMetric == .tokens
            ? Double(usage.totalTokens)
            : usage.estimatedCostUSD
        let target: Double = settings.primaryMetric == .tokens
            ? Double(settings.dailyTokenTarget)
            : settings.dailyCostTargetUSD
        guard target > 0 else { return nil }
        return String(format: "%.0f%%", min(used / target, 1.0) * 100)
    }

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "chart.bar.fill")
            if let pct = percentText {
                Text(pct)
                    .font(.caption.monospacedDigit())
            }
        }
    }
}
