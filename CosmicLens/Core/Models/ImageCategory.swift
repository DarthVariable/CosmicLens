//
//  ImageCategory.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

// MARK: - Image Category (JWST Instruments)

enum ImageCategory: String, CaseIterable, Identifiable {
    case all = "All Images"
    case nircam = "NIRCam"
    case miri = "MIRI"
    case nirspec = "NIRSpec"
    case niriss = "NIRISS"

    var id: String { rawValue }

    /// API suffix for filtering by instrument
    var suffix: String? {
        switch self {
        case .all: return nil
        case .nircam: return "nircam"
        case .miri: return "miri"
        case .nirspec: return "nirspec"
        case .niriss: return "niriss"
        }
    }

    /// Search keyword for client-side filtering
    var searchKeyword: String {
        switch self {
        case .all: return ""
        case .nircam: return "nircam"
        case .miri: return "miri"
        case .nirspec: return "nirspec"
        case .niriss: return "niriss"
        }
    }

    var iconName: String {
        switch self {
        case .all: return "sparkles"
        case .nircam: return "camera.aperture"
        case .miri: return "heat.waves"
        case .nirspec: return "waveform"
        case .niriss: return "sun.max"
        }
    }

    var description: String {
        switch self {
        case .all: return "All JWST images"
        case .nircam: return "Near-infrared images - the most colorful and detailed"
        case .miri: return "Mid-infrared images - sees through dust"
        case .nirspec: return "Spectroscopic observations"
        case .niriss: return "Wide-field imaging"
        }
    }
}

// MARK: - View State

enum ViewState<T> {
    case idle
    case loading
    case loaded(T)
    case error(Error)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}
