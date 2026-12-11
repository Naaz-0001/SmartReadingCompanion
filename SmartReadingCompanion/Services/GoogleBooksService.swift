
//
//  GoogleBooksService.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import Foundation

// MARK: - API Errors

enum GoogleBooksError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The search URL is invalid."

        case .invalidResponse:
            return "Invalid response from Google Books."

        case .serverError(let statusCode):
            return "Google Books server error: \(statusCode)"

        case .decodingError:
            return "Unable to process book information."
        }
    }
}

// MARK: - Google Books API Service

class GoogleBooksService {

    private let baseURL =
        "https://www.googleapis.com/books/v1/volumes"

    private let apiKey =
        ProcessInfo.processInfo.environment["GOOGLE_BOOKS_API_KEY"] ?? ""

    // MARK: - General Book Search

    func searchBooks(
        query: String,
        maxResults: Int = 20
    ) async throws -> [GoogleBook] {

        let searchQuery = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !searchQuery.isEmpty else {
            return []
        }

        guard var components = URLComponents(
            string: baseURL
        ) else {
            throw GoogleBooksError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(
                name: "q",
                value: searchQuery
            ),
            URLQueryItem(
                name: "maxResults",
                value: String(min(max(maxResults, 1), 40))
            ),
            URLQueryItem(
                name: "printType",
                value: "books"
            ),
            URLQueryItem(
                name: "orderBy",
                value: "relevance"
            )
        ]

        if !apiKey.isEmpty {
            components.queryItems?.append(
                URLQueryItem(name: "key", value: apiKey)
            )
        }

        guard let url = components.url else {
            throw GoogleBooksError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse
        else {
            throw GoogleBooksError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw GoogleBooksError.serverError(
                httpResponse.statusCode
            )
        }

        do {
            let result = try JSONDecoder().decode(
                GoogleBooksResponse.self,
                from: data
            )

            return result.items ?? []

        } catch {
            throw GoogleBooksError.decodingError
        }
    }

    // MARK: - Search By Title

    func searchByTitle(
        title: String
    ) async throws -> [GoogleBook] {

        let books = try await searchBooks(
            query: title,
            maxResults: 40
        )

        return books.filter {
            $0.title.localizedCaseInsensitiveContains(title)
        }
    }

    // MARK: - Search By Author

    func searchByAuthor(
        author: String
    ) async throws -> [GoogleBook] {

        let books = try await searchBooks(
            query: author,
            maxResults: 40
        )

        return books.filter {
            $0.author.localizedCaseInsensitiveContains(author)
        }
    }

    // MARK: - Search By Genre

    func searchByGenre(
        genre: String
    ) async throws -> [GoogleBook] {

        let books = try await searchBooks(
            query: "subject:\(genre)",
            maxResults: 20
        )

        if books.isEmpty {
            return try await searchBooks(query: genre)
        }

        return books
    }

    // MARK: - Default Recommendations

    func fetchPopularBooks() async throws -> [GoogleBook] {

        return try await searchBooks(
            query: "bestselling fiction",
            maxResults: 15
        )
    }
}

