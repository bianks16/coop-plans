//
//  CoopplansApp.swift
//  Coopplans
//
//  App entry point. Sets up the shared store as an @EnvironmentObject and
//  applies the user's theme app-wide.
//

import SwiftUI

@main
struct CoopplansApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(store.themeMode.colorScheme)
        }
    }
}
