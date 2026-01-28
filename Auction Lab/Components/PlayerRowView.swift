//
//  PlayerRowView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct PlayerRowView: View {
    let player: Player

    var body: some View {
        HStack {
            if let image = player.image {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
            }
            VStack(alignment: .leading) {
                Text(player.name)
                    .font(.body)
                Text("₹\(player.basePrice)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            if let soldPrice = player.soldPrice {
                Text("Sold: ₹\(soldPrice)")
                    .bold()
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 4)
    }
}


#Preview {
    PlayerRowView(player: Player(name: "Safwan", basePrice: 50))
}
