//
//  SettingsView.swift
//  129SessionLog
//

import StoreKit
import SwiftUI

struct SettingsView: View {
    private var appVersion: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
        return build.isEmpty ? short : "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                List {
                    Section {
                        settingsRow(
                            title: "Rate us",
                            icon: "star.fill",
                            iconColor: .sessionSuccess
                        ) {
                            rateApp()
                        }

                        settingsRow(
                            title: "Privacy policy",
                            icon: "hand.raised.fill",
                            iconColor: .sessionActive
                        ) {
                            openExternalURL(.privacyPolicy)
                        }

                        settingsRow(
                            title: "Terms of use",
                            icon: "doc.text.fill",
                            iconColor: .sessionActive
                        ) {
                            openExternalURL(.termsOfUse)
                        }
                    } header: {
                        Text("Support & legal")
                            .foregroundColor(.gray)
                            .textCase(nil)
                    }

                    Section {
                        HStack {
                            Text("Version")
                                .foregroundColor(.white)
                            Spacer()
                            Text(appVersion)
                                .foregroundColor(.gray)
                                .font(.subheadline.monospacedDigit())
                        }
                        .listRowBackground(Color.clear)
                    } header: {
                        Text("About")
                            .foregroundColor(.gray)
                            .textCase(nil)
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func settingsRow(
        title: String,
        icon: String,
        iconColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [iconColor, iconColor.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 36, height: 36)
                    .background(iconColor.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text(title)
                    .foregroundColor(.white)
                    .font(.body.weight(.medium))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gray.opacity(0.6))
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.sessionActive.opacity(0.06))
    }

    private func openExternalURL(_ link: AppExternalLink) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    SettingsView()
        .preferredColorScheme(.dark)
}
