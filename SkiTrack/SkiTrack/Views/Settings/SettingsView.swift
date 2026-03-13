import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var weightText: String = ""
    @State private var showDeleteAlert = false
    @State private var showAbout = false

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0a0e1a").ignoresSafeArea()

                List {
                    // Profile section
                    Section {
                        profileHeader
                    }
                    .listRowBackground(Color(hex: "141a2e"))

                    // Units
                    Section(header: sectionHeader("UNITS & MEASUREMENTS")) {
                        Picker("Units", selection: $appState.unitSystem) {
                            ForEach(UnitSystem.allCases, id: \.self) { unit in
                                Text(unit.label).tag(unit)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: appState.unitSystem) { _ in appState.saveSettings() }
                    }
                    .listRowBackground(Color(hex: "141a2e"))

                    // Body weight for calorie calc
                    Section(header: sectionHeader("CALORIE CALCULATION")) {
                        HStack {
                            Image(systemName: "figure.skiing.downhill")
                                .foregroundColor(.cyan)
                                .frame(width: 28)
                            Text("Body Weight")
                                .foregroundColor(.white)
                            Spacer()
                            TextField("75", text: $weightText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .foregroundColor(.cyan)
                                .frame(width: 60)
                            Text("kg")
                                .foregroundColor(.gray)
                        }
                        .onAppear { weightText = String(format: "%.0f", appState.weightKg) }
                        .onChange(of: weightText) { val in
                            if let w = Double(val), w > 0 {
                                appState.weightKg = w
                                appState.saveSettings()
                            }
                        }
                    }
                    .listRowBackground(Color(hex: "141a2e"))

                    // GPS section
                    Section(header: sectionHeader("GPS & TRACKING")) {
                        settingsRow(
                            icon: "location.fill",
                            title: "Location Permission",
                            value: locationStatusText,
                            color: locationStatusColor
                        ) {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }

                        settingsInfoRow(
                            icon: "antenna.radiowaves.left.and.right",
                            title: "Tracking Mode",
                            value: "GPS + Best Navigation",
                            color: .green
                        )

                        settingsInfoRow(
                            icon: "battery.100",
                            title: "Background Tracking",
                            value: "Enabled",
                            color: .cyan
                        )
                    }
                    .listRowBackground(Color(hex: "141a2e"))

                    // Data
                    Section(header: sectionHeader("DATA")) {
                        settingsRow(icon: "square.and.arrow.up", title: "Export All Runs", value: "", color: .blue) {
                            exportRuns()
                        }

                        Button(action: { showDeleteAlert = true }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(.red)
                                    .frame(width: 28)
                                Text("Delete All Runs")
                                    .foregroundColor(.red)
                                Spacer()
                            }
                        }
                    }
                    .listRowBackground(Color(hex: "141a2e"))

                    // About
                    Section(header: sectionHeader("ABOUT")) {
                        settingsInfoRow(icon: "app.fill", title: "SkiTrack", value: "v1.0.0", color: .cyan)
                        settingsInfoRow(icon: "person.fill", title: "Developer", value: "SkiTrack Team", color: .purple)

                        Button(action: { showAbout = true }) {
                            HStack {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(.cyan)
                                    .frame(width: 28)
                                Text("About SkiTrack")
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .listRowBackground(Color(hex: "141a2e"))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Delete All Runs?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    appState.allRuns.removeAll()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all \(appState.totalRuns) runs. This cannot be undone.")
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }

    // MARK: - Profile Header
    var profileHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())
                Image(systemName: "figure.skiing.downhill")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Ski Enthusiast")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                HStack(spacing: 14) {
                    miniProfileStat(value: "\(appState.totalRuns)", label: "Runs")
                    miniProfileStat(value: String(format: "%.0f m", appState.totalVerticalM), label: "Vertical")
                    miniProfileStat(value: String(format: "%.0f km/h", appState.maxSpeedKmh), label: "Top Speed")
                }
            }
        }
        .padding(.vertical, 8)
    }

    func miniProfileStat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.cyan)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
    }

    // MARK: - Helpers
    var locationStatusText: String {
        switch CLAuthorizationStatusCompat.current {
        case .authorizedAlways: return "Always"
        case .authorizedWhenInUse: return "While Using"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        default: return "Not Set"
        }
    }

    var locationStatusColor: Color {
        switch CLAuthorizationStatusCompat.current {
        case .authorizedAlways, .authorizedWhenInUse: return .green
        case .denied, .restricted: return .red
        default: return .yellow
        }
    }

    func settingsRow(icon: String, title: String, value: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .frame(width: 28)
                Text(title)
                    .foregroundColor(.white)
                Spacer()
                if !value.isEmpty {
                    Text(value)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
    }

    func settingsInfoRow(icon: String, title: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 28)
            Text(title)
                .foregroundColor(.white)
            Spacer()
            Text(value)
                .font(.system(size: 13))
                .foregroundColor(.gray)
        }
    }

    func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.gray)
            .tracking(1)
    }

    func exportRuns() {
        var csv = "Name,Resort,Date,Type,Max Speed (km/h),Avg Speed (km/h),Distance (km),Vertical (m),Duration (s),Calories,Weather,Snow,Rating\n"
        for run in appState.allRuns {
            csv += "\"\(run.name)\",\"\(run.resortName)\",\"\(run.formattedDate)\",\(run.runType.rawValue),\(run.maxSpeedKmh),\(run.avgSpeedKmh),\(run.distanceKm),\(run.verticalDropM),\(run.duration),\(run.calories),\(run.weatherCondition.rawValue),\(run.snowCondition.rawValue),\(run.rating)\n"
        }
        let av = UIActivityViewController(activityItems: [csv], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let vc = scene.windows.first?.rootViewController {
            vc.present(av, animated: true)
        }
    }
}

// MARK: - About View
struct AboutView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0a0e1a").ignoresSafeArea()

                VStack(spacing: 30) {
                    Spacer()

                    // App icon
                    ZStack {
                        LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                            .frame(width: 100, height: 100)
                            .cornerRadius(22)
                        Image(systemName: "skis")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                    .shadow(color: .cyan.opacity(0.5), radius: 20)

                    VStack(spacing: 8) {
                        Text("SkiTrack")
                            .font(.system(size: 32, weight: .black))
                            .foregroundColor(.white)
                        Text("Version 1.0.0")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }

                    VStack(spacing: 12) {
                        featureRow(icon: "location.fill", text: "Real-time GPS tracking with map visualization")
                        featureRow(icon: "bolt.fill", text: "Live speed, altitude & vertical tracking")
                        featureRow(icon: "chart.bar.fill", text: "Detailed stats & performance analytics")
                        featureRow(icon: "trophy.fill", text: "Achievements & personal records")
                        featureRow(icon: "square.and.arrow.up", text: "Export & share your runs")
                    }
                    .padding(.horizontal, 30)

                    Spacer()

                    Text("Track every run. Chase every record.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.cyan.opacity(0.8))
                        .italic()

                    Spacer()
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.cyan)
                }
            }
        }
    }

    func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.cyan)
                .frame(width: 28)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white)
            Spacer()
        }
    }
}

// MARK: - CLAuthorizationStatus compat
struct CLAuthorizationStatusCompat {
    static var current: Int {
        // Returns raw value of CLAuthorizationStatus
        // 0 = notDetermined, 1 = restricted, 2 = denied, 3 = authorizedAlways, 4 = authorizedWhenInUse
        let manager = CLLocationManager()
        return Int(manager.authorizationStatus.rawValue)
    }
}

// Extend with raw int comparison
extension CLAuthorizationStatusCompat {
    static let authorizedAlways = 3
    static let authorizedWhenInUse = 4
    static let denied = 2
    static let restricted = 1
    static let notDetermined = 0
}

import CoreLocation
