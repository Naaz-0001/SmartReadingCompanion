//
//  HomeView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//



import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: \LibraryBook.dateAdded, order: .reverse)
    private var books: [LibraryBook]

    @State private var searchText = ""
    @State private var selectedStatus = "All"
    @State private var showAddBook = false

    var filteredBooks: [LibraryBook] {
        let statusFilteredBooks = selectedStatus == "All"
            ? books
            : books.filter { $0.status == selectedStatus }

        if searchText.isEmpty {
            return statusFilteredBooks
        }

        return statusFilteredBooks.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.author.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        VStack {
            Picker("Status", selection: $selectedStatus) {
                Text("All").tag("All")
                Text("Want to Read").tag("Want to Read")
                Text("Reading").tag("Reading")
                Text("Finished").tag("Finished")
            }
            .pickerStyle(.menu)
            .padding()

            List {
                ForEach(filteredBooks) { book in
                    NavigationLink {
                        BookDetailsView(book: book)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(book.title)
                                .font(.headline)

                            Text(book.author)
                                .foregroundStyle(.secondary)

                            Text(book.status)
                                .font(.caption)
                        }
                    }
                }
            }
            .searchable(text: $searchText)
            .searchable(text: $searchText)
        }
        .navigationTitle("My Library")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddBook = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddBook) {
            AddBookView()
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .modelContainer(for: LibraryBook.self)
}

