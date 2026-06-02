//
//  Theme.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 02/06/26.
//


//
//  Theme.swift
//  Auction Lab
//
//  Single source of truth for the "Floodlit Turf" look: a dark, living-green
//  night-match palette with an electric-lime accent and floodlight-white text.
//
//  These are hardcoded scene colors (they should NOT invert in light mode),
//  so they're plain Color values rather than semantic system colors. The app
//  runs dark, so design against the dark surfaces below.
//
//  Nothing else in the project needs to change for this file to compile.
//

import SwiftUI

enum Theme {

    // MARK: - Turf base (dark, living green — not navy)
    static let turf900 = Color(hex: 0x06140C)   // deepest / window bg
    static let turf800 = Color(hex: 0x0A1F12)   // content bg
    static let turf700 = Color(hex: 0x0F2A19)   // card surface
    static let turf600 = Color(hex: 0x13371F)   // raised / hover
    static let line    = Color(hex: 0x1E4A2C)   // hairline separators
    static let line2   = Color(hex: 0x2A5E39)   // stronger separators

    // MARK: - Accents
    static let lime       = Color(hex: 0xB6F03C) // primary: money, leading, primary action
    static let limeBright = Color(hex: 0xD4FF5A) // the big current-bid number
    static let limeDim    = Color(hex: 0x7FA62A) // lime borders / muted lime
    static let pitch      = Color(hex: 0xC8A24B) // clay / role accent
    static let flood      = Color(hex: 0xF4FBE8) // floodlight white — names & headings

    // MARK: - Text
    static let text  = Color(hex: 0xEAF6E2)      // primary
    static let text2 = Color(hex: 0x9DBBA4)      // secondary
    static let text3 = Color(hex: 0x5E7A66)      // tertiary / hints

    // MARK: - Semantic
    static let danger  = Color(hex: 0xE24B4A)
    static let success = lime

    // MARK: - Team jersey palette (assigned by team index at creation)
    static let teamColors: [Color] = [
        Color(hex: 0xE24B4A), // red
        Color(hex: 0x3FA9F5), // blue
        Color(hex: 0xFF8A3D), // orange
        Color(hex: 0x9B6BE8), // purple
        Color(hex: 0x1FB36B), // green
        Color(hex: 0xF2C14E), // amber
        Color(hex: 0x18B5B0), // teal
        Color(hex: 0xE85FA0), // pink
    ]

    /// Stable jersey color for a team by its position among the teams.
    static func teamColor(forIndex i: Int) -> Color {
        guard !teamColors.isEmpty else { return lime }
        let idx = ((i % teamColors.count) + teamColors.count) % teamColors.count
        return teamColors[idx]
    }

    /// Hex string ("#RRGGBB") for the indexed jersey color — used to default
    /// the stored `colorHex` when a team is created.
    static func teamColorHex(forIndex i: Int) -> String {
        let palette: [UInt] = [0xE24B4A, 0x3FA9F5, 0xFF8A3D, 0x9B6BE8, 0x1FB36B, 0xF2C14E, 0x18B5B0, 0xE85FA0]
        guard !palette.isEmpty else { return "#B6F03C" }
        let idx = ((i % palette.count) + palette.count) % palette.count
        return String(format: "#%06X", palette[idx])
    }

    // MARK: - Fonts
    // Custom faces are optional. If "Barlow Condensed" is bundled (added to the
    // target + Info.plist ATSApplicationFontsPath), the display style uses it;
    // otherwise it falls back to the rounded system font. Money always uses the
    // monospaced system font for aligned digits.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        if NSFont(name: "BarlowCondensed-SemiBold", size: size) != nil {
            return .custom("BarlowCondensed-SemiBold", size: size)
        }
        return .system(size: size, weight: weight, design: .rounded)
    }
    static func mono(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
    static func body(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }
}

// MARK: - Hex Color init

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8)  & 0xFF) / 255,
            blue:  Double( hex        & 0xFF) / 255,
            opacity: alpha
        )
    }

    /// Parse "#RRGGBB" (or "RRGGBB"). Returns nil on malformed input.
    init?(hexString: String) {
        var s = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let v = UInt(s, radix: 16) else { return nil }
        self.init(hex: v)
    }
}

// MARK: - Currency formatting (₹ with Indian grouping)

enum Money {
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_IN")
        f.maximumFractionDigits = 0
        return f
    }()

    static func string(_ value: Int) -> String {
        "₹" + (formatter.string(from: NSNumber(value: value)) ?? "\(value)")
    }
}

// MARK: - Reusable text styles

extension View {
    /// Mono + lime money styling.
    func moneyStyle(_ size: CGFloat = 14) -> some View {
        self.font(Theme.mono(size, .bold)).foregroundStyle(Theme.lime)
    }

    /// Small-caps lime section label (the "PLAYERS", "TEAMS & SPEND" headers).
    func sectionLabel() -> some View {
        self.font(Theme.display(11, .semibold))
            .textCase(.uppercase)
            .tracking(2)
            .foregroundStyle(Theme.lime)
    }
}