//
//  Book.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//


import Foundation
import SwiftData

@Model
class LibraryBook {
    var id: UUID
    var title: String
    var author: String
    var genre: String
    var totalPages: Int
    var pagesRead: Int
    var status: String
    var dateAdded: Date

    init(title: String, author: String, genre: String,
         totalPages: Int, pagesRead: Int = 0,
         status: String = "Want to Read") {

        self.id = UUID()
        self.title = title
        self.author = author
        self.genre = genre
        self.totalPages = totalPages
        self.pagesRead = pagesRead
        self.status = status
        self.dateAdded = Date()
    }
}

