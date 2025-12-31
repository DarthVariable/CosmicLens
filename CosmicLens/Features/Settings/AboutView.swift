//
//  AboutView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // App icon placeholder
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .overlay {
                        Image(systemName: "sparkles")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }

                VStack(spacing: 4) {
                    Text("CosmicLens")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Version 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Divider()
                    .padding(.horizontal, 40)

                VStack(spacing: 16) {
                    Text("Explore the universe through the eyes of the James Webb Space Telescope.")
                        .multilineTextAlignment(.center)

                    Text("All images courtesy of NASA, ESA, CSA, and STScI. Images are in the public domain.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)

                Divider()
                    .padding(.horizontal, 40)

                Text("Made with ♥")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 40)
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
    .preferredColorScheme(.dark)
}
