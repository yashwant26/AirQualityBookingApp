//
//  Book.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation

struct Book: Equatable, Hashable {
    let a: LocationInfo
    let b: LocationInfo
    let price: Double
    var id: String?
}
