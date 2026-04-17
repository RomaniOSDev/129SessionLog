//
//  ContentView.swift
//  129SessionLog
//
//  Created by Roman on 4/11/26.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var viewModel = SessionLogViewModel()
    @State private var selectedTab = 0
    @AppStorage("sessionlog_onboarding_completed") private var onboardingCompleted = false

    var body: some View {
        Group {
            if onboardingCompleted {
                mainTabView
            } else {
                OnboardingFlowView {
                    onboardingCompleted = true
                }
            }
        }
        .onAppear {
            viewModel.loadFromUserDefaults()
            Self.applyTabBarAppearance()
        }
        .preferredColorScheme(.dark)
        .accentColor(.sessionSuccess)
        .tint(.sessionSuccess)
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            GamesView(viewModel: viewModel)
                .tabItem {
                    Label("Games", systemImage: "gamecontroller.fill")
                }
                .tag(1)

            AchievementsView(viewModel: viewModel)
                .tabItem {
                    Label("Achievements", systemImage: "star.fill")
                }
                .tag(2)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
    }

    private static func applyTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.102, green: 0.173, blue: 0.220, alpha: 1)

        let success = UIColor(red: 0.086, green: 1.0, blue: 0.086, alpha: 1)
        let dim = UIColor(white: 0.55, alpha: 1)

        let stacked = appearance.stackedLayoutAppearance
        stacked.selected.iconColor = success
        stacked.selected.titleTextAttributes = [.foregroundColor: success]
        stacked.normal.iconColor = dim
        stacked.normal.titleTextAttributes = [.foregroundColor: dim]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().layer.shadowColor = UIColor.black.cgColor
        UITabBar.appearance().layer.shadowOffset = CGSize(width: 0, height: -4)
        UITabBar.appearance().layer.shadowRadius = 12
        UITabBar.appearance().layer.shadowOpacity = 0.45
        UITabBar.appearance().clipsToBounds = false
    }
}

#Preview {
    ContentView()
}
