//
//  CosmicLensApp.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI
import SwiftData

@main
struct CosmicLensApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(for: FavoriteImage.self)
        } catch {
            // Migration failed - delete old database and retry
            print("SwiftData migration failed: \(error). Cleaning up...")
            Self.deleteCorruptDatabase()

            do {
                modelContainer = try ModelContainer(for: FavoriteImage.self)
            } catch {
                fatalError("Failed to initialize SwiftData after cleanup: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .environment(NetworkMonitor.shared)
                .task {
                    FavoritesService.shared.configure(with: modelContainer.mainContext)
                }
        }
        .modelContainer(modelContainer)
    }

    private static func deleteCorruptDatabase() {
        let fileManager = FileManager.default
        guard let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return
        }

        // Delete all .store files
        if let contents = try? fileManager.contentsOfDirectory(at: appSupport, includingPropertiesForKeys: nil) {
            for url in contents where url.lastPathComponent.contains(".store") {
                try? fileManager.removeItem(at: url)
            }
        }
    }
}
