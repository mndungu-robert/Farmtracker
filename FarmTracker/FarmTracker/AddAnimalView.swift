//
//  AddAnimalView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  AddAnimalView.swift
//  FarmTracker
//

import Foundation
import SwiftUI

struct AddAnimalView: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss

    @State private var selectedType    = "Cow"
    @State private var customTypeName  = ""          // used when "Other" is selected
    @State private var selectedPurpose = "Dairy"
    @State private var count           = 1
    @State private var dailyFeedKg     = ""          // blank — farmer must enter

    // Standard types + Other option
    let animalTypes = ["Cow", "Goat", "Chicken", "Pig", "Sheep", "Other"]

    let purposeOptions: [String: [String]] = [
        "Cow":     ["Dairy", "Beef", "Dairy & Beef"],
        "Goat":    ["Meat", "Dairy", "Meat & Dairy"],
        "Chicken": ["Layer", "Broiler"],
        "Pig":     ["Meat"],
        "Sheep":   ["Meat", "Wool", "Meat & Wool"],
        "Other":   ["General", "Meat", "Dairy", "Other"]
    ]

    var isCustomType: Bool { selectedType == "Other" }

    var resolvedType: String {
        isCustomType
            ? customTypeName.trimmingCharacters(in: .whitespaces)
            : selectedType
    }

    var purposes: [String] { purposeOptions[selectedType] ?? ["General"] }

    var canSave: Bool {
        !dailyFeedKg.isEmpty &&
        (!isCustomType || !resolvedType.isEmpty)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Animal Type")) {
                    Picker("Type", selection: $selectedType) {
                        ForEach(animalTypes, id: \.self) { Text($0) }
                    }
                    .onChange(of: selectedType) { _ in
                        selectedPurpose = purposes.first ?? "General"
                        dailyFeedKg = ""   // always clear so farmer enters real value
                    }

                    // Only shown when "Other" is picked
                    if isCustomType {
                        HStack {
                            Text("Animal name")
                            Spacer()
                            TextField("e.g. Rabbit, Turkey", text: $customTypeName)
                                .multilineTextAlignment(.trailing)
                        }
                    }

                    Picker("Purpose", selection: $selectedPurpose) {
                        ForEach(purposes, id: \.self) { Text($0) }
                    }
                }

                Section(header: Text("Count")) {
                    Stepper(
                        "\(count) \(selectedPurpose) \(resolvedType.isEmpty ? "animal" : resolvedType)(s)",
                        value: $count, in: 1...9999
                    )
                }

                // Feed — no defaults, farmer enters their own value
                Section(
                    header: Text("Per-Head Feed"),
                    footer: Text("Enter the actual average daily feed for one animal.")
                ) {
                    HStack {
                        Text("Daily Feed / Head (kg)")
                        Spacer()
                        TextField("e.g. 8.0", text: $dailyFeedKg)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
            }
            .onAppear {
                selectedPurpose = purposes.first ?? "General"
            }
            .navigationTitle("Add Animals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading)  { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        let group = Animal(
            type:        resolvedType,
            purpose:     selectedPurpose,
            count:       count,
            dailyFeedKg: Double(dailyFeedKg) ?? 0
        )
        store.addAnimalGroup(group)
        dismiss()
    }
}
