//
//  ImageDetailViewModel.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

@MainActor
@Observable
final class ImageDetailViewModel {
    // MARK: - Public State
    let image: SpaceImage
    var isFavorite: Bool = false

    // Error handling
    var errorMessage: String?
    var showError = false

    // MARK: - Computed Properties

    /// Full resolution URL is now directly available from SpaceImage
    var fullResolutionURL: URL {
        image.fullResolutionURL
    }

    // MARK: - Dependencies
    private let favoritesService: FavoritesServiceProtocol

    init(
        image: SpaceImage,
        favoritesService: FavoritesServiceProtocol = FavoritesService.shared
    ) {
        self.image = image
        self.favoritesService = favoritesService

        // Check initial favorite status
        self.isFavorite = (try? favoritesService.isFavorite(image)) ?? false
    }

    // MARK: - Public Methods

    func toggleFavorite() {
        clearError()

        do {
            if isFavorite {
                try favoritesService.delete(image)
                isFavorite = false
            } else {
                try favoritesService.save(image)
                isFavorite = true
            }
        } catch {
            handleError(error)
            // Revert state on error
            refreshFavoriteStatus()
        }
    }

    func dismissError() {
        showError = false
    }

    // MARK: - Private Methods

    private func refreshFavoriteStatus() {
        isFavorite = (try? favoritesService.isFavorite(image)) ?? false
    }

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
