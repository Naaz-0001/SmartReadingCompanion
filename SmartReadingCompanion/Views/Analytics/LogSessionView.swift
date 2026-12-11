//
//  LogSessionView.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-10.
//

import SwiftUI
import SwiftData
import MapKit

struct LogSessionView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var viewModel = ReadingSessionViewModel()
    @State private var locationService = LocationService()
    @State private var cameraPosition: MapCameraPosition = .automatic

    var book: LibraryBook
    
    var body: some View {
        NavigationStack {
            Form {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(.gray.opacity(0.2))
                        .frame(width: 50, height: 70)
                        .overlay {
                            Image(systemName: "book.closed")
                                .foregroundStyle(.secondary)
                        }
                    
                    VStack(alignment: .leading, spacing: 4){
                        Text(book.title)
                            .font(.headline)
                        Text("Currently on page \(book.pagesRead) of \(book.totalPages)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // Pages and minutes input
                Section {
                    Stepper(value: $viewModel.pagesRead,
                            in: 0...viewModel.remainingPages(for: book)) {
                        HStack {
                            Text("Pages Read")
                            Spacer()
                            Text("\(viewModel.pagesRead)")
                                .bold()
                        }
                    }

                    Stepper(value: $viewModel.minutesSpent,
                            in: 0...600,
                            step: 5) {
                        HStack {
                            Text("Minutes")
                            Spacer()
                            Text("\(viewModel.minutesSpent)")
                                .bold()
                        }
                    }
                }
                
                // Map and place name
                Section("Your Location") {
                    Map(position: $cameraPosition) {
                        if let location = locationService.currentLocation {
                            Marker("You", coordinate: location.coordinate)
                                .tint(.red)
                        }
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .listRowInsets(EdgeInsets())
                    
                    if locationService.isLoading {
                        HStack {
                            ProgressView()
                            Text("Finding your location…")
                                .foregroundStyle(.secondary)
                        }
                    } else if let placeName = locationService.placeName {
                        Label(placeName, systemImage: "mappin.and.ellipse")
                    } else if let error = locationService.errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(error)
                                .font(.footnote)
                                .foregroundStyle(.red)
                            Button("Try Again") {
                                locationService.requestLocation()
                            }
                        }
                    } else {
                        Text("Location not available. The session will save without it.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                
                HStack(spacing: 16) {
                    Button("Save") {
                        saveSession()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .tint(.red)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Log Session")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                locationService.requestLocation()
            }
            .onChange(of: locationService.currentLocation) { _, newLocation in
                if let newLocation {
                    cameraPosition = .region(
                        MKCoordinateRegion(center: newLocation.coordinate, latitudinalMeters: 1000, longitudinalMeters: 1000)
                    )
                }
            }
            .alert("Could Not Save Session", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    private func saveSession() {
        let saved = viewModel.saveSession(
            for: book,
            location: locationService.currentLocation,
            placeName: locationService.placeName,
            context: context
        )
        if saved {
            dismiss()
        }
    }
}

#Preview {
    LogSessionView(
        book: LibraryBook(
            title: "Book Title",
            author: "Author Name",
            genre: "Fiction",
            totalPages: 309,
            pagesRead: 120,
            status: "Reading"
        )
    )
    .modelContainer(for: [LibraryBook.self, ReadingSession.self], inMemory: true)
}
