//
//  SearchView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct SearchView: View {
    @State private var viewModel = SearchViewModel()

    private let columns = [
        GridItem(.adaptive(minimum: Constants.Layout.gridMinItemSize, maximum: Constants.Layout.gridMaxItemSize), spacing: Constants.Layout.gridSpacing)
    ]

    private let categoryColumns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.searchText.isEmpty {
                    // Show categories and recent searches
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            // Offline banner
                            if viewModel.isOffline {
                                offlineBanner
                            }

                            // Recent searches
                            if !viewModel.recentSearches.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Text("Recent Searches")
                                            .font(.headline)
                                        Spacer()
                                        Button("Clear") {
                                            viewModel.clearRecentSearches()
                                        }
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    }
                                    .padding(.horizontal)

                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(viewModel.recentSearches, id: \.self) { term in
                                                Button {
                                                    viewModel.selectRecentSearch(term)
                                                } label: {
                                                    Text(term)
                                                        .font(.subheadline)
                                                        .padding(.horizontal, 12)
                                                        .padding(.vertical, 8)
                                                        .background(Color.gray.opacity(0.2))
                                                        .clipShape(Capsule())
                                                }
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                }
                            }

                            // Instrument Categories
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Browse by Instrument")
                                    .font(.headline)
                                    .padding(.horizontal)

                                LazyVGrid(columns: categoryColumns, spacing: 12) {
                                    ForEach(ImageCategory.allCases.filter { $0 != .all }) { category in
                                        CategoryCard(category: category) {
                                            viewModel.selectRecentSearch(category.searchKeyword)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top)
                    }
                } else {
                    // Show search results
                    ScrollView {
                        if viewModel.isLoading && viewModel.results.isEmpty {
                            ProgressView()
                                .padding(.top, 100)
                        } else if viewModel.showError {
                            errorState
                        } else if viewModel.results.isEmpty && !viewModel.isLoading {
                            VStack(spacing: 16) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray)
                                Text("No images found")
                                    .font(.headline)
                                Text("Try different search terms")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 100)
                        } else {
                            LazyVGrid(columns: columns, spacing: Constants.Layout.gridSpacing) {
                                ForEach(viewModel.results) { image in
                                    NavigationLink(value: image) {
                                        ImageGridItem(image: image)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, Constants.Layout.gridSpacing)
                        }
                    }
                }
            }
            .background(Color.cosmicBackground)
            .navigationTitle("Search")
            .searchable(
                text: $viewModel.searchText,
                prompt: "Search JWST images..."
            )
            .navigationDestination(for: SpaceImage.self) { image in
                ImageDetailView(image: image)
            }
            .alert("Search Error", isPresented: $viewModel.showError) {
                Button("OK") {
                    viewModel.dismissError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "Unable to complete search")
            }
        }
        .task {
            await viewModel.loadImages()
        }
    }

    // MARK: - Subviews

    private var offlineBanner: some View {
        HStack {
            Image(systemName: "wifi.slash")
            Text("You're offline - search requires internet")
            Spacer()
        }
        .font(.subheadline)
        .foregroundColor(.white)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.9))
    }

    private var errorState: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.yellow)
            Text("Search failed")
                .font(.headline)
            Text(viewModel.errorMessage ?? "Please try again")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Retry") {
                viewModel.search()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.top, 100)
    }
}

#Preview {
    SearchView()
        .preferredColorScheme(.dark)
}
