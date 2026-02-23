//
//  LocationCache.swift
//  AirQualityBookingApp
//

import Foundation
import CoreLocation

/// Caches location info by coordinate key (lat/lng rounded to 3 decimal places).
/// Same location = both lat and lng match to 3 decimals.
final class LocationCache {
    static let shared = LocationCache()
    private var cache: [String: LocationInfo] = [:]
    private let queue = DispatchQueue(label: "location.cache")

    private init() {}

    func get(latitude: Double, longitude: Double) -> LocationInfo? {
        queue.sync { cache[LocationInfo.cacheKey(lat: latitude, lng: longitude)] }
    }

    func set(_ info: LocationInfo) {
        queue.async { [weak self] in
            self?.cache[LocationInfo.cacheKey(lat: info.latitude, lng: info.longitude)] = info
        }
    }

    func updateNickname(latitude: Double, longitude: Double, nickname: String?) {
        queue.async { [weak self] in
            let key = LocationInfo.cacheKey(lat: latitude, lng: longitude)
            if var existing = self?.cache[key] {
                existing.nickname = nickname
                self?.cache[key] = existing
            }
        }
    }

    /// All cached locations (for fifth screen / cached list).
    func allCached() -> [LocationInfo] {
        queue.sync { Array(cache.values).sorted { ($0.name, $0.latitude) < ($1.name, $1.latitude) } }
    }
}
