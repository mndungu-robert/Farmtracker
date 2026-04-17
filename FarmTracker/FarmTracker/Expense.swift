//
//  Expense.view.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import Foundation

struct Expense: Identifiable, Codable {
    var id = UUID()
    var category: String   // Feed, Seeds, Vet, Labor, Other
    var amount: Double
    var date: Date
    var note: String
}
