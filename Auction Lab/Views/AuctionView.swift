//
//  AuctionView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct AuctionView: View {
    @ObservedObject private var keyboard = KeyboardResponder()
    @ObservedObject var auctionVM: AuctionViewModel
    @EnvironmentObject var viewModel: PlayerManagerViewModel

    // Keep this since you said "no UI changes", but we'll sync it with the VM.
    @State private var selectedOwner: Player?

    @State private var isShuffling = false
    @State private var shuffleProgress = 0.0
    @State private var customBid: String = ""

    var body: some View {

        VStack(spacing: 20) {

            // Owner Cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.owners) { owner in
                        VStack(alignment: .leading, spacing: 8) {

                            Text(owner.teamName ?? "")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                            Text("Balance: ₹\(owner.remainingBudget)")
                                .font(.subheadline)
                            Text("Players Left: \(owner.remainingPlayers ?? 0)")
                                .font(.subheadline)
                            Text("Max Bid: ₹\(owner.maxAffordableBid ?? 0)")
                                .font(.subheadline)
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                        .shadow(radius: 2)
                    }
                }.padding(.horizontal)
            }

            Divider()

            // Shuffle Player Section
            if auctionVM.selectedPlayer == nil {
                if isShuffling {

                } else {

                    // IMPORTANT: Use the chosen item from ShuffleButton.
                    ShuffleButton(items: auctionVM.playersToShuffle(), onSelectionComplete: { chosen in
                        auctionVM.startBidding(for: chosen)
                        isShuffling = false
                        shuffleProgress = 0.0
                    })
                    .padding(.horizontal)

                }
            }

            // Player Display
            if let player = auctionVM.selectedPlayer {
                ZStack {
                    VStack {
                        VStack(spacing: 5) {
                            HStack(alignment: .top, spacing: 16) {
                                VStack(spacing: 4) {
                                    Image(uiImage: player.image ?? UIImage(systemName: "person.circle.fill")!)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 100, height: 140)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .strokeBorder(
                                                    LinearGradient(colors: [.green, .blue],
                                                                   startPoint: .topLeading,
                                                                   endPoint: .bottomTrailing),
                                                    lineWidth: 4
                                                )
                                        )

                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 10)

                                VStack(alignment: .leading, spacing: 10) {
                                    Text("₹\(auctionVM.currentBid)")
                                        .layoutPriority(1)
                                        .font(.system(size: 48, weight: .bold, design: .rounded))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.yellow, .orange],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .shadow(color: .orange.opacity(0.5), radius: 5, x: 2, y: 2)
                                }
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            Text(player.name)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            // Radio Button-style team selection
                            let columns = [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ]

                            HStack {
                                LazyVGrid(columns: columns, spacing: 12) {
                                    ForEach(viewModel.owners, id: \.self) { team in
                                        Button(action: {
                                            // Keep local + VM in sync
                                            selectedOwner = team
                                            auctionVM.selectOwner(team)
                                        }) {
                                            Text(team.teamName ?? "")
                                                .font(.caption)
                                                .bold()
                                                .padding(8)
                                                .frame(maxWidth: .infinity)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .fill(team == selectedOwner ?
                                                              LinearGradient(colors: [.green.opacity(0.9), .green.opacity(0.7)], startPoint: .top, endPoint: .bottom) :
                                                                LinearGradient(colors: [.indigo.opacity(0.8), .blue.opacity(0.6)], startPoint: .top, endPoint: .bottom))
                                                )
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .stroke(team == selectedOwner ? Color.white : Color.clear, lineWidth: 2)
                                                )
                                                .foregroundColor(.white)
                                        }
                                    }
                                }

                            }.padding(.horizontal, 20)
                                .padding(.bottom, 20)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color(UIColor.clear))
                                .shadow(color: .green.opacity(0.2), radius: 5, x: 0, y: 3)
                                .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.green, lineWidth: 2))
                        )
                        .padding(.horizontal)


                        HStack(spacing: 10) {
                            ForEach([10, 50, 100, 200], id: \.self) { amount in
                                Button("+₹\(amount)") {
                                    // Use the VM’s selectedOwner as the source of truth,
                                    // fall back to local state if needed.
                                    if let owner = auctionVM.selectedOwner ?? selectedOwner {
                                        auctionVM.raiseBid(amount: amount, by: owner, isCustom: false)
                                    }
                                }
                                .padding(8)
                                .background(Color.blue.opacity(0.8))
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }
                        }

                        HStack {
                            TextField("Custom Bid", text: $customBid)
                                .keyboardType(.numberPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 100)

                            Button("Bid") {
                                if let amount = Int(customBid),
                                   let owner = auctionVM.selectedOwner ?? selectedOwner {
                                    auctionVM.raiseBid(amount: amount, by: owner, isCustom: true)
                                    customBid = ""
                                }
                            }
                            .padding(8)
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }

                        HStack {
                            Button("✅ Sell") {
                                auctionVM.finalizeSale()
                                // Optional: clear local selection after sale
                                selectedOwner = nil
                                customBid = ""
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)

                            Button("❌ Mark Unsold") {
                                // Correct action: mark unsold, NOT finalize sale.
                                auctionVM.markPlayerAsUnsold()
                                selectedOwner = nil
                                customBid = ""
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                }
            }

            Spacer()
        }
        .navigationTitle("Live Auction")
        .padding(.bottom, keyboard.currentHeight)
        .animation(.easeOut(duration: 0.25), value: keyboard.currentHeight)
        .hideKeyboardOnTap()
        .onAppear {
            // Start a round if none is active (since VM no longer shuffles in init)
            if auctionVM.selectedPlayer == nil {
                auctionVM.shufflePlayer()
            }
        }
        .onChange(of: auctionVM.selectedOwner?.id) { _, _ in
            // keep local state synced if VM selection changes elsewhere
            selectedOwner = auctionVM.selectedOwner
        }
    }

    // unchanged
    private var honeycombBackground: some View {
        GeometryReader { geometry in
            let size = geometry.size
            Canvas { context, _ in
                let hexRadius: CGFloat = 12
                let spacing: CGFloat = hexRadius * 1.5
                let rows = Int(size.height / spacing) + 2
                let cols = Int(size.width / spacing) + 2

                for row in 0..<rows {
                    for col in 0..<cols {
                        let xOffset = CGFloat(col) * spacing + (row % 2 == 0 ? 0 : hexRadius * 0.75)
                        let yOffset = CGFloat(row) * spacing * 0.866

                        let hexPath = Path { path in
                            for i in 0..<6 {
                                let angle = CGFloat(i) * .pi / 3
                                let x = xOffset + hexRadius * cos(angle)
                                let y = yOffset + hexRadius * sin(angle)
                                if i == 0 {
                                    path.move(to: CGPoint(x: x, y: y))
                                } else {
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                            path.closeSubpath()
                        }

                        context.stroke(hexPath, with: .color(.green.opacity(0.2)), lineWidth: 0.5)
                    }
                }
            }
            .background(
                LinearGradient(colors: [.black, .green.opacity(0.2)], startPoint: .top, endPoint: .bottom)
            )
        }
    }
}




//#Preview {
//    AuctionView(playerManager: PlayerManagerViewModel())
//}
