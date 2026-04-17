//
//  AuthView.swift
//  FarmTracker
//
//  Created by Student1 on 27/03/2026.
//

import Foundation
import SwiftUI

struct AuthView: View {
    @State private var showingRegister = false
    
    var body: some View {
        if showingRegister {
            RegisterView(showingRegister: $showingRegister)
        } else {
            LoginView(showingRegister: $showingRegister)
        }
    }
}

// ── LOGIN ─────────────────────────────────────────────────────────
struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Binding var showingRegister: Bool
    
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // Header
                VStack(spacing: 8) {
                    Text("🌱")
                        .font(.system(size: 64))
                    Text("Farm Manager")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Welcome back, farmer!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 60)
                
                // Error
                if !authVM.errorMessage.isEmpty {
                    Text(authVM.errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Fields
                VStack(spacing: 12) {
                    TextField("Email address", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    SecureField("Password", text: $password)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                
                // Login button
                Button {
                    authVM.login(email: email, password: password)
                } label: {
                    Group {
                        if authVM.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Log In")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(email.isEmpty || password.isEmpty ? Color.gray : Color.green)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .disabled(email.isEmpty || password.isEmpty || authVM.isLoading)
                
                // Switch to register
                Button {
                    authVM.errorMessage = ""
                    showingRegister = true
                } label: {
                    Text("\(Text("Don't have an account? ").foregroundColor(.secondary))\(Text("Register here").foregroundColor(.green).bold())")
                }
                .font(.subheadline)
            }
        }
    }
}

// ── REGISTER ──────────────────────────────────────────────────────
struct RegisterView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Binding var showingRegister: Bool
    
    @State private var name = ""
    @State private var farmName = ""
    @State private var location = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    var passwordsMatch: Bool {
        password == confirmPassword
    }
    
    var formIsValid: Bool {
        !name.isEmpty &&
        !farmName.isEmpty &&
        !location.isEmpty &&
        !email.isEmpty &&
        password.count >= 6 &&
        passwordsMatch
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // Header
                VStack(spacing: 8) {
                    Text("🌾")
                        .font(.system(size: 64))
                    Text("Create Account")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Set up your farm profile")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 60)
                
                // Error
                if !authVM.errorMessage.isEmpty {
                    Text(authVM.errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Fields
                VStack(spacing: 12) {
                    TextField("Your full name", text: $name)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    TextField("Farm name (e.g. Maisha Farm)", text: $farmName)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    TextField("Location (e.g. Nakuru, Kenya)", text: $location)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    TextField("Email address", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    SecureField("Password (min. 6 characters)", text: $password)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    SecureField("Confirm password", text: $confirmPassword)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    // Password mismatch warning
                    if !confirmPassword.isEmpty && !passwordsMatch {
                        Text("Passwords do not match")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal)
                
                // Register button
                Button {
                    authVM.register(
                        email: email,
                        password: password,
                        name: name,
                        farmName: farmName,
                        location: location
                    )
                } label: {
                    Group {
                        if authVM.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Create Account")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(formIsValid ? Color.green : Color.gray)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .disabled(!formIsValid || authVM.isLoading)
                
                // Back to login
                Button {
                    authVM.errorMessage = ""
                    showingRegister = false
                } label: {
                    Text("\(Text("Already have an account? ").foregroundColor(.secondary))\(Text("Log in").foregroundColor(.green).bold())")
                }
                .font(.subheadline)
                .padding(.bottom, 32)
            }
        }
    }
}
