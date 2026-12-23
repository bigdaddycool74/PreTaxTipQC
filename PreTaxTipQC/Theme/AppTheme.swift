import SwiftUI

/// AMOLED-first palette matching the PreTaxTipQC icon (emerald -> amber arc on true black).
enum AppTheme {
    static let emerald = Color(red: 0.063, green: 0.722, blue: 0.525) // #10B886
    static let emeraldBright = Color(red: 0.145, green: 0.827, blue: 0.592)
    static let amber = Color(red: 0.961, green: 0.620, blue: 0.043) // #F59E0B

    static func background(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.0, green: 0.0, blue: 0.0) // True AMOLED #000000
            : Color(red: 0.961, green: 0.969, blue: 0.976) // Crisp light gray
    }

    static func surface(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.075, green: 0.082, blue: 0.090) // Elevated obsidian card
            : Color.white
    }

    static func surfaceElevated(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.125, green: 0.137, blue: 0.153)
            : Color(red: 0.937, green: 0.949, blue: 0.961)
    }

    static func border(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color.white.opacity(0.09)
            : Color.black.opacity(0.08)
    }

    static func primaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? .white : Color(red: 0.067, green: 0.094, blue: 0.153)
    }

    static func secondaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color.white.opacity(0.62)
            : Color(red: 0.353, green: 0.396, blue: 0.459)
    }

    static func accentGradient() -> LinearGradient {
        LinearGradient(
            colors: [emerald, amber],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
