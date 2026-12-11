//
//  GoogleBook.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import Foundation

// MARK: - API Response

struct GoogleBooksResponse: Codable {
    let totalItems: Int
    let items: [GoogleBook]?
}

// MARK: - Google Book

struct GoogleBook: Codable, Identifiable {
    let id: String
    let volumeInfo: VolumeInfo

    var title: String {
        volumeInfo.title
    }

    var author: String {
        volumeInfo.authors?.joined(separator: ", ")
        ?? "Unknown Author"
    }

    var genre: String {
        volumeInfo.categories?.first ?? "Unknown Genre"
    }

    var description: String {
        volumeInfo.description ?? "No description available."
    }

    var pageCount: Int {
        volumeInfo.pageCount ?? 0
    }

    var publishedDate: String {
        volumeInfo.publishedDate ?? "Unknown"
    }

    var thumbnailURL: URL? {
        guard let thumbnail = volumeInfo.imageLinks?.thumbnail
                ?? volumeInfo.imageLinks?.smallThumbnail else {
            return nil
        }

        let secureURL = thumbnail.replacingOccurrences(
            of: "http://",
            with: "https://"
        )

        return URL(string: secureURL)
    }
}

// MARK: - Volume Information

struct VolumeInfo: Codable {
    let title: String
    let authors: [String]?
    let publisher: String?
    let publishedDate: String?
    let description: String?
    let pageCount: Int?
    let categories: [String]?
    let averageRating: Double?
    let imageLinks: ImageLinks?
    let language: String?
}

// MARK: - Book Cover Images

struct ImageLinks: Codable {
    let smallThumbnail: String?
    let thumbnail: String?
}
