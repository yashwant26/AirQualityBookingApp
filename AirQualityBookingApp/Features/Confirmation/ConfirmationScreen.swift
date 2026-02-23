//
//  ConfirmationScreen.swift
//  AirQualityBookingApp
//

import SwiftUI
import MapKit

struct ConfirmationScreen: View {
    @ObservedObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let book: Book

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                section(title: "A", location: book.a)
                section(title: "B", location: book.b)
                HStack {
                    Text("price:")
                        .font(.headline)
                    Spacer()
                    Text(String(format: "%.0f", book.price))
                        .font(.title2)
                }
                .padding()
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))

                Spacer(minLength: 24)

                Button(action: {
                    state.dismissConfirmationToStart()
                    dismiss()
                }) {
                    Text("Back to start")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)

                Button(action: {
                    state.goToHistory()
                    dismiss()
                }) {
                    Text("View History")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            .padding(24)
        }
        .navigationTitle("Booking Confirmation")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section(title: String, location: LocationInfo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title2.weight(.semibold))
            Text(location.displayName)
                .font(.body)
            Text("aqi: \(location.aqi)")
                .font(.body)
                .foregroundStyle(.secondary)
            if let nick = location.nickname, !nick.isEmpty {
                Text("nickname: \(nick)")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
    }
}
