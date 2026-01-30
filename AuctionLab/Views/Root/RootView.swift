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
                VStack(alignment: .leading, spacing: 12) {
                    Text(t.name)
                        .font(.title)

                    HStack(spacing: 10) {
                        Button("Setup Teams") {
                            store.openWindow(.teams(t.id))
                        }
                        Button("Setup Players") {
                            store.openWindow(.players(t.id))
                        }
                        Button("Open Auction") {
                            store.openWindow(.auction(t.id))
                        }
                    }
                }
                .padding()
            } else {
                Text("Create or select a tournament")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateTournamentView()
                .environmentObject(store)
        }
        .onChange(of: store.routeToOpen) { _, route in
            guard let route else { return }
            openWindow(value: route)
            store.routeToOpen = nil // IMPORTANT: reset
        }
    }
}
