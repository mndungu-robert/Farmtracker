//
//  AddFarmView.swift
//  FarmTracker
//
//  Created by Student1 on 16/04/2026.
//

import Foundation
import SwiftUI

struct AddFarmView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var store:  FarmStore
    @Environment(\.dismiss) var dismiss

    @State private var farmName  = ""
    @State private var location  = ""
    @State private var isSaving  = false

    private var isValid: Bool {
        !farmName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !location.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(
                    header: Text("New Farm Details"),
                    footer: Text("The new farm will be added to your account and you will be switched to it automatically.")
                ) {
                    TextField("Farm name (e.g. Shamba ya Pili)", text: $farmName)
                    TextField("Location (e.g. Kisumu, Kenya)",   text: $location)
                }
            }
            .navigationTitle("Add Farm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        isSaving = true
                        Task {
                            // 1. Call the function with await
                            await authVM.addFarm(
                                name: farmName.trimmingCharacters(in: .whitespaces),
                                location: location.trimmingCharacters(in: .whitespaces)
                            )
                            
                            // 2. Perform the follow-up actions after it finishes
                            if let newFarmID = authVM.farmerProfile?.activeFarmID {
                                store.activeFarmID = newFarmID
                                store.fetchAll()
                            }
                            
                            isSaving = false
                            dismiss()
                        }
                    }

                    .disabled(!isValid || isSaving)
                }
            }
        }
    }
}

