
//
//  SearchView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//  Book discovery implemented by Paraspreet Singh.
//

import SwiftUI

struct SearchView: View {

    @StateObject private var viewModel = SearchViewModel()

    var body: some View {

        VStack(spacing: 16) {

            // Search Bar

            HStack {

                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField(
                    "Search by title or author",
                    text: $viewModel.searchText
                )
                .submitLabel(.search)
                .onSubmit {
                    Task {
                        await viewModel.searchBooks()
                    }
                }
                .disabled(viewModel.isLoading)

                if !viewModel.searchText.isEmpty {

                    Button {
                        viewModel.clearSearch()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .padding(12)
            .background(Color.gray.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)

            // Search Category Picker

            Picker(
                "Search Category",
                selection: $viewModel.selectedCategory
            ) {
                ForEach(SearchCategory.allCases) { category in

                    Text(category.rawValue)
                        .tag(category)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .disabled(viewModel.isLoading)

            // Search Button

            Button {

                Task {
                    await viewModel.searchBooks()
                }

            } label: {

                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Search Books")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(12)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
            .disabled(
                viewModel.isLoading ||
                viewModel.searchText
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )
                    .isEmpty
            )

            // Search Content

            if viewModel.isLoading {

                Spacer()

                ProgressView("Searching for books...")
                    .padding()

                Spacer()

            } else if let error = viewModel.errorMessage {

                Spacer()

                VStack(spacing: 12) {

                    Image(
                        systemName: "exclamationmark.triangle"
                    )
                    .font(.system(size: 45))
                    .foregroundStyle(.orange)

                    Text("Something went wrong")
                        .font(.headline)

                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Button("Try Again") {

                        Task {
                            await viewModel.retrySearch()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()

                Spacer()

            } else if !viewModel.searchResults.isEmpty {

                // Book Search Results

                HStack {

                    Text("Search Results")
                        .font(.headline)

                    Spacer()

                    Text(
                        "\(viewModel.searchResults.count) books"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                List(viewModel.searchResults) { book in

                    HStack(alignment: .top, spacing: 14) {

                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.blue)
                            .frame(width: 55, height: 80)
                            .background(
                                Color.blue.opacity(0.1)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 8)
                            )

                        VStack(
                            alignment: .leading,
                            spacing: 6
                        ) {

                            Text(book.title)
                                .font(.headline)
                                .lineLimit(2)

                            Text(book.author)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text(book.genre)
                                .font(.caption)
                                .foregroundStyle(.blue)

                            if book.pageCount > 0 {

                                Text(
                                    "\(book.pageCount) pages"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()
                    }
                    .padding(.vertical, 6)
                }
                .listStyle(.plain)

            } else if viewModel.hasSearched {

                // No Results

                Spacer()

                VStack(spacing: 12) {

                    Image(systemName: "book.closed")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)

                    Text("No Books Found")
                        .font(.title3)
                        .bold()

                    Text(
                        "Try searching with a different title or author."
                    )
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .padding()

                Spacer()

            } else {

                // Initial Discover Screen

                Spacer()

                VStack(spacing: 15) {

                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 65))
                        .foregroundStyle(.blue)

                    Text("Discover Books")
                        .font(.title2)
                        .bold()

                    Text(
                        "Explore new books and find your next great read."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                    Text("Search by title or author to get started.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()

                Spacer()
            }
        }
        .padding(.top, 10)
        .navigationTitle("Discover")
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
}

