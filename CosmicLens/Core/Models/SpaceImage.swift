//
//  SpaceImage.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

// MARK: - JWST API Response Models

/// Response from /all/type/jpg endpoint
struct JWSTImageListResponse: Codable, Sendable {
    let statusCode: Int
    let body: [JWSTImageItem]
}

/// Individual image item from the JWST API
struct JWSTImageItem: Codable, Identifiable, Sendable {
    let id: String
    let observation_id: String
    let program: Int
    let details: JWSTImageDetails
    let file_type: String
    let thumbnail: String
    let location: String
}

/// Image details/metadata from JWST API
struct JWSTImageDetails: Codable, Sendable {
    let mission: String?
    let instruments: [JWSTInstrument]?
    let suffix: String?
    let description: String?
}

/// Instrument object from JWST API
struct JWSTInstrument: Codable, Sendable {
    let instrument: String
}

// MARK: - App Domain Model

struct SpaceImage: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let description: String?
    let program: Int
    let instruments: [String]
    let thumbnailURL: URL
    let fullResolutionURL: URL
    let observationId: String

    // MARK: - Computed Properties

    var formattedTitle: String {
        // Create a nicer title from observation ID
        // e.g., "jw02731001002_02105_00003_nrcalong_o001" -> "JWST 02731001002"
        let parts = observationId.split(separator: "_")
        if let first = parts.first {
            return String(first).uppercased().replacingOccurrences(of: "JW", with: "JWST ")
        }
        return observationId
    }

    var instrumentsText: String {
        instruments.joined(separator: ", ").uppercased()
    }

    var creditText: String {
        "NASA, ESA, CSA, STScI"
    }

    var shortDescription: String? {
        guard let desc = description else { return nil }
        if desc.count <= 200 { return desc }
        return String(desc.prefix(200)) + "..."
    }
}

// MARK: - Extension to convert from JWST API model

extension SpaceImage {
    init?(from item: JWSTImageItem) {
        // Full resolution URL is required
        guard let fullURL = URL(string: item.location), !item.location.isEmpty else {
            return nil
        }

        // Thumbnail URL - use full URL as fallback if thumbnail is empty
        let thumbURL: URL
        if !item.thumbnail.isEmpty, let url = URL(string: item.thumbnail) {
            thumbURL = url
        } else {
            thumbURL = fullURL
        }

        self.id = item.id
        self.title = item.observation_id
        self.description = item.details.description
        self.program = item.program
        // Extract instrument names from the instrument objects
        self.instruments = item.details.instruments?.map { $0.instrument } ?? []
        self.thumbnailURL = thumbURL
        self.fullResolutionURL = fullURL
        self.observationId = item.observation_id
    }
}
