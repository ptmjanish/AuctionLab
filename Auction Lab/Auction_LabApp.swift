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
    @StateObject private var viewModel = PlayerManagerViewModel()
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(viewModel)
                .modelContainer(for: Player.self)
        }
    }
}
