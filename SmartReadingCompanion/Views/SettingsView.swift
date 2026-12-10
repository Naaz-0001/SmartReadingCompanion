//
//  SettingsView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import SwiftUI


import SwiftUI

struct SettingsView: View {
    @AppStorage("darkMode") var darkMode = false

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Dark Mode", isOn: $darkMode)
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
