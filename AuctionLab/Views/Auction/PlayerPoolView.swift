//
//  PlayerPoolView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct PlayerPoolView: View {
    let players: [Player]
    @Binding var searchText: String

    var onSelect: ((UUID) -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField("Search players", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(10)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("PLAYER POOL")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.65))

                Text("\(players.count) available")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(players) { p in
                        Button {
                            onSelect?(p.id)
                        } label: {
                            HStack(spacing: 12) {
                                // Placeholder avatar (can later swap to image)
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.10))
                                        .frame(width: 34, height: 34)
                                    Text(String(p.name.prefix(1)).uppercased())
                                        .font(.headline)
                                        .foregroundStyle(.white.opacity(0.85))
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.name)
                                        .foregroundStyle(.white)
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .lineLimit(1)

                                    Text("Base ₹\(p.basePrice)")
                                        .foregroundStyle(.white.opacity(0.55))
                                        .font(.footnote)
                                        .monospacedDigit()
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.white.opacity(0.25))
                            }
                            .padding(10)
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .frame(minWidth: 320, maxWidth: 360)
    }
}