//
//  BookRowView.swift
//  SmartReadingCompanion
//
//  Created by Paraspreet Singh on 2026-12-11.
//

import SwiftUI

struct BookRowView: View {

    let book: GoogleBook

    var body: some View {

        HStack(alignment: .top, spacing: 14) {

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
            .frame(width: 65, height: 95)
            .background(Color.gray.opacity(0.1))
            .clipShape(
                RoundedRectangle(cornerRadius: 8)
            )

            // Book Information

            VStack(alignment: .leading, spacing: 6) {

                Text(book.title)
                    .font(.headline)
                    .lineLimit(2)

                Text(book.author)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Text(book.genre)
                    .font(.caption)
                    .foregroundStyle(.blue)
                    .lineLimit(1)

                if book.pageCount > 0 {

                    Text("\(book.pageCount) pages")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if book.publishedDate != "Unknown" {

                    Text("Published: \(book.publishedDate)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 8)
    }

    // MARK: - Placeholder Image

    private var placeholderImage: some View {

        Image(systemName: "book.closed.fill")
            .font(.system(size: 30))
            .foregroundStyle(.blue)
    }
}

