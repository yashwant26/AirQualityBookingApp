//
//  LocationInfo.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation
import CoreLocation

struct LocationInfo: Equatable, Hashable {
    let latitude: Double
    let longitude: Double
    let aqi: Int
    let name: String
    var nickname: String?

    var displayName: String {
        if let nick = nickname, !nick.isEmpty { return nick }
        return name
    }

    /// Cache key: coordinates rounded to 3 decimal places (same location if both match).
    static func cacheKey(lat: Double, lng: Double) -> String {
        let r = 1000.0
        return "\(Int(lat * r) / 1000)_\(Int(lng * r) / 1000)"
    }
}
