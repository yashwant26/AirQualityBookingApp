//
//  GeocodeServiceProtocol.swift
//  AirQualityBookingApp
//

import Foundation
import CoreLocation

protocol GeocodeServiceProtocol {
    func fetchAddressName(latitude: Double, longitude: Double) async throws -> String
}
