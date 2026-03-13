import Foundation

struct CalorieCalculator {
    // MET values for skiing activities
    static func calories(
        durationMinutes: Double,
        weightKg: Double,
        avgSpeedKmh: Double,
        verticalDropM: Double
    ) -> Int {
        // Base MET for downhill skiing ~ 5.3-8.0 depending on intensity
        let met: Double
        switch avgSpeedKmh {
        case ..<20: met = 4.0
        case 20..<40: met = 5.3
        case 40..<60: met = 6.8
        case 60..<80: met = 8.0
        default: met = 9.5
        }

        // Base calories: MET * weight(kg) * time(hours)
        let baseCalories = met * weightKg * (durationMinutes / 60.0)

        // Vertical bonus (more effort for more vertical)
        let verticalBonus = verticalDropM * 0.15

        return Int(baseCalories + verticalBonus)
    }
}
