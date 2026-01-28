//
//  MainTabView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @EnvironmentObject private var viewModel: PlayerManagerViewModel
    @EnvironmentObject private var auctionVM: AuctionViewModel
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            PlayerOwnerListView(auctionVM: auctionVM)
                .tabItem { Label("List", systemImage: "list.bullet.rectangle") }

            AddPlayerOwnerView()
                .tabItem { Label("Add", systemImage: "plus.circle") }

            AuctionView(auctionVM: auctionVM)
                .tabItem { Label("Auction", systemImage: "hammer") }

            AuctionResultView()
                .tabItem { Label("Results", systemImage: "checkmark.seal") }
        }
    }
}

#Preview {
    MainTabView()
}
