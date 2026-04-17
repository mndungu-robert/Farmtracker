//
//  SellAnimalView.swift
//  FarmTracker
//
//  Created by Student1 on 01/04/2026.
//

import Foundation
import SwiftUI

struct SellAnimalView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss
    let animal: Animal

    @State private var countStr  = "1"
    @State private var priceStr  = ""
    @State private var note      = ""

    private var count:      Int    { Int(countStr) ?? 0 }
    private var price:      Double { Double(priceStr) ?? 0 }
    private var total:      Double { Double(count) * price }
    private var isValid:    Bool   { count > 0 && count <= animal.count && price > 0 }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Selling from: \(animal.label)")) {
                    HStack {
                        Text("Available")
                        Spacer()
                        Text("\(animal.count) animals")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Number to sell")
                        Spacer()
                        TextField("e.g. 2", text: $countStr)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }

                    HStack {
                        Text("Price per animal (KES)")
                        Spacer()
                        TextField("e.g. 15000", text: $priceStr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }

                    TextField("Note (optional)", text: $note)
                }

                if total > 0 {
                    Section(header: Text("Summary")) {
                        HStack {
                            Text("Total Income")
                                .fontWeight(.medium)
                            Spacer()
                            Text("KES \(String(format: "%.0f", total))")
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .navigationTitle("Record Animal Sale")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading)  { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        store.sellAnimals(
                            groupID: animal.id,
                            count: count,
                            pricePerHead: price,
                            note: note
                        )
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
