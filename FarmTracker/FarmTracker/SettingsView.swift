//
//  SettingsView.swift
//  FarmTracker
//
//  Created by Student1 on 01/04/2026.
//

import Foundation
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @AppStorage("colorScheme") private var colorSchemePreference: String = "system"

    var body: some View {
        NavigationView {
            List {

                // ── Appearance ───────────────────────────────────────────
                Section(header: Text("Appearance")) {
                    Picker("Theme", selection: $colorSchemePreference) {
                        Text("System default").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                    .padding(.vertical, 4)
                }

                // ── Account ──────────────────────────────────────────────
                Section(header: Text("Account")) {
                    // ✅ Farmer name — live from farmerProfile
                    HStack {
                        Text("Name")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(authVM.farmerProfile?.name ?? "—")
                            .font(.subheadline)
                    }

                    // ✅ Email — live from farmerProfile
                    HStack {
                        Text("Email")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(authVM.farmerProfile?.email ?? "—")
                            .font(.subheadline)
                    }

                    // Active farm
//                    HStack {
//                        Text("Active Farm")
//                            .foregroundColor(.secondary)
//                        Spacer()
//                        Text(authVM.activeFarmName)
//                            .font(.subheadline)
//                            .foregroundColor(.farmGreen)
//                    }

                    Button(role: .destructive) {
                        authVM.logout()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Log Out").fontWeight(.medium)
                            Spacer()
                        }
                    }
                }

                // ── About ────────────────────────────────────────────────
                Section(header: Text("About")) {
                    HStack {
                        Text("App")
                        Spacer()
                        Text("Farm Manager").foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0").foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
        .preferredColorScheme(resolvedColorScheme)
    }

    private var resolvedColorScheme: ColorScheme? {
        switch colorSchemePreference {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }
}
