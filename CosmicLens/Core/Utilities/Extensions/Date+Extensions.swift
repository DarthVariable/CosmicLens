//
//  Date+Extensions.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import Foundation

extension Date {
    /// Returns a formatted date string for display (e.g., "July 12, 2022")
    var formattedLong: String {
        self.formatted(date: .long, time: .omitted)
    }
    
    /// Returns an abbreviated formatted date string (e.g., "Jul 12, 2022")
    var formattedAbbreviated: String {
        self.formatted(date: .abbreviated, time: .omitted)
    }
    
    /// Returns a relative formatted date string (e.g., "2 days ago")
    var formattedRelative: String {
        self.formatted(.relative(presentation: .named))
    }
}
