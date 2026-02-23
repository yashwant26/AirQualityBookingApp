//
//  GeocodeService.swift
//  AirQualityBookingApp
//

import Foundation
@preconcurrency import Alamofire
import CoreLocation

/// BigDataCloud: GET https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=&longitude=
/// Client-side only; no API key. For server-side or stored coordinates use their server-side API.
final class GeocodeService: GeocodeServiceProtocol {
    private let baseURL = "https://api.bigdatacloud.net/data/reverse-geocode-client"

    func fetchAddressName(latitude: Double, longitude: Double) async throws -> String {
        let params: [String: Any] = [
            "latitude": latitude,
            "longitude": longitude,
            "localityLanguage": "en"
        ]
        let urlString = "\(baseURL)?latitude=\(latitude)&longitude=\(longitude)&localityLanguage=en"
        DebugLogger.logRequest("Geocode", url: urlString)
        return try await withCheckedThrowingContinuation { continuation in
            AF.request(baseURL, parameters: params)
                .validate()
                .responseData { response in
                    let statusCode = response.response?.statusCode
                    let bodyString = response.data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                    DebugLogger.logResponse("Geocode", statusCode: statusCode, body: bodyString)
                    switch response.result {
                    case .success(let data):
                        Task.detached(priority: .userInitiated) {
                            do {
                                let geo = try JSONDecoder().decode(GeocodeResponse.self, from: data)
                                let name = geo.addressName
                                continuation.resume(returning: name.isEmpty ? "Unknown" : name)
                            } catch {
                                DebugLogger.logError("Geocode", error: error)
                                continuation.resume(throwing: error)
                            }
                        }
                    case .failure(let error):
                        DebugLogger.logError("Geocode", error: error)
                        continuation.resume(throwing: error)
                    }
                }
        }
    }
}
