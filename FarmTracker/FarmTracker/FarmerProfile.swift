//
//  FarmerProfile.swift
//  FarmTracker
//
//  Created by Student1 on 26/03/2026.
//

//
//  FarmerProfile.swift
//  FarmTracker
//

import Foundation

struct Farm: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var location: String
}

struct FarmerProfile: Identifiable, Codable {
    var id: String
    var name: String
    var farmName: String
    var location: String
    var email: String

    // Additional farms (the original farmName counts as farm #1, not stored here)
    var farms: [Farm] = []
    // nil = currently viewing original farm
    var activeFarmID: String? = nil

    var activeFarmName: String {
        if let fid = activeFarmID, let match = farms.first(where: { $0.id == fid }) {
            return match.name
        }
        return farmName
    }
}
