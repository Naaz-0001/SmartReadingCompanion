//
//  SearchViewModel.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import Foundation
import Combine

// MARK: - Search Category

enum SearchCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case title = "Title"
    case author = "Author"

    var id: String {
        rawValue
    }
}

// MARK: - Search ViewModel

@MainActor
class SearchViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var searchText: String = ""
    @Published var selectedCategory: SearchCategory = .all
    @Published var searchResults: [GoogleBook] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var hasSearched: Bool = false

    // MARK: - API Service

    private let booksService = GoogleBooksService()

    // MARK: - Search Books

    func searchBooks() async {

        guard !isLoading else {
            return
        }

        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !query.isEmpty else {
            searchResults = []
            errorMessage = "Please enter a book title or author."
            hasSearched = false
            return
        }

        isLoading = true
        errorMessage = nil
        hasSearched = true
        searchResults = []

        defer {
            isLoading = false
        }

        do {

            switch selectedCategory {

            case .all:
                searchResults = try await booksService.searchBooks(
                    query: query
                )

            case .title:
                searchResults = try await booksService.searchByTitle(
                    title: query
                )

            case .author:
                searchResults = try await booksService.searchByAuthor(
                    author: query
                )
            }

        } catch {

            searchResults = []
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Clear Search

    func clearSearch() {

        guard !isLoading else {
            return
        }

        searchText = ""
        searchResults = []
        errorMessage = nil
        hasSearched = false
    }

    // MARK: - Retry Search

    func retrySearch() async {
        await searchBooks()
    }
}

