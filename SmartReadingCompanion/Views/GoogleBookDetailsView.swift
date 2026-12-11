//
//  GoogleBookDetailsView.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import SwiftUI
import SwiftData

struct GoogleBookDetailsView: View {

    let book: GoogleBook

    @Environment(\.modelContext) private var modelContext

    @Query private var libraryBooks: [LibraryBook]

    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    // MARK: - Duplicate Detection

    private var isAlreadyAdded: Bool {

        libraryBooks.contains { savedBook in

            savedBook.title.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased() == book.title.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased()

            &&

            savedBook.author.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased() == book.author.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased()
        }
    }

    // MARK: - Main View

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                // Book Cover

                if let coverURL = book.thumbnailURL {

                    AsyncImage(url: coverURL) { phase in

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

                } else {

                    placeholderImage
                        .frame(width: 150, height: 220)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                }

                // Title and Author

                VStack(spacing: 8) {

                    Text(book.title)
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)

                    Text(book.author)
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Text(book.genre)
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                        .padding(8)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Capsule())
                }

                // Add to Personal Library

                Button {

                    addBookToLibrary()

                } label: {

                    HStack {

                        Image(
                            systemName: isAlreadyAdded
                                ? "checkmark.circle.fill"
                                : "plus.circle.fill"
                        )

                        Text(
                            isAlreadyAdded
                                ? "Already in My Library"
                                : "Add to My Library"
                        )
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(
                        isAlreadyAdded
                            ? Color.green
                            : Color.blue
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }
                .disabled(isAlreadyAdded)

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

                    if let rating = book.volumeInfo.averageRating {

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

                // API Source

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
        .alert(alertTitle, isPresented: $showAlert) {

            Button("OK", role: .cancel) { }

        } message: {

            Text(alertMessage)
        }
    }

    // MARK: - Save Book Using SwiftData

    private func addBookToLibrary() {

        guard !isAlreadyAdded else {

            alertTitle = "Already Added"
            alertMessage = "This book is already in your library."
            showAlert = true

            return
        }

        let newBook = LibraryBook(
            title: book.title,
            author: book.author,
            genre: book.genre,
            totalPages: max(book.pageCount, 0),
            pagesRead: 0,
            status: "Want to Read"
        )

        modelContext.insert(newBook)

        do {

            try modelContext.save()

            alertTitle = "Book Added"

            alertMessage =
                "\(book.title) has been added to your personal library."

            showAlert = true

        } catch {

            modelContext.delete(newBook)

            alertTitle = "Unable to Save"

            alertMessage =
                "The book could not be saved. Please try again."

            showAlert = true

            print("Error saving book: \(error)")
        }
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

    // MARK: - Placeholder Image

    private var placeholderImage: some View {

        Image(systemName: "book.closed.fill")
            .font(.system(size: 65))
            .foregroundStyle(.blue)
    }
}
