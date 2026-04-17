//
//  AdminDashboardView.swift
//  FarmTracker
//
//  Created by Student1 on 14/04/2026.


//
//  AdminDashboardView.swift
//  FarmTracker
//
//  Admin-only view. Shown when the logged-in user has role == "admin"
//  in their Firestore document.
//
//  To make yourself admin:
//  Firebase Console → Firestore → users → {your UID} → add field:
//  role (string) = "admin"
//

import Foundation
import SwiftUI
import Combine
import FirebaseFirestore

// MARK: — Data model

struct AdminFarmerSummary: Identifiable {
    var id:           String
    var name:         String
    var farmName:     String
    var location:     String
    var email:        String
    var status:       String = "active"   // "active" or "deactivated"
    var animalCount:  Int    = 0
    var incomeTotal:  Double = 0
    var expenseTotal: Double = 0

    var isDeactivated: Bool { status == "deactivated" }
}

// MARK: — ViewModel
// NOTE: No @MainActor on the class — that causes ObservableObject conflicts
// with Firestore's background completion handlers.

class AdminViewModel: ObservableObject {
    @Published var farmers:     [AdminFarmerSummary] = []
    @Published var isLoading    = false
    @Published var errorMessage = ""

    private let db = Firestore.firestore()

    var totalFarmers:  Int    { farmers.count }
    var totalAnimals:  Int    { farmers.reduce(0) { $0 + $1.animalCount } }
    var totalIncome:   Double { farmers.reduce(0) { $0 + $1.incomeTotal } }
    var totalExpenses: Double { farmers.reduce(0) { $0 + $1.expenseTotal } }

    func fetchAll() {
        DispatchQueue.main.async { self.isLoading = true }

        db.collection("users").getDocuments { [weak self] snap, error in
            guard let self = self else { return }

            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isLoading    = false
                }
                return
            }

            let docs = snap?.documents ?? []
            // Exclude admin accounts from the list
            let farmerDocs = docs.filter { ($0.data()["role"] as? String) != "admin" }

            var summaries: [AdminFarmerSummary] = farmerDocs.compactMap { doc in
                let d = doc.data()
                return AdminFarmerSummary(
                    id:       doc.documentID,
                    name:     d["name"]     as? String ?? "—",
                    farmName: d["farmName"] as? String ?? "—",
                    location: d["location"] as? String ?? "—",
                    email:    d["email"]    as? String ?? "—",
                    status:   d["status"]   as? String ?? "active"
                )
            }

            let group = DispatchGroup()

            for i in summaries.indices {
                let uid = summaries[i].id

                group.enter()
                self.db.collection("users").document(uid).collection("animals")
                    .getDocuments { snap, _ in
                        summaries[i].animalCount = snap?.documents
                            .compactMap { $0.data()["count"] as? Int }
                            .reduce(0, +) ?? 0
                        group.leave()
                    }

                group.enter()
                self.db.collection("users").document(uid).collection("incomes")
                    .getDocuments { snap, _ in
                        summaries[i].incomeTotal = snap?.documents
                            .compactMap { $0.data()["amount"] as? Double }
                            .reduce(0, +) ?? 0
                        group.leave()
                    }

                group.enter()
                self.db.collection("users").document(uid).collection("expenses")
                    .getDocuments { snap, _ in
                        summaries[i].expenseTotal = snap?.documents
                            .compactMap { $0.data()["amount"] as? Double }
                            .reduce(0, +) ?? 0
                        group.leave()
                    }
            }

            group.notify(queue: .main) {
                self.farmers   = summaries.sorted { $0.name < $1.name }
                self.isLoading = false
            }
        }
    }
}

// MARK: — Main admin view

struct AdminDashboardView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = AdminViewModel()

    @State private var searchText           = ""
    @State private var selectedFarmer:      AdminFarmerSummary?
    @State private var showingLogoutConfirm = false

    private var filtered: [AdminFarmerSummary] {
        guard !searchText.isEmpty else { return vm.farmers }
        return vm.farmers.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)     ||
            $0.farmName.localizedCaseInsensitiveContains(searchText) ||
            $0.location.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            Group {
                if vm.isLoading {
                    ProgressView("Loading farmers…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {

                            // Platform overview
                            Text("Platform Overview")
                                .font(.headline).foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                AdminStatCard(title: "Total Farmers",  value: "\(vm.totalFarmers)",           color: .green,  icon: "person.2.fill")
                                AdminStatCard(title: "Total Animals",  value: "\(vm.totalAnimals)",           color: .orange, icon: "hare.fill")
                                AdminStatCard(title: "Total Income",   value: "KES \(fmt(vm.totalIncome))",   color: .green,  icon: "arrow.up.circle.fill")
                                AdminStatCard(title: "Total Expenses", value: "KES \(fmt(vm.totalExpenses))", color: .gray,   icon: "arrow.down.circle.fill")
                            }
                            .padding(.horizontal)

                            // Search + list
                            VStack(spacing: 0) {
                                HStack {
                                    Text("Farmers (\(filtered.count))")
                                        .font(.headline).foregroundColor(.secondary)
                                    Spacer()
                                    Button { vm.fetchAll() } label: {
                                        Image(systemName: "arrow.clockwise").foregroundColor(.green)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.top, 8)

                                HStack {
                                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                                    TextField("Search name, farm, location…", text: $searchText)
                                }
                                .padding(10)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                                .padding(.horizontal)
                                .padding(.vertical, 8)

                                LazyVStack(spacing: 0) {
                                    ForEach(filtered) { farmer in
                                        AdminFarmerRow(farmer: farmer)
                                            .onTapGesture { selectedFarmer = farmer }
                                        Divider().padding(.leading, 16)
                                    }
                                }
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("Admin Panel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingLogoutConfirm = true } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right").foregroundColor(.red)
                    }
                }
            }
            .confirmationDialog("Log out of admin account?",
                                isPresented: $showingLogoutConfirm,
                                titleVisibility: .visible) {
                Button("Log Out", role: .destructive) { authVM.logout() }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(item: $selectedFarmer) { farmer in
                AdminFarmerDetailView(farmer: farmer, authVM: authVM) {
                    selectedFarmer = nil
                    vm.fetchAll()
                }
            }
        }
        .onAppear { vm.fetchAll() }
    }

    private func fmt(_ v: Double) -> String {
        v >= 1_000_000 ? String(format: "%.1fM", v / 1_000_000)
        : v >= 1_000   ? String(format: "%.0fK", v / 1_000)
        :                String(format: "%.0f",  v)
    }
}

// MARK: — Farmer row

struct AdminFarmerRow: View {
    let farmer: AdminFarmerSummary
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(farmer.isDeactivated ? Color.gray.opacity(0.2) : Color.green.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Text(String(farmer.name.prefix(2)).uppercased())
                        .font(.caption).fontWeight(.bold)
                        .foregroundColor(farmer.isDeactivated ? .gray : .green)
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(farmer.name).font(.headline)
                        .foregroundColor(farmer.isDeactivated ? .secondary : .primary)
                    if farmer.isDeactivated {
                        Text("INACTIVE")
                            .font(.caption2).fontWeight(.bold).foregroundColor(.white)
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(Color.red).cornerRadius(4)
                    }
                }
                Text("\(farmer.farmName) · \(farmer.location)")
                    .font(.caption).foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(farmer.animalCount) animals").font(.caption).foregroundColor(.orange)
                let net = farmer.incomeTotal - farmer.expenseTotal
                Text("KES \(String(format: "%.0f", net))")
                    .font(.caption2).foregroundColor(net >= 0 ? .green : .red)
            }
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .contentShape(Rectangle())
        .opacity(farmer.isDeactivated ? 0.65 : 1.0)
    }
}

// MARK: — Farmer detail with admin actions

struct AdminFarmerDetailView: View {
    let farmer:    AdminFarmerSummary
    let authVM:    AuthViewModel
    let onDismiss: () -> Void

    @Environment(\.dismiss) var dismiss
    @State private var showingDeactivateConfirm = false
    @State private var showingDeleteConfirm     = false
    @State private var actionResult:  String?   = nil
    @State private var isProcessing             = false

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Farmer Info")) {
                    AdminDetailRow(label: "Name",     value: farmer.name)
                    AdminDetailRow(label: "Email",    value: farmer.email)
                    AdminDetailRow(label: "Farm",     value: farmer.farmName)
                    AdminDetailRow(label: "Location", value: farmer.location)
                    HStack {
                        Text("Status").foregroundColor(.secondary)
                        Spacer()
                        Text(farmer.isDeactivated ? "Deactivated" : "Active")
                            .fontWeight(.medium)
                            .foregroundColor(farmer.isDeactivated ? .red : .green)
                    }
                }

                Section(header: Text("Activity")) {
                    AdminDetailRow(label: "Animals",  value: "\(farmer.animalCount)")
                    AdminDetailRow(label: "Income",   value: "KES \(String(format: "%.0f", farmer.incomeTotal))")
                    AdminDetailRow(label: "Expenses", value: "KES \(String(format: "%.0f", farmer.expenseTotal))")
                    AdminDetailRow(label: "Net",      value: "KES \(String(format: "%.0f", farmer.incomeTotal - farmer.expenseTotal))")
                }

                if let result = actionResult {
                    Section {
                        Text(result).foregroundColor(.green)
                            .font(.subheadline).multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                }

                Section(
                    header: Text("Admin Actions"),
                    footer: Text("Deactivate is reversible. Delete removes the Firestore profile permanently.")
                ) {
                    Button { showingDeactivateConfirm = true } label: {
                        HStack {
                            Spacer()
                            if isProcessing { ProgressView() }
                            else {
                                Label(
                                    farmer.isDeactivated ? "Reactivate Farmer" : "Deactivate Farmer",
                                    systemImage: farmer.isDeactivated ? "checkmark.circle" : "slash.circle"
                                )
                                .foregroundColor(farmer.isDeactivated ? .green : .orange)
                            }
                            Spacer()
                        }
                    }
                    .disabled(isProcessing)

                    Button(role: .destructive) { showingDeleteConfirm = true } label: {
                        HStack {
                            Spacer()
                            Label("Delete Farmer Profile", systemImage: "trash")
                            Spacer()
                        }
                    }
                    .disabled(isProcessing)
                }
            }
            .navigationTitle(farmer.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss(); onDismiss() }
                }
            }
            .confirmationDialog(
                farmer.isDeactivated ? "Reactivate \(farmer.name)?" : "Deactivate \(farmer.name)?",
                isPresented: $showingDeactivateConfirm, titleVisibility: .visible
            ) {
                Button(farmer.isDeactivated ? "Reactivate" : "Deactivate",
                       role: farmer.isDeactivated ? .none : .destructive) {
                    isProcessing = true
                    if farmer.isDeactivated {
                        authVM.reactivateFarmer(uid: farmer.id) { success in
                            isProcessing = false
                            actionResult = success ? "✅ Farmer reactivated." : "❌ Failed. Try again."
                        }
                    } else {
                        authVM.deactivateFarmer(uid: farmer.id) { success in
                            isProcessing = false
                            actionResult = success ? "✅ Farmer deactivated." : "❌ Failed. Try again."
                        }
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog(
                "Permanently delete \(farmer.name)'s profile?",
                isPresented: $showingDeleteConfirm, titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    isProcessing = true
                    authVM.deleteFarmerProfile(uid: farmer.id) { success in
                        isProcessing = false
                        if success { dismiss(); onDismiss() }
                        else { actionResult = "❌ Delete failed. Try again." }
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

// MARK: — Shared sub-views

struct AdminStatCard: View {
    let title: String; let value: String; let color: Color; let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Image(systemName: icon).foregroundColor(color).font(.title3); Spacer() }
            Text(value).font(.title2).fontWeight(.bold)
            Text(title).font(.caption).foregroundColor(.secondary)
        }
        .padding()
        .background(color.opacity(0.10))
        .cornerRadius(12)
    }
}

struct AdminDetailRow: View {
    let label: String; let value: String
    var body: some View {
        HStack {
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
    }
}
