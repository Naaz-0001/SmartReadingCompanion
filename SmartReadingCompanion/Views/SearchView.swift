//
//  SearchView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//

import SwiftUI


import SwiftUI

struct SearchView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("Discover Books")
                    .font(.title2)
                    .bold()

                Text("Search for books online.")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Discover")
        }
    }
}

#Preview {
    SearchView()
}

