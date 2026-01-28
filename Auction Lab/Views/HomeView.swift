//
//  HomeView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var players: [Player]
    @EnvironmentObject var viewModel: PlayerManagerViewModel


    init() {
        // Initialize the view model with a model context after creation
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                NavigationLink("➕ Add Team Owners") {
                    OwnerEntryView().environmentObject(viewModel)
                }

                NavigationLink("👥 Add Players") {
                    AddPlayerOwnerView(modelContext: modelContext).environmentObject(viewModel)
                }

                NavigationLink("🎯 Start Auction") {
                    let auctionVM = AuctionViewModel(playerManager: viewModel)
                    AuctionView(auctionVM: auctionVM)
                        .environmentObject(viewModel)
                }
            }
            .padding()
            .navigationTitle("Auction Manager")
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
        }
    }
}



#Preview {
    HomeView()
}
