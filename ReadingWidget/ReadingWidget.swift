//
//  ReadingWidget.swift
//  ReadingWidget
//
//  Created by Cort Reynolds-Bolan on 2026-12-11.
//

import WidgetKit
import SwiftUI

// Gives WidgetKit the entries to show.
struct Provider: TimelineProvider {

    let service = WidgetDataService()

    // Shown while the widget is loading.
    func placeholder(in context: Context) -> ReadingEntry {
        ReadingEntry(date: Date(), data: .sample)
    }

    // Shown in the widget gallery when the user is adding the widget.
    func getSnapshot(in context: Context, completion: @escaping (ReadingEntry) -> ()) {
        let data = context.isPreview ? WidgetData.sample : service.load()
        completion(ReadingEntry(date: Date(), data: data))
    }

    // The real widget data. Refreshes at midnight
    func getTimeline(in context: Context, completion: @escaping (Timeline<ReadingEntry>) -> ()) {
        let entry = ReadingEntry(date: Date(), data: service.load())

        let startOfToday = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: startOfToday)!

        let timeline = Timeline(entries: [entry], policy: .after(tomorrow))
        completion(timeline)
    }
}

// One snapshot of reading data shown by the widget.
struct ReadingEntry: TimelineEntry {
    let date: Date
    let data: WidgetData
}

// Small size shows the reading goal. Medium size shows the current book and the goal.
struct ReadingWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: Provider.Entry

    var body: some View {
        if family == .systemSmall {
            // Small: Reading Goal 7 / 20 books in 2026
            VStack(alignment: .leading, spacing: 4) {
                Text("Reading Goal")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("\(entry.data.goalCurrent) / \(entry.data.goalTarget)")
                    .font(.title)
                    .bold()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text(entry.data.goalDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                ProgressView(value: entry.data.goalFraction)
                    .tint(.blue)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            // Medium: cover, Currently Reading, book progress and goal
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(.gray.opacity(0.25))
                    .frame(width: 60, height: 90)
                    .overlay {
                        Image(systemName: "book.closed")
                            .foregroundStyle(.secondary)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    if let title = entry.data.bookTitle {
                        Text("Currently Reading")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(title)
                            .font(.headline)
                            .lineLimit(1)

                        Text(entry.data.bookAuthor ?? "")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)

                        ProgressView(value: entry.data.bookFraction)
                            .tint(.blue)

                        Text("\(Int(entry.data.bookFraction * 100))% · Goal \(entry.data.goalCurrent) / \(entry.data.goalTarget) \(entry.data.goalDescription)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    } else {
                        Text("No book in progress")
                            .font(.headline)

                        Text("Log a reading session in the app to see it here.")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text("Goal \(entry.data.goalCurrent) / \(entry.data.goalTarget) \(entry.data.goalDescription)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// The widget configuration. Tapping the widget opens the app.
struct ReadingWidget: Widget {
    let kind: String = "ReadingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ReadingWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Reading Progress")
        .description("See your reading goal and the book you're reading.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    ReadingWidget()
} timeline: {
    ReadingEntry(date: .now, data: .sample)
}

#Preview(as: .systemMedium) {
    ReadingWidget()
} timeline: {
    ReadingEntry(date: .now, data: .sample)
    ReadingEntry(date: .now, data: .empty)
}
