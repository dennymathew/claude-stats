//
//  SettingsView.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var store: UsageStore
    @Binding var showSettings: Bool

    @State private var tokenTargetText: String = ""
    @State private var costTargetText: String = ""
    @State private var refreshIntervalText: String = ""
    @State private var apiKeyText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    displaySection
                    targetsSection
                    refreshSection
                    apiSection
                }
                .padding(12)
            }
        }
        .onAppear {
            tokenTargetText = "\(settings.dailyTokenTarget)"
            costTargetText = String(format: "%.2f", settings.dailyCostTargetUSD)
            refreshIntervalText = "\(settings.refreshIntervalSeconds)"
            apiKeyText = settings.anthropicAPIKey
        }
    }

    private var header: some View {
        HStack {
            Button {
                showSettings = false
            } label: {
                Image(systemName: "chevron.left")
                    .font(.caption.bold())
            }
            .buttonStyle(.plain)
            Text("Settings")
                .font(.headline)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var displaySection: some View {
        section("Display") {
            HStack {
                Text("Primary metric")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("", selection: $settings.primaryMetric) {
                    ForEach(AppSettings.Metric.allCases, id: \.self) { metric in
                        Text(metric.rawValue.capitalized).tag(metric)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 130)
            }
        }
    }

    private var targetsSection: some View {
        section("Daily Targets") {
            VStack(spacing: 10) {
                HStack {
                    Text("Token target")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    TextField("500000", text: $tokenTargetText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        .font(.caption.monospacedDigit())
                        .multilineTextAlignment(.trailing)
                        .onSubmit { applyTokenTarget() }
                }
                HStack {
                    Text("Cost target (USD)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    TextField("10.00", text: $costTargetText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        .font(.caption.monospacedDigit())
                        .multilineTextAlignment(.trailing)
                        .onSubmit { applyCostTarget() }
                }
            }
        }
    }

    private var refreshSection: some View {
        section("Refresh") {
            HStack {
                Text("Interval (seconds)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                TextField("60", text: $refreshIntervalText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 70)
                    .font(.caption.monospacedDigit())
                    .multilineTextAlignment(.trailing)
                    .onSubmit { applyRefreshInterval() }
            }
        }
    }

    private var apiSection: some View {
        section("Anthropic API") {
            VStack(alignment: .leading, spacing: 6) {
                Text("API Key")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                SecureField("sk-ant-…", text: $apiKeyText)
                    .textFieldStyle(.roundedBorder)
                    .font(.caption.monospacedDigit())
                    .onSubmit { applyAPIKey() }
                Text("Optional. Fetches API usage alongside Claude Code local stats.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func applyTokenTarget() {
        if let value = Int(tokenTargetText), value > 0 {
            settings.dailyTokenTarget = value
        } else {
            tokenTargetText = "\(settings.dailyTokenTarget)"
        }
    }

    private func applyCostTarget() {
        if let value = Double(costTargetText), value > 0 {
            settings.dailyCostTargetUSD = value
        } else {
            costTargetText = String(format: "%.2f", settings.dailyCostTargetUSD)
        }
    }

    private func applyRefreshInterval() {
        if let value = Int(refreshIntervalText), value >= 10 {
            settings.refreshIntervalSeconds = value
            store.updateRefreshTimer()
        } else {
            refreshIntervalText = "\(settings.refreshIntervalSeconds)"
        }
    }

    private func applyAPIKey() {
        settings.anthropicAPIKey = apiKeyText
    }
}

#Preview {
    SettingsView(
        settings: .init(),
        store: .init(),
        showSettings: .constant(true)
    )
}
