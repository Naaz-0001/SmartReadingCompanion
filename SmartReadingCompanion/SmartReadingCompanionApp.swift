//
//  SmartReadingCompanionApp.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import SwiftUI
import SwiftData


import SwiftUI
import SwiftData

@main
struct SmartReadingCompanionApp: App {
    @AppStorage("darkMode") private var darkMode = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(darkMode ? .dark : .light)
        }
        .modelContainer(for: [LibraryBook.self, ReadingSession.self] )
    }
}
