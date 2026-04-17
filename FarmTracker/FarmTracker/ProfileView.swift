//
//  ProfileView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

//
//  ProfileView.swift
//  FarmTracker
//

import Foundation
import SwiftUI
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var store:  FarmStore
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var profileImage:  Image?
    @State private var showingLogoutConfirm = false
    @State private var showingAddFarm       = false   // NEW

    var initials: String {
        let parts = (authVM.farmerProfile?.name ?? "F").split(separator: " ")
        return String(parts.compactMap { $0.first }.prefix(2)).uppercased()
    }

    var body: some View {
        NavigationView {
            List {

                // ── Original avatar + name header ────────────────────────
                Section {
                    HStack(spacing: 16) {
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            ZStack(alignment: .bottomTrailing) {
                                if let img = profileImage {
                                    img.resizable()
                                        .scaledToFill()
                                        .frame(width: 72, height: 72)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(Color.green.opacity(0.2))
                                        .frame(width: 72, height: 72)
                                        .overlay(
                                            Text(initials)
                                                .font(.title2).fontWeight(.bold)
                                                .foregroundColor(.green)
                                        )
                                }
                                Circle()
                                    .fill(Color.green)
                                    .frame(width: 22, height: 22)
                                    .overlay(
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 11))
                                            .foregroundColor(.white)
                                    )
                            }
                        }
                        .onChange(of: selectedPhoto) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImg = UIImage(data: data) {
                                    profileImage = Image(uiImage: uiImg)
                                }
                            }
                        }

                        // Original name block — email and location added (already in original)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(authVM.farmerProfile?.name ?? "Farmer")
                                .font(.title3).fontWeight(.bold)
                            Text(authVM.farmerProfile?.farmName ?? "")
                                .font(.subheadline).foregroundColor(.secondary)
                            Text(authVM.farmerProfile?.location ?? "")
                                .font(.caption).foregroundColor(.secondary)
                            Text(authVM.farmerProfile?.email ?? "")
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                // ── NEW: My Farms section ────────────────────────────────
                // All farms are equal — no "primary" label. Each tap
                // switches the active farm and re-fetches store data.
                Section(header: Text("My Farms")) {
                    ForEach(authVM.farmerProfile?.farms ?? []) { farm in
                        Button {
                            authVM.switchFarm(to: farm.id)
                            store.activeFarmID = farm.id
                            store.fetchAll()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(farm.name).font(.headline)
                                        .foregroundColor(
                                            authVM.farmerProfile?.activeFarmID == farm.id
                                            ? .green : .primary
                                        )
                                    Text(farm.location).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                if authVM.farmerProfile?.activeFarmID == farm.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        showingAddFarm = true
                    } label: {
                        Label("Add another farm", systemImage: "plus.circle.fill")
                            .foregroundColor(.green)
                    }
                }

                // ── Original farm stats section ──────────────────────────
                Section(header: Text("Farm Stats")) {
                    ProfileRow(label: "Total Animals",  value: "\(store.totalAnimals)")
                    ProfileRow(label: "Active Alerts",  value: "\(store.lowFeedAlerts.count)")
                    ProfileRow(label: "Total Income",   value: "KES \(String(format: "%.0f", store.totalIncome))")
                    ProfileRow(label: "Total Expenses", value: "KES \(String(format: "%.0f", store.totalExpenses))")
                    ProfileRow(label: "Net Profit",     value: "KES \(String(format: "%.0f", store.profit))")
                }

                // ── Original logout section ──────────────────────────────
                Section {
                    Button(role: .destructive) {
                        showingLogoutConfirm = true
                    } label: {
                        HStack {
                            Spacer()
                            Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                                .fontWeight(.medium)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog("Are you sure you want to log out?",
                                isPresented: $showingLogoutConfirm,
                                titleVisibility: .visible) {
                Button("Log Out", role: .destructive) { authVM.logout() }
                Button("Cancel", role: .cancel) {}
            }
            // NEW: add farm sheet
            .sheet(isPresented: $showingAddFarm) {
                AddFarmSheet()
                    .environmentObject(authVM)
                    .environmentObject(store)
            }
        }
    }
}

// NEW: Add Farm sheet — simple form, no logic changes to existing code
struct AddFarmSheet: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var store:  FarmStore
    @Environment(\.dismiss) var dismiss

    @State private var farmName = ""
    @State private var location = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("New Farm Details")) {
                    TextField("Farm name (e.g. Maisha Farm 2)", text: $farmName)
                    TextField("Location (e.g. Eldoret, Kenya)", text: $location)
                }
            }
            .navigationTitle("Add Farm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading)  { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        authVM.addFarm(name: farmName, location: location)
                        // Switch store to the newly created farm
                        if let newID = authVM.farmerProfile?.activeFarmID {
                            store.activeFarmID = newID
                            store.fetchAll()
                        }
                        dismiss()
                    }
                    .disabled(farmName.isEmpty || location.isEmpty)
                }
            }
        }
    }
}

// Original ProfileRow — unchanged
struct ProfileRow: View {
    let label: String; let value: String
    var body: some View {
        HStack {
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
    }
}
