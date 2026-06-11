//
//  ContentView.swift
//  Coopplans
//
//  RootView — the flow coordinator. Splash -> (first launch) Onboarding -> Main.
//  No auth, no welcome gate.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                LaunchView(onFinished: {
                    withAnimation(.easeInOut(duration: 0.4)) { showSplash = false }
                })
                .transition(.opacity)
            } else if !store.hasCompletedOnboarding {
                OnboardingView()
                    .transition(.asymmetric(
                        insertion: .opacity,
                        removal: .move(edge: .leading).combined(with: .opacity)))
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: store.hasCompletedOnboarding)
    }
}
