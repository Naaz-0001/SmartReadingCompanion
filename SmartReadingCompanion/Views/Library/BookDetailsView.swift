//
//  BookDetailsView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import SwiftUI


import SwiftUI
import SwiftData

struct BookDetailsView: View {
    @Environment(\.modelContext) private var context

    @State private var viewModel = BookViewModel()
    @State private var showEdit = false

    @Bindable var book: LibraryBook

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

            Button("Edit Book") {
                showEdit = true
            }
        }
        .navigationTitle(book.title)
        .sheet(isPresented: $showEdit) {
            EditBookView(book: book)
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
    .modelContainer(for: LibraryBook.self)
}
