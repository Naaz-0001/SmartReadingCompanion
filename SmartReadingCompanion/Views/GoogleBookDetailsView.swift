//
//  GoogleBookDetailsView.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import SwiftUI

struct GoogleBookDetailsView: View {

    let book: GoogleBook

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                // Book Cover

                AsyncImage(url: book.thumbnailURL) { phase in

                    switch phase {

                    case .empty:

                        ProgressView()

                    case .success(let image):

                        image
                            .resizable()
                            .scaledToFit()

                    case .failure:

                        placeholderImage

                    @unknown default:

                        placeholderImage
                    }
                }
                .frame(width: 150, height: 220)
                .background(Color.gray.opacity(0.1))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
                .shadow(radius: 5)

                // Title and Author

                VStack(spacing: 8) {

                    Text(book.title)
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)

                    Text(book.author)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Text(book.genre)
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(
                            Color.blue.opacity(0.1)
                        )
                        .clipShape(Capsule())
                }

                Divider()

                // Book Information

                VStack(alignment: .leading, spacing: 16) {

                    Text("Book Information")
                        .font(.title3)
                        .bold()

                    informationRow(
                        icon: "book",
                        title: "Pages",
                        value: book.pageCount > 0
                            ? "\(book.pageCount)"
                            : "Unknown"
                    )

                    informationRow(
                        icon: "calendar",
                        title: "Published",
                        value: book.publishedDate
                    )

                    informationRow(
                        icon: "building.2",
                        title: "Publisher",
                        value: book.volumeInfo.publisher
                            ?? "Unknown"
                    )

                    informationRow(
                        icon: "globe",
                        title: "Language",
                        value: book.volumeInfo.language
                            ?? "Unknown"
                    )

                    if let rating =
                        book.volumeInfo.averageRating {

                        informationRow(
                            icon: "star.fill",
                            title: "Rating",
                            value: String(
                                format: "%.1f / 5",
                                rating
                            )
                        )
                    }
                }
                .padding()
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .background(Color.gray.opacity(0.08))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

                // Book Description

                VStack(alignment: .leading, spacing: 12) {

                    Text("About This Book")
                        .font(.title3)
                        .bold()

                    Text(book.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(5)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                }
                .padding()
                .background(Color.gray.opacity(0.08))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

                // Data Source

                Text(
                    book.id.hasPrefix("openlibrary:")
                    ? "Source: Open Library"
                    : "Source: Google Books"
                )
                .font(.caption)
                .foregroundStyle(.secondary)

            }
            .padding()
        }
        .navigationTitle("Book Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Information Row

    private func informationRow(
        icon: String,
        title: String,
        value: String
    ) -> some View {

        HStack(alignment: .top) {

            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 25)

            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }

    // MARK: - Placeholder Cover

    private var placeholderImage: some View {

        Image(systemName: "book.closed.fill")
            .font(.system(size: 65))
            .foregroundStyle(.blue)
    }
}

