//
//  JWSTAPIService.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

// MARK: - API Configuration

enum JWSTAPIConfig {
    static let apiKey = "039dc384-31c3-444f-b091-811d7cb92f63"
    static let baseURL = "https://api.jwstapi.com"
}

// MARK: - Protocol for Dependency Injection

protocol JWSTAPIServiceProtocol: Sendable {
    func fetchAllImages() async throws -> [SpaceImage]
    func fetchImages(category: ImageCategory) async throws -> [SpaceImage]
    func fetchImages(bySuffix suffix: String) async throws -> [SpaceImage]
}

// MARK: - Implementation

actor JWSTAPIService: JWSTAPIServiceProtocol {
    static let shared = JWSTAPIService()

    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = Constants.API.requestTimeout
        config.waitsForConnectivity = true
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
    }

    // MARK: - Fetch All JPG Images

    func fetchAllImages() async throws -> [SpaceImage] {
        guard let url = URL(string: "\(JWSTAPIConfig.baseURL)/all/type/jpg") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue(JWSTAPIConfig.apiKey, forHTTPHeaderField: "X-API-KEY")

        let (data, response) = try await performRequest(request: request)

        let apiResponse: JWSTImageListResponse
        do {
            apiResponse = try decoder.decode(JWSTImageListResponse.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }

        return apiResponse.body.compactMap { SpaceImage(from: $0) }
    }

    // MARK: - Fetch by Category

    func fetchImages(category: ImageCategory) async throws -> [SpaceImage] {
        if let suffix = category.suffix {
            return try await fetchImages(bySuffix: suffix)
        } else {
            return try await fetchAllImages()
        }
    }

    // MARK: - Fetch by Suffix/Instrument

    func fetchImages(bySuffix suffix: String) async throws -> [SpaceImage] {
        guard let url = URL(string: "\(JWSTAPIConfig.baseURL)/suffix/\(suffix)") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue(JWSTAPIConfig.apiKey, forHTTPHeaderField: "X-API-KEY")

        let (data, _) = try await performRequest(request: request)

        let apiResponse: JWSTImageListResponse
        do {
            apiResponse = try decoder.decode(JWSTImageListResponse.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }

        // Filter to only JPG images
        return apiResponse.body
            .filter { $0.file_type == "jpg" }
            .compactMap { SpaceImage(from: $0) }
    }

    // MARK: - Private Helpers

    private func performRequest(request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response): (Data, URLResponse)

        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost:
                throw APIError.noInternet
            case .timedOut:
                throw APIError.timeout
            default:
                throw error
            }
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                throw APIError.noApiKey
            }
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        return (data, httpResponse)
    }
}
