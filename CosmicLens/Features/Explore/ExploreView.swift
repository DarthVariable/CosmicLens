//
//  ExploreView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct ExploreView: View {
    @State private var viewModel = ExploreViewModel()
    @State private var showFilterSheet = false

    private let columns = [
        GridItem(.adaptive(minimum: Constants.Layout.gridMinItemSize, maximum: Constants.Layout.gridMaxItemSize), spacing: Constants.Layout.gridSpacing)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    // Offline banner
                    if viewModel.isOffline {
                        offlineBanner
                    }

                    LazyVGrid(columns: columns, spacing: Constants.Layout.gridSpacing) {
                        ForEach(viewModel.images) { image in
                            NavigationLink(value: image) {
                                ImageGridItem(image: image)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, Constants.Layout.gridSpacing)

                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    }

                    // Empty state with error
                    if viewModel.images.isEmpty && !viewModel.isLoading && viewModel.showError {
                        errorEmptyState
                    }
                }
                .background(Color.cosmicBackground)
            }
            .navigationTitle("CosmicLens")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFilterSheet = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .navigationDestination(for: SpaceImage.self) { image in
                ImageDetailView(image: image)
            }
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheet(
                    selectedCategory: $viewModel.selectedCategory
                ) {
                    Task {
                        await viewModel.applyFilters()
                    }
                }
                .presentationDetents([.medium])
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("Retry") {
                    Task { await viewModel.retry() }
                }
                Button("Dismiss", role: .cancel) {
                    viewModel.dismissError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "An unexpected error occurred")
            }
        }
        .task {
            await viewModel.loadInitialImages()
        }
    }

    // MARK: - Subviews

    private var offlineBanner: some View {
        HStack {
            Image(systemName: "wifi.slash")
            Text("You're offline")
            Spacer()
        }
        .font(.subheadline)
        .foregroundColor(.white)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.9))
    }

    private var errorEmptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.yellow)
            Text("Unable to load images")
                .font(.headline)
            Text(viewModel.errorMessage ?? "Please try again")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await viewModel.retry() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .padding(.top, 100)
    }
}

#Preview {
    ExploreView()
        .preferredColorScheme(.dark)
}
