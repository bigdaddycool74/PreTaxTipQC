import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme

    @AppStorage(StorageKeys.inputMode)
    private var inputModeRaw: String = InputMode.subtotal.rawValue

    @AppStorage(StorageKeys.tipPreset)
    private var tipPresetRaw: String = TipPreset.eighteen.rawValue

    @AppStorage(StorageKeys.customTipPercent)
    private var customTipPercent: Double = 18.0

    @AppStorage(StorageKeys.roundingOption)
    private var roundingRaw: String = RoundingOption.exact.rawValue

    @AppStorage(StorageKeys.splitCount)
    private var splitCount: Int = 1

    @AppStorage(StorageKeys.gstPercent)
    private var gstPercent: Double = QuebecTaxDefaults.gstPercent

    @AppStorage(StorageKeys.qstPercent)
    private var qstPercent: Double = QuebecTaxDefaults.qstPercent

    @AppStorage(StorageKeys.themePreference)
    private var themeRaw: String = ThemePreference.system.rawValue

    @State private var amountText: String = "100.00"
    @State private var showTaxSheet: Bool = false
    @State private var didCopy: Bool = false
    @State private var copyFeedbackTrigger: Int = 0
    @FocusState private var isAmountFocused: Bool

    private var modeBinding: Binding<InputMode> {
        Binding(
            get: { InputMode(rawValue: inputModeRaw) ?? .subtotal },
            set: { inputModeRaw = $0.rawValue }
        )
    }

    private var tipPresetBinding: Binding<TipPreset> {
        Binding(
            get: { TipPreset(rawValue: tipPresetRaw) ?? .eighteen },
            set: { tipPresetRaw = $0.rawValue }
        )
    }

    private var roundingBinding: Binding<RoundingOption> {
        Binding(
            get: { RoundingOption(rawValue: roundingRaw) ?? .exact },
            set: { roundingRaw = $0.rawValue }
        )
    }

    private var currentTheme: ThemePreference {
        ThemePreference(rawValue: themeRaw) ?? .system
    }

    private var activeTipPercent: Double {
        tipPresetBinding.wrappedValue.percentValue ?? customTipPercent
    }

    private var taxRates: TaxRates {
        TaxRates(gstPercent: gstPercent, qstPercent: qstPercent)
    }

    private var calculationResult: TipCalculationResult {
        TipCalculator.calculate(
            amount: TipCalculator.parseAmount(amountText),
            mode: modeBinding.wrappedValue,
            tipPercent: activeTipPercent,
            taxRates: taxRates,
            rounding: roundingBinding.wrappedValue,
            splitCount: splitCount
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background(for: colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        headerBar
                        amountInputCard
                        controlsCard
                        ResultBreakdownCard(
                            result: calculationResult,
                            didCopy: didCopy,
                            onCopy: copySummary
                        )
                        footerNote
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isAmountFocused = false
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showTaxSheet) {
                TaxRatesSheet(gstPercent: $gstPercent, qstPercent: $qstPercent)
            }
            .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
        }
    }

    private var headerBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("PreTaxTipQC")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.primaryText(for: colorScheme))

                    Text("QC")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(AppTheme.accentGradient()))
                }

                Text("Tip on pre-tax subtotal • \(TipCalculator.formatRate(taxRates.combinedPercent))% tax")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
            }

            Spacer()

            // Tax Rates Sheet Trigger
            Button {
                showTaxSheet = true
            } label: {
                Image(systemName: taxRates.isDefault ? "percent" : "slider.horizontal.3")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(taxRates.isDefault ? AppTheme.primaryText(for: colorScheme) : AppTheme.amber)
                    .frame(width: 38, height: 38)
                    .background(
                        Circle()
                            .fill(AppTheme.surface(for: colorScheme))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(AppTheme.border(for: colorScheme), lineWidth: 1)
                    )
            }
            .accessibilityLabel("Edit tax rates")

            // Day / Night / System Theme Toggle
            Menu {
                ForEach(ThemePreference.allCases) { option in
                    Button {
                        themeRaw = option.rawValue
                    } label: {
                        Label(option.label, systemImage: option.iconName)
                    }
                }
            } label: {
                Image(systemName: currentTheme.iconName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                    .frame(width: 38, height: 38)
                    .background(
                        Circle()
                            .fill(AppTheme.surface(for: colorScheme))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(AppTheme.border(for: colorScheme), lineWidth: 1)
                    )
            }
            .accessibilityLabel("Theme: \(currentTheme.label)")
        }
    }

    private var amountInputCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 14) {
                ModePickerView(mode: modeBinding)

                VStack(alignment: .leading, spacing: 6) {
                    Text(modeBinding.wrappedValue.fieldLabel)
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .tracking(0.8)
                        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))

                    HStack(spacing: 8) {
                        Text("$")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.emerald)

                        TextField("0.00", text: $amountText)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .keyboardType(.decimalPad)
                            .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                            .focused($isAmountFocused)
                            .accessibilityLabel(modeBinding.wrappedValue.fieldLabel)

                        if !amountText.isEmpty {
                            Button {
                                amountText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Clear amount")
                        }
                    }
                    .padding(.vertical, 4)

                    Text(modeBinding.wrappedValue.helperText)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                }
            }
        }
    }

    private var controlsCard: some View {
        CardContainer {
            VStack(spacing: 18) {
                TipPresetChipsView(
                    selectedPreset: tipPresetBinding,
                    customTipPercent: $customTipPercent
                )

                Divider()
                    .overlay(AppTheme.border(for: colorScheme))

                RoundingPickerView(rounding: roundingBinding)

                Divider()
                    .overlay(AppTheme.border(for: colorScheme))

                SplitStepperView(splitCount: $splitCount)
            }
        }
    }

    private var footerNote: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.shield")
                .font(.caption2)
            Text("Local-only • Non-compounded QC GST/QST • Tip never applied to tax")
                .font(.caption2)
        }
        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
        .padding(.top, 4)
    }

    private func copySummary() {
        UIPasteboard.general.string = calculationResult.formattedSummary()
        copyFeedbackTrigger += 1
        withAnimation(.easeInOut(duration: 0.18)) {
            didCopy = true
        }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.2)) {
                    didCopy = false
                }
            }
        }
    }
}

#if DEBUG
#Preview("Night (AMOLED)") {
    ContentView()
        .preferredColorScheme(.dark)
}

#Preview("Day") {
    ContentView()
        .preferredColorScheme(.light)
}
#endif
