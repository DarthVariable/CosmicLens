//
//  Constants.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation
import SwiftUI

enum Constants {
    // MARK: - API
    enum API {
        static let baseURL = "https://images-api.nasa.gov"
        static let pageSize = 20
        static let requestTimeout: TimeInterval = 30
    }
    
    // MARK: - Layout
    enum Layout {
        static let gridSpacing: CGFloat = 2
        static let gridMinItemSize: CGFloat = 110
        static let gridMaxItemSize: CGFloat = 150
        static let cornerRadiusSmall: CGFloat = 4
        static let cornerRadiusMedium: CGFloat = 12
        static let cornerRadiusLarge: CGFloat = 20
    }
    
    // MARK: - Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }
    
    // MARK: - Images
    enum Images {
        static let minZoomScale: CGFloat = 1.0
        static let maxZoomScale: CGFloat = 5.0
        static let defaultZoomScale: CGFloat = 2.0
    }
    
    // MARK: - Storage
    enum Storage {
        static let recentSearchesKey = "recentSearches"
        static let maxRecentSearches = 10
    }
    
    // MARK: - URLs
    enum URLs {
        static let privacyPolicy = "https://example.com/privacy"
        static let imageCredits = "https://webbtelescope.org/copyright"
        static let appScheme = "cosmiclens"
    }
}
