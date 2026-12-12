import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    @Query private var books: [LibraryBook]
    @Query(sort: \ReadingSession.date) private var sessions: [ReadingSession]

    // Goal settings saved by GoalSettingsView
    @AppStorage("goalPeriod") private var goalPeriod: GoalPeriod = .yearly
    @AppStorage("dailyPagesGoal") private var dailyPagesGoal = 20
    @AppStorage("weeklyPagesGoal") private var weeklyPagesGoal = 150
    @AppStorage("yearlyBooksGoal") private var yearlyBooksGoal = 20

    @State private var viewModel = StatisticsViewModel()
    @State private var showGoalSettings = false

    // The target for whichever goal type is selected.
    private var goalTarget: Int {
        switch goalPeriod {
        case .daily: dailyPagesGoal
        case .weekly: weeklyPagesGoal
        case .yearly: yearlyBooksGoal
        }
    }

    var body: some View {
        let progress = viewModel.goalProgress(period: goalPeriod, target: goalTarget,
                                              sessions: sessions, books: books)
        let dailyPages = viewModel.pagesPerDay(sessions)
        let genreCounts = viewModel.booksByGenre(books)

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // Week / Month picker
                Picker("Range", selection: $viewModel.selectedRange) {
                    ForEach(StatsRange.allCases) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)

                // Reading goal card. Tap to change the goal.
                Button {
                    showGoalSettings = true
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(progress.title)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("\(progress.current) of \(progress.target) \(progress.unit)")
                            .font(.title2)
                            .bold()
                        ProgressView(value: progress.fraction)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)

                // Pages Read and Hours Read cards
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Pages Read")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("\(viewModel.totalPages(sessions))")
                            .font(.title2)
                            .bold()
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Hours Read")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(viewModel.totalHours(sessions),
                             format: .number.precision(.fractionLength(0...1)))
                            .font(.title2)
                            .bold()
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 16))
                }

                // Pages per Day bar chart
                Text("Pages per Day")
                    .font(.headline)

                Chart(dailyPages) { day in
                    BarMark(
                        x: .value("Day", day.date, unit: .day),
                        y: .value("Pages", day.pages)
                    )
                    .foregroundStyle(.blue)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: viewModel.axisStride)) { _ in
                        AxisValueLabel(format: viewModel.axisFormat)
                    }
                }
                .frame(height: 200)

                // Books by Genre stacked bar with a legend
                Text("Books by Genre")
                    .font(.headline)

                if genreCounts.isEmpty {
                    Text("Add books to your library to see your genres.")
                        .foregroundStyle(.secondary)
                } else {
                    Chart(genreCounts) { item in
                        BarMark(x: .value("Books", item.count))
                            .foregroundStyle(by: .value("Genre", "\(item.genre) \(item.percent)%"))
                    }
                    .chartXAxis(.hidden)
                    .chartLegend(position: .bottom, alignment: .leading)
                    .frame(height: 70)
                }
            }
            .padding()
        }
        .navigationTitle("Statistics")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showGoalSettings = true
                } label: {
                    Label("Reading Goal", systemImage: "target")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SessionMapView()
                } label: {
                    Label("Reading Map", systemImage: "map")
                }
            }
        }
        .sheet(isPresented: $showGoalSettings, onDismiss: {
            // Update widget with the goal
            viewModel.updateWidget(books: books, sessions: sessions)
        }) {
            GoalSettingsView()
        }
        .onAppear {
            viewModel.updateWidget(books: books, sessions: sessions)
        }
    }
}

#Preview {
    // In-memory sample data so the charts show something in the Canvas
    let container = try! ModelContainer(
        for: LibraryBook.self, ReadingSession.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let context = container.mainContext
    context.insert(LibraryBook(title: "Book Title", author: "Author", genre: "Fantasy",
                               totalPages: 300, pagesRead: 300, status: "Finished"))
    context.insert(LibraryBook(title: "Book Title 2", author: "Author", genre: "Sci-fi",
                               totalPages: 250, pagesRead: 80, status: "Reading"))
    for daysAgo in 0..<7 {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
        context.insert(ReadingSession(bookID: UUID(), bookTitle: "Book Title",
                                      pagesRead: 10 + daysAgo * 5, minutesSpent: 30, date: date))
    }

    return NavigationStack {
        StatisticsView()
    }
    .modelContainer(container)
}
