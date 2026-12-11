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
    case servicesUnavailable

    var errorDescription: String? {

        switch self {

        case .invalidURL:
            return "Invalid search URL."

        case .invalidResponse:
            return "Invalid response from the server."

        case .serverError(let statusCode):
            return "Server error: \(statusCode)"

        case .decodingError:
            return "Unable to process book information."

        case .servicesUnavailable:
            return "Book services are currently unavailable. Please try again."
        }
    }
}

// MARK: - Open Library Response

struct OpenLibraryResponse: Codable {
    let docs: [OpenLibraryBook]
}

struct OpenLibraryBook: Codable {

    let key: String
    let title: String
    let author_name: [String]?
    let first_publish_year: Int?
    let number_of_pages_median: Int?
    let subject: [String]?
    let cover_i: Int?
    let publisher: [String]?
    let first_sentence: [String]?

    // Convert Open Library data into GoogleBook

    func toGoogleBook() -> GoogleBook {

        var imageLinks: ImageLinks? = nil

        if let coverID = cover_i {

            let coverURL =
                "https://covers.openlibrary.org/b/id/\(coverID)-M.jpg"

            imageLinks = ImageLinks(
                smallThumbnail: coverURL,
                thumbnail: coverURL
            )
        }

        let volumeInfo = VolumeInfo(
            title: title,
            authors: author_name,
            publisher: publisher?.first,
            publishedDate: first_publish_year.map {
                String($0)
            },
            description: first_sentence?.first.map {
                "Opening excerpt: \($0)"
            },
            pageCount: number_of_pages_median,
            categories: subject,
            averageRating: nil,
            imageLinks: imageLinks,
            language: nil
        )

        return GoogleBook(
            id: "openlibrary:\(key)",
            volumeInfo: volumeInfo
        )
    }
}

// MARK: - Book API Service

class GoogleBooksService {

    private let googleBaseURL =
        "https://www.googleapis.com/books/v1/volumes"

    private let openLibraryBaseURL =
        "https://openlibrary.org/search.json"

    private let apiKey =
        ProcessInfo.processInfo.environment[
            "GOOGLE_BOOKS_API_KEY"
        ] ?? ""

    // MARK: - General Search

    func searchBooks(
        query: String,
        maxResults: Int = 20
    ) async throws -> [GoogleBook] {

        return try await performSearch(
            query: query,
            searchType: "all",
            maxResults: maxResults
        )
    }

    // MARK: - Search By Title

    func searchByTitle(
        title: String
    ) async throws -> [GoogleBook] {

        return try await performSearch(
            query: title,
            searchType: "title",
            maxResults: 20
        )
    }

    // MARK: - Search By Author

    func searchByAuthor(
        author: String
    ) async throws -> [GoogleBook] {

        return try await performSearch(
            query: author,
            searchType: "author",
            maxResults: 20
        )
    }

    // MARK: - Search By Genre

    func searchByGenre(
        genre: String
    ) async throws -> [GoogleBook] {

        return try await performSearch(
            query: genre,
            searchType: "subject",
            maxResults: 20
        )
    }

    // MARK: - Default Recommendations

    func fetchPopularBooks() async throws -> [GoogleBook] {

        return try await performSearch(
            query: "fiction",
            searchType: "subject",
            maxResults: 15
        )
    }

    // MARK: - Primary and Fallback Search

    private func performSearch(
        query: String,
        searchType: String,
        maxResults: Int
    ) async throws -> [GoogleBook] {

        let cleanQuery = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanQuery.isEmpty else {
            return []
        }

        // First attempt: Google Books API

        do {

            let books = try await fetchGoogleBooks(
                query: cleanQuery,
                searchType: searchType,
                maxResults: maxResults
            )

            if !books.isEmpty {

                print("Books loaded from Google Books API")

                return books
            }

        } catch {

            try Task.checkCancellation()

            print(
                "Google Books unavailable: \(error.localizedDescription)"
            )

            print("Switching to Open Library API")
        }

        // Second attempt: Open Library API

        do {

            let books = try await fetchOpenLibraryBooks(
                query: cleanQuery,
                searchType: searchType,
                maxResults: maxResults
            )

            print("Books loaded from Open Library API")

            return books

        } catch {

            try Task.checkCancellation()

            print(
                "Open Library unavailable: \(error.localizedDescription)"
            )

            throw GoogleBooksError.servicesUnavailable
        }
    }

    // MARK: - Google Books API

    private func fetchGoogleBooks(
        query: String,
        searchType: String,
        maxResults: Int
    ) async throws -> [GoogleBook] {

        var searchQuery = query

        switch searchType {

        case "title":
            searchQuery = "intitle:\(query)"

        case "author":
            searchQuery = "inauthor:\(query)"

        case "subject":
            searchQuery = "subject:\(query)"

        default:
            searchQuery = query
        }

        guard var components = URLComponents(
            string: googleBaseURL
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
                URLQueryItem(
                    name: "key",
                    value: apiKey
                )
            )
        }

        guard let url = components.url else {
            throw GoogleBooksError.invalidURL
        }

        let data = try await fetchData(from: url)

        do {

            let response = try JSONDecoder().decode(
                GoogleBooksResponse.self,
                from: data
            )

            return response.items ?? []

        } catch {

            throw GoogleBooksError.decodingError
        }
    }

    // MARK: - Open Library API

    private func fetchOpenLibraryBooks(
        query: String,
        searchType: String,
        maxResults: Int
    ) async throws -> [GoogleBook] {

        guard var components = URLComponents(
            string: openLibraryBaseURL
        ) else {
            throw GoogleBooksError.invalidURL
        }

        var parameterName = "q"

        switch searchType {

        case "title":
            parameterName = "title"

        case "author":
            parameterName = "author"

        case "subject":
            parameterName = "subject"

        default:
            parameterName = "q"
        }

        components.queryItems = [

            URLQueryItem(
                name: parameterName,
                value: query
            ),

            URLQueryItem(
                name: "limit",
                value: String(min(max(maxResults, 1), 40))
            ),

            URLQueryItem(
                name: "fields",
                value: "key,title,author_name,first_publish_year,number_of_pages_median,subject,cover_i,publisher,first_sentence"
            )
        ]

        guard let url = components.url else {
            throw GoogleBooksError.invalidURL
        }

        let data = try await fetchData(from: url)

        do {

            let response = try JSONDecoder().decode(
                OpenLibraryResponse.self,
                from: data
            )

            return response.docs.map {
                $0.toGoogleBook()
            }

        } catch {

            throw GoogleBooksError.decodingError
        }
    }

    // MARK: - Network Request

    private func fetchData(
        from url: URL
    ) async throws -> Data {

        var request = URLRequest(url: url)

        request.httpMethod = "GET"
        request.timeoutInterval = 15

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let (data, response) =
            try await URLSession.shared.data(
                for: request
            )

        guard let httpResponse =
                response as? HTTPURLResponse else {

            throw GoogleBooksError.invalidResponse
        }

        guard (200...299).contains(
            httpResponse.statusCode
        ) else {

            throw GoogleBooksError.serverError(
                httpResponse.statusCode
            )
        }

        return data
    }
}

