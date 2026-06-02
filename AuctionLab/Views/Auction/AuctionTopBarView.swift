//
//  AuctionTopBarView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct AuctionTopBarView: View {
    let title: String
    let currentPlayerName: String?
    let leadingTeamName: String?
    let bid: Int
    
    let onShowTeams: () -> Void

    var body: some View {
        HStack(spacing: 14) {

            HStack(spacing: 8) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 8, height: 8)
                    .shadow(radius: 6)

                Text("LIVE")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("•")
                    .foregroundStyle(.white.opacity(0.4))

                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
                
                Button {
                    onShowTeams()
                } label: {
                    Label("Teams", systemImage: "person.3.fill")
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            statChip(label: "PLAYER", value: currentPlayerName ?? "—")
            statChip(label: "LEADING", value: leadingTeamName ?? "—")
            statChip(label: "BID", value: bid > 0 ? "₹\(bid)" : "—", mono: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private func statChip(label: String, value: String, mono: Bool = false) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.caption2.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.6))

            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .if(mono) { $0.monospacedDigit() }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .frame(minWidth: 170, alignment: .leading)
    }
}

// Small helper to conditionally apply modifiers without writing garbage everywhere
private extension View {
    @ViewBuilder func `if`<Content: View>(_ condition: Bool,
                                          transform: (Self) -> Content) -> some View {
        if condition { transform(self) } else { self }
    }
}
