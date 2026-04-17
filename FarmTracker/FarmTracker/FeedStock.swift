//
//  FeedStock.view.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import Foundation

struct FeedStock: Identifiable, Codable {
    // Unique identifier to conform to Identifiable
    var id = UUID()
    var animalType: String
    var quantityKg: Double   // how much is left
    var minimumKg: Double   //alert threshhold
    var lastDeductedDate: String? // "yyyy-MM-dd" — tracks last auto-deduct
    
    var isLowOnFeed: Bool {
        return quantityKg < minimumKg
    }
}
