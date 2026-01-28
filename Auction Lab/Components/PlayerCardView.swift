//
//  PlayerCardView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct PlayerCardView: View {
    let player: Player

    var body: some View {
        VStack {
            if let image = player.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 80, height: 80)
                    .overlay(Text("📷"))
            }

            Text(player.name)
                .font(.headline)

            Text("Base ₹\(player.basePrice)")
                .font(.subheadline)
                .foregroundColor(.secondary)

            if player.isOwner {
                Text("Owner")
                    .font(.caption)
                    .padding(4)
                    .background(Color.orange.opacity(0.3))
                    .cornerRadius(6)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 4)
    }
}


#Preview {
    PlayerCardView(player: Player(name: "Safwan", basePrice: 50))
}
