//
//  AddExpenseView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  AddExpenseView.swift
//  FarmTracker
//

import Foundation
import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss

    // Original categories + Other
    let categories = ["Feed", "Seeds", "Vet", "Labor", "Other"]

    @State private var category       = "Feed"
    @State private var customCategory = ""
    @State private var amount         = ""
    @State private var note           = ""

    var isCustom: Bool { category == "Other" }

    var resolvedCategory: String {
        isCustom ? customCategory.trimmingCharacters(in: .whitespaces) : category
    }

    var canSave: Bool {
        !amount.isEmpty && (!isCustom || !resolvedCategory.isEmpty)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Expense Details")) {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }

                    // Custom category text field — only shown when Other is selected
                    if isCustom {
                        TextField("Category name (e.g. Transport)", text: $customCategory)
                    }

                    TextField("Amount (KES)", text: $amount)
                        .keyboardType(.decimalPad)

                    TextField("Note (optional)", text: $note)
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        store.addExpense(Expense(
                            category: resolvedCategory,
                            amount: Double(amount) ?? 0,
                            date: Date(),
                            note: note
                        ))
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}
