//
//  AuthViewModel.swift
//  FarmTracker
//
//  Created by Student1 on 26/03/2026.
//

//
//  AuthViewModel.swift
//  FarmTracker
//

import Foundation
import SwiftUI
import Combine
import FirebaseAuth
import FirebaseFirestore

class AuthViewModel: ObservableObject {
    @Published var currentUser: FirebaseAuth.User? = nil
    @Published var farmerProfile: FarmerProfile? = nil
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var isAdmin = false  // NEW — read from Firestore role field

    private let db = Firestore.firestore()

    init() {
        self.currentUser = Auth.auth().currentUser
        if let user = currentUser {
            fetchProfile(for: user.uid)
        }
    }

    // MARK: — Register New Farmer (original, unchanged)
    func register(email: String, password: String, name: String, farmName: String, location: String) {
        isLoading = true
        errorMessage = ""

        Auth.auth().createUser(withEmail: email, password: password) { authResult, error in
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            guard let user = authResult?.user else { return }

            // Seed first farm so the farms array is never empty
            let firstFarm = Farm(name: farmName, location: location)
            let profile = FarmerProfile(
                id: user.uid,
                name: name,
                farmName: farmName,
                location: location,
                email: email,
                farms: [firstFarm],
                activeFarmID: firstFarm.id
            )
            self.saveProfile(profile)
            self.currentUser = user
            self.farmerProfile = profile
        }
    }

    // MARK: — Login existing Farmer (original, unchanged)
    func login(email: String, password: String) {
        isLoading = true
        errorMessage = ""

        Auth.auth().signIn(withEmail: email, password: password) { authResult, error in
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            guard let user = authResult?.user else { return }
            self.currentUser = user
            self.fetchProfile(for: user.uid)
        }
    }

    // MARK: — Logout (original, unchanged)
    func logout() {
        do {
            try Auth.auth().signOut()
            self.currentUser = nil
            self.farmerProfile = nil
            self.isAdmin = false
        } catch {
            self.errorMessage = "Failed to sign out"
        }
    }

    // MARK: — Save profile to Firestore (original, unchanged)
    private func saveProfile(_ profile: FarmerProfile) {
        do {
            try db.collection("users")
                .document(profile.id)
                .setData(from: profile)
        } catch {
            self.errorMessage = "Failed to save profile"
        }
    }

    // MARK: — Fetch profile from Firestore
    // Original logic. Only addition: read `role` field and dispatch to main thread.
    func fetchProfile(for userID: String) {
        db.collection("users").document(userID).getDocument { snapshot, error in
            if let error = error {
                print("Error getting document: \(error)")
                return
            }
            do {
                let profile = try snapshot?.data(as: FarmerProfile.self)
                let role = snapshot?.data()?["role"] as? String ?? ""
                // Firestore completion can run on a background thread,
                // so dispatch @Published mutations to main thread.
                DispatchQueue.main.async {
                    self.farmerProfile = profile
                    self.isAdmin = (role == "admin")
                }
            } catch {
                print("Error decoding profile: \(error)")
            }
        }
    }

    // MARK: — NEW: Add a farm to this account
    func addFarm(name: String, location: String) {
        guard var profile = farmerProfile else { return }
        let newFarm = Farm(name: name, location: location)
        profile.farms.append(newFarm)
        profile.activeFarmID = newFarm.id   // auto-switch to new farm
        farmerProfile = profile
        saveProfile(profile)
    }

    // MARK: — NEW: Switch active farm (caller must also call store.fetchAll())
    func switchFarm(to farmID: String) {
        guard var profile = farmerProfile else { return }
        profile.activeFarmID = farmID
        farmerProfile = profile
        saveProfile(profile)
    }

    // MARK: — NEW: Admin actions

    func deactivateFarmer(uid: String, completion: @escaping (Bool) -> Void) {
        db.collection("users").document(uid)
            .updateData(["status": "deactivated"]) { error in
                DispatchQueue.main.async { completion(error == nil) }
            }
    }

    func reactivateFarmer(uid: String, completion: @escaping (Bool) -> Void) {
        db.collection("users").document(uid)
            .updateData(["status": "active"]) { error in
                DispatchQueue.main.async { completion(error == nil) }
            }
    }

    func deleteFarmerProfile(uid: String, completion: @escaping (Bool) -> Void) {
        db.collection("users").document(uid).delete { error in
            DispatchQueue.main.async { completion(error == nil) }
        }
    }
}
