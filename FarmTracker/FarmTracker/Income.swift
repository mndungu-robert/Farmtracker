//
//  Income.view.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import Foundation

enum IncomeType: String, Codable, CaseIterable {
    case milk       = "Milk"
    case eggs       = "Eggs"
    case meat       = "Meat Sale"
    case animalSale = "Animal Sale"
    case other      = "Other"
}

struct Income: Identifiable, Codable {
    var id = UUID()
    var type: IncomeType
    var quantity: Double       // litres / eggs count / kg / number of animals
    var unitPrice: Double      // price per unit
    var amount: Double         // quantity × unitPrice  (stored for quick access)
    var date: Date
    var note: String

    // For animal sales: which animal group was sold and how many
    var animalGroupID: String?
    var animalsSold: Int?

    static func make(
        type: IncomeType,
        quantity: Double,
        unitPrice: Double,
        date: Date = Date(),
        note: String = "",
        animalGroupID: String? = nil,
        animalsSold: Int? = nil
    ) -> Income {
        Income(
            id: UUID(),
            type: type,
            quantity: quantity,
            unitPrice: unitPrice,
            amount: quantity * unitPrice,
            date: date,
            note: note,
            animalGroupID: animalGroupID,
            animalsSold: animalsSold
        )
    }
}
