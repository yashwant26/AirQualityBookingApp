//
//  BookServiceMock.swift
//  AirQualityBookingApp
//

import Foundation

/// Mock: POST returns echo + price 10000; GET returns fixed list for current month.
final class BookServiceMock: BookServiceProtocol {
    private var storedBooks: [Book] = []

    func postBook(a: LocationInfo, b: LocationInfo) async throws -> Book {
        let body = "{\"a\":{\"lat\":\(a.latitude),\"lng\":\(a.longitude),\"aqi\":\(a.aqi),\"name\":\"\(a.displayName)\"},\"b\":{...}}"
        DebugLogger.logRequest("POST /books [MOCK]", url: "/books", body: body)
        let book = Book(a: a, b: b, price: 10000, id: UUID().uuidString)
        storedBooks.append(book)
        let resp = "{\"a\":{...},\"b\":{...},\"price\":10000,\"id\":\"\(book.id ?? "")\"}"
        DebugLogger.logResponse("POST /books [MOCK]", body: resp)
        return book
    }

    func getBooks(year: Int, month: Int) async throws -> [Book] {
        DebugLogger.logRequest("GET /books [MOCK]", url: "/books?year=\(year)&month=\(month)")
        let cal = Calendar.current
        let now = Date()
        let books: [Book]
        if cal.component(.year, from: now) == year && cal.component(.month, from: now) == month {
            books = storedBooks.isEmpty ? Self.sampleBooks() : storedBooks
        } else {
            books = Self.sampleBooks()
        }
        let respPreview = "[\(books.count) items]"
        DebugLogger.logResponse("GET /books [MOCK]", body: respPreview)
        return books
    }

    private static func sampleBooks() -> [Book] {
        [
            Book(
                a: LocationInfo(latitude: 36.564, longitude: 127.001, aqi: 30, name: "Seoul A", nickname: nil),
                b: LocationInfo(latitude: 36.567, longitude: 127, aqi: 40, name: "Seoul B", nickname: nil),
                price: 10000,
                id: "1"
            ),
            Book(
                a: LocationInfo(latitude: 36.577, longitude: 127.033, aqi: 50, name: "Seoul C", nickname: nil),
                b: LocationInfo(latitude: 36.567, longitude: 127, aqi: 60, name: "Seoul D", nickname: nil),
                price: 20000,
                id: "2"
            )
        ]
    }
}
