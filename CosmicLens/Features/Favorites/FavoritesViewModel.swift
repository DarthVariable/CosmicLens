//
//  FavoritesViewModel.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

@MainActor
@Observable
final class FavoritesViewModel {
    // MARK: - Public State
    var favorites: [SpaceImage] = []
    var isLoading = false

    // Error handling
    var errorMessage: String?
    var showError = false

    // MARK: - Dependencies
    private let service: FavoritesServiceProtocol

    init(service: FavoritesServiceProtocol = FavoritesService.shared) {
        self.service = service
    }

    // MARK: - Public Methods

    func refresh() {
        isLoading = true
        clearError()

        do {
            favorites = try service.getAllFavorites()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    func deleteSelected(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }

        let toDelete = favorites.filter { ids.contains($0.id) }

        do {
            try service.deleteMultiple(toDelete)
            // Remove from local array immediately for snappy UI
            favorites.removeAll { ids.contains($0.id) }
        } catch {
            handleError(error)
            // Refresh to get accurate state
            refresh()
        }
    }

    func deleteFavorite(_ image: SpaceImage) {
        do {
            try service.delete(image)
            favorites.removeAll { $0.id == image.id }
        } catch {
            handleError(error)
            refresh()
        }
    }

    func dismissError() {
        showError = false
    }

    var isEmpty: Bool {
        favorites.isEmpty && !isLoading
    }

    var count: Int {
        favorites.count
    }

    // MARK: - Private Methods

    private func handleError(_ error: Error) {
        if let favError = error as? FavoritesError {
            errorMessage = favError.errorDescription
        } else {
            errorMessage = error.localizedDescription
        }
        showError = true
    }

    private func clearError() {
        errorMessage = nil
        showError = false
    }
}
