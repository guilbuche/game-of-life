import Foundation
import CoreLocation

struct SkiRun: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var name: String
    var resortName: String
    var runType: RunType
    var locations: [TrackLocation]

    // Performance metrics
    var maxSpeedKmh: Double
    var avgSpeedKmh: Double
    var distanceKm: Double
    var verticalDropM: Double
    var topAltitudeM: Double
    var bottomAltitudeM: Double
    var duration: TimeInterval
    var calories: Int

    // Conditions
    var weatherCondition: WeatherCondition
    var snowCondition: SnowCondition
    var temperature: Double? // Celsius
    var rating: Int // 1-5 stars
    var notes: String

    enum RunType: String, Codable, CaseIterable {
        case downhill = "Downhill"
        case slalom = "Slalom"
        case freeride = "Freeride"
        case park = "Park"
        case backcountry = "Backcountry"
        case crossCountry = "Cross-Country"

        var icon: String {
            switch self {
            case .downhill: return "arrow.down.forward"
            case .slalom: return "arrow.triangle.swap"
            case .freeride: return "wind"
            case .park: return "star.fill"
            case .backcountry: return "mountain.2.fill"
            case .crossCountry: return "arrow.right"
            }
        }
    }

    enum WeatherCondition: String, Codable, CaseIterable {
        case sunny = "Sunny"
        case partlyCloudy = "Partly Cloudy"
        case cloudy = "Cloudy"
        case snowing = "Snowing"
        case blizzard = "Blizzard"
        case foggy = "Foggy"
        case windy = "Windy"

        var icon: String {
            switch self {
            case .sunny: return "sun.max.fill"
            case .partlyCloudy: return "cloud.sun.fill"
            case .cloudy: return "cloud.fill"
            case .snowing: return "snow"
            case .blizzard: return "wind.snow"
            case .foggy: return "cloud.fog.fill"
            case .windy: return "wind"
            }
        }
    }

    enum SnowCondition: String, Codable, CaseIterable {
        case powder = "Powder"
        case groomed = "Groomed"
        case packed = "Packed"
        case icy = "Icy"
        case slush = "Slush"
        case crusty = "Crusty"
        case wet = "Wet"

        var icon: String {
            switch self {
            case .powder: return "sparkles"
            case .groomed: return "checkmark.seal.fill"
            case .packed: return "rectangle.fill"
            case .icy: return "snowflake"
            case .slush: return "drop.fill"
            case .crusty: return "circle.dashed"
            case .wet: return "humidity.fill"
            }
        }
    }

    // Convenience
    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }

    var formattedDuration: String {
        let m = Int(duration) / 60
        let s = Int(duration) % 60
        return String(format: "%d:%02d", m, s)
    }

    var grade: Double {
        guard distanceKm > 0 else { return 0 }
        return (verticalDropM / (distanceKm * 1000)) * 100
    }
}

// MARK: - Sample Data
extension SkiRun {
    static let sampleRuns: [SkiRun] = [
        SkiRun(
            date: Date().addingTimeInterval(-3600 * 2),
            name: "Black Diamond Blast",
            resortName: "Whistler Blackcomb",
            runType: .downhill,
            locations: [],
            maxSpeedKmh: 98.4,
            avgSpeedKmh: 62.1,
            distanceKm: 3.2,
            verticalDropM: 487,
            topAltitudeM: 2182,
            bottomAltitudeM: 1695,
            duration: 185,
            calories: 312,
            weatherCondition: .sunny,
            snowCondition: .groomed,
            temperature: -8,
            rating: 5,
            notes: "Perfect conditions!"
        ),
        SkiRun(
            date: Date().addingTimeInterval(-3600 * 3),
            name: "Groomer Cruise",
            resortName: "Whistler Blackcomb",
            runType: .freeride,
            locations: [],
            maxSpeedKmh: 74.2,
            avgSpeedKmh: 48.5,
            distanceKm: 2.8,
            verticalDropM: 342,
            topAltitudeM: 2037,
            bottomAltitudeM: 1695,
            duration: 208,
            calories: 256,
            weatherCondition: .partlyCloudy,
            snowCondition: .groomed,
            temperature: -6,
            rating: 4,
            notes: ""
        ),
        SkiRun(
            date: Date().addingTimeInterval(-86400),
            name: "Powder Day!",
            resortName: "Whistler Blackcomb",
            runType: .freeride,
            locations: [],
            maxSpeedKmh: 55.8,
            avgSpeedKmh: 32.4,
            distanceKm: 2.1,
            verticalDropM: 398,
            topAltitudeM: 2093,
            bottomAltitudeM: 1695,
            duration: 232,
            calories: 289,
            weatherCondition: .snowing,
            snowCondition: .powder,
            temperature: -12,
            rating: 5,
            notes: "50cm overnight!"
        )
    ]
}
