//
//  SettingsView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct SettingsView: View {
    @State private var cacheSize: String = "Calculating..."
    @State private var showClearCacheAlert = false

    var body: some View {
        NavigationStack {
            List {
                Section("Storage") {
                    HStack {
                        Text("Cache Size")
                        Spacer()
                        Text(cacheSize)
                            .foregroundColor(.secondary)
                    }

                    Button("Clear Cache") {
                        showClearCacheAlert = true
                    }
                    .foregroundColor(.red)
                }

                Section("About") {
                    NavigationLink("About CosmicLens") {
                        AboutView()
                    }

                    Link(destination: URL(string: Constants.URLs.imageCredits)!) {
                        HStack {
                            Text("Image Credits")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)

                    Link(destination: URL(string: Constants.URLs.privacyPolicy)!) {
                        HStack {
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)
                }

                Section {
                    HStack {
                        Spacer()
                        Text("Version 1.0.0")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Settings")
            .alert("Clear Cache?", isPresented: $showClearCacheAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    clearCache()
                }
            } message: {
                Text("This will remove all cached images. They will be re-downloaded when viewed.")
            }
            .task {
                calculateCacheSize()
            }
        }
    }

    private func calculateCacheSize() {
        let urlCache = URLCache.shared
        let diskUsage = urlCache.currentDiskUsage
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        cacheSize = formatter.string(fromByteCount: Int64(diskUsage))
    }

    private func clearCache() {
        URLCache.shared.removeAllCachedResponses()
        calculateCacheSize()
    }
}

#Preview {
    SettingsView()
        .preferredColorScheme(.dark)
}
