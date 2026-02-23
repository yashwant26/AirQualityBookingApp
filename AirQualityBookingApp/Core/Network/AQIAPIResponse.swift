//
//  AQIAPIResponse.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation

/// AQICN geo feed: GET https://api.waqicn.org/feed/geo:{lat};{lng}/?token=...
struct AQIFeedResponse: Decodable, Sendable {
    let data: AQIData?
    let status: String?

    struct AQIData: Decodable, Sendable {
        let aqi: Int?
        let idx: Int?
        let city: City?
    }

    struct City: Decodable, Sendable {
        let name: String?
        let geo: [Double]?
    }
}
