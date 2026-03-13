import SwiftUI
import MapKit

struct RunDetailView: View {
    let run: SkiRun
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showMap = false

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0a0e1a").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        // Hero stats
                        heroStats

                        // Map preview (if has locations)
                        if !run.locations.isEmpty {
                            mapPreviewCard
                        }

                        // Detailed metrics
                        metricsCard

                        // Conditions
                        conditionsCard

                        // Altitude profile (simplified)
                        if run.locations.count > 2 {
                            altitudeProfileCard
                        }

                        // Speed breakdown
                        speedBreakdownCard

                        // Notes
                        if !run.notes.isEmpty {
                            notesCard
                        }

                        Spacer(minLength: 30)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle(run.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.cyan)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    shareButton
                }
            }
            .fullScreenCover(isPresented: $showMap) {
                NavigationView {
                    RunMapView(run: run)
                        .navigationTitle("Run Map")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button("Close") { showMap = false }
                                    .foregroundColor(.cyan)
                            }
                        }
                }
            }
        }
    }

    // MARK: - Hero Stats
    var heroStats: some View {
        VStack(spacing: 12) {
            // Date + resort
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(run.formattedDate)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    if !run.resortName.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.cyan)
                            Text(run.resortName)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                }
                Spacer()
                VStack(spacing: 2) {
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= run.rating ? "star.fill" : "star")
                                .font(.system(size: 14))
                                .foregroundColor(star <= run.rating ? .yellow : .gray.opacity(0.4))
                        }
                    }
                    Text("\(run.calories) cal")
                        .font(.system(size: 12))
                        .foregroundColor(.orange.opacity(0.8))
                }
            }

            Divider().background(Color.white.opacity(0.1))

            // Big numbers
            HStack(spacing: 0) {
                bigStat(value: String(format: "%.1f", run.maxSpeedKmh), unit: "km/h", label: "MAX SPEED", color: .red)
                Divider().background(Color.white.opacity(0.2)).frame(height: 60)
                bigStat(value: String(format: "%.0f", run.verticalDropM), unit: "m", label: "VERTICAL", color: .orange)
                Divider().background(Color.white.opacity(0.2)).frame(height: 60)
                bigStat(value: String(format: "%.2f", run.distanceKm), unit: "km", label: "DISTANCE", color: .green)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: "141a2e")))
    }

    func bigStat(value: String, unit: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                Text(unit)
                    .font(.system(size: 13))
                    .foregroundColor(color.opacity(0.8))
            }
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.gray)
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Map Preview
    var mapPreviewCard: some View {
        Button(action: { showMap = true }) {
            ZStack(alignment: .bottomTrailing) {
                Rectangle()
                    .fill(Color(hex: "1e2640"))
                    .frame(height: 160)
                    .cornerRadius(14)
                    .overlay(
                        VStack {
                            Image(systemName: "map.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Color.cyan.opacity(0.4))
                            Text("Tap to view run map")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                        }
                    )

                Label("View Map", systemImage: "arrow.up.right.square")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.cyan)
                    .cornerRadius(8)
                    .padding(12)
            }
        }
    }

    // MARK: - Detailed Metrics
    var metricsCard: some View {
        sectionCard(title: "METRICS") {
            VStack(spacing: 0) {
                metricRow(label: "Duration", value: run.formattedDuration, icon: "timer", color: .cyan)
                Divider().background(Color.white.opacity(0.08))
                metricRow(label: "Avg Speed", value: String(format: "%.1f km/h", run.avgSpeedKmh), icon: "speedometer", color: .blue)
                Divider().background(Color.white.opacity(0.08))
                metricRow(label: "Top Altitude", value: String(format: "%.0f m", run.topAltitudeM), icon: "mountain.2.fill", color: .purple)
                Divider().background(Color.white.opacity(0.08))
                metricRow(label: "Bottom Altitude", value: String(format: "%.0f m", run.bottomAltitudeM), icon: "arrow.down.to.line", color: .indigo)
                Divider().background(Color.white.opacity(0.08))
                metricRow(label: "Grade", value: String(format: "%.1f%%", run.grade), icon: "angle", color: .orange)
                Divider().background(Color.white.opacity(0.08))
                metricRow(label: "Calories", value: "\(run.calories) kcal", icon: "flame.fill", color: .red)
            }
        }
    }

    func metricRow(label: String, value: String, icon: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(color)
                .frame(width: 28)
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
    }

    // MARK: - Conditions
    var conditionsCard: some View {
        sectionCard(title: "CONDITIONS") {
            HStack(spacing: 12) {
                conditionBadge(
                    title: "Weather",
                    value: run.weatherCondition.rawValue,
                    icon: run.weatherCondition.icon,
                    color: .blue
                )
                conditionBadge(
                    title: "Snow",
                    value: run.snowCondition.rawValue,
                    icon: run.snowCondition.icon,
                    color: .cyan
                )
                if let temp = run.temperature {
                    conditionBadge(
                        title: "Temp",
                        value: String(format: "%.0f°C", temp),
                        icon: "thermometer",
                        color: temp < 0 ? .cyan : .orange
                    )
                }
                conditionBadge(
                    title: "Type",
                    value: run.runType.rawValue,
                    icon: run.runType.icon,
                    color: .purple
                )
            }
            .padding(14)
        }
    }

    func conditionBadge(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            Text(title)
                .font(.system(size: 9))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Altitude Profile
    var altitudeProfileCard: some View {
        sectionCard(title: "ALTITUDE PROFILE") {
            AltitudeProfileView(locations: run.locations)
                .frame(height: 100)
                .padding(14)
        }
    }

    // MARK: - Speed Breakdown
    var speedBreakdownCard: some View {
        sectionCard(title: "SPEED BREAKDOWN") {
            VStack(spacing: 12) {
                speedBar(label: "Max", speed: run.maxSpeedKmh, maxRef: run.maxSpeedKmh, color: .red)
                speedBar(label: "Average", speed: run.avgSpeedKmh, maxRef: run.maxSpeedKmh, color: .orange)
            }
            .padding(14)
        }
    }

    func speedBar(label: String, speed: Double, maxRef: Double, color: Color) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                Spacer()
                Text(String(format: "%.1f km/h", speed))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [color.opacity(0.7), color], startPoint: .leading, endPoint: .trailing))
                        .frame(width: maxRef > 0 ? geo.size.width * (speed / maxRef) : 0, height: 8)
                }
            }
            .frame(height: 8)
        }
    }

    // MARK: - Notes
    var notesCard: some View {
        sectionCard(title: "NOTES") {
            Text(run.notes)
                .font(.system(size: 14))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
        }
    }

    // MARK: - Share
    var shareButton: some View {
        Button(action: shareRun) {
            Image(systemName: "square.and.arrow.up")
                .foregroundColor(.cyan)
        }
    }

    func shareRun() {
        let text = """
        🎿 \(run.name) at \(run.resortName)
        📅 \(run.formattedDate)
        ⚡ Max Speed: \(String(format: "%.1f", run.maxSpeedKmh)) km/h
        📏 Distance: \(String(format: "%.2f", run.distanceKm)) km
        ⬇️ Vertical: \(String(format: "%.0f", run.verticalDropM)) m
        ⏱ Duration: \(run.formattedDuration)
        🔥 Calories: \(run.calories) kcal

        Tracked with SkiTrack
        """
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let vc = scene.windows.first?.rootViewController {
            vc.present(av, animated: true)
        }
    }

    func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.gray)
                .tracking(2)
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 8)
            content()
        }
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: "141a2e")))
    }
}

// MARK: - Altitude Profile
struct AltitudeProfileView: View {
    let locations: [TrackLocation]

    var altitudes: [Double] { locations.map(\.altitude) }
    var minAlt: Double { altitudes.min() ?? 0 }
    var maxAlt: Double { altitudes.max() ?? 1 }
    var range: Double { maxAlt - minAlt }

    var body: some View {
        GeometryReader { geo in
            Path { path in
                guard altitudes.count > 1 else { return }
                let w = geo.size.width
                let h = geo.size.height
                let step = w / Double(altitudes.count - 1)

                path.move(to: CGPoint(
                    x: 0,
                    y: h - (range > 0 ? (altitudes[0] - minAlt) / range * h : h / 2)
                ))

                for (i, alt) in altitudes.enumerated() {
                    let x = Double(i) * step
                    let y = h - (range > 0 ? (alt - minAlt) / range * h : h / 2)
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            .stroke(
                LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing),
                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
            )

            // Fill
            Path { path in
                guard altitudes.count > 1 else { return }
                let w = geo.size.width
                let h = geo.size.height
                let step = w / Double(altitudes.count - 1)

                path.move(to: CGPoint(x: 0, y: h))
                path.addLine(to: CGPoint(
                    x: 0,
                    y: h - (range > 0 ? (altitudes[0] - minAlt) / range * h : h / 2)
                ))

                for (i, alt) in altitudes.enumerated() {
                    let x = Double(i) * step
                    let y = h - (range > 0 ? (alt - minAlt) / range * h : h / 2)
                    path.addLine(to: CGPoint(x: x, y: y))
                }

                path.addLine(to: CGPoint(x: w, y: h))
                path.closeSubpath()
            }
            .fill(
                LinearGradient(
                    colors: [Color.cyan.opacity(0.3), Color.cyan.opacity(0.05)],
                    startPoint: .top, endPoint: .bottom
                )
            )
        }
    }
}
