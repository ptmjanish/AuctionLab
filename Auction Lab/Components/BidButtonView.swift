//
//  BidButtonView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct BidButtonView: View {
    var owner: Player
    var amount: Int
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                Text(owner.teamName ?? "")
                Text("Bid ₹\(amount)")
            }
            .padding()
            .background(Color.blue.opacity(0.3))
            .cornerRadius(8)
        }
    }
}



//#Preview {
//    BidButtonView(title: "", action: () -> Void)
//}
