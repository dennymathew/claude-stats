//
//  ClaudeStatsApp.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import SwiftUI

@main
struct ClaudeStatsApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var store = UsageStore()
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
