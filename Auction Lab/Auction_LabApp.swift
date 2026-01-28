//
//  Auction_LabApp.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI
import SwiftData

@main
struct Auction_LabApp: App {
    @StateObject private var playerManager: PlayerManagerViewModel
    @StateObject private var auctionVM: AuctionViewModel

    init() {
        let pm = PlayerManagerViewModel()
        _playerManager = StateObject(wrappedValue: pm)
        _auctionVM = StateObject(wrappedValue: AuctionViewModel(playerManager: pm))
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(playerManager)
                .environmentObject(auctionVM)
                .modelContainer(for: Player.self)
        }
    }
}
