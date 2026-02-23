//
//  GeocodeServiceMock.swift
//  AirQualityBookingApp
//

import Foundation

final class GeocodeServiceMock: GeocodeServiceProtocol {
    func fetchAddressName(latitude: Double, longitude: Double) async throws -> String {
        DebugLogger.logRequest("Geocode [MOCK]", url: "lat=\(latitude), lng=\(longitude)")
        let name = String(format: "Mock City %.2f, %.2f", latitude, longitude)
        DebugLogger.logResponse("Geocode [MOCK]", body: "{\"addressName\":\"\(name)\"}")
        return name
    }
}
