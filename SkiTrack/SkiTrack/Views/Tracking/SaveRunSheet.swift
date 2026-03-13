import SwiftUI

struct SaveRunSheet: View {
    @ObservedObject var vm: TrackingViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0a0e1a").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Run summary banner
                        if let run = vm.pendingRun {
                            runSummaryBanner(run: run)
                        }

                        // Name
                        formSection(title: "RUN NAME") {
                            TextField("e.g. Black Diamond Blast", text: $vm.runName)
                                .textFieldStyle(SkiTextFieldStyle())
                        }

                        // Resort
                        formSection(title: "RESORT") {
                            TextField("e.g. Whistler Blackcomb", text: $vm.resortName)
                                .textFieldStyle(SkiTextFieldStyle())
                        }

                        // Run Type
                        formSection(title: "RUN TYPE") {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(SkiRun.RunType.allCases, id: \.self) { type in
                                        Button(action: { vm.runType = type }) {
                                            HStack(spacing: 6) {
                                                Image(systemName: type.icon)
                                                Text(type.rawValue)
                                                    .font(.system(size: 13, weight: .medium))
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(
                                                vm.runType == type
                                                    ? Color.cyan
                                                    : Color(hex: "1e2640")
                                            )
                                            .foregroundColor(vm.runType == type ? .black : .white)
                                            .cornerRadius(20)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }

                        // Weather
                        formSection(title: "WEATHER") {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(SkiRun.WeatherCondition.allCases, id: \.self) { w in
                                        Button(action: { vm.weatherCondition = w }) {
                                            VStack(spacing: 4) {
                                                Image(systemName: w.icon)
                                                    .font(.system(size: 20))
                                                Text(w.rawValue)
                                                    .font(.system(size: 10))
                                            }
                                            .frame(width: 70, height: 60)
                                            .background(
                                                vm.weatherCondition == w
                                                    ? Color.cyan.opacity(0.3)
                                                    : Color(hex: "1e2640")
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(vm.weatherCondition == w ? Color.cyan : Color.clear, lineWidth: 1.5)
                                            )
                                            .foregroundColor(.white)
                                            .cornerRadius(10)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }

                        // Snow Condition
                        formSection(title: "SNOW") {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(SkiRun.SnowCondition.allCases, id: \.self) { s in
                                        Button(action: { vm.snowCondition = s }) {
                                            VStack(spacing: 4) {
                                                Image(systemName: s.icon)
                                                    .font(.system(size: 20))
                                                Text(s.rawValue)
                                                    .font(.system(size: 10))
                                            }
                                            .frame(width: 70, height: 60)
                                            .background(
                                                vm.snowCondition == s
                                                    ? Color.blue.opacity(0.3)
                                                    : Color(hex: "1e2640")
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(vm.snowCondition == s ? Color.blue : Color.clear, lineWidth: 1.5)
                                            )
                                            .foregroundColor(.white)
                                            .cornerRadius(10)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }

                        // Temperature
                        formSection(title: "TEMPERATURE (°C)") {
                            TextField("-8", text: $vm.temperature)
                                .keyboardType(.numbersAndPunctuation)
                                .textFieldStyle(SkiTextFieldStyle())
                        }

                        // Rating
                        formSection(title: "RATING") {
                            HStack(spacing: 8) {
                                ForEach(1...5, id: \.self) { star in
                                    Button(action: { vm.rating = star }) {
                                        Image(systemName: star <= vm.rating ? "star.fill" : "star")
                                            .font(.system(size: 28))
                                            .foregroundColor(star <= vm.rating ? .yellow : .gray)
                                    }
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                        }

                        // Notes
                        formSection(title: "NOTES") {
                            TextField("How was the run?", text: $vm.notes, axis: .vertical)
                                .lineLimit(3...6)
                                .textFieldStyle(SkiTextFieldStyle())
                        }

                        // Save / Discard buttons
                        HStack(spacing: 12) {
                            Button(action: vm.discardRun) {
                                Text("Discard")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.red)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: "1e2640")))
                            }

                            Button(action: { vm.finalizeRun(appState: appState) }) {
                                Text("Save Run")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        LinearGradient(colors: [.cyan, .blue],
                                                       startPoint: .leading, endPoint: .trailing)
                                    )
                                    .cornerRadius(14)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("Save Run")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    func runSummaryBanner(run: SkiRun) -> some View {
        HStack(spacing: 0) {
            summaryItem(value: String(format: "%.1f", run.maxSpeedKmh), unit: "km/h", label: "MAX SPEED", color: .red)
            Divider().background(Color.white.opacity(0.2)).frame(height: 50)
            summaryItem(value: String(format: "%.0f", run.verticalDropM), unit: "m", label: "VERTICAL", color: .orange)
            Divider().background(Color.white.opacity(0.2)).frame(height: 50)
            summaryItem(value: String(format: "%.2f", run.distanceKm), unit: "km", label: "DISTANCE", color: .green)
            Divider().background(Color.white.opacity(0.2)).frame(height: 50)
            summaryItem(value: run.formattedDuration, unit: "", label: "DURATION", color: .cyan)
        }
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "141a2e"))
        )
        .padding(.horizontal, 16)
    }

    func summaryItem(value: String, unit: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 12))
                        .foregroundColor(color.opacity(0.8))
                }
            }
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.gray)
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
    }

    func formSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.gray)
                .tracking(2)
                .padding(.horizontal, 16)
            content()
        }
    }
}

struct SkiTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: "1e2640")))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
    }
}
