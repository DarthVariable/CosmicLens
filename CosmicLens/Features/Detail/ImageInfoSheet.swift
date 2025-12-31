//
//  ImageInfoSheet.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct ImageInfoSheet: View {
    let image: SpaceImage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Title
                    Text(image.formattedTitle)
                        .font(.title2)
                        .fontWeight(.bold)

                    // Description
                    if let description = image.description {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }

                    Divider()

                    // Metadata
                    VStack(alignment: .leading, spacing: 12) {
                        MetadataRow(label: "Observation ID", value: image.observationId)
                        MetadataRow(label: "Program", value: "JWST Program \(image.program)")
                        MetadataRow(label: "Credit", value: image.creditText)

                        if !image.instruments.isEmpty {
                            MetadataRow(
                                label: "Instruments",
                                value: image.instrumentsText
                            )
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemBackground))
            .navigationTitle("Image Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct MetadataRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline)
        }
    }
}

#Preview {
    ImageInfoSheet(
        image: SpaceImage(
            id: "preview",
            title: "jw02731-o001_t017_nircam",
            description: "This landscape of mountains and valleys speckled with glittering stars is actually the edge of a nearby, young, star-forming region called NGC 3324.",
            program: 2731,
            instruments: ["NIRCAM"],
            thumbnailURL: URL(string: "https://via.placeholder.com/800")!,
            fullResolutionURL: URL(string: "https://via.placeholder.com/2000")!,
            observationId: "jw02731-o001_t017_nircam"
        )
    )
}
