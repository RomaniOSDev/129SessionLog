//
//  OnboardingFlowView.swift
//  129SessionLog
//

import SwiftUI

struct OnboardingFlowView: View {
    var onFinish: () -> Void

    @State private var page = 0

    private let pages: [OnboardingPageModel] = [
        OnboardingPageModel(
            symbol: "gamecontroller.fill",
            symbolSecondary: "clock.fill",
            title: "Track every session",
            message: "Start and stop play time in one tap. Build a history you can trust—no guesswork.",
            accent: .sessionActive
        ),
        OnboardingPageModel(
            symbol: "star.fill",
            symbolSecondary: "square.stack.3d.up.fill",
            title: "Games & milestones",
            message: "Add your library, log achievements, and keep notes. Everything works offline on your device.",
            accent: .sessionSuccess
        ),
        OnboardingPageModel(
            symbol: "chart.bar.fill",
            symbolSecondary: "flame.fill",
            title: "See the big picture",
            message: "Weekly activity, streaks, and stats help you spot patterns—privacy first, no accounts required.",
            accent: .sessionActive
        )
    ]

    var body: some View {
        ZStack {
            SessionScreenBackground()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Skip") {
                        onFinish()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.sessionActive)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, model in
                        OnboardingPageView(model: model)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: 20) {
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { i in
                            Capsule()
                                .fill(
                                    i == page
                                        ? LinearGradient(
                                            colors: [.sessionSuccess, .sessionActive],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                        : LinearGradient(
                                            colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                )
                                .frame(width: i == page ? 28 : 8, height: 8)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: page)
                        }
                    }

                    if page < pages.count - 1 {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                page += 1
                            }
                        } label: {
                            Text("Next")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .foregroundColor(.white)
                                .background(
                                    LinearGradient(
                                        colors: [Color.sessionActive, Color.sessionActive.opacity(0.72)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                                )
                                .sessionButtonGlow(accent: .sessionActive)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            onFinish()
                        } label: {
                            Text("Get started")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .foregroundColor(Color.sessionBackground)
                                .background(
                                    LinearGradient(
                                        colors: [Color.sessionSuccess, Color.sessionSuccess.opacity(0.78)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
                                )
                                .sessionButtonGlow(accent: .sessionSuccess)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
                .padding(.top, 8)
            }
        }
    }
}

private struct OnboardingPageModel {
    let symbol: String
    let symbolSecondary: String
    let title: String
    let message: String
    let accent: Color
}

private struct OnboardingPageView: View {
    let model: OnboardingPageModel

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 20)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [model.accent.opacity(0.45), model.accent.opacity(0.05)],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)
                    .blur(radius: 2)

                ZStack {
                    Image(systemName: model.symbolSecondary)
                        .font(.system(size: 44, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [model.accent.opacity(0.9), model.accent.opacity(0.45)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .offset(x: -52, y: -40)
                        .shadow(color: model.accent.opacity(0.4), radius: 12, x: 0, y: 6)

                    Image(systemName: model.symbol)
                        .font(.system(size: 72, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, model.accent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: model.accent.opacity(0.55), radius: 20, x: 0, y: 10)
                }
            }
            .frame(height: 200)

            VStack(spacing: 14) {
                Text(model.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, model.accent.opacity(0.95)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text(model.message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray.opacity(0.92))
                    .lineSpacing(4)
                    .padding(.horizontal, 12)
            }
            .padding(.horizontal, 16)

            Spacer(minLength: 40)
        }
    }
}

#Preview {
    OnboardingFlowView(onFinish: {})
}
