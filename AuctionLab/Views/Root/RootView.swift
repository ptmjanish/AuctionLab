//
//  RootView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//


import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: TournamentStore
    @Environment(\.openWindow) private var openWindow

    @State private var showCreate = false
    @State private var showTeamSetup = false
    @State private var showPlayerSetup = false

    var body: some View {
        NavigationSplitView {
            List(selection: $store.selectedTournamentId) {
                ForEach(store.tournaments) { t in
                    Text(t.name)
                        .tag(t.id)
                }
            }
            .toolbar {
                Button {
                    showCreate = true
                } label: {
                    Label("New Tournament", systemImage: "plus")
                }
            }

        } detail: {
            if let t = store.selectedTournament {
                VStack(alignment: .leading, spacing: 16) {

                    VStack(alignment: .leading, spacing: 6) {
                        Text(t.name)
                            .font(.system(size: 34, weight: .black, design: .rounded))

                        Text("Teams: \(t.teams.count)/\(t.rules.maxTeams)  •  Max Players/Team: \(t.rules.maxPlayersPerTeam)  •  Budget: ₹\(t.rules.maxTeamBudget)")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                    }

                    HStack(spacing: 12) {
                        Button {
                            showTeamSetup = true
                        } label: {
                            Label("Setup Teams", systemImage: "person.3.fill")
                        }
                        .buttonStyle(.borderedProminent)

                        Button {
                            showPlayerSetup = true
                        } label: {
                            Label("Setup Players", systemImage: "person.crop.circle.badge.plus")
                        }
                        .buttonStyle(.bordered)
                        .disabled(t.teams.count < 2) // optional: require teams first
                        .sheet(isPresented: $showPlayerSetup) {
                            PlayerSetupView(tournamentId: t.id)
                                .environmentObject(store)
                        }
                        
                        Button {
                            openWindow(id: "auction", value: t.id)
                        } label: {
                            Label("Open Auction Window", systemImage: "rectangle.on.rectangle")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(t.teams.count < 2 || t.players.isEmpty)
                    }

                    Divider()

                    // Quick status / next steps
                    GroupBox("Next Steps") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("1. Setup Teams")
                            Text("2. Setup Players")
                            Text("3. Start Auction (Dashboard)")
                        }
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer()
                }
                .padding(20)
                .sheet(isPresented: $showTeamSetup) {
                    TeamSetupView(tournamentId: t.id)
                        .environmentObject(store)
                }

            } else {
                Text("Create or select a tournament")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateTournamentView()
                .environmentObject(store)
        }
    }
}
