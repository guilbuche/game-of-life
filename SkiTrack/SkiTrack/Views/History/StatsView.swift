import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedPeriod: Period = .allTime

    enum Period: String, CaseIterable {
        case today = "Today"
        case week = "This Week"
        case month = "This Month"
        case season = "This Season"
        case allTime = "All Time"
    }

    var filteredRuns: [SkiRun] {
        let now = Date()
        switch selectedPeriod {
        case .today:
            return appState.allRuns.filter { Calendar.current.isDateInToday($0.date) }
        case .week:
            let start = Calendar.current.date(byAdding: .day, value: -7, to: now)!
            return appState.allRuns.filter { $0.date >= start }
        case .month:
            let start = Calendar.current.date(byAdding: .month, value: -1, to: now)!
            return appState.allRuns.filter { $0.date >= start }
        case .season:
            // Season starts in October
            let year = Calendar.current.component(.year, from: now)
            let month = Calendar.current.component(.month, from: now)
            let seasonYear = month >= 10 ? year : year - 1
            let start = Calendar.current.date(from: DateComponents(year: seasonYear, month: 10, day: 1))!
            return appState.allRuns.filter { $0.date >= start }
        case .allTime:
            return appState.allRuns
        }
    }

    var totalRuns: Int { filteredRuns.count }
    var totalDistanceKm: Double { filteredRuns.reduce(0) { $0 + $1.distanceKm } }
    var totalVerticalM: Double { filteredRuns.reduce(0) { $0 + $1.verticalDropM } }
    var totalDuration: TimeInterval { filteredRuns.reduce(0) { $0 + $1.duration } }
    var maxSpeed: Double { filteredRuns.map(\.maxSpeedKmh).max() ?? 0 }
    var avgSpeed: Double {
        guard !filteredRuns.isEmpty else { return 0 }
        return filteredRuns.map(\.avgSpeedKmh).reduce(0, +) / Double(filteredRuns.count)
    }
    var totalCalories: Int { filteredRuns.reduce(0) { $0 + $1.calories } }

    var formattedTotalDuration: String {
        let hours = Int(totalDuration) / 3600
        let minutes = (Int(totalDuration) % 3600) / 60
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m"
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0a0e1a").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        // Period selector
                        periodPicker

                        if filteredRuns.isEmpty {
                            noDataView
                        } else {
                            // Summary cards
                            summaryGrid

                            // Speed chart
                            speedChartCard

                            // Distance chart
                            distanceChartCard

                            // Top speeds leaderboard
                            topSpeedsCard

                            // Snow conditions breakdown
                            snowBreakdownCard

                            // Achievements
                            achievementsCard
                        }

                        Spacer(minLength: 30)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Period Picker
    var periodPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Period.allCases, id: \.self) { period in
                    Button(action: { selectedPeriod = period }) {
                        Text(period.rawValue)
                            .font(.system(size: 13, weight: selectedPeriod == period ? .semibold : .regular))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selectedPeriod == period ? Color.cyan : Color(hex: "1e2640"))
                            .foregroundColor(selectedPeriod == period ? .black : .white)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Summary Grid
    var summaryGrid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                statTile(value: "\(totalRuns)", label: "Total Runs", icon: "skis", color: .cyan)
                statTile(value: String(format: "%.0f m", totalVerticalM), label: "Total Vertical", icon: "arrow.down.to.line", color: .orange)
            }
            HStack(spacing: 12) {
                statTile(value: String(format: "%.1f km", totalDistanceKm), label: "Total Distance", icon: "ruler.fill", color: .green)
                statTile(value: formattedTotalDuration, label: "Total Time", icon: "timer", color: .purple)
            }
            HStack(spacing: 12) {
                statTile(value: String(format: "%.1f km/h", maxSpeed), label: "Top Speed Ever", icon: "bolt.fill", color: .red)
                statTile(value: "\(totalCalories)", label: "Total Calories", icon: "flame.fill", color: .yellow)
            }
        }
    }

    func statTile(value: String, label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: "141a2e")))
    }

    // MARK: - Speed Chart
    var speedChartCard: some View {
        sectionCard(title: "MAX SPEED PER RUN") {
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(Array(filteredRuns.suffix(10).enumerated()), id: \.element.id) { idx, run in
                        BarMark(
                            x: .value("Run", idx + 1),
                            y: .value("Speed", run.maxSpeedKmh)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [.cyan, .blue], startPoint: .bottom, endPoint: .top)
                        )
                        .cornerRadius(4)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text("\(Int(v))")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.gray)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel { Text("").font(.system(size: 10)) }
                    }
                }
                .frame(height: 140)
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            } else {
                SimpleBarChart(values: filteredRuns.suffix(10).map(\.maxSpeedKmh), color: .cyan)
                    .frame(height: 100)
                    .padding(14)
            }
        }
    }

    // MARK: - Distance Chart
    var distanceChartCard: some View {
        sectionCard(title: "DISTANCE PER RUN (km)") {
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(Array(filteredRuns.suffix(10).enumerated()), id: \.element.id) { idx, run in
                        BarMark(
                            x: .value("Run", idx + 1),
                            y: .value("Distance", run.distanceKm)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [.green, .teal], startPoint: .bottom, endPoint: .top)
                        )
                        .cornerRadius(4)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text(String(format: "%.1f", v))
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.gray)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in AxisValueLabel { Text("") } }
                }
                .frame(height: 140)
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            } else {
                SimpleBarChart(values: filteredRuns.suffix(10).map(\.distanceKm), color: .green)
                    .frame(height: 100)
                    .padding(14)
            }
        }
    }

    // MARK: - Top Speeds
    var topSpeedsCard: some View {
        sectionCard(title: "TOP SPEEDS") {
            VStack(spacing: 0) {
                ForEach(Array(filteredRuns.sorted { $0.maxSpeedKmh > $1.maxSpeedKmh }.prefix(5).enumerated()), id: \.element.id) { idx, run in
                    HStack {
                        Text("#\(idx + 1)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(idx == 0 ? .yellow : idx == 1 ? .gray : idx == 2 ? .orange : .gray.opacity(0.6))
                            .frame(width: 30)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(run.name)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Text(run.formattedDate)
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Text(String(format: "%.1f km/h", run.maxSpeedKmh))
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)

                    if idx < min(4, filteredRuns.count - 1) {
                        Divider().background(Color.white.opacity(0.08))
                    }
                }
            }
        }
    }

    // MARK: - Snow Breakdown
    var snowBreakdownCard: some View {
        sectionCard(title: "SNOW CONDITIONS") {
            let grouped = Dictionary(grouping: filteredRuns, by: \.snowCondition)
            let sorted = grouped.sorted { $0.value.count > $1.value.count }

            VStack(spacing: 8) {
                ForEach(sorted, id: \.key) { condition, runs in
                    HStack(spacing: 10) {
                        Image(systemName: condition.icon)
                            .font(.system(size: 14))
                            .foregroundColor(.cyan)
                            .frame(width: 20)
                        Text(condition.rawValue)
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                        Spacer()
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 6)
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.cyan)
                                    .frame(width: geo.size.width * Double(runs.count) / Double(totalRuns), height: 6)
                            }
                        }
                        .frame(width: 80, height: 6)
                        Text("\(runs.count)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(width: 20, alignment: .trailing)
                    }
                }
            }
            .padding(14)
        }
    }

    // MARK: - Achievements
    var achievementsCard: some View {
        sectionCard(title: "ACHIEVEMENTS") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                achievementBadge(
                    title: "Speed Demon",
                    icon: "bolt.fill",
                    unlocked: maxSpeed >= 80,
                    description: "80+ km/h",
                    color: .red
                )
                achievementBadge(
                    title: "Vertical King",
                    icon: "mountain.2.fill",
                    unlocked: totalVerticalM >= 5000,
                    description: "5,000m vertical",
                    color: .orange
                )
                achievementBadge(
                    title: "Marathon",
                    icon: "ruler.fill",
                    unlocked: totalDistanceKm >= 50,
                    description: "50km total",
                    color: .green
                )
                achievementBadge(
                    title: "Dedicated",
                    icon: "skis",
                    unlocked: totalRuns >= 10,
                    description: "10 runs",
                    color: .cyan
                )
                achievementBadge(
                    title: "Century",
                    icon: "100.circle.fill",
                    unlocked: totalRuns >= 100,
                    description: "100 runs",
                    color: .purple
                )
                achievementBadge(
                    title: "Powder Hunter",
                    icon: "sparkles",
                    unlocked: filteredRuns.filter({ $0.snowCondition == .powder }).count >= 5,
                    description: "5 powder runs",
                    color: .blue
                )
            }
            .padding(14)
        }
    }

    func achievementBadge(title: String, icon: String, unlocked: Bool, description: String, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(unlocked ? color.opacity(0.25) : Color.white.opacity(0.05))
                    .frame(width: 52, height: 52)
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(unlocked ? color : .gray.opacity(0.3))
            }
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(unlocked ? .white : .gray.opacity(0.4))
                .multilineTextAlignment(.center)
            Text(description)
                .font(.system(size: 9))
                .foregroundColor(unlocked ? color.opacity(0.8) : .gray.opacity(0.3))
        }
    }

    var noDataView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "chart.bar")
                .font(.system(size: 60))
                .foregroundColor(Color.cyan.opacity(0.3))
            Text("No runs for this period")
                .font(.title3.bold())
                .foregroundColor(.white)
            Spacer()
        }
        .frame(height: 300)
    }

    func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.gray)
                .tracking(2)
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 6)
            content()
        }
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: "141a2e")))
    }
}

// MARK: - Fallback bar chart for < iOS 16
struct SimpleBarChart: View {
    let values: [Double]
    let color: Color

    var maxVal: Double { values.max() ?? 1 }

    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(Array(values.enumerated()), id: \.offset) { _, val in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color)
                        .frame(
                            width: max(4, (geo.size.width - Double(values.count - 1) * 4) / Double(values.count)),
                            height: maxVal > 0 ? geo.size.height * val / maxVal : 4
                        )
                }
            }
        }
    }
}
