# Kaizen Auto — Project Overrides

## Architecture & Persistence Override
- **App Scope:** 100% offline-first single-user Arabic RTL car oils, filters, and spare parts inventory & invoicing app (products only, no services).
- **Database Override:** Use **Drift (SQLite)** instead of Hive for all structured data (`categories`, `products`, `parties`, `invoices`, `invoice_items`, `payments`, `stock_movements`). Ignore global `flutter_data_hive.md` in this repository.
- **UI Reference:** Stitch design exports live in `docs/ui_reference/`. Match colors, spacing, and RTL layout strictly from the `@`-mentioned screen file.
- **PDF Export:** Offline Arabic RTL PDFs using `pdf`, `printing`, and `share_plus` with bundled Arabic font in `assets/fonts/`.

## Token & Execution Rules
- **No Auto-CLI:** Do NOT run `build_runner`, `dart format`, `flutter analyze`, or `flutter test` unless explicitly asked.
- **Scoped Reads:** Read only `@`-mentioned files and direct imports/DAOs. Avoid broad repo searches.
- **Code Hygiene:** Verify exact DAO method names before calling them; use Dart initializing formals (`required this._field`).

- **Hard File-Size Cap:** Every non-generated Dart file MUST stay `<= 180` lines **while writing** (not just in review). Split long forms, sheets, and screens into small private/shared widgets under `widgets/` and helper methods/formatters in `utils/`.
- **Concise Output:** List only changed/created files with a 1-line summary per file.