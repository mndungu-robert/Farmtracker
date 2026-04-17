//
//  FarmStore.swift
//  FarmTracker
//

//
//  FarmStore.swift
//  FarmTracker
//

//
//  FarmStore.swift
//  FarmTracker
//
//  FIX: snapshot listeners are now tracked in `listeners` array.
//  When switchFarm() or fetchAll() is called the old listeners are
//  removed first, so the previous farm's data is fully cleared and
//  replaced by the new farm's data.
//

import Foundation
import Combine
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

class FarmStore: ObservableObject {

    @Published var animals:    [Animal]    = []
    @Published var feedStocks: [FeedStock] = []
    @Published var expenses:   [Expense]   = []
    @Published var incomes:    [Income]    = []

    private let db = Firestore.firestore()

    // Set this before calling fetchAll() to scope queries to a specific farm.
    // nil = original flat path  users/{uid}/{collection}
    var activeFarmID: String? = nil

    // Track active listeners so we can remove them when switching farms
    private var listeners: [ListenerRegistration] = []

    private var userID: String { Auth.auth().currentUser?.uid ?? "" }

    private func ref(_ collection: String) -> CollectionReference? {
        guard !userID.isEmpty else { return nil }
        if let fid = activeFarmID, !fid.isEmpty {
            return db.collection("users").document(userID)
                     .collection("farms").document(fid)
                     .collection(collection)
        }
        return db.collection("users").document(userID).collection(collection)
    }

    init() {}

    // MARK: — fetchAll
    // Removes ALL existing snapshot listeners first, then clears local data,
    // then re-attaches under the current activeFarmID path.
    func fetchAll() {
        guard !userID.isEmpty else { return }

        // 1. Remove old listeners so previous farm data stops arriving
        listeners.forEach { $0.remove() }
        listeners.removeAll()

        // 2. Clear local arrays so the UI shows blank while new data loads
        //    (prevents old farm's data staying visible during the switch)
        DispatchQueue.main.async {
            self.animals    = []
            self.feedStocks = []
            self.expenses   = []
            self.incomes    = []
        }

        // 3. Re-attach listeners under the new path
        fetchAnimals()
        fetchFeedStocks()
        fetchExpenses()
        fetchIncomes()
    }

    // MARK: — Animals

    func fetchAnimals() {
        guard let r = ref("animals") else { return }
        let l = r.addSnapshotListener { snap, _ in
            guard let docs = snap?.documents else { return }
            DispatchQueue.main.async {
                self.animals = docs.compactMap { try? $0.data(as: Animal.self) }
            }
        }
        listeners.append(l)
    }

    func addAnimalGroup(_ animal: Animal) {
        guard let r = ref("animals") else { return }
        try? r.document(animal.id.uuidString).setData(from: animal)
    }

    func updateAnimalCount(id: UUID, delta: Int) {
        guard let r = ref("animals"),
              let idx = animals.firstIndex(where: { $0.id == id }) else { return }
        let newCount = max(0, animals[idx].count + delta)
        r.document(id.uuidString).updateData(["count": newCount])
    }

    func deleteAnimalGroup(at offsets: IndexSet) {
        guard let r = ref("animals") else { return }
        offsets.forEach { r.document(animals[$0].id.uuidString).delete() }
    }

    func sellAnimals(groupID: UUID, count: Int, pricePerHead: Double, note: String) {
        updateAnimalCount(id: groupID, delta: -count)
        guard let group = animals.first(where: { $0.id == groupID }) else { return }
        let income = Income.make(
            type: .animalSale,
            quantity: Double(count),
            unitPrice: pricePerHead,
            date: Date(),
            note: note.isEmpty ? "\(count) \(group.label)" : note,
            animalGroupID: groupID.uuidString,
            animalsSold: count
        )
        addIncome(income)
    }

    // MARK: — Feed Stocks

    func fetchFeedStocks() {
        guard let r = ref("feedStocks") else { return }
        let l = r.addSnapshotListener { snap, _ in
            guard let docs = snap?.documents else { return }
            DispatchQueue.main.async {
                self.feedStocks = docs.compactMap { try? $0.data(as: FeedStock.self) }
                self.runAutoDeductIfNeeded()
            }
        }
        listeners.append(l)
    }

    func addFeedStock(_ stock: FeedStock) {
        guard let r = ref("feedStocks") else { return }
        try? r.document(stock.id.uuidString).setData(from: stock)
    }

    func topUpFeed(for animalType: String, amount: Double) {
        guard let r = ref("feedStocks"),
              let stock = feedStocks.first(where: { $0.animalType == animalType }) else { return }
        r.document(stock.id.uuidString).updateData(["quantityKg": stock.quantityKg + amount])
    }

    func logFeedConsumption(for animalType: String, amount: Double) {
        guard let r = ref("feedStocks"),
              let stock = feedStocks.first(where: { $0.animalType == animalType }) else { return }
        r.document(stock.id.uuidString)
            .updateData(["quantityKg": max(0, stock.quantityKg - amount)])
    }

    func runAutoDeductIfNeeded() {
        let today = todayString()
        for stock in feedStocks {
            guard stock.lastDeductedDate != today else { continue }
            let totalConsumption = animals
                .filter { $0.type == stock.animalType }
                .reduce(0.0) { $0 + $1.totalDailyFeedKg }
            guard totalConsumption > 0 else { continue }
            guard let r = ref("feedStocks") else { continue }
            let newQty = max(0, stock.quantityKg - totalConsumption)
            r.document(stock.id.uuidString).updateData([
                "quantityKg": newQty,
                "lastDeductedDate": today
            ])
        }
    }

    private func todayString() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: Date())
    }

    // MARK: — Expenses

    func fetchExpenses() {
        guard let r = ref("expenses") else { return }
        let l = r.addSnapshotListener { snap, _ in
            guard let docs = snap?.documents else { return }
            DispatchQueue.main.async {
                self.expenses = docs
                    .compactMap { try? $0.data(as: Expense.self) }
                    .sorted { $0.date > $1.date }
            }
        }
        listeners.append(l)
    }

    func addExpense(_ expense: Expense) {
        guard let r = ref("expenses") else { return }
        try? r.document(expense.id.uuidString).setData(from: expense)
    }

    func deleteExpense(at offsets: IndexSet) {
        guard let r = ref("expenses") else { return }
        offsets.forEach { r.document(expenses[$0].id.uuidString).delete() }
    }

    // MARK: — Incomes

    func fetchIncomes() {
        guard let r = ref("incomes") else { return }
        let l = r.addSnapshotListener { snap, _ in
            guard let docs = snap?.documents else { return }
            DispatchQueue.main.async {
                self.incomes = docs
                    .compactMap { try? $0.data(as: Income.self) }
                    .sorted { $0.date > $1.date }
            }
        }
        listeners.append(l)
    }

    func addIncome(_ income: Income) {
        guard let r = ref("incomes") else { return }
        try? r.document(income.id.uuidString).setData(from: income)
    }

    func deleteIncome(at offsets: IndexSet) {
        guard let r = ref("incomes") else { return }
        offsets.forEach { r.document(incomes[$0].id.uuidString).delete() }
    }

    // MARK: — Computed

    var totalIncome:   Double { incomes.reduce(0)  { $0 + $1.amount } }
    var totalExpenses: Double { expenses.reduce(0) { $0 + $1.amount } }
    var profit:        Double { totalIncome - totalExpenses }
    var totalAnimals:  Int    { animals.reduce(0)  { $0 + $1.count } }
    var lowFeedAlerts: [FeedStock] { feedStocks.filter { $0.isLowOnFeed } }
    var hasAlerts:     Bool   { !lowFeedAlerts.isEmpty }

    // Distinct animal types currently on this farm — used by AddFeedStockView
    var animalTypesOnFarm: [String] {
        let types = animals.map { $0.type }
        // Preserve order of first appearance, deduplicate
        var seen = Set<String>()
        return types.filter { seen.insert($0).inserted }
    }
}
