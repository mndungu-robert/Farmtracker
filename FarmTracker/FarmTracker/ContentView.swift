//
//  ContentView.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: FarmStore
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Home", systemImage: "house.fill") }

            LivestockView()
                .tabItem { Label("Animals", systemImage: "hare.fill") }

            FinanceView()
                .tabItem { Label("Finance", systemImage: "dollarsign.circle.fill") }

            FeedStockView()
                .tabItem { Label("Feed", systemImage: "leaf.fill") }
                .badge(store.lowFeedAlerts.count > 0 ? store.lowFeedAlerts.count : 0)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .accentColor(.green)
    }
}
#Preview {
    ContentView()
        .environmentObject(FarmStore())
        .environmentObject(AuthViewModel())
}
