//
//  ExploreViewModel.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

@MainActor
@Observable
final class ExploreViewModel {
    // MARK: - Public State
    var images: [SpaceImage] = []
    var isLoading = false
    var selectedCategory: ImageCategory = .all

    // Error handling
    var errorMessage: String?
    var showError = false

    // Network status
    var isOffline: Bool { !networkMonitor.isConnected }

    // MARK: - Private State
    private var currentFetchTask: Task<Void, Never>?
    private let maxImagesInMemory = 200

    // MARK: - Dependencies
    private let api: JWSTAPIServiceProtocol
    private let networkMonitor: NetworkMonitor

    init(
        api: JWSTAPIServiceProtocol = JWSTAPIService.shared,
        networkMonitor: NetworkMonitor = .shared
    ) {
        self.api = api
        self.networkMonitor = networkMonitor
    }

    // MARK: - Public Methods

    func loadInitialImages() async {
        guard images.isEmpty else { return }
        await fetchImages()
    }

    func refresh() async {
        currentFetchTask?.cancel()
        images = []
        clearError()
        await fetchImages()
    }

    func applyFilters() async {
        await refresh()
    }

    func dismissError() {
        showError = false
    }

    func retry() async {
        clearError()
        await fetchImages()
    }

    // MARK: - Private Methods

    private func fetchImages() async {
        guard !isLoading else { return }

        isLoading = true
        clearError()

        do {
            // Check network before request
            try networkMonitor.ensureConnected()

            let result = try await api.fetchImages(category: selectedCategory)

            // Check for cancellation
            guard !Task.isCancelled else { return }

            // Limit to maxImagesInMemory for performance
            images = Array(result.prefix(maxImagesInMemory))
        } catch {
            guard !Task.isCancelled else { return }
            handleError(error)
        }

        isLoading = false
    }

    private func handleError(_ error: Error) {
        if let apiError = error as? APIError {
            errorMessage = apiError.errorDescription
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
