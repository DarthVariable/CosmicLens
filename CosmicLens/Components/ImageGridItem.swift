//
//  ImageGridItem.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI
import NukeUI

struct ImageGridItem: View {
    let image: SpaceImage

    var body: some View {
        LazyImage(url: image.thumbnailURL) { state in
            if let image = state.image {
                image
                    .resizable()
                    .aspectRatio(1, contentMode: .fill)
            } else if state.error != nil {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    }
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .overlay {
                        ProgressView()
                    }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: Constants.Layout.cornerRadiusSmall))
    }
}

#Preview {
    ImageGridItem(
        image: SpaceImage(
            id: "preview",
            title: "jw02731-o001_t017_nircam",
            description: "A preview image",
            program: 2731,
            instruments: ["NIRCAM"],
            thumbnailURL: URL(string: "https://example.com/image.jpg")!,
            fullResolutionURL: URL(string: "https://example.com/full.jpg")!,
            observationId: "jw02731-o001_t017_nircam"
        )
    )
    .frame(width: 150, height: 150)
}
