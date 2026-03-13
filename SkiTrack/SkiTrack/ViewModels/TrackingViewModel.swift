import SwiftUI
import Combine
import CoreLocation

class TrackingViewModel: ObservableObject {
    @Published var locationManager = LocationManager()
    @Published var showSaveSheet = false
    @Published var showingPermissionAlert = false
    @Published var pendingRun: SkiRun?

    // Run save form
    @Published var runName: String = ""
    @Published var resortName: String = ""
    @Published var runType: SkiRun.RunType = .downhill
    @Published var weatherCondition: SkiRun.WeatherCondition = .sunny
    @Published var snowCondition: SkiRun.SnowCondition = .groomed
    @Published var temperature: String = ""
    @Published var rating: Int = 5
    @Published var notes: String = ""

    private var cancellables = Set<AnyCancellable>()

    var isTracking: Bool { locationManager.isTracking }
    var isPaused: Bool { locationManager.isPaused }

    func startRun() {
        guard locationManager.authorizationStatus == .authorizedWhenInUse ||
              locationManager.authorizationStatus == .authorizedAlways else {
            locationManager.requestPermission()
            if locationManager.authorizationStatus == .denied {
                showingPermissionAlert = true
            }
            return
        }
        locationManager.startTracking()
    }

    func pauseRun() {
        locationManager.pauseTracking()
    }

    func resumeRun() {
        locationManager.resumeTracking()
    }

    func stopRun() {
        let locations = locationManager.stopTracking()
        guard !locations.isEmpty else { return }

        let topAlt = locations.map(\.altitude).max() ?? 0
        let botAlt = locations.map(\.altitude).min() ?? 0
        let dur = locationManager.sessionDuration
        let dist = locationManager.sessionDistanceKm
        let maxSpd = locationManager.maxSpeedKmh
        let avgSpd = dist > 0 ? dist / (dur / 3600.0) : 0
        let vertical = max(0, topAlt - botAlt)

        let cal = CalorieCalculator.calories(
            durationMinutes: dur / 60.0,
            weightKg: 75,
            avgSpeedKmh: avgSpd,
            verticalDropM: vertical
        )

        runName = "Run \(DateFormatter.runName.string(from: Date()))"
        pendingRun = SkiRun(
            date: Date(),
            name: runName,
            resortName: resortName,
            runType: runType,
            locations: locations,
            maxSpeedKmh: maxSpd,
            avgSpeedKmh: avgSpd,
            distanceKm: dist,
            verticalDropM: vertical,
            topAltitudeM: topAlt,
            bottomAltitudeM: botAlt,
            duration: dur,
            calories: cal,
            weatherCondition: weatherCondition,
            snowCondition: snowCondition,
            temperature: Double(temperature),
            rating: rating,
            notes: notes
        )
        showSaveSheet = true
    }

    func finalizeRun(appState: AppState) {
        guard var run = pendingRun else { return }
        run.name = runName
        run.resortName = resortName
        run.runType = runType
        run.weatherCondition = weatherCondition
        run.snowCondition = snowCondition
        run.temperature = Double(temperature)
        run.rating = rating
        run.notes = notes
        appState.saveRun(run)
        pendingRun = nil
        showSaveSheet = false
        resetForm()
    }

    func discardRun() {
        pendingRun = nil
        showSaveSheet = false
        resetForm()
    }

    private func resetForm() {
        runName = ""
        runType = .downhill
        weatherCondition = .sunny
        snowCondition = .groomed
        temperature = ""
        rating = 5
        notes = ""
    }
}

extension DateFormatter {
    static let runName: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d HH:mm"
        return f
    }()
}
