//
//  EditBookView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//


import SwiftUI
import SwiftData

struct EditBookView: View {
    @Environment(\.dismiss) private var dismiss

    @Bindable var book: LibraryBook

    var body: some View {
        NavigationStack {
            Form {
                TextField("Book Title", text: $book.title)
                TextField("Author", text: $book.author)
                TextField("Genre", text: $book.genre)

                Stepper(
                    "Total Pages: \(book.totalPages)",
                    value: $book.totalPages,
                    in: 0...5000
                )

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
            }
            .navigationTitle("Edit Book")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    EditBookView(
        book: LibraryBook(
            title: "Sample Book",
            author: "Sample Author",
            genre: "Fiction",
            totalPages: 200
        )
    )
    .modelContainer(for: LibraryBook.self)
}

