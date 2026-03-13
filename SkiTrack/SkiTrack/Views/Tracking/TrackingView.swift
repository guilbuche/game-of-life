import SwiftUI
import CoreLocation

struct TrackingView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = TrackingViewModel()
    @State private var showMap = false

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "0a0e1a"), Color(hex: "0d1530")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                trackingHeader

                ScrollView {
                    VStack(spacing: 16) {
                        // Main speed display
                        speedCard

                        // Stats row
                        HStack(spacing: 12) {
                            statCard(
                                title: "Altitude",
                                value: appState.unitSystem == .metric
                                    ? String(format: "%.0f m", vm.locationManager.currentAltitude)
                                    : String(format: "%.0f ft", vm.locationManager.currentAltitude * 3.28084),
                                icon: "mountain.2.fill",
                                color: .purple
                            )
                            statCard(
                                title: "Vertical",
                                value: appState.unitSystem == .metric
                                    ? String(format: "%.0f m", vm.locationManager.currentRunVertical)
                                    : String(format: "%.0f ft", vm.locationManager.currentRunVertical * 3.28084),
                                icon: "arrow.down.to.line",
                                color: .orange
                            )
                        }

                        HStack(spacing: 12) {
                            statCard(
                                title: "Distance",
                                value: appState.unitSystem == .metric
                                    ? String(format: "%.2f km", vm.locationManager.sessionDistanceKm)
                                    : String(format: "%.2f mi", vm.locationManager.sessionDistanceKm * 0.621371),
                                icon: "ruler.fill",
                                color: .green
                            )
                            statCard(
                                title: "Max Speed",
                                value: appState.unitSystem == .metric
                                    ? String(format: "%.1f km/h", vm.locationManager.maxSpeedKmh)
                                    : String(format: "%.1f mph", vm.locationManager.maxSpeedKmh * 0.621371),
                                icon: "bolt.fill",
                                color: .yellow
                            )
                        }

                        // Duration
                        durationCard

                        // GPS accuracy indicator
                        gpsCard

                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }

                // Control buttons
                controlButtons
            }
        }
        .sheet(isPresented: $vm.showSaveSheet) {
            SaveRunSheet(vm: vm)
                .environmentObject(appState)
        }
        .alert("Location Access Required", isPresented: $vm.showingPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("SkiTrack needs location access to track your runs. Please enable it in Settings.")
        }
    }

    // MARK: - Header
    var trackingHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("SKI TRACK")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                if vm.isTracking {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(vm.isPaused ? Color.yellow : Color.red)
                            .frame(width: 8, height: 8)
                            .shadow(color: vm.isPaused ? .yellow : .red, radius: 4)
                        Text(vm.isPaused ? "PAUSED" : "RECORDING")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(vm.isPaused ? .yellow : .red)
                    }
                } else {
                    Text("Ready to ski")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            Spacer()

            // Weather/conditions quick set
            if !vm.isTracking {
                HStack(spacing: 10) {
                    Image(systemName: vm.vm.weatherCondition.icon)
                        .foregroundColor(.cyan)
                    Image(systemName: vm.vm.snowCondition.icon)
                        .foregroundColor(.blue)
                }
                .font(.system(size: 18))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color(hex: "0a0e1a").opacity(0.9))
    }

    // MARK: - Speed Card
    var speedCard: some View {
        VStack(spacing: 8) {
            Text(appState.unitSystem == .metric ? "km/h" : "mph")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)

            let speed = appState.unitSystem == .metric
                ? vm.locationManager.currentSpeedKmh
                : vm.locationManager.currentSpeedMph

            Text(String(format: "%.1f", speed))
                .font(.system(size: 80, weight: .black, design: .rounded))
                .foregroundColor(speedColor(speed: vm.locationManager.currentSpeedKmh))
                .shadow(color: speedColor(speed: vm.locationManager.currentSpeedKmh).opacity(0.5), radius: 20)
                .monospacedDigit()

            Text("CURRENT SPEED")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(.gray)
                .tracking(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "141a2e"))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(speedColor(speed: vm.locationManager.currentSpeedKmh).opacity(0.3), lineWidth: 1)
                )
        )
    }

    func speedColor(speed: Double) -> Color {
        switch speed {
        case ..<20: return .cyan
        case 20..<40: return .green
        case 40..<60: return .yellow
        case 60..<80: return .orange
        default: return .red
        }
    }

    // MARK: - Stat Card
    func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.gray)
                    .tracking(1)
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "141a2e"))
        )
    }

    // MARK: - Duration Card
    var durationCard: some View {
        HStack(spacing: 0) {
            Spacer()
            VStack(spacing: 4) {
                Text(vm.locationManager.formattedDuration)
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                Text("DURATION")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.gray)
                    .tracking(2)
            }
            Spacer()
        }
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "141a2e"))
        )
    }

    // MARK: - GPS Card
    var gpsCard: some View {
        HStack(spacing: 10) {
            let acc = vm.locationManager.currentAccuracy
            Image(systemName: acc < 10 ? "location.fill" : acc < 20 ? "location" : "location.slash")
                .foregroundColor(acc < 10 ? .green : acc < 20 ? .yellow : .red)
                .font(.system(size: 14))

            Text(vm.locationManager.currentLocation != nil
                 ? String(format: "GPS ±%.0fm", vm.locationManager.currentAccuracy)
                 : "Acquiring GPS...")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.gray)

            Spacer()

            if let loc = vm.locationManager.currentLocation {
                Text(String(format: "%.5f, %.5f", loc.coordinate.latitude, loc.coordinate.longitude))
                    .font(.system(size: 10))
                    .foregroundColor(Color.gray.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(hex: "0d1225"))
        )
    }

    // MARK: - Control Buttons
    var controlButtons: some View {
        VStack(spacing: 0) {
            Divider().background(Color.white.opacity(0.1))
            HStack(spacing: 20) {
                if !vm.isTracking {
                    // START button
                    Button(action: vm.startRun) {
                        HStack(spacing: 10) {
                            Image(systemName: "play.fill")
                            Text("START RUN")
                                .fontWeight(.bold)
                        }
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [.cyan, .blue],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                    }
                } else {
                    // PAUSE/RESUME
                    Button(action: { vm.isPaused ? vm.resumeRun() : vm.pauseRun() }) {
                        Image(systemName: vm.isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(Color(hex: "1e2640")))
                    }

                    // STOP button
                    Button(action: vm.stopRun) {
                        HStack(spacing: 10) {
                            Image(systemName: "stop.fill")
                            Text("END RUN")
                                .fontWeight(.bold)
                        }
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [.red.opacity(0.9), .orange.opacity(0.8)],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color(hex: "0a0e1a").opacity(0.95))
        }
    }
}

// Needed to access weatherCondition/snowCondition from vm
extension TrackingView {
    // shim to access nested vm
    var vm_inner: TrackingViewModel { vm }
}

// Inner helper to access vm properties in header
private extension TrackingViewModel {
    var vm: TrackingViewModel { self }
}
