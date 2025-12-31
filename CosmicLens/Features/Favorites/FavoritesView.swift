//
//  FavoritesView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct FavoritesView: View {
    @State private var viewModel = FavoritesViewModel()
    @State private var isEditing = false
    @State private var selectedImages: Set<String> = []

    private let columns = [
        GridItem(.adaptive(minimum: Constants.Layout.gridMinItemSize, maximum: Constants.Layout.gridMaxItemSize), spacing: Constants.Layout.gridSpacing)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.isEmpty {
                    // Empty state
                    EmptyStateView(
                        icon: "heart",
                        title: "No favorites yet",
                        message: "Tap the heart icon on any image to save it here",
                        actionTitle: "Explore Images",
                        action: nil
                    )
                } else {
                    ScrollView {
                        // Show count
                        HStack {
                            Text("\(viewModel.count) favorites")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)

                        LazyVGrid(columns: columns, spacing: Constants.Layout.gridSpacing) {
                            ForEach(viewModel.favorites) { image in
                                if isEditing {
                                    FavoriteGridItem(
                                        image: image,
                                        isSelected: selectedImages.contains(image.id)
                                    ) {
                                        toggleSelection(image)
                                    }
                                } else {
                                    NavigationLink(value: image) {
                                        ImageGridItem(image: image)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, Constants.Layout.gridSpacing)
                    }
                }
            }
            .background(Color.cosmicBackground)
            .navigationTitle("Favorites")
            .toolbar {
                if !viewModel.favorites.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(isEditing ? "Done" : "Edit") {
                            withAnimation {
                                isEditing.toggle()
                                if !isEditing {
                                    selectedImages.removeAll()
                                }
                            }
                        }
                    }
                }

                if isEditing && !selectedImages.isEmpty {
                    ToolbarItem(placement: .bottomBar) {
                        Button("Delete \(selectedImages.count) Images") {
                            viewModel.deleteSelected(selectedImages)
                            selectedImages.removeAll()
                            // Exit edit mode if no more favorites
                            if viewModel.isEmpty {
                                isEditing = false
                            }
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationDestination(for: SpaceImage.self) { image in
                ImageDetailView(image: image)
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") {
                    viewModel.dismissError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "An error occurred")
            }
        }
        .onAppear {
            viewModel.refresh()
        }
    }

    private func toggleSelection(_ image: SpaceImage) {
        if selectedImages.contains(image.id) {
            selectedImages.remove(image.id)
        } else {
            selectedImages.insert(image.id)
        }
    }
}

struct FavoriteGridItem: View {
    let image: SpaceImage
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                ImageGridItem(image: image)
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(isSelected ? .blue : .white)
                    .padding(8)
                    .shadow(radius: 2)
            }
        }
    }
}

#Preview {
    FavoritesView()
        .preferredColorScheme(.dark)
}
