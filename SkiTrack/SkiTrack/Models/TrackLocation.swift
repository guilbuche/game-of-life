import Foundation
import CoreLocation

struct TrackLocation: Codable, Identifiable {
    var id: UUID = UUID()
    var latitude: Double
    var longitude: Double
    var altitude: Double      // meters
    var speed: Double         // m/s
    var course: Double        // degrees
    var timestamp: Date
    var horizontalAccuracy: Double
    var verticalAccuracy: Double

    init(from location: CLLocation) {
        self.latitude = location.coordinate.latitude
        self.longitude = location.coordinate.longitude
        self.altitude = location.altitude
        self.speed = max(0, location.speed)
        self.course = location.course
        self.timestamp = location.timestamp
        self.horizontalAccuracy = location.horizontalAccuracy
        self.verticalAccuracy = location.verticalAccuracy
    }

    init(latitude: Double, longitude: Double, altitude: Double,
         speed: Double, course: Double, timestamp: Date,
         horizontalAccuracy: Double = 5, verticalAccuracy: Double = 5) {
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.speed = speed
        self.course = course
        self.timestamp = timestamp
        self.horizontalAccuracy = horizontalAccuracy
        self.verticalAccuracy = verticalAccuracy
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var speedKmh: Double { speed * 3.6 }
    var speedMph: Double { speed * 2.23694 }
    var altitudeFt: Double { altitude * 3.28084 }
}
