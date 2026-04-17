//
//  AnimalDetailView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  AnimalDetailView.swift
//  FarmTracker
//
//  Original code kept. Weight card removed because the Animal model
//  no longer has a weightKg field (per supervisor requirement).
//

import Foundation
import SwiftUI

struct AnimalDetailView: View {
    @EnvironmentObject var store: FarmStore
    let animal: Animal

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                // Header — original unchanged
                VStack(spacing: 8) {
                    Text(animal.icon).font(.system(size: 60))
                    Text(animal.label)
                        .font(.title).fontWeight(.bold)
                    Text("\(animal.count) animals")
                        .font(.subheadline).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(16)

                // Stats grid — weight removed, 3-column layout
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    SummaryCard(title: "Count",          value: "\(animal.count)",                               color: .orange)
                    SummaryCard(title: "Feed/Head (kg)", value: String(format: "%.1f", animal.dailyFeedKg),      color: .green)
                    SummaryCard(title: "Total Feed/Day", value: String(format: "%.1f", animal.totalDailyFeedKg), color: .teal)
                }

                // Feed stock section — original unchanged
                if let stock = store.feedStocks.first(where: { $0.animalType == animal.type }) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Feed Stock").font(.headline)

                        HStack {
                            Text("Remaining:").foregroundColor(.secondary)
                            Spacer()
                            Text("\(String(format: "%.1f", stock.quantityKg)) kg")
                                .fontWeight(.bold)
                                .foregroundColor(stock.isLowOnFeed ? .red : .green)
                        }

                        ProgressView(value: min(stock.quantityKg / max(stock.minimumKg * 2, 1), 1.0))
                            .tint(stock.isLowOnFeed ? .red : .green)

                        if stock.isLowOnFeed {
                            Label("Stock is low — top up soon!", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption).foregroundColor(.orange)
                        }

                        let days = animal.totalDailyFeedKg > 0
                            ? Int(stock.quantityKg / animal.totalDailyFeedKg) : nil
                        if let d = days {
                            Text("~\(d) day(s) of feed remaining at current consumption")
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle(animal.label)
        .navigationBarTitleDisplayMode(.inline)
    }
}
