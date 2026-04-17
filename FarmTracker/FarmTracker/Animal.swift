//
//  animal.view.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  Animal.swift
//  FarmTracker
//

import Foundation

struct Animal: Identifiable, Codable, Equatable {
    var id = UUID()
    var type: String        // "Cow", "Goat", "Chicken", "Pig", "Sheep"
    var purpose: String     // "Dairy", "Beef", "Layer", "Broiler", "Meat", etc.
    var count: Int
    var dailyFeedKg: Double // feed per head per day — entered by farmer, no defaults

    // Derived (original)
    var totalDailyFeedKg: Double { dailyFeedKg * Double(count) }

    var label: String { "\(purpose) \(type)" }

    var icon: String {
        switch type {
        case "Cow":     return "🐄"
        case "Goat":    return "🐐"
        case "Chicken": return "🐔"
        case "Pig":     return "🐖"
        case "Sheep":   return "🐑"
        default:        return "🐾"
        }
    }
}
