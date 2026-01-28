//
//  AuctionResultView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct AuctionResultView: View {
    @EnvironmentObject var viewModel: PlayerManagerViewModel


    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(viewModel.ownersOnly()) { owner in
                        if !viewModel.team(for: owner).isEmpty {
                            Section {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(spacing: 12) {
                                        if let image = owner.image {
                                            Image(uiImage: image)
                                                .resizable()
                                                .frame(width: 40, height: 40)
                                                .clipShape(Circle())
                                        } else {
                                            Circle()
                                                .fill(Color.gray.opacity(0.4))
                                                .frame(width: 40, height: 40)
                                                .overlay(
                                                    Image(systemName: "person.fill")
                                                        .foregroundColor(.white)
                                                )
                                        }

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(owner.name)
                                                .font(.headline)
                                            if let teamName = owner.teamName {
                                                Text(teamName)
                                                    .font(.subheadline)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    .padding(.bottom, 8)

                                    VStack(spacing: 10) {
                                        ForEach(viewModel.team(for: owner)) { player in
                                            HStack {
                                                if let image = player.image {
                                                    Image(uiImage: image)
                                                        .resizable()
                                                        .frame(width: 36, height: 36)
                                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                                } else {
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(Color.gray.opacity(0.3))
                                                        .frame(width: 36, height: 36)
                                                        .overlay(
                                                            Image(systemName: "person")
                                                                .foregroundColor(.white)
                                                        )
                                                }

                                                Text(player.name)
                                                    .font(.body)
                                                    .lineLimit(1)

                                                Spacer()

                                                if let soldPrice = player.soldPrice {
                                                    Text("₹\(soldPrice)")
                                                        .font(.subheadline)
                                                        .foregroundColor(.blue)
                                                }
                                            }
                                            .padding(.horizontal)
                                            .padding(.vertical, 6)
                                            .background(Color(.systemGray6))
                                            .cornerRadius(10)
                                        }
                                    }
                                }
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(16)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Auction Results")
        }
    }
}
