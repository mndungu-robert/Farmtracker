//
//  FinanceView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import Foundation
import SwiftUI

struct FinanceView: View {
    @EnvironmentObject var store: FarmStore
    @State private var showingAddExpense = false
    @State private var showingAddIncome  = false
    @State private var selectedTab       = 0

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {

                // Summary bar
                HStack {
                    VStack(alignment: .leading) {
                        Text("Net Profit")
                            .font(.caption).foregroundColor(.secondary)
                        Text("KES \(String(format: "%.0f", store.profit))")
                            .font(.title2).fontWeight(.bold)
                            .foregroundColor(store.profit >= 0 ? .green : .red)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Income: KES \(String(format: "%.0f", store.totalIncome))")
                            .font(.caption).foregroundColor(.green)
                        Text("Expenses: KES \(String(format: "%.0f", store.totalExpenses))")
                            .font(.caption).foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color(.systemGray6))

                Picker("", selection: $selectedTab) {
                    Text("Expenses").tag(0)
                    Text("Income").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                if selectedTab == 0 {
                    GroupedExpenseList()
                } else {
                    GroupedIncomeList()
                }
            }
            .navigationTitle("Finance")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Add Expense") { showingAddExpense = true }
                        Button("Add Income")  { showingAddIncome  = true }
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAddExpense) { AddExpenseView() }
            .sheet(isPresented: $showingAddIncome)  { AddIncomeView()  }
        }
    }
}

// MARK: — Grouped Expense List

struct GroupedExpenseList: View {
    @EnvironmentObject var store: FarmStore

    private var grouped: [(String, [Expense])] {
        groupByDay(store.expenses)
    }

    var body: some View {
        List {
            ForEach(grouped, id: \.0) { label, items in
                Section(header: Text(label)) {
                    ForEach(items) { expense in
                        ExpenseRow(expense: expense)
                    }
                    .onDelete { offsets in
                        // Map section offsets back to global offsets
                        let ids = Set(offsets.map { items[$0].id })
                        let globalOffsets = IndexSet(
                            store.expenses.enumerated()
                                .filter { ids.contains($0.element.id) }
                                .map { $0.offset }
                        )
                        store.deleteExpense(at: globalOffsets)
                    }
                }
            }
        }
    }
}

// MARK: — Grouped Income List

struct GroupedIncomeList: View {
    @EnvironmentObject var store: FarmStore

    private var grouped: [(String, [Income])] {
        groupByDay(store.incomes)
    }

    var body: some View {
        List {
            ForEach(grouped, id: \.0) { label, items in
                Section(header: Text(label)) {
                    ForEach(items) { income in
                        IncomeRow(income: income)
                    }
                    .onDelete { offsets in
                        let ids = Set(offsets.map { items[$0].id })
                        let globalOffsets = IndexSet(
                            store.incomes.enumerated()
                                .filter { ids.contains($0.element.id) }
                                .map { $0.offset }
                        )
                        store.deleteIncome(at: globalOffsets)
                    }
                }
            }
        }
    }
}

// MARK: — Row Views

struct ExpenseRow: View {
    let expense: Expense
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(expense.category).font(.headline)
                if !expense.note.isEmpty {
                    Text(expense.note).font(.caption).foregroundColor(.secondary)
                }
                Text(expense.date, style: .time)
                    .font(.caption2).foregroundColor(.secondary)
            }
            Spacer()
            Text("- KES \(String(format: "%.0f", expense.amount))")
                .fontWeight(.bold).foregroundColor(.red)
        }
    }
}

struct IncomeRow: View {
    let income: Income
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(income.type.rawValue).font(.headline)
                if income.quantity > 0 && income.unitPrice > 0 {
                    Text("\(formattedQty(income)) × KES \(String(format: "%.2f", income.unitPrice))")
                        .font(.caption).foregroundColor(.secondary)
                }
                if !income.note.isEmpty {
                    Text(income.note).font(.caption).foregroundColor(.secondary)
                }
                Text(income.date, style: .time)
                    .font(.caption2).foregroundColor(.secondary)
            }
            Spacer()
            Text("+ KES \(String(format: "%.0f", income.amount))")
                .fontWeight(.bold).foregroundColor(.green)
        }
    }

    private func formattedQty(_ income: Income) -> String {
        let qty = income.quantity
        switch income.type {
        case .milk:       return "\(String(format: "%.1f", qty)) L"
        case .eggs:       return "\(Int(qty)) eggs"
        case .meat:       return "\(String(format: "%.1f", qty)) kg"
        case .animalSale: return "\(Int(qty)) animals"
        case .other:      return "\(String(format: "%.1f", qty)) units"
        }
    }
}

// MARK: — Helpers

private func groupByDay<T: Dated>(_ items: [T]) -> [(String, [T])] {
    let cal = Calendar.current
    let fmt = DateFormatter()
    fmt.dateStyle = .full      // "Wednesday, 1 April 2026"

    var dict: [(String, [T])] = []
    var keys: [String] = []

    for item in items {
        let label: String
        if cal.isDateInToday(item.date) {
            label = "Today"
        } else if cal.isDateInYesterday(item.date) {
            label = "Yesterday"
        } else {
            label = fmt.string(from: item.date)
        }

        if let idx = keys.firstIndex(of: label) {
            dict[idx].1.append(item)
        } else {
            keys.append(label)
            dict.append((label, [item]))
        }
    }
    return dict
}

protocol Dated {
    var date: Date { get }
}
extension Expense: Dated {}
extension Income:  Dated {}
