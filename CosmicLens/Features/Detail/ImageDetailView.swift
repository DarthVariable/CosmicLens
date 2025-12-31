//
//  ImageDetailView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI
import NukeUI
import Nuke

struct ImageDetailView: View {
    let image: SpaceImage

    @State private var viewModel: ImageDetailViewModel
    @State private var showShareSheet = false
    @State private var showInfoSheet = false
    @State private var hideUI = false

    // Zoom state
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    init(image: SpaceImage) {
        self.image = image
        self._viewModel = State(initialValue: ImageDetailViewModel(image: image))
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.cosmicBackground.ignoresSafeArea()

                // Image with gestures - using NukeUI with memory-safe loading
                // Full resolution URL is now directly available from SpaceImage
                LazyImage(url: viewModel.fullResolutionURL) { state in
                    if let image = state.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else if state.error != nil {
                        errorPlaceholder
                    } else {
                        loadingPlaceholder
                    }
                }
                .processors(geometry.size.height > 0 ? [
                    // Downsample high-res images for display to prevent OOM
                    .resize(size: CGSize(
                        width: geometry.size.width * Constants.Images.maxZoomScale,
                        height: geometry.size.height * Constants.Images.maxZoomScale
                    ))
                ] : [])
                .priority(.high)
                .scaleEffect(scale)
                .offset(offset)
                .gesture(magnificationGesture)
                .gesture(dragGesture)
                .onTapGesture(count: 2) {
                    withAnimation(.spring()) {
                        if scale > 1 {
                            scale = 1
                            offset = .zero
                        } else {
                            scale = Constants.Images.defaultZoomScale
                        }
                    }
                }
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        hideUI.toggle()
                    }
                }

                // Error alert
                if viewModel.showError {
                    errorOverlay
                }

                // UI Overlay
                if !hideUI {
                    VStack {
                        Spacer()

                        // Bottom info and buttons
                        VStack(alignment: .leading, spacing: 12) {
                            Text(image.formattedTitle)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)

                            Text(image.instrumentsText)
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            HStack(spacing: 24) {
                                // Favorite button
                                Button {
                                    viewModel.toggleFavorite()
                                } label: {
                                    Label(
                                        viewModel.isFavorite ? "Saved" : "Save",
                                        systemImage: viewModel.isFavorite ? "heart.fill" : "heart"
                                    )
                                }
                                .foregroundColor(viewModel.isFavorite ? .red : .white)

                                // Share button
                                Button {
                                    showShareSheet = true
                                } label: {
                                    Label("Share", systemImage: "square.and.arrow.up")
                                }
                                .foregroundColor(.white)

                                // Info button
                                Button {
                                    showInfoSheet = true
                                } label: {
                                    Label("Info", systemImage: "info.circle")
                                }
                                .foregroundColor(.white)
                            }
                            .padding(.top, 8)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            LinearGradient(
                                colors: [.clear, .black.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar(hideUI ? .hidden : .visible, for: .navigationBar)
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(url: viewModel.fullResolutionURL, title: image.formattedTitle)
        }
        .sheet(isPresented: $showInfoSheet) {
            ImageInfoSheet(image: image)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Subviews

    private var loadingPlaceholder: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading image...")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private var errorPlaceholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundColor(.gray)
            Text("Failed to load image")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private var errorOverlay: some View {
        VStack {
            Spacer()
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.yellow)
                Text(viewModel.errorMessage ?? "An error occurred")
                    .font(.subheadline)
                Spacer()
                Button("Dismiss") {
                    viewModel.dismissError()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(12)
            .padding()
        }
    }

    // MARK: - Gestures

    private var magnificationGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let newScale = lastScale * value.magnification
                scale = min(max(newScale, Constants.Images.minZoomScale), Constants.Images.maxZoomScale)
            }
            .onEnded { _ in
                lastScale = scale
                if scale <= 1 {
                    withAnimation(.spring()) {
                        offset = .zero
                        lastOffset = .zero
                    }
                }
            }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if scale > 1 {
                    offset = CGSize(
                        width: lastOffset.width + value.translation.width,
                        height: lastOffset.height + value.translation.height
                    )
                }
            }
            .onEnded { _ in
                lastOffset = offset
            }
    }
}

#Preview {
    NavigationStack {
        ImageDetailView(
            image: SpaceImage(
                id: "preview",
                title: "jw02731-o001_t017_nircam",
                description: "This landscape of mountains and valleys is actually the edge of a nearby, young, star-forming region.",
                program: 2731,
                instruments: ["NIRCAM"],
                thumbnailURL: URL(string: "https://via.placeholder.com/800")!,
                fullResolutionURL: URL(string: "https://via.placeholder.com/2000")!,
                observationId: "jw02731-o001_t017_nircam"
            )
        )
    }
    .preferredColorScheme(.dark)
}
