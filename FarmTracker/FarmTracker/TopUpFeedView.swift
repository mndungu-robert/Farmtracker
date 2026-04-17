//
//  topUpFeedView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  TopUpFeedView.swift
//  FarmTracker
//
//  Expense auto-logging removed entirely — it was recording kg as KES
//  which made no sense. This view now just tops up the stock quantity,
//  nothing more.
//

import Foundation
import SwiftUI

struct TopUpFeedView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss
    let stock: FeedStock

    @State private var amount = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Top Up Feed for \(stock.animalType)")) {
                    HStack {
                        Text("Current Stock:")
                        Spacer()
                        Text("\(String(format: "%.1f", stock.quantityKg)) kg")
                            .foregroundColor(stock.isLowOnFeed ? .red : .green)
                    }
                    TextField("Amount to add (kg)", text: $amount)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Top Up Feed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if let value = Double(amount) {
                            store.topUpFeed(for: stock.animalType, amount: value)
                            dismiss()
                        }
                    }
                    .disabled(amount.isEmpty)
                }
            }
        }
    }
}
