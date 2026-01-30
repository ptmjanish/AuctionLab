//
//  PlayerStageView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI
import AppKit

struct PlayerStageView: View {
    let player: Player?
    let bid: Int
    let leadingTeamName: String?
    private let stageHeight: CGFloat = 620 // tune for Air 13/15; 620 is a good “broadcast” default

    var body: some View {
        ZStack {
            stageBackground

            if let p = player {
                stageContent(player: p)
            } else {
                emptyState
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    // MARK: - Background

    private var stageBackground: some View {
        ZStack {
            Color.white.opacity(0.03)

            LinearGradient(
                colors: [
                    .black.opacity(0.20),
                    .black.opacity(0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.square")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.white.opacity(0.25))

            Text("No player on stage")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))

            Text("Draw or pick a player to start bidding.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Content

    private func stageContent(player p: Player) -> some View {
        ZStack(alignment: .bottom) {

            // PHOTO AREA (fixed height)
            ZStack {
                if let data = p.imageData, let nsImage = NSImage(data: data) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: stageHeight)
                        .clipped()
                } else {
                    Color.white.opacity(0.02)
                }

                // Vignette for readability
                photoVignette

                // TOP CHIPS (inside photo)
                VStack {
                    HStack {
                        roleChip(p.role.rawValue)
                        Spacer()
                        if let lead = leadingTeamName, !lead.isEmpty {
                            leadingChip(lead)
                        }
                    }
                    .padding(14)

                    Spacer()
                }

                // BOTTOM OVERLAYS (inside photo)
                VStack {
                    Spacer()

                    ZStack(alignment: .bottomTrailing) {
                        bottomBroadcastFooter(player: p) // footer sits inside photo

                        bidBadge()
                            .padding(.trailing, 16)
                            .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
            }
            .frame(height: stageHeight) // ✅ fixed height
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) // stage sits stable in its parent
    }

    private var photoVignette: some View {
        LinearGradient(
            colors: [
                .black.opacity(0.15),
                .black.opacity(0.10),
                .black.opacity(0.35)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Footer

    private func bottomBroadcastFooter(player p: Player) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    .black.opacity(0.00),
                    .black.opacity(0.22),
                    .black.opacity(0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            HStack(alignment: .bottom, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(p.name)
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.70)

                    HStack(spacing: 10) {
                        metaPill("BASE", "₹\(p.basePrice)")
                        if let lead = leadingTeamName, !lead.isEmpty {
                            metaPill("LEADING", lead)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .frame(height: 130) // footer strip inside the image
        .background(.ultraThinMaterial.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    // MARK: - Chips / Pills
    
    private func bidBadge() -> some View {
        VStack(alignment: .trailing, spacing: 6) {
            Text("CURRENT BID")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.75))

            Text("₹\(bid)")
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow.opacity(0.95), .orange.opacity(0.95)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .monospacedDigit()
                .shadow(color: .orange.opacity(0.25), radius: 10, x: 0, y: 6)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private func roleChip(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption.weight(.bold))
            .tracking(1.2)
            .foregroundStyle(.white.opacity(0.92))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.10))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
    }

    private func leadingChip(_ team: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "crown.fill")
                .font(.system(size: 12, weight: .bold))
            Text(team)
                .font(.caption.weight(.bold))
                .lineLimit(1)
        }
        .foregroundStyle(.black)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.green)
        .clipShape(Capsule())
    }

    private func metaPill(_ title: String, _ value: String) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white.opacity(0.65))
                .tracking(1.1)
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.90))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.black.opacity(0.25))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1))
    }
}

