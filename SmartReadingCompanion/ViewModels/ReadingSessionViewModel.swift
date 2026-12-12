//
//  ReadingSessionViewModel.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-10.
//

import Foundation
import SwiftData
import CoreLocation
import Observation

@Observable
class ReadingSessionViewModel{
    var pagesRead: Int = 0
    var minutesSpent: Int = 0
    
    var showError: Bool = false
    var errorMessage: String = ""
    
    func remainingPages(for book: LibraryBook) -> Int {
        max(book.totalPages - book.pagesRead, 0)
    }
    
    func saveSession(for book: LibraryBook, location: CLLocation?, placeName: String?, context: ModelContext) -> Bool {
        guard pagesRead > 0 else {
            errorMessage = "Pages read must be greater than zero."
            showError = true
            return false
        }
        
        guard minutesSpent > 0 else {
            errorMessage = "Minutes must be greater than zero."
            showError = true
            return false
        }
        
        let session = ReadingSession(
            bookID: book.id,
            bookTitle: book.title,
            pagesRead: pagesRead,
            minutesSpent: minutesSpent,
            latitude: location?.coordinate.latitude,
            longitude: location?.coordinate.longitude,
            placeName: placeName
        )
        
        context.insert(session)
        
        updateProgress(for: book)
        
        do {
            try context.save()
            
            // Refresh the home-screen widget with the new progress
            let books = (try? context.fetch(FetchDescriptor<LibraryBook>())) ?? []
            let sessions = (try? context.fetch(FetchDescriptor<ReadingSession>())) ?? []
            StatisticsViewModel().updateWidget(books: books, sessions: sessions)
            
            return true
        } catch {
            errorMessage = "Could not save the session. Please try again."
            showError = true
            print("Error saving session: \(error)")
            return false
        }
    }
    
    private func updateProgress(for book: LibraryBook) {
        book.pagesRead = min(book.pagesRead + pagesRead, book.totalPages)
        
        if book.pagesRead >= book.totalPages {
            book.status = "Finished"
        } else if book.status == "Want to Read" {
            book.status = "Reading"
        }
    }
    
    func deleteSession(_ session: ReadingSession, context: ModelContext) {
        context.delete(session)
        
        do {
            try context.save()
        } catch {
            print("Error deleting session: \(error)")
        }
    }
}
