//
//  PlayerCard.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/07/25.
//

import SwiftUI

struct PlayerCard: View {
    var player: Player

    var body: some View {
        VStack(spacing: 8) {
            Text("🏏 \(player.name)")
                .font(.title)

            Image(uiImage: player.image ?? UIImage(systemName: "person.crop.circle")!)
                .resizable()
                .frame(width: 150, height: 150)
                .clipShape(Circle())

            Text("Base Price: ₹\(player.basePrice)")
                .font(.subheadline)
        }
        .padding()
    }
}


#Preview {
    PlayerCard(player: Player(name: "Safwan", basePrice: 50))
}
