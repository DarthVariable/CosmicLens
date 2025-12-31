//
//  SearchViewModel.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

@MainActor
@Observable
final class SearchViewModel {
    // MARK: - Public State
    var searchText: String = "" {
        didSet {
            if searchText != oldValue {
                performSearch()
            }
        }
    }
    var results: [SpaceImage] = []
    var isLoading = false
    var recentSearches: [String] = []

    // Error handling
    var errorMessage: String?
    var showError = false

    // Network status
    var isOffline: Bool { !networkMonitor.isConnected }

    // MARK: - Private State
    private var allImages: [SpaceImage] = []
    private var searchTask: Task<Void, Never>?
    private static let debounceInterval: UInt64 = 300_000_000 // 300ms for client-side filtering
    private static let minSearchLength = 2

    // MARK: - Dependencies
    private let api: JWSTAPIServiceProtocol
    private let networkMonitor: NetworkMonitor

    init(
        api: JWSTAPIServiceProtocol = JWSTAPIService.shared,
        networkMonitor: NetworkMonitor = .shared
    ) {
        self.api = api
        self.networkMonitor = networkMonitor
        loadRecentSearches()
    }

    // MARK: - Public Methods

    func loadImages() async {
        guard allImages.isEmpty else { return }

        isLoading = true
        clearError()

        do {
            try networkMonitor.ensureConnected()
            allImages = try await api.fetchAllImages()
        } catch {
            handleError(error)
        }

        isLoading = false
    }

    func search() {
        performSearch()
    }

    func selectRecentSearch(_ term: String) {
        searchText = term
    }

    func clearRecentSearches() {
        recentSearches = []
        UserDefaults.standard.removeObject(forKey: Constants.Storage.recentSearchesKey)
    }

    func dismissError() {
        showError = false
    }

    // MARK: - Private Methods

    private func performSearch() {
        searchTask?.cancel()

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !query.isEmpty else {
            results = []
            return
        }

        guard query.count >= Self.minSearchLength else {
            return
        }

        searchTask = Task {
            // Short debounce for client-side filtering
            do {
                try await Task.sleep(nanoseconds: Self.debounceInterval)
            } catch {
                return
            }

            guard !Task.isCancelled else { return }

            // If no images loaded yet, try to load them
            if allImages.isEmpty {
                await loadImages()
            }

            // Filter images client-side
            results = allImages.filter { image in
                // Search in observationId, instruments, title, and description
                image.observationId.lowercased().contains(query) ||
                image.title.lowercased().contains(query) ||
                image.instrumentsText.lowercased().contains(query) ||
                String(image.program).contains(query) ||
                (image.description?.lowercased().contains(query) ?? false)
            }

            saveRecentSearch(searchText.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    private func saveRecentSearch(_ term: String) {
        var recent = recentSearches
        recent.removeAll { $0.lowercased() == term.lowercased() }
        recent.insert(term, at: 0)
        recent = Array(recent.prefix(Constants.Storage.maxRecentSearches))
        recentSearches = recent
        UserDefaults.standard.set(recent, forKey: Constants.Storage.recentSearchesKey)
    }

    private func loadRecentSearches() {
        recentSearches = UserDefaults.standard.stringArray(forKey: Constants.Storage.recentSearchesKey) ?? []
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
