//
//  AlertsView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import Foundation
import SwiftUI

struct AlertsView: View {
    @EnvironmentObject var store: FarmStore
    
    var body: some View {
        NavigationView {
            Group {
                if store.lowFeedAlerts.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        Text("All good!")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("No feed stocks are running low.")
                            .foregroundColor(.secondary)
                    }
                } else {
                    List(store.lowFeedAlerts) { stock in
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(stock.animalType) Feed")
                                    .font(.headline)
                                Text("Only \(String(format: "%.1f", stock.quantityKg)) kg left — minimum is \(String(format: "%.0f", stock.minimumKg)) kg")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Alerts")
        }
    }
}
