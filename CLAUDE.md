# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

CosmicLens is an iOS app that displays NASA space imagery (primarily James Webb Space Telescope images) using SwiftUI and SwiftData. It fetches images from NASA's Images API and allows users to browse, search, and save favorites locally.

## Build Commands

```bash
# Open in Xcode
open CosmicLens.xcodeproj

# Build from command line (use iPhone 17 Pro simulator)
xcodebuild -scheme CosmicLens -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build

# Run tests (uses Swift Testing framework)
xcodebuild -scheme CosmicLens -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test

# Clean build
xcodebuild -scheme CosmicLens clean
```

Requires iOS 18+ simulator or device.

## Architecture

**Pattern**: MVVM with Actor-based concurrency, Swift 6 compatible, and SwiftData persistence.

### Project Structure

```
CosmicLens/
├── App/                    # App entry point and root view
│   ├── CosmicLensApp.swift
│   └── ContentView.swift   # Root TabView
├── Features/               # Feature modules (MVVM)
│   ├── Explore/            # Main image grid with infinite scroll
│   ├── Detail/             # Full-screen image view with zoom
│   ├── Search/             # Search with 500ms debounce
│   ├── Favorites/          # Saved images with edit mode
│   └── Settings/           # App settings and about
├── Core/
│   ├── Models/             # Data models (SpaceImage, FavoriteImage, etc.)
│   ├── Services/           # Business logic with protocols for DI
│   ├── Networking/         # API layer with error types
│   └── Utilities/          # Constants and Extensions
├── Components/             # Reusable UI components (ImageGridItem, EmptyStateView)
└── Assets.xcassets/        # App resources
```

### Key Services

| Service | Type | Purpose |
|---------|------|---------|
| `NASAAPIService.shared` | Actor + Protocol | Thread-safe NASA API communication |
| `FavoritesService.shared` | @MainActor + Protocol | SwiftData persistence for favorites |
| `NetworkMonitor.shared` | @MainActor @Observable | Network connectivity tracking (singleton) |

### Protocols for Dependency Injection

```swift
protocol NASAAPIServiceProtocol: Sendable { ... }
protocol FavoritesServiceProtocol { ... }
```

ViewModels accept protocol-typed dependencies in init for testing.

### Error Handling

Centralized error types in `Core/Networking/APIError.swift`:
- `APIError` - Network and API errors with recovery suggestions
- `FavoritesError` - SwiftData persistence errors
- `AppError` - Unified error wrapper

All ViewModels expose `errorMessage: String?` and `showError: Bool` for UI.

### Data Flow

1. Views use `@MainActor @Observable` ViewModels
2. ViewModels call actor-isolated services via protocols
3. Services decode on background threads (not MainActor)
4. All errors propagate to UI via ViewModel error properties

### API

NASA Images API at `https://images-api.nasa.gov`:
- Search endpoint with pagination (20 items/page)
- Asset manifest endpoint for full-resolution image URLs
- 30-second timeout with proper error handling
- Input validation and sanitization in `NASAEndpoint`

### State Management

- `@MainActor @Observable` for all ViewModels (Swift 6 ready)
- `@State` for local view state
- Error states with retry capability
- Offline detection via `NetworkMonitor.shared.isConnected`

### Image Loading

Uses NukeUI for memory-efficient image loading:
- `LazyImage` with downsampling to prevent OOM on large images
- 500-image memory limit in ExploreViewModel
- Full-resolution loading with fallback to thumbnails

## Testing

Uses Swift Testing framework (`import Testing`) with `@Test` macro. Test files are in `CosmicLensTests/`.

Services have protocol abstractions for mock injection in tests.

## Key Patterns

1. **Error Handling**: Never swallow errors - always surface to UI
2. **Concurrency**: All ViewModels are `@MainActor`, services are actors
3. **Memory**: Limit arrays, downsample images, handle memory warnings
4. **Offline**: Check `NetworkMonitor` before network calls
5. **Testability**: Use protocol abstractions and dependency injection
