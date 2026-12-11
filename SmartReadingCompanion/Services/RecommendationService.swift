//
//  RecommendationService.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import Foundation

@MainActor
class RecommendationService {

    private let booksService = GoogleBooksService()

    // MARK: - Identify Preferred Genres

    func preferredGenres(
        from libraryBooks: [LibraryBook]
    ) -> [String] {

        var genreScores: [String: Int] = [:]

        for book in libraryBooks {

            let genre = book.genre.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased()

            guard !genre.isEmpty,
                  genre != "unknown",
                  genre != "unknown genre" else {
                continue
            }

            var score = 1

            // Give priority to completed books

            if book.totalPages > 0 &&
                book.pagesRead >= book.totalPages {

                score = 5

            } else if book.pagesRead > 0 {

                // Currently reading books

                score = 3
            }

            genreScores[genre, default: 0] += score
        }

        return genreScores.sorted {

            if $0.value == $1.value {
                return $0.key < $1.key
            }

            return $0.value > $1.value

        }.map { $0.key }
    }

    // MARK: - Generate Recommendations

    func recommendBooks(
        from libraryBooks: [LibraryBook]
    ) async throws -> [GoogleBook] {

        let genres = preferredGenres(
            from: libraryBooks
        )

        var recommendations: [GoogleBook] = []

        if genres.isEmpty {

            // Default suggestions for new users

            recommendations = try await booksService
                .fetchPopularBooks()

        } else {

            // Search books from top preferred genres

            for genre in genres.prefix(2) {

                do {

                    let books = try await booksService
                        .searchByGenre(genre: genre)

                    recommendations.append(
                        contentsOf: books
                    )

                } catch {

                    try Task.checkCancellation()

                    print(
                        "Unable to load genre: \(genre)"
                    )
                }
            }

            if recommendations.isEmpty {

                recommendations = try await booksService
                    .fetchPopularBooks()
            }
        }

        // Remove saved and duplicate books

        let savedBooks = Set(
            libraryBooks.map {
                bookKey(
                    title: $0.title,
                    author: $0.author
                )
            }
        )

        var seenBooks = savedBooks

        let filteredBooks = recommendations.filter { book in

            let key = bookKey(
                title: book.title,
                author: book.author
            )

            return seenBooks.insert(key).inserted
        }

        return Array(filteredBooks.prefix(15))
    }

    // MARK: - Unique Book Identifier

    private func bookKey(
        title: String,
        author: String
    ) -> String {

        let cleanTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).lowercased()

        let cleanAuthor = author.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).lowercased()

        return "\(cleanTitle)|\(cleanAuthor)"
    }
}
