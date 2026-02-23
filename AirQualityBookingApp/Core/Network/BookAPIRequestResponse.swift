//
//  BookAPIRequestResponse.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation

// MARK: - POST /books request & response

struct BookLocationPayload: Codable, Equatable, Sendable {
    let latitude: Double
    let longitude: Double
    let aqi: Int
    let name: String
}

struct PostBookRequest: Encodable, Sendable {
    let a: BookLocationPayload
    let b: BookLocationPayload
}

struct PostBookResponse: Decodable, Sendable {
    let a: BookLocationPayload
    let b: BookLocationPayload
    let price: Double
    let id: String?
}

// MARK: - GET /books?year=&month= response

struct GetBooksResponse: Decodable, Sendable {
    let items: [BookItem]

    struct BookItem: Decodable, Sendable {
        let a: BookLocationPayload
        let b: BookLocationPayload
        let price: Double
        let id: String?
    }
}

// Decode GET response as array
typealias GetBooksArrayResponse = [GetBooksResponse.BookItem]
