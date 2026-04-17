//
//  LivestockView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import Foundation
import SwiftUI

struct LivestockView: View {
    @EnvironmentObject var store: FarmStore
    @State private var showingAddAnimal = false
    @State private var sellTarget: Animal?

    var body: some View {
        NavigationView {
            Group {
                if store.animals.isEmpty {
                    VStack(spacing: 16) {
                        Text("🐾").font(.system(size: 60))
                        Text("No animals yet")
                            .font(.title2).fontWeight(.bold)
                        Text("Tap + to add your first group")
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(store.animals) { animal in
                            AnimalGroupRow(animal: animal, onSell: { sellTarget = animal })
                        }
                        .onDelete(perform: store.deleteAnimalGroup)
                    }
                }
            }
            .navigationTitle("My Animals")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddAnimal = true } label: {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) { EditButton() }
            }
            .sheet(isPresented: $showingAddAnimal) { AddAnimalView() }
            .sheet(item: $sellTarget) { animal in SellAnimalView(animal: animal) }
        }
    }
}

struct AnimalGroupRow: View {
    @EnvironmentObject var store: FarmStore
    let animal: Animal
    let onSell: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Text(animal.icon)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(animal.label)
                        .font(.headline)
                    Text("\(String(format: "%.1f", animal.dailyFeedKg)) kg feed/head/day")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Count stepper
                HStack(spacing: 0) {
                    Button {
                        store.updateAnimalCount(id: animal.id, delta: -1)
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.title2)
                            .foregroundColor(animal.count > 0 ? .orange : .gray)
                    }
                    .buttonStyle(.plain)
                    .disabled(animal.count == 0)

                    Text("\(animal.count)")
                        .font(.title3).fontWeight(.bold)
                        .frame(minWidth: 36)
                        .multilineTextAlignment(.center)

                    Button {
                        store.updateAnimalCount(id: animal.id, delta: +1)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.green)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Sell button
            Button {
                onSell()
            } label: {
                Label("Record Sale", systemImage: "tag.fill")
                    .font(.caption)
                    .foregroundColor(.teal)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
    }
}

    
func iconFor(_ type: String) -> String {
        switch type {
        case "Cow":     return "🐄"
        case "Goat":    return "🐐"
        case "Chicken": return "🐔"
        case "Pig":     return "🐖"
        case "Sheep":   return "🐑"
        default:        return "🐾"
    }
}

