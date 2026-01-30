//
//  StageStampOverlay.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct StageStampOverlay: View {
    let stamp: AuctionDashboardViewModel.StageStamp

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.black.opacity(0.18))
                .blur(radius: 0.5)

            stampView
                .rotationEffect(.degrees(-12))
                .scaleEffect(1.02)
        }
        .padding(40)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var stampView: some View {
        switch stamp {
        case .sold(let team, let price):
            stampCard(
                title: "SOLD",
                subtitle: "\(team) • ₹\(price)",
                color: .green
            )

        case .unsold:
            stampCard(
                title: "UNSOLD",
                subtitle: "Back to pool",
                color: .red
            )
        }
    }

    private func stampCard(title: String, subtitle: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 52, weight: .heavy, design: .rounded))
                .tracking(2.0)

            Text(subtitle)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .opacity(0.9)
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 18)
        .foregroundStyle(color)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.black.opacity(0.55))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(color.opacity(0.75), lineWidth: 3)
        )
        .shadow(color: color.opacity(0.25), radius: 22, x: 0, y: 14)
    }
}