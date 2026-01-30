//
//  BidConsoleView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//

import SwiftUI

struct BidConsoleView: View {
    let bidIncrement: Int

    let canDrawNext: Bool
    let canResolveRound: Bool

    let onDrawNext: () -> Void
    let onSkip: () -> Void
    let onUndoBid: () -> Void
    let onUndoAction: () -> Void
    let onUnsold: () -> Void
    let onSell: () -> Void

    var body: some View {
        HStack(spacing: 12) {

            // LEFT: Round control (primary)
            HStack(spacing: 10) {
                primaryCTA

                secondaryAction(
                    title: "Skip",
                    systemImage: "forward.end",
                    shortcut: "S",
                    enabled: canResolveRound,
                    style: .warning,
                    action: onSkip
                )
            }

            Divider()
                .frame(height: 26)
                .opacity(0.25)

            // MIDDLE: Auction rules hint (not a dead button)
            incrementPill

            Spacer()

            // RIGHT: Utilities + Resolve cluster
            HStack(spacing: 10) {
                utilityAction(
                    title: "Undo Bid",
                    systemImage: "arrow.uturn.backward",
                    shortcut: "⇧⌘Z",
                    enabled: true,
                    action: onUndoBid
                )

                utilityAction(
                    title: "Undo Action",
                    systemImage: "gobackward",
                    shortcut: "⌘Z",
                    enabled: true,
                    action: onUndoAction
                )
            }

            Divider()
                .frame(height: 26)
                .opacity(0.25)

            HStack(spacing: 10) {
                secondaryAction(
                    title: "Unsold",
                    systemImage: "xmark.circle",
                    shortcut: "U",
                    enabled: canResolveRound,
                    style: .danger,
                    action: onUnsold
                )

                secondaryAction(
                    title: "Sell",
                    systemImage: "checkmark.seal.fill",
                    shortcut: "↩︎",
                    enabled: canResolveRound,
                    style: .success,
                    isProminent: true,
                    action: onSell
                )
            }
        }
        .padding(12)
        .background(consoleBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.30), radius: 16, x: 0, y: 10)
    }

    // MARK: - Primary CTA

    private var primaryCTA: some View {
        Button {
            onDrawNext()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "shuffle")
                    .font(.system(size: 14, weight: .bold))
                VStack(alignment: .leading, spacing: 2) {
                    Text("DRAW NEXT")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(1.1)
                    Text("Space")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(width: 190)
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: canDrawNext
                        ? [Color.white.opacity(0.16), Color.white.opacity(0.07)]
                        : [Color.white.opacity(0.08), Color.white.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(canDrawNext ? Color.white.opacity(0.18) : Color.white.opacity(0.10), lineWidth: 1)
        )
        .foregroundStyle(.white.opacity(canDrawNext ? 0.95 : 0.45))
        .shadow(color: canDrawNext ? Color.white.opacity(0.08) : .clear, radius: 12, x: 0, y: 8)
        .disabled(!canDrawNext)
        .animation(.easeOut(duration: 0.18), value: canDrawNext)
    }

    // MARK: - Increment pill

    private var incrementPill: some View {
        HStack(spacing: 10) {
            Image(systemName: "arrow.up.right.circle")
                .foregroundStyle(.white.opacity(0.70))

            VStack(alignment: .leading, spacing: 2) {
                Text("INCREMENT")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.60))
                Text("₹\(bidIncrement)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.90))
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    // MARK: - Button styles

    private enum ActionStyle {
        case warning, danger, success
    }

    private var consoleBackground: some View {
        ZStack {
            Color.white.opacity(0.05)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.10),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .blendMode(.overlay)
        }
        .background(.ultraThinMaterial)
    }

    private func utilityAction(
        title: String,
        systemImage: String,
        shortcut: String,
        enabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                shortcutPill(shortcut)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .foregroundStyle(.white.opacity(enabled ? 0.90 : 0.40))
        .disabled(!enabled)
    }

    private func secondaryAction(
        title: String,
        systemImage: String,
        shortcut: String,
        enabled: Bool,
        style: ActionStyle,
        isProminent: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .bold))
                Text(title.uppercased())
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                shortcutPill(shortcut)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .background(backgroundFor(style: style, enabled: enabled, prominent: isProminent))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(strokeFor(style: style, enabled: enabled, prominent: isProminent), lineWidth: 1)
        )
        .foregroundStyle(.white.opacity(enabled ? 0.95 : 0.40))
        .shadow(color: shadowFor(style: style, enabled: enabled, prominent: isProminent),
                radius: 14, x: 0, y: 10)
        .disabled(!enabled)
        .animation(.easeOut(duration: 0.18), value: enabled)
    }

    private func shortcutPill(_ s: String) -> some View {
        Text(s)
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundStyle(.white.opacity(0.75))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.black.opacity(0.28))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1))
    }

    private func backgroundFor(style: ActionStyle, enabled: Bool, prominent: Bool) -> some View {
        let base: Color = {
            switch style {
            case .warning: return .orange
            case .danger: return .red
            case .success: return .green
            }
        }()

        if prominent {
            return AnyView(
                LinearGradient(
                    colors: enabled
                    ? [base.opacity(0.95), base.opacity(0.65)]
                    : [Color.white.opacity(0.08), Color.white.opacity(0.04)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            return AnyView(
                base.opacity(enabled ? 0.12 : 0.05)
            )
        }
    }

    private func strokeFor(style: ActionStyle, enabled: Bool, prominent: Bool) -> Color {
        let base: Color = {
            switch style {
            case .warning: return .orange
            case .danger: return .red
            case .success: return .green
            }
        }()
        if prominent {
            return enabled ? base.opacity(0.45) : Color.white.opacity(0.10)
        } else {
            return enabled ? base.opacity(0.30) : Color.white.opacity(0.10)
        }
    }

    private func shadowFor(style: ActionStyle, enabled: Bool, prominent: Bool) -> Color {
        guard enabled, prominent else { return .clear }
        switch style {
        case .warning: return Color.orange.opacity(0.25)
        case .danger: return Color.red.opacity(0.22)
        case .success: return Color.green.opacity(0.25)
        }
    }
}
