//
//  BookViewModel.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import Foundation
import SwiftData
import Observation

@Observable
class BookViewModel {

    func addBook(
        title: String,
        author: String,
        genre: String,
        totalPages: Int,
        context: ModelContext
    ) {
        let book = LibraryBook(
            title: title,
            author: author,
            genre: genre,
            totalPages: totalPages
        )

        context.insert(book)
        
        do {
                try context.save()
            } catch {
                print("Error saving book: \(error)")
            }
    }

    func deleteBook(_ book: LibraryBook, context: ModelContext) {
        context.delete(book)
    }

    func updateBook(
        _ book: LibraryBook,
        title: String,
        author: String,
        genre: String,
        totalPages: Int,
        pagesRead: Int,
        status: String
    ) {
        book.title = title
        book.author = author
        book.genre = genre
        book.totalPages = totalPages
        book.pagesRead = pagesRead
        book.status = status
    }
}

