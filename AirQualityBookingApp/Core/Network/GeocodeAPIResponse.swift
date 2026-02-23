//
//  GeocodeAPIResponse.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation

/// BigDataCloud reverse geocode: GET .../reverse-geocode-client?latitude=&longitude=
struct GeocodeResponse: Decodable, Sendable {
    let localityInfo: LocalityInfo?
    let locality: String?
    let city: String?
    let principalSubdivision: String?
    let countryName: String?

    struct LocalityInfo: Decodable, Sendable {
        let administrative: [AdminLevel]?
    }

    struct AdminLevel: Decodable, Sendable {
        let name: String?
        let order: Int?
    }

    /// Two names with highest order from localityInfo.administrative, concatenated.
    var addressName: String {
        guard let admin = localityInfo?.administrative, !admin.isEmpty else {
            return [city, principalSubdivision, locality]
                .compactMap { $0 }.filter { !$0.isEmpty }.prefix(2).joined(separator: ", ")
        }
        let sorted = admin
            .filter { ($0.name ?? "").isEmpty == false }
            .sorted { ($0.order ?? 0) > ($1.order ?? 0) }
        let two = Array(sorted.prefix(2)).compactMap { $0.name }
        return two.joined(separator: ", ")
    }
}
