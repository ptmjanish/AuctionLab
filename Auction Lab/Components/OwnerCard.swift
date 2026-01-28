//
//  OwnerCard.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/07/25.
//

import SwiftUI

struct OwnerCard: View {
    var owner: Player

    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            Image(uiImage: owner.image ?? UIImage(systemName: "person.crop.circle")!)
                .resizable()
                .frame(width: 60, height: 60)
                .clipShape(Circle())
            Text(owner.teamName ?? "")
                .font(.headline)
            Text("₹\(owner.remainingBudget)")
                .font(.subheadline)
            Text("Players Left: \(owner.remainingPlayers)")
                .font(.caption)
            Text("Max Bid: ₹\(owner.maxAffordableBid)")
                .font(.caption2)
        }
        .padding()
        .background(Color.orange.opacity(0.2))
        .cornerRadius(12)
    }
}

#Preview {
    OwnerCard(owner: Player(name: "Safwan", basePrice: 50))
}



