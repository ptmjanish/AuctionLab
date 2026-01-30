//
//  PlayerStageBroadcastCard.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct PlayerStageBroadcastCard: View {
    let player: Player
    let bid: Int
    let leadingTeamName: String?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.45), radius: 24, x: 0, y: 18)

            // Background photo
            ZStack {
                if let img = player.nsImage {
                    Image(nsImage: img)
                        .resizable()
                        .scaledToFill()
                        .clipped()
                        .overlay(vignette)
                } else {
                    fallbackArt
                }

                // Bottom glass
                VStack {
                    Spacer()
                    glassPanel
                        .padding(.bottom, 6)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 26))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .topLeading) { roleBadge.padding(16) }
        .overlay(alignment: .topTrailing) { leaderChip.padding(16) }
        .overlay(alignment: .center) { spotlight }
        .padding(.horizontal, 10)
    }

    private var vignette: some View {
        LinearGradient(
            colors: [
                Color.black.opacity(0.10),
                Color.black.opacity(0.55),
                Color.black.opacity(0.82)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var fallbackArt: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.white.opacity(0.06),
                    Color.white.opacity(0.03),
                    Color.black.opacity(0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: "sportscourt.fill")
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(.white.opacity(0.25))
        }
    }

    private var glassPanel: some View {
        VStack(spacing: 10) {
            // Name + bid cluster only, compact
            Text(player.name)
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .shadow(color: .black.opacity(0.35), radius: 10, x: 0, y: 6)

            Text("₹\(bid)")
                .font(.system(size: 74, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.yellow.opacity(0.95), Color.orange.opacity(0.95)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .orange.opacity(0.30), radius: 18, x: 0, y: 10)

            HStack(spacing: 10) {
                pricePill("Base", "₹\(player.basePrice)")
                Spacer()
                pricePill("Role", player.role.rawValue)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(
            // thinner + more transparent
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.55)
                .overlay(
                    LinearGradient(
                        colors: [Color.black.opacity(0.25), Color.clear],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
        )
    }

    private var bidBig: some View {
        VStack(spacing: 4) {
            Text("CURRENT BID")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .tracking(1.2)

            Text("₹\(bid)")
                .font(.system(size: 78, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.yellow.opacity(0.95), Color.orange.opacity(0.95)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .orange.opacity(0.35), radius: 18, x: 0, y: 10)
        }
    }

    private func pricePill(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.uppercased())
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.65))
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var roleBadge: some View {
        Text(player.role.short)
            .font(.system(size: 13, weight: .heavy, design: .rounded))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.45))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
            .foregroundStyle(.white.opacity(0.95))
    }

    private var leaderChip: some View {
        HStack(spacing: 8) {
            Image(systemName: leadingTeamName == nil ? "circle.dotted" : "crown.fill")
                .font(.system(size: 12, weight: .bold))
            Text(leadingTeamName ?? "No bids yet")
                .font(.system(size: 12, weight: .bold, design: .rounded))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.45))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
        .foregroundStyle(.white.opacity(0.92))
    }

    private var spotlight: some View {
        RadialGradient(
            colors: [
                Color.white.opacity(0.10),
                Color.clear
            ],
            center: .center,
            startRadius: 10,
            endRadius: 320
        )
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}
