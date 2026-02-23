//
//  HistoryScreen.swift
//  AirQualityBookingApp
//

import SwiftUI

struct HistoryScreen: View {
    @ObservedObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var books: [Book] = []
    @State private var totalCount: Int = 0
    @State private var totalPrice: Double = 0
    @State private var isLoading = true

    private var bookService: BookServiceProtocol { state.bookService }
    private let calendar = Calendar.current

    init(state: AppState) {
        self.state = state
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Summary
            VStack(alignment: .leading, spacing: 8) {
                Text("total count: \(totalCount)")
                    .font(.headline)
                Text("total price: \(totalPrice, format: .number)")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.systemGray6))

            Divider()

            if isLoading {
                Spacer()
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else {
                List {
                    ForEach(Array(books.enumerated()), id: \.offset) { _, book in
                        Button(action: {
                            state.selectHistoryBook(book)
                            dismiss()
                        }) {
                            row(book: book)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Usage History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task { await load() }
        }
    }

    private func row(book: Book) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("A \(book.a.displayName)")
                .font(.subheadline)
            Text("B \(book.b.displayName)")
                .font(.subheadline)
            Text(String(format: "price: %.0f", book.price))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
    }

    private func load() async {
        let now = Date()
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        do {
            let list = try await bookService.getBooks(year: year, month: month)
            books = list
            totalCount = list.count
            totalPrice = list.reduce(0) { $0 + $1.price }
        } catch {
            books = []
            totalCount = 0
            totalPrice = 0
        }
        isLoading = false
    }
}
