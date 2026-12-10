//
//  HomeView.swift
//  SmartReadingCompanion
//
//  Created by Shehnazpreet Singh on 2026-12-09.
//


import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Image(systemName: "books.vertical")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)

                Text("My Reading Library")
                    .font(.title2)
                    .bold()

                Text("Your books will appear here.")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("My Library")
        }
    }
}

#Preview {
    HomeView()
}

