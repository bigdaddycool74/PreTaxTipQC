import SwiftUI

struct CardContainer<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.surface(for: colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(AppTheme.border(for: colorScheme), lineWidth: 1)
            )
    }
}

struct ModePickerView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var mode: InputMode

    var body: some View {
        HStack(spacing: 6) {
            ForEach(InputMode.allCases) { option in
                let isSelected = option == mode
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        mode = option
                    }
                } label: {
                    Text(option.title)
                        .font(.subheadline.weight(isSelected ? .semibold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .foregroundStyle(isSelected ? .black : AppTheme.secondaryText(for: colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(isSelected ? AppTheme.emerald : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AppTheme.surfaceElevated(for: colorScheme))
        )
    }
}

struct TipPresetChipsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var selectedPreset: TipPreset
    @Binding var customTipPercent: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Pre-Tax Tip")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                Spacer()
                Text("On subtotal only")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.emerald)
            }

            HStack(spacing: 8) {
                ForEach(TipPreset.allCases) { preset in
                    let isSelected = selectedPreset == preset
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            selectedPreset = preset
                        }
                    } label: {
                        Text(preset.label)
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(isSelected ? .black : AppTheme.primaryText(for: colorScheme))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(isSelected ? AppTheme.emerald : AppTheme.surfaceElevated(for: colorScheme))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? AppTheme.emerald : AppTheme.border(for: colorScheme),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }

            if selectedPreset == .custom {
                HStack(spacing: 12) {
                    Text("Custom %")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))

                    Slider(value: $customTipPercent, in: 0...35, step: 0.5)
                        .tint(AppTheme.emerald)

                    Text(String(format: "%.1f%%", customTipPercent))
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                        .frame(width: 54, alignment: .trailing)
                }
                .padding(.top, 2)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

struct RoundingPickerView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var rounding: RoundingOption

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rounding")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.primaryText(for: colorScheme))

            HStack(spacing: 8) {
                ForEach(RoundingOption.allCases) { option in
                    let isSelected = rounding == option
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            rounding = option
                        }
                    } label: {
                        Text(option.label)
                            .font(.subheadline.weight(.medium))
                            .monospacedDigit()
                            .foregroundStyle(isSelected ? .black : AppTheme.primaryText(for: colorScheme))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(isSelected ? AppTheme.amber : AppTheme.surfaceElevated(for: colorScheme))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

struct SplitStepperView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var splitCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Split Bill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                Spacer()
                Text(splitCount == 1 ? "1 person" : "\(splitCount) people")
                    .font(.subheadline.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.emerald)
            }

            HStack(spacing: 6) {
                ForEach(TipCalculator.minSplitCount...TipCalculator.maxSplitCount, id: \.self) { count in
                    let isSelected = splitCount == count
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            splitCount = count
                        }
                    } label: {
                        Text("\(count)")
                            .font(.subheadline.weight(isSelected ? .bold : .medium))
                            .monospacedDigit()
                            .foregroundStyle(isSelected ? .black : AppTheme.primaryText(for: colorScheme))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(isSelected ? AppTheme.emerald : AppTheme.surfaceElevated(for: colorScheme))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Split between \(count) \(count == 1 ? "person" : "people")")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

struct ResultBreakdownCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let result: TipCalculationResult
    let didCopy: Bool
    let onCopy: () -> Void

    var body: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 16) {
                // Hero Total
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Grand Total")
                            .font(.caption.weight(.semibold))
                            .textCase(.uppercase)
                            .tracking(0.8)
                            .foregroundStyle(AppTheme.secondaryText(for: colorScheme))

                        Text(TipCalculator.formatCurrency(result.grandTotal))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                            .contentTransition(.numericText())
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Tip Amount")
                            .font(.caption.weight(.semibold))
                            .textCase(.uppercase)
                            .tracking(0.8)
                            .foregroundStyle(AppTheme.emerald)

                        Text(TipCalculator.formatCurrency(result.finalTipAmount))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(AppTheme.emerald)
                            .contentTransition(.numericText())
                    }
                }

                // POS Terminal Equivalent Badge
                HStack(spacing: 8) {
                    Image(systemName: "creditcard.and.123")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.amber)

                    Text(
                        String(
                            format: "POS terminal equiv: ~%.1f%% of taxed bill",
                            result.posEquivalentPercent
                        )
                    )
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.amber)
                    .contentTransition(.numericText())

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppTheme.amber.opacity(colorScheme == .dark ? 0.14 : 0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(AppTheme.amber.opacity(0.35), lineWidth: 1)
                )

                Divider()
                    .overlay(AppTheme.border(for: colorScheme))

                // Detailed Breakdown
                VStack(spacing: 10) {
                    breakdownRow(
                        label: "Subtotal (Pre-Tax)",
                        value: TipCalculator.formatCurrency(result.subtotal),
                        highlight: result.mode == .fromTotal
                    )
                    breakdownRow(
                        label: "GST (\(TipCalculator.formatRate(result.taxRates.clampedGSTPercent))%)",
                        value: TipCalculator.formatCurrency(result.gstAmount)
                    )
                    breakdownRow(
                        label: "QST (\(TipCalculator.formatRate(result.taxRates.clampedQSTPercent))%)",
                        value: TipCalculator.formatCurrency(result.qstAmount)
                    )
                    breakdownRow(
                        label: "Taxed Bill (Subtotal + Tax)",
                        value: TipCalculator.formatCurrency(result.taxedBill)
                    )
                    breakdownRow(
                        label: "Tip (\(TipCalculator.formatRate(result.effectivePreTaxTipPercent))% pre-tax)",
                        value: TipCalculator.formatCurrency(result.finalTipAmount),
                        valueColor: AppTheme.emerald
                    )

                    if result.roundingOption != .exact && abs(result.roundingDelta) >= 0.005 {
                        breakdownRow(
                            label: "Rounding Adjustment (\(result.roundingOption.label))",
                            value: String(format: "%@$%.2f", result.roundingDelta >= 0 ? "+" : "-", abs(result.roundingDelta)),
                            valueColor: AppTheme.amber
                        )
                    }
                }

                // Per-person Breakdown (when split > 1)
                if result.splitCount > 1 {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Per Person (\(result.splitCount) ways)", systemImage: "person.2.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppTheme.emerald)
                            Spacer()
                            Text(TipCalculator.formatCurrency(result.perPersonTotal))
                                .font(.headline.weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(AppTheme.primaryText(for: colorScheme))
                                .contentTransition(.numericText())
                        }

                        HStack {
                            Text("Subtotal \(TipCalculator.formatCurrency(result.perPersonSubtotal))")
                            Text("•")
                            Text("Tax \(TipCalculator.formatCurrency(result.perPersonTax))")
                            Text("•")
                            Text("Tip \(TipCalculator.formatCurrency(result.perPersonTip))")
                        }
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(AppTheme.secondaryText(for: colorScheme))
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTheme.emerald.opacity(colorScheme == .dark ? 0.10 : 0.08))
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // Copy Summary Action
                Button(action: onCopy) {
                    HStack(spacing: 8) {
                        Image(systemName: didCopy ? "checkmark.circle.fill" : "doc.on.doc")
                            .font(.subheadline.weight(.semibold))
                        Text(didCopy ? "Summary Copied" : "Copy Summary")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(didCopy ? .black : AppTheme.primaryText(for: colorScheme))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(didCopy ? AppTheme.emerald : AppTheme.surfaceElevated(for: colorScheme))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .strokeBorder(
                                didCopy ? AppTheme.emerald : AppTheme.border(for: colorScheme),
                                lineWidth: 1
                            )
                    )
                }
                .buttonStyle(.plain)
                .disabled(!result.hasAmount)
                .opacity(result.hasAmount ? 1.0 : 0.5)
            }
        }
    }

    private func breakdownRow(
        label: String,
        value: String,
        highlight: Bool = false,
        valueColor: Color? = nil
    ) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(highlight ? AppTheme.primaryText(for: colorScheme) : AppTheme.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.subheadline.weight(highlight ? .semibold : .medium))
                .monospacedDigit()
                .foregroundStyle(valueColor ?? AppTheme.primaryText(for: colorScheme))
                .contentTransition(.numericText())
        }
    }
}

struct TaxRatesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @Binding var gstPercent: Double
    @Binding var qstPercent: Double

    @State private var gstText: String = ""
    @State private var qstText: String = ""

    private var previewCombined: Double {
        let g = max(0.0, min(TipCalculator.parseAmount(gstText), 50.0))
        let q = max(0.0, min(TipCalculator.parseAmount(qstText), 50.0))
        return g + q
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("GST / TPS (%)")
                        Spacer()
                        TextField("5.0", text: $gstText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                            .frame(width: 90)
                    }

                    HStack {
                        Text("QST / TVQ (%)")
                        Spacer()
                        TextField("9.975", text: $qstText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                            .frame(width: 90)
                    }

                    HStack {
                        Text("Combined (Non-Compounded)")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(TipCalculator.formatRate(previewCombined))%")
                            .fontWeight(.semibold)
                            .monospacedDigit()
                            .foregroundStyle(AppTheme.emerald)
                    }
                } header: {
                    Text("Quebec Tax Rates")
                } footer: {
                    Text("Since 2013, QST is calculated on the pre-tax subtotal (not compounded on GST), giving a combined 14.975% rate.")
                }

                Section {
                    Button {
                        gstText = TipCalculator.formatRate(QuebecTaxDefaults.gstPercent)
                        qstText = TipCalculator.formatRate(QuebecTaxDefaults.qstPercent)
                    } label: {
                        Label("Reset to QC Defaults (5% + 9.975%)", systemImage: "arrow.counterclockwise")
                            .foregroundStyle(AppTheme.emerald)
                    }
                }
            }
            .navigationTitle("Tax Rates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let parsedGST = TipCalculator.parseAmount(gstText)
                        let parsedQST = TipCalculator.parseAmount(qstText)
                        gstPercent = max(0.0, min(gstText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.0 : parsedGST, 50.0))
                        qstPercent = max(0.0, min(qstText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.0 : parsedQST, 50.0))
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                gstText = TipCalculator.formatRate(gstPercent)
                qstText = TipCalculator.formatRate(qstPercent)
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
