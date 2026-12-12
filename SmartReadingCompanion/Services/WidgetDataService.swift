//
//  WidgetDataService.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-11.
//

import Foundation

struct WidgetData: Codable {
    var goalCurrent: Int
    var goalTarget: Int
    var goalDescription: String
    var bookTitle: String?
    var bookAuthor: String?
    var bookPagesRead: Int
    var bookTotalPages: Int
    
    // Goal progress from 0 to 1.
    var goalFraction: Double {
        goalTarget > 0 ? min(Double(goalCurrent) / Double(goalTarget), 1) : 0
    }
    
    // Current book progress from 0 to 1.
    var bookFraction: Double {
        bookTotalPages > 0 ? min(Double(bookPagesRead) / Double(bookTotalPages), 1) : 0
    }
    
    // Sample data for the widget gallery and previews.
    static let sample = WidgetData(goalCurrent: 7, goalTarget: 20, goalDescription: "books in 2026",
                                   bookTitle: "Book Title", bookAuthor: "Author Name",
                                   bookPagesRead: 120, bookTotalPages: 309)

    // Shown before the app has saved anything.
    static let empty = WidgetData(goalCurrent: 0, goalTarget: 20, goalDescription: "books this year",
                                  bookTitle: nil, bookAuthor: nil,
                                  bookPagesRead: 0, bookTotalPages: 0)
}

class WidgetDataService {
    private let defaults = UserDefaults(suiteName: "group.com.shehnaz.SmartReadingCompanion")
    private let key = "widgetData"
    
    // Saves the widget data to the shared App Group storage.
    func save(_ data: WidgetData) {
        do {
            let encoded = try JSONEncoder().encode(data)
            defaults?.set(encoded, forKey: key)
        } catch {
            print("Error saving widget data: \(error)")
        }
    }

    // Loads the widget data or empty data if the app hasn't saved any yet.
    func load() -> WidgetData {
        guard let saved = defaults?.data(forKey: key),
              let data = try? JSONDecoder().decode(WidgetData.self, from: saved) else {
            return .empty
        }
        return data
    }
}
