//
//  AppDependencies.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation

/// Dependency injection: used mock services when no backend.
struct AppDependencies {
    var aqiService: AQIServiceProtocol
    var geocodeService: GeocodeServiceProtocol
    var bookService: BookServiceProtocol

    static let mock = AppDependencies(
        aqiService: AQIServiceMock(),
        geocodeService: GeocodeServiceMock(),
        bookService: BookServiceMock()
    )

    static func live(aqiToken: String) -> AppDependencies {
        AppDependencies(
            aqiService: AQIService(token: aqiToken),
            geocodeService: GeocodeService(),
            bookService: BookService(baseURL: "https://api.example.com")
        )
    }
}
