//
//  AuctionBannerView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct AuctionBannerView: View {
    let message: String
    let kind: AuctionDashboardViewModel.BannerKind
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(fg)

            Text(message)
                .foregroundStyle(fg)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .lineLimit(2)

            Spacer()

            Button {
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(fg.opacity(0.8))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(fg.opacity(0.18), lineWidth: 1)
        )
        .shadow(radius: 12)
    }

    private var icon: String {
        switch kind {
        case .error: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        case .success: return "checkmark.seal.fill"
        }
    }

    private var fg: Color {
        switch kind {
        case .error: return Color.red.opacity(0.95)
        case .info: return Color.cyan.opacity(0.95)
        case .success: return Color.green.opacity(0.95)
        }
    }

    private var bg: some View {
        Color.black.opacity(0.65)
            .overlay(
                LinearGradient(
                    colors: [fg.opacity(0.16), Color.white.opacity(0.02)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
}