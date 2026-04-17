//
//  StatCard.swift
//  129SessionLog
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.35), accent.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 34, height: 34)
                        .shadow(color: accent.opacity(0.35), radius: 6, x: 0, y: 3)
                    Image(systemName: icon)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [accent, accent.opacity(0.75)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .font(.subheadline.weight(.semibold))
                }
                Text(title)
                    .foregroundColor(.gray)
                    .font(.caption)
            }

            Text(value)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color.white.opacity(0.88)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .font(.title2)
                .bold()
        }
        .padding()
        .frame(width: 140, alignment: .leading)
        .sessionDepthCard(cornerRadius: 14, accent: accent, borderAccent: accent, elevation: .floating)
    }
}
