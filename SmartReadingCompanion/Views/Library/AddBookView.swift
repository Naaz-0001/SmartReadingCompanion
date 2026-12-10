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

    @State private var showValidationAlert = false
    @State private var validationMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Book Information") {
                    TextField("Book Title", text: $title)

                    TextField("Author", text: $author)

                    TextField("Genre", text: $genre)
                }

                Section("Reading Information") {
                    Stepper(
                        "Total Pages: \(totalPages)",
                        value: $totalPages,
                        in: 0...5000
                    )
                }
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
                        saveBook()
                    }
                }
            }
            .alert("Invalid Book Information", isPresented: $showValidationAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(validationMessage)
            }
        }
    }

    private func saveBook() {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedAuthor = author.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)

        if cleanedTitle.isEmpty {
            validationMessage = "Please enter a book title."
            showValidationAlert = true
            return
        }

        if cleanedAuthor.isEmpty {
            validationMessage = "Please enter the author's name."
            showValidationAlert = true
            return
        }

        if totalPages <= 0 {
            validationMessage = "Total pages must be greater than zero."
            showValidationAlert = true
            return
        }

        viewModel.addBook(
            title: cleanedTitle,
            author: cleanedAuthor,
            genre: cleanedGenre,
            totalPages: totalPages,
            context: context
        )

        dismiss()
    }
}

#Preview {
    AddBookView()
        .modelContainer(for: LibraryBook.self)
}
