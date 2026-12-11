//
//  GoalSettingsView.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-11.
//

import SwiftUI

struct GoalSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    // These keys must match the ones in StatisticsView
    @AppStorage("goalPeriod") private var goalPeriod: GoalPeriod = .yearly
    @AppStorage("dailyPagesGoal") private var dailyPagesGoal = 20
    @AppStorage("weeklyPagesGoal") private var weeklyPagesGoal = 150
    @AppStorage("yearlyBooksGoal") private var yearlyBooksGoal = 20
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Goal Type") {
                    Picker("Goal Type", selection: $goalPeriod) {
                        ForEach(GoalPeriod.allCases) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Target") {
                    switch goalPeriod {
                    case .daily:
                        Stepper("\(dailyPagesGoal) pages per day",
                                value: $dailyPagesGoal, in: 5...500, step: 5)
                    case .weekly:
                        Stepper("\(weeklyPagesGoal) pages per week",
                                value: $weeklyPagesGoal, in: 10...3000, step: 10)
                    case .yearly:
                        Stepper("\(yearlyBooksGoal) books this year",
                                value: $yearlyBooksGoal, in: 1...200)
                    }
                }
                
                Section {
                    Text("Daily and weekly goals count pages from your reading sessions. The yearly goal counts books marked Finished.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Reading Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    GoalSettingsView()
}
