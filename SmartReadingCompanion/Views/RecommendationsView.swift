//
//  RecommendationsView.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import SwiftUI
import SwiftData

struct RecommendationsView: View {

    @Query private var libraryBooks: [LibraryBook]

    @StateObject private var viewModel =
        RecommendationViewModel()

    // Detect changes in the user's reading history

    private var librarySignature: String {

        libraryBooks.map { book in

            "\(book.id)|\(book.title)|\(book.author)|\(book.genre)|\(book.pagesRead)|\(book.totalPages)|\(book.status)"

        }
        .sorted()
        .joined(separator: ";")
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // Recommendation Header

                HStack {

                    VStack(alignment: .leading, spacing: 6) {

                        Text("Recommended for You")
                            .font(.title2)
                            .bold()

                        Text(
                            "Discover your next favourite book."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {

                        Task {
                            await viewModel.loadRecommendations(
                                libraryBooks: libraryBooks
                            )
                        }

                    } label: {

                        Image(systemName: "arrow.clockwise")
                            .font(.title3)
                    }
                    .disabled(viewModel.isLoading)
                }

                // Preferred Genres

                if !viewModel.preferredGenres.isEmpty {

                    VStack(alignment: .leading, spacing: 10) {

                        Text("Based on Your Reading History")
                            .font(.headline)

                        ScrollView(
                            .horizontal,
                            showsIndicators: false
                        ) {

                            HStack {

                                ForEach(
                                    viewModel.preferredGenres,
                                    id: \.self
                                ) { genre in

                                    Text(genre.capitalized)
                                        .font(.subheadline)
                                        .foregroundStyle(.blue)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Color.blue.opacity(0.1)
                                        )
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }

                } else {

                    Text(
                        "Start adding and reading books to receive personalized recommendations."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .background(Color.blue.opacity(0.08))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }

                // Loading State

                if viewModel.isLoading {

                    ProgressView("Loading recommendations...")
                        .frame(maxWidth: .infinity)
                        .padding(30)

                // Error State

                } else if let error = viewModel.errorMessage {

                    VStack(spacing: 12) {

                        Image(
                            systemName: "exclamationmark.triangle"
                        )
                        .font(.largeTitle)
                        .foregroundStyle(.orange)

                        Text(error)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Button("Try Again") {

                            Task {
                                await viewModel.loadRecommendations(
                                    libraryBooks: libraryBooks
                                )
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()

                // Recommendation Results

                } else if !viewModel.recommendations.isEmpty {

                    LazyVStack(spacing: 12) {

                        ForEach(
                            viewModel.recommendations
                        ) { book in

                            NavigationLink {

                                GoogleBookDetailsView(
                                    book: book
                                )

                            } label: {

                                HStack {

                                    BookRowView(book: book)

                                    Image(
                                        systemName: "chevron.right"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                                .padding(10)
                                .background(
                                    Color.gray.opacity(0.07)
                                )
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 12
                                    )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                } else {

                    Text("No recommendations available.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .padding()
        }
        .task(id: librarySignature) {

            await viewModel.loadRecommendations(
                libraryBooks: libraryBooks
            )
        }
    }
}
