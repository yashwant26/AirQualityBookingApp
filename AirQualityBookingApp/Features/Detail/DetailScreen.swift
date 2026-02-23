//
//  DetailScreen.swift
//  AirQualityBookingApp
//

import SwiftUI

struct DetailScreen: View {
    @ObservedObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var nicknameText: String = ""
    private let slot: AppState.SelectedLabel

    init(state: AppState, slot: AppState.SelectedLabel) {
        self.state = state
        self.slot = slot
    }

    private var location: LocationInfo? {
        switch slot {
        case .a: state.locationA
        case .b: state.locationB
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let loc = location {
                Text(loc.name)
                    .font(.title2)
                Text("aqi: \(loc.aqi)")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("nickname")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Optional nickname", text: $nicknameText)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: nicknameText) { _, newValue in
                        if newValue.count > 20 {
                            nicknameText = String(newValue.prefix(20))
                        }
                    }
            }

            Spacer()

            Button(action: {
                state.setNickname(for: slot, nickname: nicknameText.isEmpty ? nil : nicknameText)
                dismiss()
            }) {
                Text("Confirm")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .navigationTitle(slot == .a ? "Location A" : "Location B")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            nicknameText = location?.nickname ?? ""
        }
    }
}
