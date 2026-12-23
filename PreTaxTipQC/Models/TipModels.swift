import Foundation
import SwiftUI

/// Centralized keys for `@AppStorage` persistence.
enum StorageKeys {
    static let inputMode = "preTaxTipQC.inputMode"
    static let tipPreset = "preTaxTipQC.tipPreset"
    static let customTipPercent = "preTaxTipQC.customTipPercent"
    static let roundingOption = "preTaxTipQC.roundingOption"
    static let splitCount = "preTaxTipQC.splitCount"
    static let gstPercent = "preTaxTipQC.gstPercent"
    static let qstPercent = "preTaxTipQC.qstPercent"
    static let themePreference = "preTaxTipQC.themePreference"
}

/// Default Quebec non-compounded tax rates (as percentages, e.g. `5.0` = 5%).
enum QuebecTaxDefaults {
    static let gstPercent: Double = 5.0
    static let qstPercent: Double = 9.975
    static let combinedPercent: Double = gstPercent + qstPercent // 14.975%
}

enum InputMode: String, CaseIterable, Identifiable {
    case subtotal = "subtotal"
    case fromTotal = "fromTotal"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .subtotal: return "Subtotal (Pre-Tax)"
        case .fromTotal: return "From Total (Reverse)"
        }
    }

    var shortTitle: String {
        switch self {
        case .subtotal: return "Subtotal"
        case .fromTotal: return "From Total"
        }
    }

    var fieldLabel: String {
        switch self {
        case .subtotal: return "Pre-Tax Subtotal"
        case .fromTotal: return "Taxed Total (Before Tip)"
        }
    }

    var helperText: String {
        switch self {
        case .subtotal:
            return "Tip is calculated directly on this pre-tax amount."
        case .fromTotal:
            return "Removes GST + QST first, then calculates tip on the pre-tax subtotal."
        }
    }
}

enum TipPreset: String, CaseIterable, Identifiable {
    case fifteen = "15"
    case eighteen = "18"
    case twenty = "20"
    case custom = "custom"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .fifteen: return "15%"
        case .eighteen: return "18%"
        case .twenty: return "20%"
        case .custom: return "Custom"
        }
    }

    var percentValue: Double? {
        switch self {
        case .fifteen: return 15.0
        case .eighteen: return 18.0
        case .twenty: return 20.0
        case .custom: return nil
        }
    }
}

enum RoundingOption: String, CaseIterable, Identifiable {
    case exact = "exact"
    case halfDollar = "half"
    case dollar = "dollar"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .exact: return "Exact"
        case .halfDollar: return "$0.50"
        case .dollar: return "$1.00"
        }
    }

    var detailLabel: String {
        switch self {
        case .exact: return "Exact ($0.01)"
        case .halfDollar: return "Nearest $0.50"
        case .dollar: return "Nearest $1.00"
        }
    }

    var increment: Double {
        switch self {
        case .exact: return 0.01
        case .halfDollar: return 0.50
        case .dollar: return 1.00
        }
    }
}

enum ThemePreference: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Day"
        case .dark: return "Night"
        }
    }

    var iconName: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct TaxRates: Equatable {
    var gstPercent: Double
    var qstPercent: Double

    static let quebecDefault = TaxRates(
        gstPercent: QuebecTaxDefaults.gstPercent,
        qstPercent: QuebecTaxDefaults.qstPercent
    )

    var clampedGSTPercent: Double { max(0.0, min(gstPercent, 50.0)) }
    var clampedQSTPercent: Double { max(0.0, min(qstPercent, 50.0)) }

    var gstRate: Double { clampedGSTPercent / 100.0 }
    var qstRate: Double { clampedQSTPercent / 100.0 }
    var combinedRate: Double { gstRate + qstRate }
    var combinedPercent: Double { clampedGSTPercent + clampedQSTPercent }

    var isDefault: Bool {
        abs(clampedGSTPercent - QuebecTaxDefaults.gstPercent) < 0.0001 &&
        abs(clampedQSTPercent - QuebecTaxDefaults.qstPercent) < 0.0001
    }
}

struct TipCalculationResult: Equatable {
    let inputAmount: Double
    let mode: InputMode
    let taxRates: TaxRates
    let subtotal: Double
    let gstAmount: Double
    let qstAmount: Double
    let totalTax: Double
    let taxedBill: Double
    let requestedTipPercent: Double
    let rawTipAmount: Double
    let finalTipAmount: Double
    let roundingOption: RoundingOption
    let roundingDelta: Double
    let grandTotal: Double
    let splitCount: Int
    let perPersonSubtotal: Double
    let perPersonTax: Double
    let perPersonTip: Double
    let perPersonTotal: Double
    /// Equivalent tip percentage if entered on a post-tax POS terminal.
    let posEquivalentPercent: Double
    /// Effective pre-tax tip percentage after optional rounding.
    let effectivePreTaxTipPercent: Double

    var hasAmount: Bool {
        inputAmount > 0.0001 && subtotal > 0.0001
    }

    func formattedSummary() -> String {
        let lines: [String] = [
            "PreTaxTipQC Summary",
            "Mode: \(mode.title)",
            String(format: "Subtotal (Pre-Tax): $%.2f", subtotal),
            String(format: "GST (%@%%): $%.2f", TipCalculator.formatRate(taxRates.clampedGSTPercent), gstAmount),
            String(format: "QST (%@%%): $%.2f", TipCalculator.formatRate(taxRates.clampedQSTPercent), qstAmount),
            String(format: "Taxed Bill: $%.2f", taxedBill),
            String(format: "Tip (%@%% pre-tax): $%.2f", TipCalculator.formatRate(effectivePreTaxTipPercent), finalTipAmount),
            String(format: "POS terminal equiv: ~%.1f%% of taxed bill", posEquivalentPercent),
            String(format: "Rounding: %@", roundingOption.detailLabel),
            String(format: "Grand Total: $%.2f", grandTotal),
        ]

        if splitCount > 1 {
            let splitLines = [
                "Split: \(splitCount) people",
                String(format: "Per Person: $%.2f (tip $%.2f)", perPersonTotal, perPersonTip),
            ]
            return (lines + splitLines).joined(separator: "\n")
        }

        return lines.joined(separator: "\n")
    }
}

enum TipCalculator {
    static let maxSplitCount = 8
    static let minSplitCount = 1

    /// Parses user currency input accepting both `.` and `,` decimal separators
    /// (common for Quebec English/French keypads).
    static func parseAmount(_ raw: String) -> Double {
        let cleaned = raw
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "\u{00A0}", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let value = Double(cleaned), value.isFinite, value > 0 else {
            return 0.0
        }
        return min(value, 999_999.99)
    }

    /// Computes non-compounded Quebec taxes and pre-tax tip.
    ///
    /// - When `mode == .fromTotal`: `subtotal = amount / (1 + gstRate + qstRate)`
    /// - Tip is **always** calculated on `subtotal` (never `subtotal + tax`).
    /// - Rounding (if enabled) snaps `grandTotal` to the nearest `$0.50` or `$1.00`,
    ///   never dropping below `taxedBill`, and absorbs the delta into `finalTipAmount`.
    static func calculate(
        amount: Double,
        mode: InputMode,
        tipPercent: Double,
        taxRates: TaxRates,
        rounding: RoundingOption,
        splitCount: Int
    ) -> TipCalculationResult {
        let safeAmount = max(0.0, amount)
        let safeTipPercent = max(0.0, min(tipPercent, 100.0))
        let safeSplit = max(minSplitCount, min(splitCount, maxSplitCount))
        let divisor = 1.0 + taxRates.combinedRate

        let subtotal: Double
        switch mode {
        case .subtotal:
            subtotal = safeAmount
        case .fromTotal:
            subtotal = divisor > 0 ? safeAmount / divisor : safeAmount
        }

        let gstAmount = subtotal * taxRates.gstRate
        let qstAmount = subtotal * taxRates.qstRate
        let totalTax = gstAmount + qstAmount
        let taxedBill = subtotal + totalTax

        let rawTipAmount = subtotal * (safeTipPercent / 100.0)
        let rawGrandTotal = taxedBill + rawTipAmount

        let grandTotal: Double
        if safeAmount <= 0.0 {
            grandTotal = 0.0
        } else {
            switch rounding {
            case .exact:
                grandTotal = roundToCents(rawGrandTotal)
            case .halfDollar:
                let snapped = (rawGrandTotal * 2.0).rounded() / 2.0
                grandTotal = max(roundToCents(taxedBill), snapped)
            case .dollar:
                let snapped = rawGrandTotal.rounded()
                grandTotal = max(roundToCents(taxedBill), snapped)
            }
        }

        let roundingDelta = safeAmount > 0 ? grandTotal - rawGrandTotal : 0.0
        let finalTipAmount = safeAmount > 0 ? max(0.0, grandTotal - taxedBill) : 0.0

        let posEquivalentPercent = taxedBill > 0 ? (finalTipAmount / taxedBill) * 100.0 : 0.0
        let effectivePreTaxTipPercent = subtotal > 0 ? (finalTipAmount / subtotal) * 100.0 : safeTipPercent

        let people = Double(safeSplit)

        return TipCalculationResult(
            inputAmount: safeAmount,
            mode: mode,
            taxRates: taxRates,
            subtotal: subtotal,
            gstAmount: gstAmount,
            qstAmount: qstAmount,
            totalTax: totalTax,
            taxedBill: taxedBill,
            requestedTipPercent: safeTipPercent,
            rawTipAmount: rawTipAmount,
            finalTipAmount: finalTipAmount,
            roundingOption: rounding,
            roundingDelta: roundingDelta,
            grandTotal: grandTotal,
            splitCount: safeSplit,
            perPersonSubtotal: subtotal / people,
            perPersonTax: totalTax / people,
            perPersonTip: finalTipAmount / people,
            perPersonTotal: grandTotal / people,
            posEquivalentPercent: posEquivalentPercent,
            effectivePreTaxTipPercent: effectivePreTaxTipPercent
        )
    }

    static func roundToCents(_ value: Double) -> Double {
        (value * 100.0).rounded() / 100.0
    }

    static func formatCurrency(_ value: Double) -> String {
        String(format: "$%.2f", abs(value) < 0.0049 ? 0.0 : value)
    }

    static func formatRate(_ percent: Double) -> String {
        let formatted = String(format: "%.3f", percent)
        var trimmed = formatted
        while trimmed.hasSuffix("0") {
            trimmed.removeLast()
        }
        if trimmed.hasSuffix(".") {
            trimmed.removeLast()
        }
        return trimmed
    }
}
