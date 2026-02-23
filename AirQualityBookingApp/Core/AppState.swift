//
//  AppState.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import Foundation
import CoreLocation
import SwiftUI
import Combine

/// Unidirectional app state: single source of truth for map, A/B, booking, and navigation.
@MainActor
final class AppState: ObservableObject {

    @Published var centerCoordinate: CLLocationCoordinate2D
    @Published var currentAQI: Int?
    @Published var isLoadingAQI = false
    @Published var locationA: LocationInfo?
    @Published var locationB: LocationInfo?
    @Published var userLocation: CLLocation?

    // Navigation
    @Published var selectedLabelForDetail: SelectedLabel?
    @Published var showConfirmation: Book?
    @Published var showHistory: Bool = false
    @Published var historyBookToRestore: Book?
    @Published var navigationPath: [AppRoute] = []
    /// When non-nil, an alert is shown with this message.
    @Published var errorAlertMessage: String?

    enum SelectedLabel: Hashable {
        case a, b
    }

    enum AppRoute: Hashable {
        case detail(SelectedLabel)
        case confirmation(Book)
        case history
    }

    var vButtonTitle: String {
        if locationA == nil { return "Set A" }
        if locationB == nil { return "Set B" }
        return "Book"
    }

    var canTapA: Bool { locationA != nil }
    var canTapB: Bool { locationB != nil }

    private let aqiService: AQIServiceProtocol
    private let geocodeService: GeocodeServiceProtocol
    let bookService: BookServiceProtocol

    init(
        aqiService: AQIServiceProtocol,
        geocodeService: GeocodeServiceProtocol,
        bookService: BookServiceProtocol,
        initialCenter: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 12.9716, longitude: 77.5946)
    ) {
        self.aqiService = aqiService
        self.geocodeService = geocodeService
        self.bookService = bookService
        self.centerCoordinate = initialCenter
    }

    func resetFirstScreen() {
        locationA = nil
        locationB = nil
        currentAQI = nil
        showConfirmation = nil
        showHistory = false
        historyBookToRestore = nil
        selectedLabelForDetail = nil
        errorAlertMessage = nil
        navigationPath.removeAll()
    }

    /// Set first screen from a selected history book; V button becomes Book; re-fetch AQI for center.
    func restoreFromHistory(_ book: Book) {
        locationA = book.a
        locationB = book.b
        centerCoordinate = CLLocationCoordinate2D(latitude: book.a.latitude, longitude: book.a.longitude)
        historyBookToRestore = nil
        Task { await refreshAQIAtCenter() }
    }

    func refreshAQIAtCenter() async {
        let lat = centerCoordinate.latitude
        let lng = centerCoordinate.longitude
        isLoadingAQI = true
        defer { isLoadingAQI = false }
        do {
            let aqi = try await aqiService.fetchAQI(latitude: lat, longitude: lng)
            currentAQI = aqi
        } catch {
            currentAQI = nil
        }
    }

    func setLocationA() async {
        await setLocation(slot: .a)
    }

    func setLocationB() async {
        await setLocation(slot: .b)
    }

    private func setLocation(slot: SelectedLabel) async {
        let lat = centerCoordinate.latitude
        let lng = centerCoordinate.longitude
        if let cached = LocationCache.shared.get(latitude: lat, longitude: lng) {
            updateSlot(slot, with: cached)
            return
        }
        do {
            let (aqi, name) = try await (aqiService.fetchAQI(latitude: lat, longitude: lng), geocodeService.fetchAddressName(latitude: lat, longitude: lng))
            var info = LocationInfo(latitude: lat, longitude: lng, aqi: aqi, name: name, nickname: nil)
            if let existing = LocationCache.shared.get(latitude: lat, longitude: lng) {
                info.nickname = existing.nickname
            }
            LocationCache.shared.set(info)
            updateSlot(slot, with: info)
        } catch {
            errorAlertMessage = "Could not get location or air quality: \(error.localizedDescription)"
        }
    }

    private func updateSlot(_ slot: SelectedLabel, with info: LocationInfo) {
        switch slot {
        case .a: locationA = info
        case .b: locationB = info
        }
    }

    func setNickname(for slot: SelectedLabel, nickname: String?) {
        let trimmed = nickname?.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalNick = trimmed?.isEmpty == true ? nil : String((trimmed ?? "").prefix(20))
        switch slot {
        case .a:
            guard var a = locationA else { return }
            a.nickname = finalNick
            locationA = a
            LocationCache.shared.set(a)
        case .b:
            guard var b = locationB else { return }
            b.nickname = finalNick
            locationB = b
            LocationCache.shared.set(b)
        }
        selectedLabelForDetail = nil
        if navigationPath.last != nil { navigationPath.removeLast() }
    }

    func performBook() async {
        guard let a = locationA, let b = locationB else { return }
        do {
            let book = try await bookService.postBook(a: a, b: b)
            showConfirmation = book
            navigationPath.append(.confirmation(book))
        } catch {
            errorAlertMessage = "Booking failed: \(error.localizedDescription)"
        }
    }

    func goToHistory() {
        if navigationPath.last != nil { navigationPath.removeLast() }
        navigationPath.append(.history)
    }

    func selectHistoryBook(_ book: Book) {
        navigationPath.removeAll()
        historyBookToRestore = book
    }

    func dismissConfirmationToStart() {
        navigationPath.removeAll()
        resetFirstScreen()
    }
}
