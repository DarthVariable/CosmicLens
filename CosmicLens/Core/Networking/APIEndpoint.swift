//
//  APIEndpoint.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

enum NASAEndpoint: Sendable {
    case search(query: String, page: Int, mediaType: String)
    case asset(nasaId: String)

    nonisolated var url: URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "images-api.nasa.gov"

        switch self {
        case .search(let query, let page, let mediaType):
            // Validate inputs
            let sanitizedQuery = Self.sanitize(query)
            guard !sanitizedQuery.isEmpty else { return nil }
            guard page > 0 else { return nil }

            components.path = "/search"
            components.queryItems = [
                URLQueryItem(name: "q", value: sanitizedQuery),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "media_type", value: mediaType),
                URLQueryItem(name: "page_size", value: String(Constants.API.pageSize))
            ]

        case .asset(let nasaId):
            // Validate NASA ID - alphanumeric with hyphens and underscores only
            let sanitizedId = Self.sanitizeNasaId(nasaId)
            guard !sanitizedId.isEmpty else { return nil }

            components.path = "/asset/\(sanitizedId)"
        }

        return components.url
    }

    /// Sanitize search query to prevent injection
    private static func sanitize(_ input: String) -> String {
        input.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Sanitize NASA ID to prevent path traversal
    private static func sanitizeNasaId(_ input: String) -> String {
        // Only allow alphanumeric, hyphens, underscores
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        return input.unicodeScalars
            .filter { allowed.contains($0) }
            .map { Character($0) }
            .reduce(into: "") { $0.append($1) }
    }
}
