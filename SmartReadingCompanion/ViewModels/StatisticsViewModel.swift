//
//  StatisticsViewModel.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-11.
//

import Foundation
import Observation
import WidgetKit

// Time period a reading goal covers
enum GoalPeriod: String, CaseIterable, Identifiable {
    case daily = "Daily"
    case weekly = "Weekly"
    case yearly = "Yearly"

    var id: String { rawValue }
}

// The range of days shown on the Stats screen
enum StatsRange: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"

    var id: String { rawValue }

    var days: Int {
        self == .week ? 7 : 30
    }
}

// One bar in the Pages per Day chart
struct DailyPages: Identifiable {
    let date: Date
    let pages: Int

    var id: Date { date }
}

// One section of the Books by Genre chart
struct GenreCount: Identifiable {
    let genre: String
    let count: Int
    let percent: Int

    var id: String { genre }
}

// Progress toward the user's current reading goal
struct GoalProgress {
    let title: String
    let current: Int
    let target: Int
    let unit: String

    // Progress from 0 to 1 for the progress bar.
    var fraction: Double {
        target > 0 ? min(Double(current) / Double(target), 1) : 0
    }
}

@Observable
class StatisticsViewModel {
    var selectedRange: StatsRange = .week

    private let calendar = Calendar.current

    private var rangeStart: Date {
        let today = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .day, value: -(selectedRange.days - 1), to: today) ?? today
    }
    
    private func sessionsInRange(_ sessions: [ReadingSession]) -> [ReadingSession] {
        sessions.filter { $0.date >= rangeStart }
    }
    
    func totalPages(_ sessions: [ReadingSession]) -> Int {
        sessionsInRange(sessions).reduce(0) { $0 + $1.pagesRead }
    }
    
    func totalHours(_ sessions: [ReadingSession]) -> Double {
        let minutes = sessionsInRange(sessions).reduce(0) { $0 + $1.minutesSpent }
        return (Double(minutes) / 60 * 10).rounded() / 10
    }
    
    func pagesPerDay(_ sessions: [ReadingSession]) -> [DailyPages] {
        (0..<selectedRange.days).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: rangeStart) else {
                return nil
            }

            let pages = sessions
                .filter { calendar.isDate($0.date, inSameDayAs: day) }
                .reduce(0) { $0 + $1.pagesRead }

            return DailyPages(date: day, pages: pages)
        }
    }
    
    func booksByGenre(_ books: [LibraryBook]) -> [GenreCount] {
        let total = books.count
        guard total > 0 else { return [] }

        // Books with no genre are grouped as "Other"
        let groups = Dictionary(grouping: books) { $0.genre.isEmpty ? "Other" : $0.genre }

        return groups.map { group in
            GenreCount(
                genre: group.key,
                count: group.value.count,
                percent: Int((Double(group.value.count) / Double(total) * 100).rounded())
            )
        }
        .sorted { $0.count > $1.count }
    }
    
    func goalProgress(period: GoalPeriod,
                      target: Int,
                      sessions: [ReadingSession],
                      books: [LibraryBook]) -> GoalProgress {
        switch period {
        case .daily:
            let pages = sessions
                .filter { calendar.isDateInToday($0.date) }
                .reduce(0) { $0 + $1.pagesRead }
            return GoalProgress(title: "Today's Reading Goal", current: pages, target: target, unit: "pages")

        case .weekly:
            let pages = sessions
                .filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear) }
                .reduce(0) { $0 + $1.pagesRead }
            return GoalProgress(title: "This Week's Reading Goal", current: pages, target: target, unit: "pages")

        case .yearly:
            let finished = books.filter { $0.status == "Finished" }.count
            let year = calendar.component(.year, from: Date())
            return GoalProgress(title: "\(year) Reading Goal", current: finished, target: target, unit: "books")
        }
    }
    
    // Spacing of the chart's day labels: every day for Week, every 7 days for Month
    var axisStride: Int {
        selectedRange == .week ? 1 : 7
    }

    // Label format for the chart's days: "M T W" for Week, "Dec 4" for Month
    var axisFormat: Date.FormatStyle {
        selectedRange == .week
            ? .dateTime.weekday(.narrow)
            : .dateTime.month(.abbreviated).day()
    }
    
    // Widget functions
    
    // Saves the current goal progress and current book for the home-screen widget,
    // then tells WidgetKit to reload it. Goal settings are read from UserDefaults.
    func updateWidget(books: [LibraryBook], sessions: [ReadingSession]) {
        let defaults = UserDefaults.standard
        let period = GoalPeriod(rawValue: defaults.string(forKey: "goalPeriod") ?? "") ?? .yearly

        // Use the saved target, or the same default as @AppStorage if nothing is saved yet
        let target: Int
        let description: String
        switch period {
        case .daily:
            target = defaults.object(forKey: "dailyPagesGoal") as? Int ?? 20
            description = "pages today"
        case .weekly:
            target = defaults.object(forKey: "weeklyPagesGoal") as? Int ?? 150
            description = "pages this week"
        case .yearly:
            target = defaults.object(forKey: "yearlyBooksGoal") as? Int ?? 20
            description = "books in \(calendar.component(.year, from: Date()))"
        }

        let progress = goalProgress(period: period, target: target, sessions: sessions, books: books)

        // Current book: the book from the latest session if still being read,
        // otherwise any book marked "Reading"
        let latestSession = sessions.max { $0.date < $1.date }
        let currentBook = books.first { $0.id == latestSession?.bookID && $0.status == "Reading" }
            ?? books.first { $0.status == "Reading" }

        let data = WidgetData(
            goalCurrent: progress.current,
            goalTarget: progress.target,
            goalDescription: description,
            bookTitle: currentBook?.title,
            bookAuthor: currentBook?.author,
            bookPagesRead: currentBook?.pagesRead ?? 0,
            bookTotalPages: currentBook?.totalPages ?? 0
        )

        WidgetDataService().save(data)
        WidgetCenter.shared.reloadTimelines(ofKind: "ReadingWidget")
    }
}
