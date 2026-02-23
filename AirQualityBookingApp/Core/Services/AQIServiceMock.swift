//
//  AQIServiceMock.swift
//  AirQualityBookingApp
//

import Foundation

/// Mock AQI: returns a deterministic value based on coordinates so tests/UI are stable.
final class AQIServiceMock: AQIServiceProtocol {
    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int {
        DebugLogger.logRequest("AQI [MOCK]", url: "geo:\(latitude);\(longitude)")
        let seed = Int(latitude * 1000 + longitude * 1000) % 200
        let aqi = max(10, min(500, 50 + seed))
        DebugLogger.logResponse("AQI [MOCK]", body: "{\"data\":{\"aqi\":\(aqi)}}")
        return aqi
    }
}
