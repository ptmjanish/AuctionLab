//
//  RootView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 28/01/26.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var store: TournamentStore

    @Query(sort: \TournamentEntity.name, order: .forward)
    private var tournaments: [TournamentEntity]

    @State private var showCreate = false
    
    @State private var editingTournament: TournamentEntity? = nil
    @State private var showEdit = false

    var body: some View {
        NavigationSplitView {
            List(selection: $store.selectedTournamentId) {
                ForEach(tournaments) { t in
                    Text(t.name)
                        .tag(t.id as UUID?)
                        .contextMenu {
                            Button {
                                editingTournament = t
                                showEdit = true
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            
                            Divider()
                            
                            Button(role: .destructive) {
                                deleteTournament(t)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
                .onDelete(perform: deleteTournaments)
            }
            .navigationTitle("Tournaments")
            .toolbar {
                Button {
                    showCreate = true
                } label: {
                    Label("New Tournament", systemImage: "plus")
                }
            }
        } detail: {
            if let t = selectedTournament {
                VStack(alignment: .leading, spacing: 12) {
                    Text(t.name)
                        .font(.title)
                    
                    HStack(spacing: 10) {
                        Button("Setup Teams") { store.openWindow(.teams(t.id)) }
                        Button("Setup Players") { store.openWindow(.players(t.id)) }
                        Button("Open Auction") { store.openWindow(.auction(t.id)) }
                            .buttonStyle(.borderedProminent)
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
                .environment(\.modelContext, context)
                .environmentObject(store)
        }
        .onChange(of: store.routeToOpen) { _, route in
            guard let route else { return }
            openWindow(value: route)
            store.routeToOpen = nil
        }
        
        // ✅ Better than onAppear: runs when tournaments actually arrive/refresh
        .task { ensureSelection() }
        .onChange(of: tournaments.map(\.id)) { _, _ in
            ensureSelection()
        }
        .onChange(of: tournaments.count) { _, _ in
            // If nothing selected yet, select first available
            if store.selectedTournamentId == nil {
                store.selectedTournamentId = tournaments.first?.id
            }
        }
    }
    
    private func deleteTournament(_ t: TournamentEntity) {
        // If current selection is being deleted, clear it first
        if store.selectedTournamentId == t.id {
            store.selectedTournamentId = nil
        }

        context.delete(t)
        try? context.save()

        // Reselect something sensible
        store.selectedTournamentId = tournaments.first(where: { $0.id != t.id })?.id
    }

    private var selectedTournament: TournamentEntity? {
        guard let id = store.selectedTournamentId else { return nil }
        return tournaments.first(where: { $0.id == id })
    }

    private func ensureSelection() {
        // If selection exists and is valid, keep it
        if let selected = store.selectedTournamentId,
           tournaments.contains(where: { $0.id == selected }) {
            return
        }

        // Otherwise pick first available
        store.selectedTournamentId = tournaments.first?.id
    }

    private func deleteTournaments(_ indexSet: IndexSet) {
        for idx in indexSet {
            context.delete(tournaments[idx])
        }
        try? context.save()

        // selection will self-heal via ensureSelection() after @Query updates
    }
}
