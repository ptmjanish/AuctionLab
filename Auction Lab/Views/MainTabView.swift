//
//  MainTabView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject var auctionVM: AuctionViewModel
    @StateObject var viewModel = PlayerManagerViewModel()
    @Environment(\.modelContext) private var modelContext
    init() {
        let pm = PlayerManagerViewModel()
        _viewModel = StateObject(wrappedValue: pm)
        _auctionVM = StateObject(wrappedValue: AuctionViewModel(playerManager: pm))
    }

    var body: some View {
        TabView {
            PlayerOwnerListView(auctionVM: auctionVM)
                .environmentObject(viewModel)
                .tabItem {
                    Label("List", systemImage: "list.bullet.rectangle")
                }

            AddPlayerOwnerView(modelContext: modelContext)
                .environmentObject(viewModel)
                .tabItem {
                    Label("Add", systemImage: "plus.circle")
                }
            AuctionView(auctionVM: auctionVM)
                .environmentObject(viewModel)
                .tabItem {
                    Label("Auction", systemImage: "hammer")
                }


            AuctionResultView()
                .environmentObject(viewModel)
                .tabItem {
                    Label("Results", systemImage: "checkmark.seal")
                }
        }
    }
}

#Preview {
    MainTabView()
}
