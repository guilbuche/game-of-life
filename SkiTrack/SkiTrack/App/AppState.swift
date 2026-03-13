import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var allRuns: [SkiRun] = []
    @Published var unitSystem: UnitSystem = .metric
    @Published var weightKg: Double = 75.0
    @Published var resortName: String = ""

    private let runsKey = "ski_runs"
    private let unitKey = "unit_system"
    private let weightKey = "weight_kg"

    init() {
        loadRuns()
        loadSettings()
    }

    func saveRun(_ run: SkiRun) {
        allRuns.append(run)
        persistRuns()
    }

    func deleteRun(at offsets: IndexSet) {
        allRuns.remove(atOffsets: offsets)
        persistRuns()
    }

    private func persistRuns() {
        if let data = try? JSONEncoder().encode(allRuns) {
            UserDefaults.standard.set(data, forKey: runsKey)
        }
    }

    private func loadRuns() {
        if let data = UserDefaults.standard.data(forKey: runsKey),
           let runs = try? JSONDecoder().decode([SkiRun].self, from: data) {
            allRuns = runs
        } else {
            allRuns = SkiRun.sampleRuns
        }
    }

    private func loadSettings() {
        if let raw = UserDefaults.standard.string(forKey: unitKey),
           let unit = UnitSystem(rawValue: raw) {
            unitSystem = unit
        }
        let w = UserDefaults.standard.double(forKey: weightKey)
        if w > 0 { weightKg = w }
    }

    func saveSettings() {
        UserDefaults.standard.set(unitSystem.rawValue, forKey: unitKey)
        UserDefaults.standard.set(weightKg, forKey: weightKey)
    }

    // MARK: - Computed totals
    var totalRuns: Int { allRuns.count }
    var totalDistanceKm: Double { allRuns.reduce(0) { $0 + $1.distanceKm } }
    var totalVerticalM: Double { allRuns.reduce(0) { $0 + $1.verticalDropM } }
    var totalDuration: TimeInterval { allRuns.reduce(0) { $0 + $1.duration } }
    var maxSpeedKmh: Double { allRuns.map(\.maxSpeedKmh).max() ?? 0 }
    var avgMaxSpeedKmh: Double {
        guard !allRuns.isEmpty else { return 0 }
        return allRuns.map(\.maxSpeedKmh).reduce(0, +) / Double(allRuns.count)
    }
    var totalCalories: Int { allRuns.reduce(0) { $0 + $1.calories } }
}

enum UnitSystem: String, CaseIterable {
    case metric = "metric"
    case imperial = "imperial"

    var label: String { self == .metric ? "Metric (km/h, m)" : "Imperial (mph, ft)" }
}
