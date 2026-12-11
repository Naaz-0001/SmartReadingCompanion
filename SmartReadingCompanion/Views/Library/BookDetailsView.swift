//
//  BookDetailsView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//


import SwiftUI
import SwiftData

struct BookDetailsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var showEdit = false
    @State private var showDeleteConfirmation = false
    @State private var showLogSession = false

    @Bindable var book: LibraryBook
    
    @Query(sort: \ReadingSession.date, order: .reverse)
    private var allSessions: [ReadingSession]
    
    private var bookSessions: [ReadingSession] {
        allSessions.filter { $0.bookID == book.id }
    }

    var body: some View {
        Form {
            Section("Book Information") {
                Text(book.title)
                Text(book.author)
                Text(book.genre)
                Text("Total Pages: \(book.totalPages)")
            }

            Section("Reading Progress") {
                Stepper(
                    "Pages Read: \(book.pagesRead)",
                    value: $book.pagesRead,
                    in: 0...max(book.totalPages, 0)
                )

                Picker("Status", selection: $book.status) {
                    Text("Want to Read").tag("Want to Read")
                    Text("Reading").tag("Reading")
                    Text("Finished").tag("Finished")
                }
                

                ProgressView(
                    value: Double(book.pagesRead),
                    total: Double(max(book.totalPages, 1))
                )
            }
            
            Section {
                Button("Log Session") {
                    showLogSession = true
                }
                .bold()
            }
            
            Section("Past Sessions") {
                if bookSessions.isEmpty {
                    Text("No reading sessions yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(bookSessions) { session in
                        Text("\(session.date.formatted(.dateTime.month(.abbreviated).day())) · \(session.pagesRead) pages · \(session.minutesSpent) min · \(session.placeName ?? "No Location")")
                            .font(.subheadline)
                    }
                }
            }

            Section {
                Button("Edit Book") {
                    showEdit = true
                }
            }

            Section {
                Button("Delete Book", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }
        }
        .navigationTitle(book.title)
        .sheet(isPresented: $showEdit) {
            EditBookView(book: book)
        }
        .sheet(isPresented: $showLogSession) {
            LogSessionView(book: book)
        }
        .alert("Delete Book?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }

            Button("Delete", role: .destructive) {
                context.delete(book)

                do {
                    try context.save()
                    dismiss()
                } catch {
                    print("Error deleting book: \(error)")
                }
            }
        } message: {
            Text("Are you sure you want to delete this book? This action cannot be undone.")
        }
    }
}

#Preview {
    NavigationStack {
        BookDetailsView(
            book: LibraryBook(
                title: "Sample Book",
                author: "Sample Author",
                genre: "Fiction",
                totalPages: 200
            )
        )
    }
    .modelContainer(for: [LibraryBook.self, ReadingSession.self], inMemory: true)
}
