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
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [LibraryBook.self, ReadingSession.self] )
    }
}
