//
//  PlayersDrawerView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct PlayersDrawerView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case pending = "Pending"
        case unsold = "Unsold"
        case sold = "Sold"
        var id: String { rawValue }
    }

    @ObservedObject var vm: AuctionDashboardViewModel
    let onSelect: (UUID) -> Void
    let onClose: () -> Void

    @State private var tab: Tab = .pending

    var body: some View {
        VStack(spacing: 12) {

            header

            Picker("", selection: $tab) {
                ForEach(Tab.allCases) { t in
                    Text(t.rawValue).tag(t)
                }
            }
            .pickerStyle(.segmented)

            search

            list
        }
        .padding(14)
        .frame(minWidth: 360, idealWidth: 380, maxWidth: 420)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 12)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("PLAYERS")
                    .font(.caption.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.65))

                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }

            Spacer()

            Button {
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(width: 34, height: 34)          // <- real button size
                    .contentShape(Rectangle())              // <- full hit area
            }
            .buttonStyle(.plain)
            .background(Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
    }

    private var search: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.55))

            TextField("Search players", text: $vm.searchText)
                .textFieldStyle(.plain)
                .foregroundStyle(.white.opacity(0.92))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(filteredPlayers, id: \.id) { p in
                    Button {
                        onSelect(p.id)
                    } label: {
                        row(p)
                    }
                    .buttonStyle(.plain)
                    .disabled(!vm.canSelectOrDrawNext)
                    .opacity(vm.canSelectOrDrawNext ? 1 : 0.45)
                }

                if filteredPlayers.isEmpty {
                    Text("No players here.")
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(.vertical, 24)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func row(_ p: Player) -> some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.06))
                    .frame(width: 44, height: 44)

                Text(String(p.name.prefix(1)).uppercased())
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(p.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text("Base ₹\(p.basePrice)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                        .monospacedDigit()

                    if tab == .sold, let team = vm.teamName(for: p.soldToTeamId), let price = p.soldPrice {
                        Text("• Sold ₹\(price) to \(team)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                            .lineLimit(1)
                    } else if tab == .unsold {
                        Text("• Unsold pool")
                            .font(.caption)
                            .foregroundStyle(.red.opacity(0.75))
                    }
                }
            }

            Spacer()

            Image(systemName: vm.canSelectOrDrawNext ? "chevron.right" : "lock.fill")
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var playersForTab: [Player] {
        switch tab {
        case .pending: return vm.pendingPlayers
        case .unsold:  return vm.unsoldPlayers
        case .sold:    return vm.soldPlayers
        }
    }

    private var filteredPlayers: [Player] {
        let q = vm.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return playersForTab }
        return playersForTab.filter { $0.name.localizedCaseInsensitiveContains(q) }
    }

    private var subtitle: String {
        switch tab {
        case .pending: return "\(vm.pendingPlayers.count) available"
        case .unsold:  return "\(vm.unsoldPlayers.count) in unsold pool"
        case .sold:    return "\(vm.soldPlayers.count) sold"
        }
    }
}
