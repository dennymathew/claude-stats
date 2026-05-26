//
//  MenuBarPopoverView.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var store: UsageStore
    @State private var showSettings = false

    var body: some View {
        Group {
            if showSettings {
                SettingsView(settings: settings, store: store, showSettings: $showSettings)
            } else {
                mainView
            }
        }
        .frame(width: 280)
    }

    private var mainView: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    progressSection
                    Divider()
                    statsSection
                }
                .padding(12)
            }
            Divider()
            footer
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            Image(systemName: "chart.bar.fill")
                .foregroundStyle(Color.accentColor)
                .font(.subheadline)
            Text("Claude Stats")
                .font(.headline)
            Spacer()
            if store.isRefreshing {
                ProgressView()
                    .scaleEffect(0.6)
                    .frame(width: 16, height: 16)
            } else {
                Button {
                    Task { await store.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.subheadline)
                }
                .buttonStyle(.plain)
            }
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.subheadline)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var progressSection: some View {
        let usage = store.snapshot?.today.total ?? .zero
        return VStack(spacing: 12) {
            UsageProgressView(
                label: "Tokens today",
                used: Double(usage.totalTokens),
                total: Double(settings.dailyTokenTarget),
                color: .blue
            )
            UsageProgressView(
                label: "Cost today (USD)",
                used: usage.estimatedCostUSD,
                total: settings.dailyCostTargetUSD,
                color: .green
            )
        }
    }

    private var statsSection: some View {
        let usage = store.snapshot?.today.total ?? .zero
        return VStack(spacing: 8) {
            StatRowView(
                label: "Total tokens",
                value: usage.totalTokens.formatted(),
                detail: nil
            )
            StatRowView(
                label: "Input",
                value: usage.inputTokens.formatted(),
                detail: nil
            )
            StatRowView(
                label: "Output",
                value: usage.outputTokens.formatted(),
                detail: nil
            )
            StatRowView(
                label: "Cache write",
                value: usage.cacheCreationTokens.formatted(),
                detail: nil
            )
            StatRowView(
                label: "Cache read",
                value: usage.cacheReadTokens.formatted(),
                detail: nil
            )
            Divider()
            StatRowView(
                label: "Est. cost",
                value: String(format: "$%.4f", usage.estimatedCostUSD),
                detail: nil
            )
        }
    }

    private var footer: some View {
        HStack {
            if store.isRefreshing {
                Text("Refreshing…")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            } else if let lastUpdated = store.snapshot?.lastUpdated {
                Text("Updated \(lastUpdated, style: .relative) ago")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            } else {
                Text("Not yet loaded")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .font(.caption)
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

#Preview {
    MenuBarPopoverView(settings: .init(), store: .init())
}
