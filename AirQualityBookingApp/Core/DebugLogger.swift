//
//  DebugLogger.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation

/// Logs request/response to Xcode console (Debug only). Check Xcode log for "[API]" lines.
enum DebugLogger: Sendable {
    nonisolated static func logRequest(_ label: String, url: String, body: String? = nil) {
        #if DEBUG
        var msg = "[API] REQUEST \(label): \(url)"
        if let body = body, !body.isEmpty {
            msg += "\n[API] REQUEST BODY: \(body)"
        }
        print(msg)
        #endif
    }

    nonisolated static func logResponse(_ label: String, statusCode: Int? = nil, body: String) {
        #if DEBUG
        var msg = "[API] RESPONSE \(label)"
        if let code = statusCode {
            msg += " (HTTP \(code))"
        }
        msg += ": \(body)"
        print(msg)
        #endif
    }

    nonisolated static func logError(_ label: String, error: Error) {
        #if DEBUG
        print("[API] ERROR \(label): \(error.localizedDescription)")
        #endif
    }
}
