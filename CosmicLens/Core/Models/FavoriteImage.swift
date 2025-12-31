//
//  FavoriteImage.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation
import SwiftData

@Model
final class FavoriteImage {
    @Attribute(.unique) var id: String
    var title: String
    var imageDescription: String?
    var program: Int
    var instruments: [String]
    var thumbnailURLString: String
    var fullResolutionURLString: String
    var observationId: String
    var dateSaved: Date

    init(from image: SpaceImage) {
        self.id = image.id
        self.title = image.title
        self.imageDescription = image.description
        self.program = image.program
        self.instruments = image.instruments
        self.thumbnailURLString = image.thumbnailURL.absoluteString
        self.fullResolutionURLString = image.fullResolutionURL.absoluteString
        self.observationId = image.observationId
        self.dateSaved = Date()
    }

    var thumbnailURL: URL? {
        URL(string: thumbnailURLString)
    }

    var fullResolutionURL: URL? {
        URL(string: fullResolutionURLString)
    }

    func toSpaceImage() -> SpaceImage? {
        guard let thumbURL = thumbnailURL,
              let fullURL = fullResolutionURL else { return nil }

        return SpaceImage(
            id: id,
            title: title,
            description: imageDescription,
            program: program,
            instruments: instruments,
            thumbnailURL: thumbURL,
            fullResolutionURL: fullURL,
            observationId: observationId
        )
    }
}
