import SwiftUI
import MapKit

struct RunMapView: View {
    let run: SkiRun
    @State private var region: MKCoordinateRegion
    @State private var mapType: MapStyle = .standard

    enum MapStyle: String, CaseIterable {
        case standard = "Standard"
        case satellite = "Satellite"
        case hybrid = "Hybrid"
    }

    init(run: SkiRun) {
        self.run = run
        if let first = run.locations.first {
            _region = State(initialValue: MKCoordinateRegion(
                center: first.coordinate,
                latitudinalMeters: 1500,
                longitudinalMeters: 1500
            ))
        } else {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 50.0, longitude: -122.0),
                latitudinalMeters: 2000,
                longitudinalMeters: 2000
            ))
        }
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Map(coordinateRegion: $region, overlays: routeOverlays, annotationItems: mapAnnotations) { annotation in
                MapAnnotation(coordinate: annotation.coordinate) {
                    mapPin(annotation)
                }
            }
            .mapStyle(currentMapStyle)
            .ignoresSafeArea()

            // Map type picker
            VStack(spacing: 0) {
                ForEach(MapStyle.allCases, id: \.self) { style in
                    Button(action: { mapType = style }) {
                        Text(style.rawValue)
                            .font(.system(size: 12, weight: mapType == style ? .bold : .regular))
                            .foregroundColor(mapType == style ? .black : .primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(mapType == style ? Color.cyan : Color(UIColor.systemBackground))
                    }
                    if style != MapStyle.allCases.last {
                        Divider()
                    }
                }
            }
            .background(Color(UIColor.systemBackground).opacity(0.9))
            .cornerRadius(10)
            .shadow(radius: 4)
            .padding(.top, 60)
            .padding(.trailing, 16)
        }
    }

    var routeOverlays: [MKOverlay] {
        guard run.locations.count > 1 else { return [] }
        let coords = run.locations.map(\.coordinate)
        return [MKPolyline(coordinates: coords, count: coords.count)]
    }

    var mapAnnotations: [MapAnnotationItem] {
        var items: [MapAnnotationItem] = []
        if let first = run.locations.first {
            items.append(MapAnnotationItem(id: "start", coordinate: first.coordinate, type: .start))
        }
        if let last = run.locations.last, run.locations.count > 1 {
            items.append(MapAnnotationItem(id: "end", coordinate: last.coordinate, type: .end))
        }
        return items
    }

    var currentMapStyle: some MapStyle {
        switch mapType {
        case .satellite: return .imagery
        case .hybrid: return .hybrid
        default: return .standard
        }
    }

    func mapPin(_ annotation: MapAnnotationItem) -> some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(annotation.type == .start ? Color.green : Color.red)
                    .frame(width: 28, height: 28)
                Image(systemName: annotation.type == .start ? "flag.fill" : "checkered.flag")
                    .font(.system(size: 14))
                    .foregroundColor(.white)
            }
            Triangle()
                .fill(annotation.type == .start ? Color.green : Color.red)
                .frame(width: 10, height: 6)
        }
    }
}

struct MapAnnotationItem: Identifiable {
    let id: String
    let coordinate: CLLocationCoordinate2D
    enum AnnotationType { case start, end }
    let type: AnnotationType
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Live Tracking Map
struct LiveTrackingMapView: View {
    @ObservedObject var locationManager: LocationManager
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 50.0, longitude: -122.0),
        latitudinalMeters: 500,
        longitudinalMeters: 500
    )
    @State private var followUser = true

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Map(coordinateRegion: $region, showsUserLocation: true, overlays: routeOverlays)
                .ignoresSafeArea()
                .onChange(of: locationManager.currentLocation) { loc in
                    if followUser, let loc = loc {
                        region.center = loc.coordinate
                    }
                }

            Button(action: { followUser.toggle() }) {
                Image(systemName: followUser ? "location.fill" : "location")
                    .font(.system(size: 16))
                    .foregroundColor(followUser ? .cyan : .primary)
                    .padding(12)
                    .background(Circle().fill(Color(UIColor.systemBackground).opacity(0.9)))
                    .shadow(radius: 4)
            }
            .padding(.bottom, 20)
            .padding(.trailing, 16)
        }
    }

    var routeOverlays: [MKOverlay] {
        let coords = locationManager.trackLocations.map(\.coordinate)
        guard coords.count > 1 else { return [] }
        return [MKPolyline(coordinates: coords, count: coords.count)]
    }
}
