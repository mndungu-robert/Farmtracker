//
//  AddIncomeView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//


//
//  AddIncomeView.swift
//  FarmTracker
//

//
//  AddIncomeView.swift
//  FarmTracker
//

import Foundation
import SwiftUI

struct AddIncomeView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss

    @State private var selectedType: IncomeType = .milk
    @State private var customLabel  = ""         // used when type == .other
    @State private var quantityStr  = ""
    @State private var priceStr     = ""
    @State private var note         = ""

    private var quantity: Double { Double(quantityStr) ?? 0 }
    private var price:    Double { Double(priceStr) ?? 0 }
    private var total:    Double { quantity * price }
    private var isValid:  Bool   {
        quantity > 0 && price > 0 &&
        (selectedType != .other || !customLabel.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    private var unitLabel: String {
        switch selectedType {
        case .milk:       return "litres"
        case .eggs:       return "eggs"
        case .meat:       return "kg"
        case .animalSale: return "animals"
        case .other:      return "units"
        }
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("What are you selling?")) {
                    // Original filter — animalSale handled via SellAnimalView
                    Picker("Type", selection: $selectedType) {
                        ForEach(IncomeType.allCases.filter { $0 != .animalSale }, id: \.self) {
                            Text($0.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)

                    // NEW: custom label when "Other" is selected
                    if selectedType == .other {
                        HStack {
                            Text("Item name")
                            Spacer()
                            TextField("e.g. Honey, Wool", text: $customLabel)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                }

                // Original sale detail fields — unchanged
                Section(header: Text("Sale Details")) {
                    HStack {
                        Text("Quantity (\(unitLabel))")
                        Spacer()
                        TextField("e.g. 40", text: $quantityStr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    HStack {
                        Text("Price per \(String(unitLabel.dropLast()))")
                        Spacer()
                        TextField("KES", text: $priceStr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    TextField("Note (optional)", text: $note)
                }

                // Original total section — unchanged
                if total > 0 {
                    Section(header: Text("Total")) {
                        HStack {
                            Text("\(quantityStr) \(unitLabel) × KES \(priceStr)")
                                .foregroundColor(.secondary)
                                .font(.caption)
                            Spacer()
                            Text("KES \(String(format: "%.0f", total))")
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .navigationTitle("Add Income")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading)  { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // Prepend custom label into note so it's visible in the list
                        let finalNote: String
                        if selectedType == .other && !customLabel.trimmingCharacters(in: .whitespaces).isEmpty {
                            finalNote = "[\(customLabel.trimmingCharacters(in: .whitespaces))] \(note)".trimmingCharacters(in: .whitespaces)
                        } else {
                            finalNote = note
                        }
                        store.addIncome(Income.make(
                            type: selectedType,
                            quantity: quantity,
                            unitPrice: price,
                            date: Date(),
                            note: finalNote
                        ))
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
