//
//  APIError.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

// MARK: - API Errors
enum APIError: LocalizedError, Sendable {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(String)
    case noAssetsFound
    case noInternet
    case timeout
    case noApiKey

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "Server error (code: \(code))"
        case .decodingError(let message):
            return "Failed to parse response: \(message)"
        case .noAssetsFound:
            return "No image files found"
        case .noInternet:
            return "No internet connection. Please check your network settings."
        case .timeout:
            return "Request timed out. Please try again."
        case .noApiKey:
            return "API key not configured. Get one at jwstapi.com"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .noInternet:
            return "Check your Wi-Fi or cellular connection and try again."
        case .timeout:
            return "The server is taking too long to respond. Try again later."
        case .httpError(let code) where code >= 500:
            return "The JWST API servers are experiencing issues. Please try again later."
        case .noApiKey:
            return "Visit jwstapi.com to get a free API key."
        default:
            return nil
        }
    }
}

// MARK: - Favorites Errors
enum FavoritesError: LocalizedError, Sendable {
    case notInitialized
    case saveFailed(String)
    case deleteFailed(String)
    case fetchFailed(String)

    var errorDescription: String? {
        switch self {
        case .notInitialized:
            return "Favorites storage is not available"
        case .saveFailed(let message):
            return "Failed to save favorite: \(message)"
        case .deleteFailed(let message):
            return "Failed to delete favorite: \(message)"
        case .fetchFailed(let message):
            return "Failed to load favorites: \(message)"
        }
    }
}

// MARK: - App Error (Unified)
enum AppError: LocalizedError, Sendable {
    case api(APIError)
    case favorites(FavoritesError)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .api(let error):
            return error.errorDescription
        case .favorites(let error):
            return error.errorDescription
        case .unknown(let message):
            return message
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .api(let error):
            return error.recoverySuggestion
        default:
            return nil
        }
    }
}
