//
//  FavoritesService.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftData
import Foundation

// MARK: - Protocol for Dependency Injection
@MainActor
protocol FavoritesServiceProtocol {
    func save(_ image: SpaceImage) throws
    func delete(_ image: SpaceImage) throws
    func isFavorite(_ image: SpaceImage) throws -> Bool
    func getAllFavorites() throws -> [SpaceImage]
    func getFavoritesCount() throws -> Int
    func deleteMultiple(_ images: [SpaceImage]) throws
}

// MARK: - Implementation
@MainActor
final class FavoritesService: FavoritesServiceProtocol {
    static let shared = FavoritesService()

    private var modelContext: ModelContext?
    private var initializationError: Error?

    private init() {
        // Will be configured by app entry point
    }

    /// Configure with shared model context from app
    func configure(with context: ModelContext) {
        self.modelContext = context
        self.initializationError = nil
    }

    /// Fallback: create own container if not configured
    func ensureInitialized() throws {
        if modelContext == nil {
            do {
                let container = try ModelContainer(for: FavoriteImage.self)
                modelContext = container.mainContext
            } catch {
                initializationError = error
                throw FavoritesError.notInitialized
            }
        }
    }

    private func getContext() throws -> ModelContext {
        if let context = modelContext {
            return context
        }
        try ensureInitialized()
        guard let context = modelContext else {
            throw FavoritesError.notInitialized
        }
        return context
    }

    // MARK: - CRUD Operations

    func save(_ image: SpaceImage) throws {
        let context = try getContext()

        // Check if already exists
        if (try? isFavorite(image)) == true {
            return // Already saved
        }

        let favorite = FavoriteImage(from: image)
        context.insert(favorite)

        do {
            try context.save()
        } catch {
            throw FavoritesError.saveFailed(error.localizedDescription)
        }
    }

    func delete(_ image: SpaceImage) throws {
        let context = try getContext()
        let id = image.id

        let descriptor = FetchDescriptor<FavoriteImage>(
            predicate: #Predicate { $0.id == id }
        )

        do {
            if let favorite = try context.fetch(descriptor).first {
                context.delete(favorite)
                try context.save()
            }
        } catch {
            throw FavoritesError.deleteFailed(error.localizedDescription)
        }
    }

    func isFavorite(_ image: SpaceImage) throws -> Bool {
        let context = try getContext()
        let id = image.id

        let descriptor = FetchDescriptor<FavoriteImage>(
            predicate: #Predicate { $0.id == id }
        )

        do {
            let count = try context.fetchCount(descriptor)
            return count > 0
        } catch {
            throw FavoritesError.fetchFailed(error.localizedDescription)
        }
    }

    func getAllFavorites() throws -> [SpaceImage] {
        let context = try getContext()

        let descriptor = FetchDescriptor<FavoriteImage>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )

        do {
            let favorites = try context.fetch(descriptor)
            return favorites.compactMap { $0.toSpaceImage() }
        } catch {
            throw FavoritesError.fetchFailed(error.localizedDescription)
        }
    }

    func getFavoritesCount() throws -> Int {
        let context = try getContext()
        let descriptor = FetchDescriptor<FavoriteImage>()

        do {
            return try context.fetchCount(descriptor)
        } catch {
            throw FavoritesError.fetchFailed(error.localizedDescription)
        }
    }

    func deleteMultiple(_ images: [SpaceImage]) throws {
        let context = try getContext()

        do {
            for image in images {
                let id = image.id
                let descriptor = FetchDescriptor<FavoriteImage>(
                    predicate: #Predicate { $0.id == id }
                )

                if let favorite = try context.fetch(descriptor).first {
                    context.delete(favorite)
                }
            }

            try context.save()
        } catch {
            throw FavoritesError.deleteFailed(error.localizedDescription)
        }
    }
}
