# BLUEPRINT.md — PreTaxTipQC

Technical blueprint covering architecture, tax/tip math invariants, persistence, and the FlareStore `repo.json` contract.

## Architecture

Single-target native SwiftUI app (iOS 17.0+, Swift 5.9+, zero external dependencies, local-first):

```text
PreTaxTipQC/
├── App/
│   └── PreTaxTipQCApp.swift          # @main entry point, applies persisted color scheme
├── Models/
│   └── TipModels.swift               # Enums, TaxRates, pure TipCalculator math, summary formatter
├── Theme/
│   └── AppTheme.swift                # AMOLED #000000 dark & crisp day palette tokens
├── Views/
│   ├── ContentView.swift             # Main calculator screen, input, presets, theme toggle
│   └── Components.swift              # Mode picker, tip chips, rounding, split, breakdown, tax sheet
└── Assets.xcassets/
    ├── AppIcon.appiconset/
    │   ├── AppIcon.png               # 1024x1024 RGB PNG (no alpha)
    │   └── Contents.json             # Universal iOS icon manifest
    ├── AccentColor.colorset/
    │   └── Contents.json             # Emerald accent (#10B886)
    └── Contents.json
```

**Design principle:** All calculation logic lives in the pure, stateless `TipCalculator` enum in `TipModels.swift`, completely decoupled from SwiftUI views.

## Tax & Tip Math Rules

Quebec taxes are **non-compounded** (since 2013): QST is applied to the pre-tax subtotal, not on top of GST.

- Default rates:
  - `gstPercent = 5.0` (`gstRate = 0.05`)
  - `qstPercent = 9.975` (`qstRate = 0.09975`)
  - `combinedRate = gstRate + qstRate` (`0.14975` / `14.975%`)
- Rates are user-editable in the **Tax Rates** sheet (clamped to `0%`–`50%`) with a one-tap reset to Quebec defaults.

### Input Modes

1. **Subtotal (Pre-Tax)** (`subtotal`):
   - `subtotal = amount`
2. **From Total (Reverse QC Tax)** (`fromTotal`):
   - `subtotal = amount / (1 + gstRate + qstRate)`

### Core Calculation

1. `gstAmount = subtotal * gstRate`
2. `qstAmount = subtotal * qstRate`
3. `totalTax = gstAmount + qstAmount`
4. `taxedBill = subtotal + totalTax`
5. **Tip is ALWAYS calculated on the pre-tax subtotal:**
   - `rawTipAmount = subtotal * (tipPercent / 100)`
   - `rawGrandTotal = taxedBill + rawTipAmount`

### Rounding Rules

Rounding snaps `grandTotal` and absorbs the delta into `finalTipAmount` (clamped so `grandTotal >= taxedBill`):

- **Exact (`exact`):** rounds `rawGrandTotal` to `$0.01`.
- **Nearest $0.50 (`half`):** `round(rawGrandTotal * 2) / 2`.
- **Nearest $1.00 (`dollar`):** `round(rawGrandTotal)`.

Then:

- `roundingDelta = grandTotal - rawGrandTotal`
- `finalTipAmount = max(0, grandTotal - taxedBill)`
- `effectivePreTaxTipPercent = (finalTipAmount / subtotal) * 100`

### POS-Terminal Equivalent %

Shows what percentage you would tap on a post-tax POS terminal to leave the same dollar tip:

```text
posEquivalentPercent = (finalTipAmount / taxedBill) * 100
```

Example: At `18%` pre-tax tip with `14.975%` QC tax and exact rounding:

```text
18% / 1.14975 = 15.6556% ≈ ~15.7% of taxed bill
```

### Split Breakdown

For `splitCount` in `1...8`, each per-person figure (`subtotal`, `tax`, `tip`, `total`) is divided evenly by `Double(splitCount)`.

### Input Parsing

`TipCalculator.parseAmount(_:)` strips `$`, spaces, and non-breaking spaces, and converts `,` to `.` so both English and French-Canadian decimal keypads work seamlessly.

## `@AppStorage` Keys

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `preTaxTipQC.inputMode` | `String` | `"subtotal"` | `"subtotal"` or `"fromTotal"` |
| `preTaxTipQC.tipPreset` | `String` | `"18"` | `"15"`, `"18"`, `"20"`, or `"custom"` |
| `preTaxTipQC.customTipPercent` | `Double` | `18.0` | Slider value (`0.0`–`35.0`, step `0.5`) |
| `preTaxTipQC.roundingOption` | `String` | `"exact"` | `"exact"`, `"half"`, or `"dollar"` |
| `preTaxTipQC.splitCount` | `Int` | `1` | Number of people (`1`–`8`) |
| `preTaxTipQC.gstPercent` | `Double` | `5.0` | Editable GST/TPS rate (%) |
| `preTaxTipQC.qstPercent` | `Double` | `9.975` | Editable QST/TVQ rate (%) |
| `preTaxTipQC.themePreference` | `String` | `"system"` | `"system"`, `"light"` (Day), or `"dark"` (Night/AMOLED) |

## FlareStore `repo.json` Contract

CI generates `vps-deploy/repo.json` pointing to `https://repo.bigdaddycool74.duckdns.org/<CLEAN_SECRET_PATH>`:

```json
{
  "name": "PreTaxTipQC FlareStore Repo",
  "subtitle": "Personal iOS releases for PreTaxTipQC",
  "identifier": "com.bigdaddycool74.PreTaxTipQC.repo",
  "sourceURL": "https://repo.bigdaddycool74.duckdns.org/<CLEAN_SECRET_PATH>/repo.json",
  "website": "https://github.com/bigdaddycool74/PreTaxTipQC",
  "iconURL": "https://repo.bigdaddycool74.duckdns.org/<CLEAN_SECRET_PATH>/icon.png",
  "apps": [
    {
      "name": "PreTaxTipQC",
      "bundleIdentifier": "com.bigdaddycool74.PreTaxTipQC",
      "developerName": "bigdaddycool74",
      "subtitle": "Quebec pre-tax tip calculator (GST 5% + QST 9.975%)",
      "tintColor": "10B886",
      "category": "utilities",
      "iconURL": "https://repo.bigdaddycool74.duckdns.org/<CLEAN_SECRET_PATH>/icon.png",
      "versions": [
        {
          "version": "0.0.1",
          "buildVersion": "1",
          "date": "2026-12-23T00:00:00Z",
          "localizedDescription": "<git commit message>",
          "downloadURL": "https://repo.bigdaddycool74.duckdns.org/<CLEAN_SECRET_PATH>/ipas/PreTaxTipQC-0.0.1.ipa",
          "size": 123456,
          "minOSVersion": "17.0"
        }
      ]
    }
  ]
}
```

## Future Backlog

- Optional French/English (`fr-CA` / `en-CA`) localization toggle via String Catalogs.
- Recent calculations history sheet (local-only, capped at 10 entries).
- Optional Quick-Share image card or AirDrop receipt summary.
- Swift unit test target (`TipCalculatorTests`) runnable in CI without Simulator.
