//
//  SessionVisualStyle.swift
//  129SessionLog
//

import SwiftUI

// MARK: - Screen backdrop

struct SessionScreenBackground: View {
    var body: some View {
        ZStack {
            Color.sessionBackground
            RadialGradient(
                colors: [
                    Color.sessionActive.opacity(0.26),
                    Color.sessionBackground.opacity(0)
                ],
                center: .topTrailing,
                startRadius: 30,
                endRadius: 460
            )
            RadialGradient(
                colors: [
                    Color.sessionSuccess.opacity(0.12),
                    Color.sessionBackground.opacity(0)
                ],
                center: .bottomLeading,
                startRadius: 40,
                endRadius: 360
            )
            LinearGradient(
                colors: [
                    Color.black.opacity(0.35),
                    Color.clear,
                    Color.black.opacity(0.45)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Card depth

enum SessionCardElevation {
    /// Strong shadow — ScrollView / home.
    case floating
    /// Lighter shadow — inside List rows.
    case listRow
    /// Almost flat — chips / tiny controls.
    case subtle
}

struct SessionDepthCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 16
    var accent: Color = .sessionActive
    var borderAccent: Color?
    var elevation: SessionCardElevation = .floating

    private var effectiveBorder: Color {
        borderAccent ?? accent
    }

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.18),
                                effectiveBorder.opacity(0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(effectiveBorder.opacity(0.25), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: shadowY)
            .shadow(color: accent.opacity(glowOpacity), radius: glowRadius, x: 0, y: glowY)
    }

    private var cardFill: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color.white.opacity(0.07), location: 0),
                .init(color: Color.sessionBackground.opacity(0.88), location: 0.42),
                .init(color: accent.opacity(0.16), location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var shadowOpacity: Double {
        switch elevation {
        case .floating: return 0.5
        case .listRow: return 0.38
        case .subtle: return 0.22
        }
    }

    private var shadowRadius: CGFloat {
        switch elevation {
        case .floating: return 14
        case .listRow: return 8
        case .subtle: return 4
        }
    }

    private var shadowY: CGFloat {
        switch elevation {
        case .floating: return 10
        case .listRow: return 5
        case .subtle: return 2
        }
    }

    private var glowOpacity: Double {
        switch elevation {
        case .floating: return 0.22
        case .listRow: return 0.14
        case .subtle: return 0.08
        }
    }

    private var glowRadius: CGFloat {
        switch elevation {
        case .floating: return 22
        case .listRow: return 12
        case .subtle: return 6
        }
    }

    private var glowY: CGFloat {
        switch elevation {
        case .floating: return 12
        case .listRow: return 6
        case .subtle: return 3
        }
    }
}

extension View {
    func sessionDepthCard(
        cornerRadius: CGFloat = 16,
        accent: Color = .sessionActive,
        borderAccent: Color? = nil,
        elevation: SessionCardElevation = .floating
    ) -> some View {
        modifier(SessionDepthCardModifier(
            cornerRadius: cornerRadius,
            accent: accent,
            borderAccent: borderAccent,
            elevation: elevation
        ))
    }
}

// MARK: - Section panels (stats / lists blocks)

struct SessionPanelModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: Color.sessionActive.opacity(0.14), location: 0),
                                .init(color: Color.sessionBackground.opacity(0.92), location: 0.55),
                                .init(color: Color.sessionActive.opacity(0.08), location: 1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.sessionActive.opacity(0.4),
                                Color.sessionSuccess.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.4), radius: 16, x: 0, y: 10)
            .shadow(color: Color.sessionActive.opacity(0.12), radius: 24, x: 0, y: 12)
    }
}

extension View {
    func sessionPanel(cornerRadius: CGFloat = 18) -> some View {
        modifier(SessionPanelModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Primary / secondary actions

extension View {
    func sessionButtonGlow(accent: Color = .sessionActive) -> some View {
        self
            .shadow(color: Color.black.opacity(0.45), radius: 10, x: 0, y: 6)
            .shadow(color: accent.opacity(0.35), radius: 16, x: 0, y: 8)
    }
}
