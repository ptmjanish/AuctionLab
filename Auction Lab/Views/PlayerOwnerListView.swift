//
//  PlayerOwnerListView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct PlayerOwnerListView: View {
    @EnvironmentObject var viewModel: PlayerManagerViewModel
    @ObservedObject var auctionVM: AuctionViewModel // Injected from parent view

    var body: some View {
        List {
            // 1. Owners
            if !viewModel.owners.isEmpty {
                Section(header: Text("Team Owners")) {
                    ForEach(viewModel.owners) { owner in
                        PlayerRow(player: owner)
                    }
                }
            }

            // 2. Players yet to bid
            let yetToBid = viewModel.onlyPlayers.filter { player in
                player.soldTo == nil && !auctionVM.unsoldPlayers.contains(where: { $0.id == player.id })
            }

            if !yetToBid.isEmpty {
                Section(header: Text("Players Yet to Bid")) {
                    ForEach(yetToBid) { player in
                        PlayerRow(player: player)
                    }
                }
            }

            // 3. Unsold players
            if !auctionVM.unsoldPlayers.isEmpty {
                Section(header: Text("Players Unsold in Bid")) {
                    ForEach(auctionVM.unsoldPlayers) { player in
                        PlayerRow(player: player)
                    }
                }
            }

            // 4. Sold players
            let sold = viewModel.onlyPlayers.filter { $0.soldTo != nil }
            if !sold.isEmpty {
                Section(header: Text("Players Sold")) {
                    ForEach(sold) { player in
                        PlayerRow(player: player)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Participants")
    }
}


struct PlayerRow: View {
    let player: Player

    var body: some View {
        HStack {
            if let image = player.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
            }
            VStack(alignment: .leading) {
                Text(player.name)
                    .font(.body)
                if let team = player.teamName, player.isOwner {
                    Text(team)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}


//#Preview {
//    PlayerOwnerListView()
//}
