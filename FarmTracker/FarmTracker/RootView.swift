//
//  RootView.swift
//  FarmTracker
//
//  Created by Student1 on 27/03/2026.
//

//
//  RootView.swift
//  FarmTracker
//

import Foundation
import SwiftUI

struct RootView: View {
    @StateObject var authVM = AuthViewModel()
    @StateObject var store = FarmStore()

    var body: some View {
        Group {
            if authVM.currentUser != nil {
                if authVM.isAdmin {
                    // NEW: admin goes to their own panel
                    AdminDashboardView()
                        .environmentObject(authVM)
                } else {
                    // Original farmer flow — unchanged
                    ContentView()
                        .environmentObject(store)
                        .environmentObject(authVM)
                        .onAppear {
                            store.fetchAll()
                        }
                }
            } else {
                AuthView()
                    .environmentObject(authVM)
            }
        }
    }
}
