//
//  UsageStore.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import Foundation
import Combine

@MainActor
class UsageStore: ObservableObject {
    @Published var snapshot: UsageSnapshot?
    @Published var isRefreshing = false
    @Published var lastError: String?

    private weak var settings: AppSettings?
    private var timer: Timer?
    private var started = false

    func attach(settings: AppSettings) {
        self.settings = settings
    }

    func startAutoRefreshIfNeeded() {
        guard !started else { return }
        startAutoRefresh()
    }

    func startAutoRefresh() {
        guard !started else { return }
        started = true
        scheduleTimer()
        Task { await refresh() }
    }

    func stopAutoRefresh() {
        timer?.invalidate()
        timer = nil
        started = false
    }

    func refresh() async {
        isRefreshing = true
        lastError = nil

        let apiKey = settings?.anthropicAPIKey ?? ""
        let localService = ClaudeCodeLocalService()
        let apiService = AnthropicAPIService(apiKey: apiKey)

        async let localUsage = localService.fetchTodayUsage()
        async let apiUsage = apiService.fetchTodayUsage()

        let (local, api) = await (localUsage, apiUsage)

        let daily = DailyUsage(date: Date(), claudeCode: local, api: api)
        snapshot = UsageSnapshot(today: daily, lastUpdated: Date())
        isRefreshing = false
    }

    func updateRefreshTimer() {
        scheduleTimer()
    }

    private func scheduleTimer() {
        timer?.invalidate()
        let interval = TimeInterval(settings?.refreshIntervalSeconds ?? 60)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refresh()
            }
        }
    }
}
