//
//  UsageProgressView.swift
//  ClaudeStats
//
//  Created by Denny Mathew on 21.05.26.
//

import SwiftUI

struct UsageProgressView: View {
    let label: String
    let used: Double
    let total: Double
    let color: Color

    var fraction: Double {
        guard total > 0 else { return 0 }
        return min(used / total, 1.0)
    }

    var percentText: String {
        String(format: "%.1f%%", fraction * 100)
    }

    private var barColor: Color {
        if fraction >= 1.0 { return .red }
        if fraction >= 0.8 { return .orange }
        return color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(percentText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(
                        fraction >= 1.0 ? .red : .secondary
                    )
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.secondary.opacity(0.2))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(barColor)
                        .frame(
                            width: geo.size.width * fraction,
                            height: 6
                        )
                        .animation(
                            .easeInOut(duration: 0.4),
                            value: fraction
                        )
                }
            }
            .frame(height: 6)
        }
    }
}

#Preview {
    UsageProgressView(
        label: "Label here",
        used: 0.65,
        total: 1.0,
        color: .green
    )
}
