//
//  SessionMapView.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-11.
//

import SwiftUI
import SwiftData
import MapKit

struct SessionMapView: View {
    @Environment(\.modelContext) private var context
    
    @Query(sort: \ReadingSession.date, order: .reverse)
    private var sessions: [ReadingSession]
    
    @State private var viewModel = ReadingSessionViewModel()
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var selectedSessionID: UUID?
    
    var body: some View {
        VStack(spacing: 0) {
            if sessions.isEmpty {
                ContentUnavailableView(
                    "No Sessions Yet",
                    systemImage: "map",
                    description: Text("Log a reading session from a book to see it on the map.")
                )
            } else {
                // Map with a pin for every session with a location
                Map(position: $cameraPosition, selection: $selectedSessionID) {
                    ForEach(sessions) { session in
                        if let coordinate = session.coordinate {
                            Marker(session.bookTitle, systemImage: "book.fill", coordinate: coordinate)
                                .tint(session.id == selectedSessionID ? .blue : .red)
                                .tag(session.id)
                        }
                    }
                }
                .mapControls {
                    MapCompass()
                    MapScaleView()
                }
                .frame(minHeight: 250)
                
                // List of sessions. Tap to show on the map, swipe to delete
                List {
                    ForEach(sessions) { session in
                        Button {
                            selectedSessionID = session.id
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(session.bookTitle)
                                    .font(.headline)
                                
                                Text("\(session.date.formatted(.dateTime.month(.abbreviated).day())) · \(session.pagesRead) pages · \(session.minutesSpent) min")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                
                                Label(session.placeName ?? "No location saved", systemImage: session.coordinate == nil ? "location.slash" : "mappin.and.ellipse")
                                    .font(.caption)
                            }
                        }
                        .tint(.primary)
                        .listRowBackground(session.id == selectedSessionID ? Color.blue.opacity(0.15) : nil )
                    }
                    .onDelete(perform: deleteSessions)
                }
            }
        }
        .navigationTitle("Reading Map")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    selectedSessionID = nil
                    cameraPosition = .automatic
                } label: {
                    Label("Show All", systemImage: "arrow.clockwise")
                }
            }
        }
        .onChange(of: selectedSessionID) { _, newID in
            if let session = sessions.first(where: { $0.id == newID }),
               let coordinate = session.coordinate {
                withAnimation {
                    cameraPosition = .region(MKCoordinateRegion(
                        center: coordinate,
                        latitudinalMeters: 1000,
                        longitudinalMeters: 1000)
                    )
                }
            }
        }
    }
    
    private func deleteSessions(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteSession(sessions[index], context: context)
        }
    }
}

#Preview {
    // In-memory sample data so the map and list show something in the Canvas
    let container = try! ModelContainer(
        for: LibraryBook.self, ReadingSession.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    container.mainContext.insert(
        ReadingSession(bookID: UUID(), bookTitle: "Book Title", pagesRead: 25, minutesSpent: 30,
                       latitude: 43.4685, longitude: -79.6987, placeName: "Oakville, ON")
    )
    container.mainContext.insert(
        ReadingSession(bookID: UUID(), bookTitle: "Book Title 2", pagesRead: 40, minutesSpent: 45,
                       latitude: 43.6532, longitude: -79.3832, placeName: "Toronto, ON")
    )

    return NavigationStack {
        SessionMapView()
    }
    .modelContainer(container)
}
