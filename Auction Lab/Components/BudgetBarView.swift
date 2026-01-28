//
//  BudgetBarView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

struct BudgetBarView: View {
    var total: Int
    var remaining: Int

    var body: some View {
        VStack(alignment: .leading) {
            Text("Budget: ₹\(remaining)/₹\(total)")
                .font(.caption)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .frame(height: 10)
                        .foregroundColor(.gray.opacity(0.3))
                    Capsule()
                        .frame(width: geo.size.width * CGFloat(remaining) / CGFloat(total), height: 10)
                        .foregroundColor(.green)
                }
            }
            .frame(height: 10)
        }
        .padding(.vertical, 4)
    }
}


#Preview {
    BudgetBarView(total: 2000, remaining: 1800)
}
