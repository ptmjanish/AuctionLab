//
//  PlayerStageView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


//
//  PlayerStageView.swift
//  Auction Lab
//
//  Floodlit Turf recolor of the broadcast stage. Same init as before
//  (player / bid / leadingTeamName), so the dashboard call site is unchanged.
//
//  Changes vs the old version:
//   • Fills available height (no hardcoded 620).
//   • Cricket-ground backdrop: uses an asset named "cricket_ground" if present
//     (with a dark scrim), else a painted floodlit stadium fallback.
//   • Player photo sits bottom-anchored over the ground (works for pre-cut
//     transparent PNGs; a normal photo still reads behind the scrim/vignette).
//   • Current bid is lime + glow; name is floodlight white; role/lead chips
//     restyled to the palette.
//

import SwiftUI
import AppKit

struct PlayerStageView: View {
    let player: Player?
    let bid: Int
    let leadingTeamName: String?

    var body: some View {
        ZStack {
            GroundBackdrop()

            if let p = player {
                content(p)
            } else {
                emptyState
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.line2, lineWidth: 0.5)
        )
    }

    // MARK: - Content

    private func content(_ p: Player) -> some View {
        ZStack {
            // Player photo — bottom anchored, fills available space
            if let img = p.nsImage {
                Image(nsImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .shadow(color: .black.opacity(0.5), radius: 18, y: 14)
            }

            // Vignette for legibility of overlays
            LinearGradient(
                colors: [Theme.turf900.opacity(0.10),
                         Theme.turf900.opacity(0.12),
                         Theme.turf900.opacity(0.78)],
                startPoint: .top, endPoint: .bottom
            )
            .allowsHitTesting(false)

            // Top-left role + lot
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        roleChip(p.role.rawValue)
                    }
                    Spacer()
                    if let lead = leadingTeamName, !lead.isEmpty {
                        leadingChip(lead)
                    }
                }
                Spacer()
            }
            .padding(16)

            // Top-right floating bid
            VStack(alignment: .trailing, spacing: 2) {
                Text("Current bid")
                    .font(Theme.display(13, .semibold)).tracking(3).textCase(.uppercase)
                    .foregroundStyle(Theme.lime)
                Text(Money.string(bid))
                    .font(Theme.mono(64, .bold))
                    .foregroundStyle(Theme.limeBright)
                    .shadow(color: Theme.lime.opacity(0.5), radius: 26)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            .padding(.top, 14)
            .padding(.trailing, 18)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .shadow(color: .black.opacity(0.5), radius: 6)
            .allowsHitTesting(false)

            // Bottom-left name + meta
            VStack(alignment: .leading, spacing: 8) {
                Spacer()
                Text(p.name)
                    .font(Theme.display(54, .bold)).textCase(.uppercase)
                    .foregroundStyle(Theme.flood)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .shadow(color: .black.opacity(0.7), radius: 14, y: 3)
                HStack(spacing: 8) {
                    metaPill("BASE", Money.string(p.basePrice))
                    if let lead = leadingTeamName, !lead.isEmpty {
                        metaPill("LEADING", lead)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .padding(18)
            .allowsHitTesting(false)
        }
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.square")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(Theme.text3)
            Text("No player on stage")
                .font(Theme.display(18, .semibold)).foregroundStyle(Theme.text2)
            Text("Draw or pick a player to start bidding.")
                .font(Theme.body(13)).foregroundStyle(Theme.text3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Chips

    private func roleChip(_ text: String) -> some View {
        Text(text.uppercased())
            .font(Theme.display(12, .bold)).tracking(1.4)
            .foregroundStyle(Theme.flood)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(Capsule().fill(Theme.turf900.opacity(0.5))
                .overlay(Capsule().stroke(Theme.flood.opacity(0.15), lineWidth: 0.5)))
    }

    private func leadingChip(_ team: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "crown.fill").font(.system(size: 11, weight: .bold))
            Text(team).font(Theme.display(12, .bold)).textCase(.uppercase).lineLimit(1)
        }
        .foregroundStyle(Theme.turf800)
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(Capsule().fill(Theme.lime))
        .shadow(color: Theme.lime.opacity(0.3), radius: 10, y: 4)
    }

    private func metaPill(_ title: String, _ value: String) -> some View {
        HStack(spacing: 6) {
            Text(title).font(Theme.display(9, .bold)).tracking(1).foregroundStyle(Theme.text3)
            Text(value).font(Theme.mono(11, .bold)).foregroundStyle(Theme.text)
        }
        .padding(.horizontal, 11).padding(.vertical, 6)
        .background(Capsule().fill(Theme.turf900.opacity(0.5))
            .overlay(Capsule().stroke(Theme.line, lineWidth: 0.5)))
    }
}

// MARK: - Ground backdrop (asset or painted fallback)

private struct GroundBackdrop: View {
    var body: some View {
        ZStack {
            if let img = NSImage(named: "cricket_ground") {
                Image(nsImage: img)
                    .resizable()
                    .scaledToFill()
                LinearGradient(
                    colors: [Theme.turf900.opacity(0.55),
                             Color.black.opacity(0.15),
                             Theme.turf900.opacity(0.75)],
                    startPoint: .top, endPoint: .bottom
                )
            } else {
                PaintedStadium()
            }
        }
    }
}

private struct PaintedStadium: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0x1B2A3A), Color(hex: 0x243A2E),
                             Color(hex: 0x2C6B38), Color(hex: 0x1F5028),
                             Color(hex: 0x123A1C), Theme.turf900],
                    startPoint: .top, endPoint: .bottom
                )
                RadialGradient(colors: [Theme.limeBright.opacity(0.12), .clear],
                               center: .init(x: 0.5, y: 0.28),
                               startRadius: 0, endRadius: w * 0.5)
                Circle()
                    .strokeBorder(Theme.flood.opacity(0.12), lineWidth: 3)
                    .frame(width: w * 1.6, height: w * 1.6)
                    .offset(y: h * 0.5)
                PitchStrip()
                    .fill(LinearGradient(
                        colors: [Color(hex: 0xD2B478).opacity(0.40), Color(hex: 0xBE965F).opacity(0.26)],
                        startPoint: .top, endPoint: .bottom))
                    .frame(width: 150, height: h * 0.6)
                    .offset(y: h * 0.18)
            }
        }
    }
}

private struct PitchStrip: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY))
        p.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}
