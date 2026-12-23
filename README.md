# PreTaxTipQC

A fast, local-first native iOS (SwiftUI, iOS 17+) tip calculator built specifically for **Quebec's non-compounded GST (5.0%) + QST (9.975%)** tax rules. Tips are **always** calculated on the pre-tax subtotal.

## Features

- **Default QC Tax Rates:** GST `5.0%` + QST `9.975%` (`14.975%` non-compounded), editable in a compact sheet with one-tap reset.
- **Two Calculation Modes:**
  - **Subtotal (Pre-Tax):** Enter the pre-tax subtotal directly.
  - **From Total (Reverse QC Tax):** Enter the taxed total (before tip) and automatically reverse out GST + QST (`subtotal = total / (1 + gst + qst)`).
- **Pre-Tax Tip Presets:** `15%`, `18%`, `20%`, and `Custom` slider (`0%`–`35%`).
- **Rounding Options:** Exact (`$0.01`), Nearest `$0.50`, Nearest `$1.00`.
- **Bill Split:** `1–8` people with per-person subtotal, tax, tip, and total breakdown.
- **POS-Terminal Equivalent % Badge:** Instantly shows what percentage to tap on a post-tax card terminal (e.g., `POS terminal equiv: ~15.7% of taxed bill` for an 18% pre-tax tip).
- **One-Tap Copy Summary:** Copies a clean, shareable breakdown with haptic confirmation.
- **Theme Toggle:** Day / Night (**AMOLED `#000000`** dark base) / System, persisted with `@AppStorage`.
- **Comma & Dot Decimal Support:** Works with both English and French-Canadian decimal pads.

## FlareStore Repo URL

Add this source URL in FlareStore (replace `<CLEAN_SECRET_PATH>` with your private repo path secret):

```text
https://repo.bigdaddycool74.duckdns.org/<CLEAN_SECRET_PATH>/repo.json
```

## Version-Bump Workflow

Before pushing a new release to `main`, increment both version fields in [`project.yml`](project.yml):

```yaml
MARKETING_VERSION: "0.0.2"      # e.g. 0.0.1 -> 0.0.2
CURRENT_PROJECT_VERSION: "2"    # e.g. 1 -> 2
```

Then commit, optionally tag, and push:

```bash
git add -A
git commit -m "Describe your change (used as FlareStore release notes)"
git tag v0.0.2
git push origin main --tags
```

## CI/CD Notes

The GitHub Actions workflow ([`.github/workflows/build-ipa.yml`](.github/workflows/build-ipa.yml)) automatically:

1. Runs `xcodegen generate` on `macos-15` to create `PreTaxTipQC.xcodeproj`.
2. Builds an unsigned Release `.app` for `generic/platform=iOS` (no simulator launched).
3. Ad-hoc signs `Payload/PreTaxTipQC.app` and zips it into `PreTaxTipQC.ipa`.
4. Uploads `PreTaxTipQC-<SHORT_VER>` as a GitHub Actions workflow artifact.
5. Stages `vps-deploy/ipas/PreTaxTipQC-<SHORT_VER>.ipa`, `icon.png`, and `repo.json`.
6. Deploys to `/opt/flarestore-repo/<CLEAN_SECRET_PATH>` via `appleboy/scp-action@v1` when the following repository secrets are configured:
   - `REPO_SECRET_PATH`
   - `VPS_HOST`
   - `VPS_USER`
   - `VPS_SSH_KEY`
   - `VPS_SSH_PASSPHRASE`

## Documentation

- [`AGENTS.md`](AGENTS.md) — Agent & contributor guardrails, CI constraints, and commit rules.
- [`BLUEPRINT.md`](BLUEPRINT.md) — Architecture, math invariants, `@AppStorage` keys, `repo.json` contract, and backlog.
