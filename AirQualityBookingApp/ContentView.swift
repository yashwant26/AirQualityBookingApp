//
//  ContentView.swift
//  AirQualityBookingApp
//
//  Created by Yashwanth Kumar on 22/02/26.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var state: AppState

    init(dependencies: AppDependencies = .mock) {
        _state = StateObject(wrappedValue: AppState(
            aqiService: dependencies.aqiService,
            geocodeService: dependencies.geocodeService,
            bookService: dependencies.bookService
        ))
    }

    var body: some View {
        NavigationStack(path: $state.navigationPath) {
            MapScreen(state: state)
                .navigationDestination(for: AppState.AppRoute.self) { route in
                    switch route {
                    case .detail(let slot):
                        DetailScreen(state: state, slot: slot)
                    case .confirmation(let book):
                        ConfirmationScreen(state: state, book: book)
                    case .history:
                        HistoryScreen(state: state)
                    }
                }
                .onChange(of: state.historyBookToRestore) { _, new in
                    if let book = new {
                        state.restoreFromHistory(book)
                    }
                }
                .alert("Error", isPresented: Binding(
                    get: { state.errorAlertMessage != nil },
                    set: { if !$0 { state.errorAlertMessage = nil } }
                )) {
                    Button("OK") {
                        state.errorAlertMessage = nil
                    }
                } message: {
                    Text(state.errorAlertMessage ?? "")
                }
        }
    }
}

#Preview {
    ContentView()
}
