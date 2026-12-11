//
//  StatisticsView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import SwiftUI


import SwiftUI
import SwiftData

struct StatisticsView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Image(systemName: "chart.bar")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("Reading Statistics")
                    .font(.title2)
                    .bold()

                Text("Your reading progress will appear here.")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Statistics")
            .toolbar{
               ToolbarItem(placement: .topBarTrailing) {
                   NavigationLink {
                       SessionMapView()
                   } label : {
                       Label("Reading Map", systemImage: "map")
                   }
               }
            }
        }
    }
}

#Preview {
    NavigationStack {
        StatisticsView()
    }
    .modelContainer(for: [LibraryBook.self, ReadingSession.self], inMemory: true)
}
