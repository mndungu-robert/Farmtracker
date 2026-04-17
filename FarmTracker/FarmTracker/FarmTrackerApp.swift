//
//  FarmTrackerApp.swift
//  FarmTracker
//
//  Created by Student1 on 24/03/2026.
//

import SwiftUI
import Firebase
import FirebaseFirestore

@main
struct FarmTrackerApp: App {

    init() {
        FirebaseApp.configure()

        // Enable offline persistence so the app works without internet
        let settings = FirestoreSettings()
        settings.isPersistenceEnabled = true
        settings.cacheSizeBytes = FirestoreCacheSizeUnlimited
        Firestore.firestore().settings = settings
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
