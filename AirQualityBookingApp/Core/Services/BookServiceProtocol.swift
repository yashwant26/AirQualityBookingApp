//
//  BookServiceProtocol.swift
//  AirQualityBookingApp
//

import Foundation

protocol BookServiceProtocol {
    func postBook(a: LocationInfo, b: LocationInfo) async throws -> Book
    func getBooks(year: Int, month: Int) async throws -> [Book]
}
