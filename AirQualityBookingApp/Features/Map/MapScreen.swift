//
//  MapScreen.swift
//  AirQualityBookingApp
//

import SwiftUI
import MapKit
import CoreLocation
import Combine

struct MapScreen: View {
    @ObservedObject var state: AppState
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        ZStack(alignment: .topLeading) {
            Map(position: .constant(.region(region))) {
                Annotation("", coordinate: state.centerCoordinate) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.title)
                        .foregroundStyle(.red)
                }
            }
            .mapStyle(.standard)
            .onMapCameraChange { context in
                state.centerCoordinate = context.region.center
                Task { await state.refreshAQIAtCenter() }
            }
            .onAppear {
                if let loc = locationManager.lastLocation {
                    state.centerCoordinate = loc.coordinate
                    state.userLocation = loc
                    Task { await state.refreshAQIAtCenter() }
                }
            }
            .onChange(of: locationManager.lastLocation) { _, newLocation in
                if let loc = newLocation {
                    state.centerCoordinate = loc.coordinate
                    state.userLocation = loc
                    Task { await state.refreshAQIAtCenter() }
                }
            }

            // AQI top-right
            VStack {
                HStack {
                    Spacer()
                    aqiBadge
                        .padding(.top, 56)
                        .padding(.trailing, 16)
                }
                Spacer()
            }

            // Bottom panel: A label, B label, V button
            VStack {
                Spacer()
                bottomPanel
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private var region: MKCoordinateRegion {
        MKCoordinateRegion(
            center: state.centerCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
    }

    private var aqiBadge: some View {
        Group {
            if state.isLoadingAQI {
                ProgressView()
                    .padding(8)
            } else if let aqi = state.currentAQI {
                Text("aqi: \(aqi)")
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private var bottomPanel: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                labelRow(title: "A", value: state.locationA?.displayName ?? "—", tappable: state.canTapA) {
                    state.navigationPath.append(.detail(.a))
                }
                labelRow(title: "B", value: state.locationB?.displayName ?? "—", tappable: state.canTapB) {
                    state.navigationPath.append(.detail(.b))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: {
                Task {
                    if state.locationA == nil {
                        await state.setLocationA()
                    } else if state.locationB == nil {
                        await state.setLocationB()
                    } else {
                        await state.performBook()
                    }
                }
            }) {
                Text(state.vButtonTitle)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(minWidth: 100, minHeight: 44)
                    .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
        .padding(.bottom, 32)
    }

    private func labelRow(title: String, value: String, tappable: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(tappable ? .primary : .secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .disabled(!tappable)
        .buttonStyle(.plain)
    }
}

// MARK: - Location manager (request permission, provide initial position)
final class LocationManager: NSObject, ObservableObject {
    private let manager = CLLocationManager()
    @Published var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        manager.requestWhenInUseAuthorization()
        // Start updates so we get a callback when location becomes available (manager.location is often nil at init)
        manager.startUpdatingLocation()
        lastLocation = manager.location
    }
}

extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        // Optionally stop after first fix to save battery
        manager.stopUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }
}

#Preview {
    MapScreen(state: AppState(aqiService: AQIServiceMock(), geocodeService: GeocodeServiceMock(), bookService: BookServiceMock()))
}
