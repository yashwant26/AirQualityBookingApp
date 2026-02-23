//
//  AQIServiceProtocol.swift
//  AirQualityBookingApp
//

import Foundation
import CoreLocation

protocol AQIServiceProtocol {
    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int
}
