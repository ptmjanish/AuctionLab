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


//struct PlayerAuctionCard: View {
//    let player: Player
//    @Binding var selectedTeamID: UUID?
//    let teams: [Owner]
//    let currentBid: Int
//
//    var body: some View {
//        HStack(alignment: .center, spacing: 12) {
//            // 🏏 Player Image (compact)
//            ZStack {
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(Color.white)
//                    .shadow(color: .gray.opacity(0.25), radius: 3, x: 0, y: 2)
//
//                VStack(spacing: 4) {
//                    Image(uiImage: player.image ?? UIImage(named: "cricket_placeholder")!)
//                        .resizable()
//                        .aspectRatio(contentMode: .fill)
//                        .frame(width: 60, height: 75)
//                        .clipped()
//                        .cornerRadius(6)
//                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.green, lineWidth: 1.5))
//
//                    Text(player.name)
//                        .font(.caption2)
//                        .lineLimit(1)
//                        .foregroundColor(.primary)
//
//                    Image(systemName: "sportscourt.fill")
//                        .font(.system(size: 12))
//                        .foregroundColor(.orange)
//                }
//                .padding(6)
//            }
//            .frame(width: 80)
//
//            // 📊 Stats + Team Selection (Compact)
//            VStack(alignment: .leading, spacing: 6) {
//                Text("Bid: ₹\(currentBid)")
//                    .font(.footnote)
//                    .foregroundColor(.secondary)
//
//                Text("Team:")
//                    .font(.footnote)
//                    .bold()
//
//                // Radio Buttons – compact
//                ScrollView(.horizontal, showsIndicators: false) {
//                    HStack(spacing: 8) {
//                        ForEach(teams) { team in
//                            HStack(spacing: 4) {
//                                Circle()
//                                    .stroke(Color.primary, lineWidth: 1)
//                                    .background(Circle().fill(team.id == selectedTeamID ? Color.blue : Color.clear))
//                                    .frame(width: 14, height: 14)
//                                    .onTapGesture {
//                                        selectedTeamID = team.id
//                                    }
//
//                                Text(team.teamName)
//                                    .font(.caption2)
//                                    .lineLimit(1)
//                            }
//                            .padding(.horizontal, 6)
//                            .padding(.vertical, 3)
//                            .background(Color.gray.opacity(0.1))
//                            .cornerRadius(6)
//                        }
//                    }
//                }
//            }
//            .frame(maxWidth: .infinity, alignment: .leading)
//        }
//        .padding(8)
//        .background(
//            RoundedRectangle(cornerRadius: 12)
//                .fill(Color(UIColor.secondarySystemBackground))
//                .shadow(color: .gray.opacity(0.1), radius: 2, x: 0, y: 2)
//        )
//        .padding(.horizontal)
//    }
//}
