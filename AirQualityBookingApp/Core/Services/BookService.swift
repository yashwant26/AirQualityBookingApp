//
//  BookService.swift
//  AirQualityBookingApp
//

import Foundation
@preconcurrency import Alamofire

/// Real implementation would call backend. Not used when mocking.
final class BookService: BookServiceProtocol {
    private let baseURL: String

    init(baseURL: String) {
        self.baseURL = baseURL
    }

    func postBook(a: LocationInfo, b: LocationInfo) async throws -> Book {
        let req = PostBookRequest(
            a: BookLocationPayload(latitude: a.latitude, longitude: a.longitude, aqi: a.aqi, name: a.displayName),
            b: BookLocationPayload(latitude: b.latitude, longitude: b.longitude, aqi: b.aqi, name: b.displayName)
        )
        let bodyData: Data
        do {
            bodyData = try JSONEncoder().encode(req)
        } catch {
            throw error
        }
        let bodyString = String(data: bodyData, encoding: .utf8) ?? ""
        DebugLogger.logRequest("POST /books", url: "\(baseURL)/books", body: bodyString)
        guard let url = URL(string: "\(baseURL)/books") else {
            throw URLError(.badURL)
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = bodyData
        return try await withCheckedThrowingContinuation { continuation in
            AF.request(urlRequest)
                .validate()
                .responseData { response in
                    let statusCode = response.response?.statusCode
                    let respBody = response.data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                    DebugLogger.logResponse("POST /books", statusCode: statusCode, body: respBody)
                    switch response.result {
                    case .success(let data):
                        Task.detached(priority: .userInitiated) {
                            do {
                                let res = try JSONDecoder().decode(PostBookResponse.self, from: data)
                                let book = Book(
                                    a: LocationInfo(latitude: res.a.latitude, longitude: res.a.longitude, aqi: res.a.aqi, name: res.a.name, nickname: nil),
                                    b: LocationInfo(latitude: res.b.latitude, longitude: res.b.longitude, aqi: res.b.aqi, name: res.b.name, nickname: nil),
                                    price: res.price,
                                    id: res.id
                                )
                                continuation.resume(returning: book)
                            } catch {
                                continuation.resume(throwing: error)
                            }
                        }
                    case .failure(let error):
                        continuation.resume(throwing: error)
                    }
                }
        }
    }

    func getBooks(year: Int, month: Int) async throws -> [Book] {
        let params: [String: Any] = ["year": year, "month": month]
        let urlString = "\(baseURL)/books?year=\(year)&month=\(month)"
        DebugLogger.logRequest("GET /books", url: urlString)
        return try await withCheckedThrowingContinuation { continuation in
            AF.request("\(baseURL)/books", parameters: params)
                .validate()
                .responseData { response in
                    let statusCode = response.response?.statusCode
                    let bodyString = response.data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                    DebugLogger.logResponse("GET /books", statusCode: statusCode, body: bodyString)
                    switch response.result {
                    case .success(let data):
                        Task.detached(priority: .userInitiated) {
                            do {
                                let items = try JSONDecoder().decode(GetBooksArrayResponse.self, from: data)
                                let books = items.map { item in
                                    Book(
                                        a: LocationInfo(latitude: item.a.latitude, longitude: item.a.longitude, aqi: item.a.aqi, name: item.a.name, nickname: nil),
                                        b: LocationInfo(latitude: item.b.latitude, longitude: item.b.longitude, aqi: item.b.aqi, name: item.b.name, nickname: nil),
                                        price: item.price,
                                        id: item.id
                                    )
                                }
                                continuation.resume(returning: books)
                            } catch {
                                continuation.resume(throwing: error)
                            }
                        }
                    case .failure(let error):
                        continuation.resume(throwing: error)
                    }
                }
        }
    }
}
