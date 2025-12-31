//
//  ImageCacheService.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

// TODO: This service will be fully implemented once Nuke is added via SPM
// For now, we'll use placeholder methods

class ImageCacheService {
    static let shared = ImageCacheService()
    
    private init() {
        // Configure Nuke cache here once dependency is added
        // Example:
        // DataLoader.sharedUrlCache.diskCapacity = 150 * 1024 * 1024 // 150 MB
        // ImageCache.shared.costLimit = 100 * 1024 * 1024 // 100 MB
    }
    
    func clearCache() {
        // TODO: Clear Nuke image cache
        // DataLoader.sharedUrlCache.removeAllCachedResponses()
        // ImagePipeline.shared.cache.removeAll()
    }
    
    func getCacheSize() -> Int {
        // TODO: Return actual cache size from Nuke
        // return DataLoader.sharedUrlCache.currentDiskUsage
        return 0
    }
}
