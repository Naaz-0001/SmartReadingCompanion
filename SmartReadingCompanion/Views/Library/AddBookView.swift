//
//  AddBookView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//


import SwiftUI
import SwiftData

struct AddBookView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = BookViewModel()

    @State private var title = ""
    @State private var author = ""
    @State private var genre = ""
    @State private var totalPages = 0

    var body: some View {
        NavigationStack {
            Form {
                TextField("Book Title", text: $title)
                TextField("Author", text: $author)
                TextField("Genre", text: $genre)

                Stepper("Total Pages: \(totalPages)",
                        value: $totalPages,
                        in: 0...5000)
            }
            .navigationTitle("Add Book")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        viewModel.addBook(
                            title: title,
                            author: author,
                            genre: genre,
                            totalPages: totalPages,
                            context: context
                        )

                        dismiss()
                    }
                    .disabled(title.isEmpty || author.isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddBookView()
        .modelContainer(for: LibraryBook.self)
}
