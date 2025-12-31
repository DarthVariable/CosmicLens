//
//  NASAResponseModels.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

// MARK: - API Response Wrapper
struct NASASearchResponse: Codable, Sendable {
    let collection: NASACollection
}

struct NASACollection: Codable, Sendable {
    let version: String
    let href: String
    let items: [NASAItem]
    let metadata: NASAMetadata
    let links: [NASALink]?
}

struct NASAMetadata: Codable, Sendable {
    let totalHits: Int

    enum CodingKeys: String, CodingKey {
        case totalHits = "total_hits"
    }
}

struct NASALink: Codable, Sendable {
    let rel: String
    let prompt: String
    let href: String
}

// MARK: - Individual Image Item
struct NASAItem: Codable, Sendable, Identifiable {
    let href: String  // URL to asset manifest
    let data: [NASAImageData]
    let links: [NASAImageLink]?

    nonisolated var id: String {
        data.first?.nasaId ?? UUID().uuidString
    }
}

struct NASAImageData: Codable, Sendable {
    let center: String?
    let title: String
    let nasaId: String
    let dateCreated: String
    let keywords: [String]?
    let mediaType: String
    let description: String?
    let description508: String?  // Accessibility description
    let secondaryCreator: String?
    let photographer: String?

    enum CodingKeys: String, CodingKey {
        case center, title, keywords, description, photographer
        case nasaId = "nasa_id"
        case dateCreated = "date_created"
        case mediaType = "media_type"
        case description508 = "description_508"
        case secondaryCreator = "secondary_creator"
    }
}

struct NASAImageLink: Codable, Sendable {
    let href: String      // Thumbnail URL
    let rel: String       // "preview" or "captions"
    let render: String?   // "image" or "video"
}

// MARK: - Asset Manifest (for full-res URLs)
struct NASAAssetManifest: Codable, Sendable {
    let collection: NASAAssetCollection
}

struct NASAAssetCollection: Codable, Sendable {
    let version: String
    let href: String
    let items: [NASAAssetItem]
}

struct NASAAssetItem: Codable, Sendable {
    let href: String  // Direct URL to image file
}
