import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentLocation: CLLocation?
    @Published var currentSpeed: Double = 0       // m/s
    @Published var currentAltitude: Double = 0    // meters
    @Published var currentCourse: Double = 0
    @Published var currentAccuracy: Double = 0

    // Session tracking
    @Published var isTracking: Bool = false
    @Published var isPaused: Bool = false
    @Published var trackLocations: [TrackLocation] = []
    @Published var sessionDuration: TimeInterval = 0
    @Published var sessionDistance: Double = 0    // meters
    @Published var maxSpeed: Double = 0           // m/s
    @Published var startAltitude: Double? = nil
    @Published var currentRunVertical: Double = 0

    private var sessionStartTime: Date?
    private var pauseStartTime: Date?
    private var totalPausedTime: TimeInterval = 0
    private var lastLocation: CLLocation?
    private var timer: Timer?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = 2  // meters
        manager.activityType = .otherNavigation
        manager.allowsBackgroundLocationUpdates = true
        manager.pausesLocationUpdatesAutomatically = false
        authorizationStatus = manager.authorizationStatus
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func requestAlwaysPermission() {
        manager.requestAlwaysAuthorization()
    }

    // MARK: - Tracking Control

    func startTracking() {
        guard !isTracking else { return }
        trackLocations = []
        sessionDistance = 0
        maxSpeed = 0
        startAltitude = nil
        currentRunVertical = 0
        totalPausedTime = 0
        sessionStartTime = Date()
        lastLocation = nil
        isTracking = true
        isPaused = false

        manager.startUpdatingLocation()
        startTimer()
    }

    func pauseTracking() {
        guard isTracking && !isPaused else { return }
        isPaused = true
        pauseStartTime = Date()
        manager.stopUpdatingLocation()
        timer?.invalidate()
    }

    func resumeTracking() {
        guard isTracking && isPaused else { return }
        if let pauseStart = pauseStartTime {
            totalPausedTime += Date().timeIntervalSince(pauseStart)
        }
        isPaused = false
        pauseStartTime = nil
        manager.startUpdatingLocation()
        startTimer()
    }

    func stopTracking() -> [TrackLocation] {
        isTracking = false
        isPaused = false
        manager.stopUpdatingLocation()
        timer?.invalidate()
        timer = nil
        return trackLocations
    }

    // MARK: - Timer

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let start = self.sessionStartTime else { return }
            self.sessionDuration = Date().timeIntervalSince(start) - self.totalPausedTime
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        // Filter out inaccurate readings
        guard location.horizontalAccuracy < 30 && location.horizontalAccuracy >= 0 else { return }

        currentLocation = location
        currentSpeed = max(0, location.speed)
        currentAltitude = location.altitude
        currentCourse = location.course
        currentAccuracy = location.horizontalAccuracy

        if isTracking && !isPaused {
            let trackPoint = TrackLocation(from: location)
            trackLocations.append(trackPoint)

            // Update distance
            if let last = lastLocation {
                let dist = location.distance(from: last)
                if dist > 1 && dist < 500 { // Filter GPS jumps
                    sessionDistance += dist
                }
            }
            lastLocation = location

            // Update max speed
            if currentSpeed > maxSpeed {
                maxSpeed = currentSpeed
            }

            // Update vertical
            if startAltitude == nil {
                startAltitude = location.altitude
            }
            if let start = startAltitude {
                currentRunVertical = max(0, start - location.altitude)
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if manager.authorizationStatus == .authorizedWhenInUse ||
           manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }

    // MARK: - Computed

    var currentSpeedKmh: Double { currentSpeed * 3.6 }
    var currentSpeedMph: Double { currentSpeed * 2.23694 }
    var maxSpeedKmh: Double { maxSpeed * 3.6 }
    var sessionDistanceKm: Double { sessionDistance / 1000 }

    var formattedDuration: String {
        let total = Int(sessionDuration)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }
}
