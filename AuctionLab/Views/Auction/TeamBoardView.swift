//
//  TeamBoardView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//

import SwiftUI

struct TeamBoardView: View {
    let teams: [Team]
    let leadingTeamId: UUID?
    let canBid: Bool
    /// onBid(teamId, amount, isCustom)
    let onBid: (UUID, Int, Bool) -> Void

    var body: some View {
        VStack(spacing: 12) {
            header

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(teams) { t in
                        PremiumTeamCardView(
                            team: t,
                            isLeading: t.id == leadingTeamId,
                            canBid: canBid,
                            accent: TeamAccent.color(for: t.id),
                            onBid: { amount in onBid(t.id, amount, false) },
                            onCustomBid: { amount in onBid(t.id, amount, true) }
                        )
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.35), radius: 16, x: 0, y: 10)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("TEAMS")
                    .font(.caption.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.65))

                Text(canBid ? "Tap to bid" : "Waiting for player on stage")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
        }
    }
}

private struct PremiumTeamCardView: View {
    let team: Team
    let isLeading: Bool
    let canBid: Bool
    let accent: Color
    let onBid: (Int) -> Void
    let onCustomBid: (Int) -> Void

    @State private var customText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            topRow

            budgetBar

            quickBids

            customBidRow
        }
        .padding(14)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(cardStroke)
        .shadow(color: isLeading ? accent.opacity(0.22) : .clear, radius: 18, x: 0, y: 10)
        .animation(.easeOut(duration: 0.18), value: isLeading)
    }

    private var topRow: some View {
        HStack(alignment: .top, spacing: 10) {
            // team avatar (generated)
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(accent.opacity(0.18))
                    .frame(width: 40, height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(accent.opacity(0.35), lineWidth: 1)
                    )

                Text(teamInitials(team.name))
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(team.name)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    if isLeading {
                        leadingChip
                            .transition(.opacity.combined(with: .scale))
                    }
                }

                Text("Balance ₹\(team.remainingBudget)  •  Players left \(team.playersLeft)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.62))
                    .monospacedDigit()
            }

            Spacer()
        }
    }

    private var leadingChip: some View {
        HStack(spacing: 6) {
            Image(systemName: "crown.fill")
                .font(.system(size: 11, weight: .bold))
            Text("LEADING")
                .font(.caption2.weight(.bold))
                .tracking(1.1)
        }
        .foregroundStyle(.black)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            LinearGradient(
                colors: [accent.opacity(0.95), accent.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(Capsule())
        .shadow(color: accent.opacity(0.35), radius: 12, x: 0, y: 8)
    }

    private var budgetBar: some View {
        let total = max(1, team.totalBudget)
        let remaining = max(0, team.remainingBudget)
        let frac = CGFloat(remaining) / CGFloat(total)

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("BUDGET")
                    .font(.caption2.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.55))
                Spacer()
                Text("\(Int(frac * 100))%")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.55))
                    .monospacedDigit()
            }

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.10))
                    .frame(height: 10)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.95), accent.opacity(0.55)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(12, 260 * frac), height: 10)
                    .shadow(color: accent.opacity(isLeading ? 0.25 : 0.12),
                            radius: isLeading ? 10 : 6, x: 0, y: 5)
            }
        }
    }

    private var quickBids: some View {
        HStack(spacing: 8) {
            consoleButton("+10", 10)
            consoleButton("+50", 50)
            consoleButton("+100", 100)
            consoleButton("+200", 200)
        }
        .opacity(canBid ? 1 : 0.45)
    }

    private var customBidRow: some View {
        HStack(spacing: 8) {
            TextField("Custom", text: $customText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 110)
                .disabled(!canBid)

            Button {
                let cleaned = customText
                    .replacingOccurrences(of: "₹", with: "")
                    .replacingOccurrences(of: ",", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if let val = Int(cleaned) {
                    onCustomBid(val)
                }
                customText = ""
            } label: {
                Label("Bid", systemImage: "gavel")
            }
            .buttonStyle(.bordered)
            .disabled(!canBid)

            Spacer()
        }
        .opacity(canBid ? 1 : 0.45)
    }

    private func consoleButton(_ title: String, _ amount: Int) -> some View {
        Button {
            onBid(amount)
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(isLeading ? 0.10 : 0.07))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isLeading ? accent.opacity(0.25) : Color.white.opacity(0.10), lineWidth: 1)
        )
        .foregroundStyle(.white.opacity(0.92))
        .disabled(!canBid)
    }

    private var cardBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))

            // subtle accent wash
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            accent.opacity(isLeading ? 0.18 : 0.10),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.screen)
        }
    }

    private var cardStroke: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(
                isLeading ? accent.opacity(0.38) : Color.white.opacity(0.10),
                lineWidth: 1
            )
    }

    private func teamInitials(_ name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init)
        return letters.joined().uppercased()
    }
}

/// Stable accent per team id (no random, no flicker)
private enum TeamAccent {
    static func color(for id: UUID) -> Color {
        // simple stable hash -> hue
        let h = abs(id.uuidString.hashValue) % 360
        let hue = Double(h) / 360.0
        return Color(hue: hue, saturation: 0.75, brightness: 0.95)
    }
}
