//
//  AQIService.swift
//  AirQualityBookingApp
//

import Foundation
@preconcurrency import Alamofire
import CoreLocation

/// Real AQI API: https://api.waqicn.org/feed/geo:{lat};{lng}/?token=...
final class AQIService: AQIServiceProtocol {
    private let baseURL = "https://api.waqicn.org"
    private let token: String

    init(token: String) {
        self.token = token
    }

    func fetchAQI(latitude: Double, longitude: Double) async throws -> Int {
        let url = "\(baseURL)/feed/geo:\(latitude);\(longitude)/?token=***"
        DebugLogger.logRequest("AQI", url: url)
        let requestURL = "\(baseURL)/feed/geo:\(latitude);\(longitude)/"
        return try await withCheckedThrowingContinuation { continuation in
            AF.request(requestURL, parameters: ["token": token])
                .validate()
                .responseData { response in
                    let statusCode = response.response?.statusCode
                    let bodyString = response.data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                    DebugLogger.logResponse("AQI", statusCode: statusCode, body: bodyString)
                    switch response.result {
                    case .success(let data):
                        Task.detached(priority: .userInitiated) {
                            do {
                                let feed = try JSONDecoder().decode(AQIFeedResponse.self, from: data)
                                if let aqi = feed.data?.aqi {
                                    continuation.resume(returning: aqi)
                                } else {
                                    DebugLogger.logError("AQI", error: AQIServiceError.noData)
                                    continuation.resume(throwing: AQIServiceError.noData)
                                }
                            } catch {
                                DebugLogger.logError("AQI", error: error)
                                continuation.resume(throwing: error)
                            }
                        }
                    case .failure(let error):
                        DebugLogger.logError("AQI", error: error)
                        continuation.resume(throwing: error)
                    }
                }
        }
    }
}

enum AQIServiceError: Error {
    case noData
}
