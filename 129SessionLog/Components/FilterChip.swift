//
//  FilterChip.swift
//  129SessionLog
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color

    var body: some View {
        Text(title)
            .font(.subheadline.weight(isSelected ? .semibold : .regular))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(chipBackground)
            .foregroundColor(isSelected ? Color.sessionBackground : color)
            .clipShape(Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                color.opacity(isSelected ? 0.9 : 0.45),
                                color.opacity(isSelected ? 0.35 : 0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .shadow(color: Color.black.opacity(isSelected ? 0.35 : 0.2), radius: isSelected ? 8 : 4, x: 0, y: isSelected ? 4 : 2)
            .shadow(color: color.opacity(isSelected ? 0.35 : 0.1), radius: isSelected ? 12 : 4, x: 0, y: isSelected ? 4 : 2)
    }

    @ViewBuilder
    private var chipBackground: some View {
        if isSelected {
            LinearGradient(
                colors: [color, color.opacity(0.78)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            LinearGradient(
                colors: [
                    Color.sessionActive.opacity(0.12),
                    Color.sessionBackground.opacity(0.65)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}
