//
//  BidConsoleView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//

//
//  BidConsoleView.swift
//  Auction Lab
//
//  Floodlit Turf recolor. Identical init, actions, shortcuts and enabled
//  logic to the previous version — only the palette and surfaces changed:
//   • Draw Next = lime primary
//   • Sell = lime, Unsold = danger outline, Skip = pitch/amber outline
//   • Utilities (undo) = muted turf
//   • Increment pill = turf surface with lime value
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

            // LEFT: round control
            HStack(spacing: 10) {
                primaryCTA
                secondaryAction(title: "Skip", systemImage: "forward.end", shortcut: "S",
                                enabled: canResolveRound, style: .warning, action: onSkip)
            }

            divider

            incrementPill

            Spacer()

            // utilities
            HStack(spacing: 10) {
                utilityAction(title: "Undo Bid", systemImage: "arrow.uturn.backward",
                              shortcut: "⇧⌘Z", enabled: true, action: onUndoBid)
                utilityAction(title: "Undo Action", systemImage: "gobackward",
                              shortcut: "⌘Z", enabled: true, action: onUndoAction)
            }

            divider

            // resolve
            HStack(spacing: 10) {
                secondaryAction(title: "Unsold", systemImage: "xmark.circle", shortcut: "U",
                                enabled: canResolveRound, style: .danger, action: onUnsold)
                secondaryAction(title: "Sell", systemImage: "checkmark.seal.fill", shortcut: "↩︎",
                                enabled: canResolveRound, style: .success, isProminent: true, action: onSell)
            }
        }
        .padding(12)
        .background(consoleBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.line2, lineWidth: 0.5))
        .shadow(color: .black.opacity(0.3), radius: 16, y: 10)
    }

    private var divider: some View {
        Rectangle().fill(Theme.line).frame(width: 0.5, height: 26)
    }

    // MARK: - Primary CTA (Draw Next)

    private var primaryCTA: some View {
        Button(action: onDrawNext) {
            HStack(spacing: 10) {
                Image(systemName: "shuffle").font(.system(size: 14, weight: .bold))
                VStack(alignment: .leading, spacing: 2) {
                    Text("DRAW NEXT").font(Theme.display(13, .bold)).tracking(1.1)
                    Text("Space").font(Theme.mono(10, .bold)).foregroundStyle(Theme.turf800.opacity(0.7))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12).padding(.vertical, 10).frame(width: 190)
            .foregroundStyle(canDrawNext ? Theme.turf800 : Theme.text3)
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(canDrawNext ? Theme.lime : Color.white.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .stroke(canDrawNext ? .clear : Theme.line, lineWidth: 0.5))
        )
        .shadow(color: canDrawNext ? Theme.lime.opacity(0.25) : .clear, radius: 12, y: 6)
        .disabled(!canDrawNext)
        .animation(.easeOut(duration: 0.18), value: canDrawNext)
    }

    // MARK: - Increment pill

    private var incrementPill: some View {
        HStack(spacing: 10) {
            Image(systemName: "arrow.up.right.circle").foregroundStyle(Theme.text2)
            VStack(alignment: .leading, spacing: 2) {
                Text("INCREMENT").font(Theme.display(10, .bold)).tracking(1.2).foregroundStyle(Theme.text3)
                Text(Money.string(bidIncrement)).font(Theme.mono(14, .bold)).foregroundStyle(Theme.lime)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 0.5)))
    }

    // MARK: - Styles

    private enum ActionStyle { case warning, danger, success }

    private var consoleBackground: some View {
        Theme.turf900.opacity(0.85)
    }

    private func utilityAction(title: String, systemImage: String, shortcut: String,
                               enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage).font(.system(size: 13, weight: .bold))
                Text(title).font(Theme.display(12, .bold))
                shortcutPill(shortcut)
            }
            .padding(.horizontal, 12).padding(.vertical, 10)
            .foregroundStyle(enabled ? Theme.text : Theme.text3)
        }
        .buttonStyle(.plain)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.06))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 0.5)))
        .disabled(!enabled)
    }

    private func secondaryAction(title: String, systemImage: String, shortcut: String,
                                 enabled: Bool, style: ActionStyle, isProminent: Bool = false,
                                 action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage).font(.system(size: 13, weight: .bold))
                Text(title.uppercased()).font(Theme.display(12, .bold)).tracking(0.8)
                shortcutPill(shortcut, onColor: isProminent && enabled)
            }
            .padding(.horizontal, 12).padding(.vertical, 10)
            .foregroundStyle(foreground(style: style, enabled: enabled, prominent: isProminent))
        }
        .buttonStyle(.plain)
        .background(background(style: style, enabled: enabled, prominent: isProminent))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .stroke(stroke(style: style, enabled: enabled, prominent: isProminent), lineWidth: 1))
        .shadow(color: shadow(style: style, enabled: enabled, prominent: isProminent), radius: 12, y: 6)
        .disabled(!enabled)
        .animation(.easeOut(duration: 0.18), value: enabled)
    }

    private func shortcutPill(_ s: String, onColor: Bool = false) -> some View {
        Text(s)
            .font(Theme.mono(10, .bold))
            .foregroundStyle(onColor ? Theme.turf800.opacity(0.7) : Theme.text3)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Capsule().fill(onColor ? Color.black.opacity(0.12) : Color.black.opacity(0.28)))
    }

    // color helpers
    private func tint(_ style: ActionStyle) -> Color {
        switch style {
        case .warning: return Theme.pitch
        case .danger:  return Theme.danger
        case .success: return Theme.lime
        }
    }

    @ViewBuilder
    private func background(style: ActionStyle, enabled: Bool, prominent: Bool) -> some View {
        if prominent {
            (enabled ? tint(style) : Color.white.opacity(0.06))
        } else {
            tint(style).opacity(enabled ? 0.12 : 0.05)
        }
    }

    private func foreground(style: ActionStyle, enabled: Bool, prominent: Bool) -> Color {
        if prominent && enabled { return Theme.turf800 }            // dark text on solid lime
        return enabled ? tint(style).opacity(0.95) : Theme.text3
    }

    private func stroke(style: ActionStyle, enabled: Bool, prominent: Bool) -> Color {
        if prominent { return enabled ? .clear : Theme.line }
        return enabled ? tint(style).opacity(0.4) : Theme.line
    }

    private func shadow(style: ActionStyle, enabled: Bool, prominent: Bool) -> Color {
        guard enabled, prominent else { return .clear }
        return tint(style).opacity(0.25)
    }
}
