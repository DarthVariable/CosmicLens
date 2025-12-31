//
//  ContentView.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .explore

    enum Tab: Hashable {
        case explore
        case search
        case favorites
        case settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "sparkles")
                }
                .tag(Tab.explore)

            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
                .tag(Tab.search)

            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
                .tag(Tab.favorites)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(Tab.settings)
        }
        .tint(.white)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
