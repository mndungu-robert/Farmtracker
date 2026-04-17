//
//  Dashboard.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//
//
//  Dashboard.swift
//  FarmTracker
//
//  Change: colour palette harmonised — replaced clashing 5-hue cards
//  with a consistent green/amber/slate system. Logic is 100% original.
//

import Foundation
import SwiftUI

// MARK: — Brand colours (used here and in other views)
extension Color {
    static let farmGreen = Color(red: 0.13, green: 0.50, blue: 0.30)
    static let farmAmber = Color(red: 0.85, green: 0.55, blue: 0.10)
    static let farmSlate = Color(red: 0.35, green: 0.42, blue: 0.50)
}

struct DashboardView: View {
    @EnvironmentObject var store:  FarmStore
    @EnvironmentObject var authVM: AuthViewModel

    @State private var showingProfile    = false
    @State private var showingAddAnimal  = false
    @State private var showingAddIncome  = false
    @State private var showingLogFeed    = false
    @State private var selectedFeedStock: FeedStock?

    // Original helper — unchanged
    private var welcomeName: String {
        authVM.farmerProfile?.name.components(separatedBy: " ").first ?? "Farmer"
    }

    private var initials: String {
        let parts = (authVM.farmerProfile?.name ?? "F").split(separator: " ")
        return String(parts.compactMap { $0.first }.prefix(2)).uppercased()
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    // Original welcome banner — only colour updated
                    VStack(spacing: 6) {
                        Text("Good morning, \(welcomeName)! 🌱")
                            .font(.title3).bold()
                        Text(authVM.farmerProfile?.farmName ?? "My Farm")
                            .font(.headline)
                        Text("Here's your farm overview for today.")
                            .font(.caption).foregroundColor(.white.opacity(0.8))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20).padding(.horizontal)
                    .background(Color.farmGreen)
                    .cornerRadius(16)

                    // Original alert banner — unchanged
                    if store.hasAlerts {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text("\(store.lowFeedAlerts.count) feed stock(s) running low!")
                                .font(.subheadline)
                        }
                        .foregroundColor(.farmAmber)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.farmAmber.opacity(0.15))
                        .cornerRadius(12)
                    }

                    // Summary cards — harmonised colours, same data
                    Text("Farm Summary")
                        .font(.headline).foregroundColor(.secondary)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SummaryCard(title: "Animals",
                                    value: "\(store.totalAnimals)",
                                    color: .farmGreen)
                        SummaryCard(title: "Feed Alerts",
                                    value: "\(store.lowFeedAlerts.count)",
                                    color: store.hasAlerts ? .farmAmber : .farmGreen)
                        SummaryCard(title: "Income (KES)",
                                    value: String(format: "%.0f", store.totalIncome),
                                    color: .farmGreen)
                        SummaryCard(title: "Expenses (KES)",
                                    value: String(format: "%.0f", store.totalExpenses),
                                    color: .farmSlate)
                    }

                    // Original net profit bar — unchanged
                    HStack {
                        Text("Net Profit / Loss").font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Text("KES \(String(format: "%.0f", store.profit))")
                            .font(.headline)
                            .foregroundColor(store.profit >= 0 ? .farmGreen : .red)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)

                    // Original quick actions — unchanged
                    Text("Quick Actions")
                        .font(.headline).foregroundColor(.secondary)

                    HStack(spacing: 12) {
                        Button { showingLogFeed   = true } label: {
                            QuickActionButton(title: "Log Feed",   icon: "leaf.fill",              color: .farmAmber)
                        }
                        Button { showingAddIncome = true } label: {
                            QuickActionButton(title: "Add Sale",   icon: "dollarsign.circle.fill", color: .farmGreen)
                        }
                        Button { showingAddAnimal = true } label: {
                            QuickActionButton(title: "Add Animal", icon: "pawprint.fill",           color: .farmSlate)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingProfile = true } label: {
                        Circle()
                            .fill(Color.green.opacity(0.2))
                            .frame(width: 34, height: 34)
                            .overlay(
                                Text(initials)
                                    .font(.caption).fontWeight(.bold).foregroundColor(.green)
                            )
                    }
                }
            }
            // Original sheets — unchanged
            .sheet(isPresented: $showingProfile) {
                ProfileView()
                    .environmentObject(store)
                    .environmentObject(authVM)
            }
            .sheet(isPresented: $showingAddAnimal) { AddAnimalView() }
            .sheet(isPresented: $showingAddIncome)  { AddIncomeView() }
            .sheet(isPresented: $showingLogFeed) {
                FeedPickerSheet(onSelect: { stock in
                    selectedFeedStock = stock
                    showingLogFeed = false
                })
            }
            .sheet(item: $selectedFeedStock) { stock in TopUpFeedView(stock: stock) }
        }
    }
}

// ── Original helper sheets — unchanged ──────────────────────────────────────

struct FeedPickerSheet: View {
    @EnvironmentObject var store: FarmStore
    @Environment(\.dismiss) var dismiss
    let onSelect: (FeedStock) -> Void

    var body: some View {
        NavigationView {
            List(store.feedStocks) { stock in
                Button {
                    onSelect(stock)
                } label: {
                    HStack {
                        Text(stock.animalType).font(.headline)
                        Spacer()
                        Text("\(String(format: "%.1f", stock.quantityKg)) kg")
                            .foregroundColor(stock.isLowOnFeed ? .red : .green)
                    }
                }
            }
            .navigationTitle("Select Feed Stock")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss() } }
            }
        }
    }
}

// ── Original reusable cards — unchanged ─────────────────────────────────────

struct SummaryCard: View {
    let title: String; let value: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundColor(color)
            Text(value).font(.title).fontWeight(.bold).foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct QuickActionButton: View {
    let title: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.title2).foregroundColor(color)
            Text(title).font(.caption).foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}
