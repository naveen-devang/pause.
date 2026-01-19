//
//  pause_App.swift
//  pause.
//
//  Created by Harsha on 19/01/26.
//

import SwiftUI
import SwiftData

@main
struct pause_App: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            ImpulseItem.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @StateObject private var settings = SettingsManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(settings.appTheme == .system ? nil : (settings.appTheme == .light ? .light : .dark))
        }
        .modelContainer(sharedModelContainer)
    }
}
