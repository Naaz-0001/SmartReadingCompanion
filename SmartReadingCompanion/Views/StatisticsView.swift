//
//  StatisticsView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import SwiftUI


import SwiftUI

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
        }
    }
}

#Preview {
    StatisticsView()
}
