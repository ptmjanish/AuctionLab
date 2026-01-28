//
//  OwnerCard.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/07/25.
//

import SwiftUI

struct OwnerCard: View {
    let owner: Player

    // State from Auction
    let isSelected: Bool      // selectedOwner == owner
    let isLeading: Bool       // leadingOwner == owner
    let canBid: Bool          // derived from rules

    let onSelect: () -> Void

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
        .background(backgroundColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: isLeading ? 3 : (isSelected ? 2 : 0))
        )
        .opacity(canBid ? 1.0 : 0.4)
        .onTapGesture {
            guard canBid else { return }
            onSelect()
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .animation(.easeInOut(duration: 0.2), value: isLeading)
    }

    // MARK: - Visual state mapping

    private var backgroundColor: Color {
        if isLeading {
            return Color.green.opacity(0.3)   // winning
        }
        if isSelected {
            return Color.blue.opacity(0.25)   // active bidder
        }
        return Color.orange.opacity(0.2)      // idle
    }

    private var borderColor: Color {
        if isLeading {
            return .green
        }
        if isSelected {
            return .blue
        }
        return .clear
    }
}

//#Preview {
//    OwnerCard(owner: Player(name: "Safwan", basePrice: 50))
//}



