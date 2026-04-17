//
//  ManualFeedLogView.swift
//  FarmTracker
//
//  Created by Student1 on 01/04/2026.
//

import Foundation
import SwiftUI

struct ManualFeedLogView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss
    let stock: FeedStock

    @State private var amount = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Log Feed Usage for \(stock.animalType)")) {
                    HStack {
                        Text("Current Stock")
                        Spacer()
                        Text("\(String(format: "%.1f", stock.quantityKg)) kg")
                            .foregroundColor(stock.isLowOnFeed ? .red : .green)
                    }
                    HStack {
                        Text("Amount used (kg)")
                        Spacer()
                        TextField("e.g. 12.5", text: $amount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
            }
            .navigationTitle("Log Feed Use")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading)  { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if let value = Double(amount) {
                            store.logFeedConsumption(for: stock.animalType, amount: value)
                            dismiss()
                        }
                    }
                    .disabled(amount.isEmpty)
                }
            }
        }
    }
}
