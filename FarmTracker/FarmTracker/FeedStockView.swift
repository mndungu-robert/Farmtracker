//
//  FeedStockView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  FeedStockView.swift
//  FarmTracker
//
//  FIX: AddFeedStockView now populates the animal type picker from
//  store.animalTypesOnFarm (the animals the farmer has actually added)
//  instead of a hardcoded list. This means Rabbit, Horse, or any
//  custom type added via AddAnimalView will automatically appear here.
//
//  If the farmer has no animals yet, a message guides them to add
//  animals first before creating feed stock.
//

import Foundation
import SwiftUI

struct FeedStockView: View {
    @EnvironmentObject var store: FarmStore
    @State private var selectedStock:  FeedStock?
    @State private var manualLogStock: FeedStock?
    @State private var showingAddStock = false

    var body: some View {
        NavigationView {
            Group {
                if store.feedStocks.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "leaf.circle")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("No feed stocks yet")
                            .font(.title2).fontWeight(.bold)
                        Text("Tap + to add your first feed stock.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                } else {
                    List(store.feedStocks) { stock in
                        FeedStockRow(
                            stock: stock,
                            dailyConsumption: dailyConsumption(for: stock.animalType),
                            onTopUp:     { selectedStock    = stock },
                            onManualLog: { manualLogStock   = stock }
                        )
                    }
                }
            }
            .navigationTitle("Feed Stock")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddStock = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $selectedStock)  { stock in TopUpFeedView(stock: stock) }
            .sheet(item: $manualLogStock) { stock in ManualFeedLogView(stock: stock) }
            .sheet(isPresented: $showingAddStock) { AddFeedStockView() }
        }
    }

    private func dailyConsumption(for type: String) -> Double {
        store.animals.filter { $0.type == type }.reduce(0) { $0 + $1.totalDailyFeedKg }
    }
}

// MARK: — Feed Stock Row (original, unchanged)

struct FeedStockRow: View {
    let stock:            FeedStock
    let dailyConsumption: Double
    let onTopUp:          () -> Void
    let onManualLog:      () -> Void

    private var daysRemaining: Int? {
        guard dailyConsumption > 0 else { return nil }
        return Int(stock.quantityKg / dailyConsumption)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(iconFor(stock.animalType)).font(.title2)
                Text(stock.animalType + " Feed").font(.headline)
                Spacer()
                Text("\(String(format: "%.1f", stock.quantityKg)) kg left")
                    .fontWeight(.bold)
                    .foregroundColor(stock.isLowOnFeed ? .red : .green)
            }

            ProgressView(value: min(stock.quantityKg / max(stock.minimumKg * 3, 1), 1.0))
                .tint(stock.isLowOnFeed ? .red : .green)

            HStack {
                if dailyConsumption > 0 {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Daily use: \(String(format: "%.1f", dailyConsumption)) kg")
                            .font(.caption).foregroundColor(.secondary)
                        if let days = daysRemaining {
                            Text(days <= 3 ? "⚠️ ~\(days) day(s) left" : "~\(days) days remaining")
                                .font(.caption)
                                .foregroundColor(days <= 3 ? .orange : .secondary)
                        }
                    }
                } else {
                    Text("No animals assigned yet")
                        .font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                if stock.isLowOnFeed {
                    Text("⚠ LOW")
                        .font(.caption).fontWeight(.bold).foregroundColor(.orange)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color.orange.opacity(0.15)).cornerRadius(6)
                }
            }

            HStack(spacing: 16) {
                Button { onTopUp() } label: {
                    Label("Top Up", systemImage: "plus.circle.fill")
                        .font(.subheadline).foregroundColor(.green)
                }
                Button { onManualLog() } label: {
                    Label("Log Use", systemImage: "minus.circle.fill")
                        .font(.subheadline).foregroundColor(.orange)
                }
            }
        }
        .padding(.vertical, 6)
    }

    private func iconFor(_ type: String) -> String {
        switch type {
        case "Cow":     return "🐄"
        case "Goat":    return "🐐"
        case "Chicken": return "🐔"
        case "Pig":     return "🐖"
        case "Sheep":   return "🐑"
        default:        return "🌿"   // covers Rabbit, Horse, or any custom type
        }
    }
}

// MARK: — Add Feed Stock View
// FIX: picker reads store.animalTypesOnFarm (live from Firestore)
// instead of a hardcoded ["Cow","Goat",...] array.

struct AddFeedStockView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss

    @State private var selectedType      = ""
    @State private var initialQuantity   = ""
    @State private var minimumThreshold  = ""

    // The animal types on this farm right now — includes custom ones like Rabbit
    private var availableTypes: [String] { store.animalTypesOnFarm }

    // Types that already have a feed stock (to avoid duplicates)
    private var existingTypes: Set<String> { Set(store.feedStocks.map { $0.animalType }) }

    // Only show types that don't already have a feed stock entry
    private var selectableTypes: [String] {
        availableTypes.filter { !existingTypes.contains($0) }
    }

    var canSave: Bool {
        !selectedType.isEmpty && !initialQuantity.isEmpty && !minimumThreshold.isEmpty
    }

    var body: some View {
        NavigationView {
            Group {
                if availableTypes.isEmpty {
                    // Guard: no animals added yet
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text("No animals yet")
                            .font(.title2).fontWeight(.bold)
                        Text("Add your animals first in the Animals tab, then come back to set up feed stock for them.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    .padding()
                } else if selectableTypes.isEmpty {
                    // All animal types already have feed stocks
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                        Text("All set!")
                            .font(.title2).fontWeight(.bold)
                        Text("All your animal types already have a feed stock entry.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    .padding()
                } else {
                    Form {
                        Section(
                            header: Text("Feed Details"),
                            footer: Text("Only animal types you've added that don't have feed stock yet are shown.")
                        ) {
                            // Picker reads live animal types — no hardcoded list
                            Picker("Animal Type", selection: $selectedType) {
                                Text("Select…").tag("")
                                ForEach(selectableTypes, id: \.self) { type in
                                    Text(type).tag(type)
                                }
                            }

                            HStack {
                                Text("Current Stock")
                                Spacer()
                                TextField("0.0", text: $initialQuantity)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                Text("kg")
                            }

                            HStack {
                                Text("Alert Threshold")
                                Spacer()
                                TextField("10.0", text: $minimumThreshold)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                Text("kg")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Feed Stock")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                // Auto-select first available type so the picker isn't blank
                if selectedType.isEmpty, let first = selectableTypes.first {
                    selectedType = first
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let qty    = Double(initialQuantity)  ?? 0.0
                        let minQty = Double(minimumThreshold) ?? 0.0
                        let newStock = FeedStock(
                            id:              UUID(),
                            animalType:      selectedType,
                            quantityKg:      qty,
                            minimumKg:       minQty,
                            lastDeductedDate: nil
                        )
                        store.addFeedStock(newStock)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}
