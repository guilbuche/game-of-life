import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    @State private var sortOrder: SortOrder = .dateDesc
    @State private var filterType: SkiRun.RunType? = nil
    @State private var selectedRun: SkiRun? = nil

    enum SortOrder: String, CaseIterable {
        case dateDesc = "Newest First"
        case dateAsc = "Oldest First"
        case speedDesc = "Fastest First"
        case distanceDesc = "Longest First"
        case verticalDesc = "Most Vertical"
    }

    var filteredRuns: [SkiRun] {
        var runs = appState.allRuns

        if !searchText.isEmpty {
            runs = runs.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.resortName.localizedCaseInsensitiveContains(searchText)
            }
        }

        if let type = filterType {
            runs = runs.filter { $0.runType == type }
        }

        switch sortOrder {
        case .dateDesc: runs.sort { $0.date > $1.date }
        case .dateAsc: runs.sort { $0.date < $1.date }
        case .speedDesc: runs.sort { $0.maxSpeedKmh > $1.maxSpeedKmh }
        case .distanceDesc: runs.sort { $0.distanceKm > $1.distanceKm }
        case .verticalDesc: runs.sort { $0.verticalDropM > $1.verticalDropM }
        }

        return runs
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0a0e1a").ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search bar
                    searchBar

                    // Filter chips
                    filterRow

                    // Sort + count
                    sortRow

                    if filteredRuns.isEmpty {
                        emptyState
                    } else {
                        runList
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedRun) { run in
                RunDetailView(run: run)
                    .environmentObject(appState)
            }
        }
    }

    var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search runs or resorts...", text: $searchText)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "141a2e")))
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All", selected: filterType == nil) {
                    filterType = nil
                }
                ForEach(SkiRun.RunType.allCases, id: \.self) { type in
                    filterChip(title: type.rawValue, selected: filterType == type) {
                        filterType = filterType == type ? nil : type
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
    }

    func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: selected ? .semibold : .regular))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(selected ? Color.cyan : Color(hex: "1e2640"))
                .foregroundColor(selected ? .black : .white)
                .cornerRadius(20)
        }
    }

    var sortRow: some View {
        HStack {
            Text("\(filteredRuns.count) runs")
                .font(.system(size: 13))
                .foregroundColor(.gray)
            Spacer()
            Menu {
                ForEach(SortOrder.allCases, id: \.self) { order in
                    Button(action: { sortOrder = order }) {
                        HStack {
                            Text(order.rawValue)
                            if sortOrder == order {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(sortOrder.rawValue)
                        .font(.system(size: 13))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 11))
                }
                .foregroundColor(.cyan)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }

    var runList: some View {
        List {
            ForEach(filteredRuns) { run in
                RunRowView(run: run)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .onTapGesture { selectedRun = run }
            }
            .onDelete { offsets in
                appState.deleteRun(at: offsets)
            }
        }
        .listStyle(.plain)
        .background(Color.clear)
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "skis")
                .font(.system(size: 60))
                .foregroundColor(Color.cyan.opacity(0.4))
            Text("No runs yet")
                .font(.title2.bold())
                .foregroundColor(.white)
            Text("Start tracking your ski runs\nto see them here")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
}

// MARK: - Run Row
struct RunRowView: View {
    let run: SkiRun

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(run.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    HStack(spacing: 6) {
                        if !run.resortName.isEmpty {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.cyan)
                            Text(run.resortName)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        Text("·")
                            .foregroundColor(.gray)
                        Text(run.formattedDate)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                Spacer()
                // Stars
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= run.rating ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(star <= run.rating ? .yellow : .gray.opacity(0.4))
                    }
                }
            }

            // Stats row
            HStack(spacing: 0) {
                miniStat(value: String(format: "%.1f", run.maxSpeedKmh), unit: "km/h", label: "MAX", color: .red)
                Spacer()
                miniStat(value: String(format: "%.0f", run.verticalDropM), unit: "m", label: "VERT", color: .orange)
                Spacer()
                miniStat(value: String(format: "%.2f", run.distanceKm), unit: "km", label: "DIST", color: .green)
                Spacer()
                miniStat(value: run.formattedDuration, unit: "", label: "TIME", color: .cyan)
            }

            // Badges
            HStack(spacing: 8) {
                badge(text: run.runType.rawValue, icon: run.runType.icon, color: .purple)
                badge(text: run.weatherCondition.rawValue, icon: run.weatherCondition.icon, color: .blue)
                badge(text: run.snowCondition.rawValue, icon: run.snowCondition.icon, color: .cyan.opacity(0.8))
                Spacer()
                Text("\(run.calories) cal")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.orange.opacity(0.8))
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "141a2e"))
        )
    }

    func miniStat(value: String, unit: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 10))
                        .foregroundColor(color.opacity(0.7))
                }
            }
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.gray)
                .tracking(1)
        }
    }

    func badge(text: String, icon: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
            Text(text)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundColor(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(RoundedRectangle(cornerRadius: 6).fill(color.opacity(0.15)))
    }
}
