//
//  StatRowView.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import SwiftUI

struct StatRowView: View {
    let label: String
    let value: String
    let detail: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text(value)
                    .font(.headline.monospacedDigit())
                if let detail = detail {
                    Text(detail)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
}

#Preview {
    StatRowView(
        label: "Messages",
        value: "150",
        detail: "Last 24h: 20"
    )
}
