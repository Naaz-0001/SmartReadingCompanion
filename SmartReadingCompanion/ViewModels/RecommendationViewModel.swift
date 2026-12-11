//
//  RecommendationViewModel.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import Foundation
import Combine

@MainActor
class RecommendationViewModel: ObservableObject {

    @Published var recommendations: [GoogleBook] = []

    @Published var preferredGenres: [String] = []

    @Published var isLoading = false

    @Published var errorMessage: String? = nil

    private let recommendationService =
        RecommendationService()

    // MARK: - Load Recommendations

    func loadRecommendations(
        libraryBooks: [LibraryBook]
    ) async {

        isLoading = true
        errorMessage = nil

        preferredGenres = recommendationService
            .preferredGenres(from: libraryBooks)

        defer {
            isLoading = false
        }

        do {

            let books = try await recommendationService
                .recommendBooks(from: libraryBooks)

            try Task.checkCancellation()

            recommendations = books

        } catch is CancellationError {

            return

        } catch {

            recommendations = []

            errorMessage =
                "Unable to load recommendations. Please try again."
        }
    }
}
