---
name: "Kaizen Auto Industrial RTL"
description: "A clean, high-legibility Material 3 Arabic RTL design system for Kaizen Auto, an offline automotive oils, filters, and spare parts inventory and invoicing app."
---

## Overview

Kaizen Auto is built for auto parts shop owners, mechanics, and counter staff who need fast, error-free inventory tracking and invoicing in a workshop or parts counter environment. The design system combines a **Corporate / Modern** Material 3 foundation with a **clean industrial aesthetic**: crisp high-contrast surfaces, structured 1px card borders, and clear semantic color coding so stock alerts and payment statuses are readable at a glance.

All interfaces use native Arabic right-to-left (`dir="rtl"`, `lang="ar"`) layout, mirroring navigation, action alignment, and reading order naturally from right to left.

## Colors

The palette preserves Kaizen Auto's exact brand and semantic hexes: **Deep Slate Navy** (`#0F172A`) as the primary structural anchor, **Automotive Amber** (`#D97706`) as the industrial accent, **Cool Off-White** (`#F8FAFC`) for the app canvas, **Crisp White** (`#FFFFFF`) cards with subtle 1px **Card Borders** (`#E2E8F0`), **Emerald** (`#16A34A`) for paid and positive states, and **Crimson** (`#DC2626`) for low-stock alerts and unpaid/overdue states. Companion container tints and high-contrast text tones ensure every badge, KPI card, and button meets WCAG AA legibility.

- **Primary (`#0F172A`):** Anchors primary CTAs, active navigation indicators, and high-emphasis typography.
- **Accent (`#D97706`):** Highlights purchase actions, supplier payables, and industrial status accents.
- **Semantic States:** Emerald (`#16A34A`) indicates paid invoices and incoming receivables; Crimson (`#DC2626`) indicates stock shortages and urgent alerts. Never rely on color alone—pair semantic colors with icons and Arabic status labels.

```yaml
colors:
  deep-slate-navy: "#0F172A"
  automotive-amber: "#D97706"
  cool-off-white: "#F8FAFC"
  crisp-white: "#FFFFFF"
  card-border: "#E2E8F0"
  emerald: "#16A34A"
  crimson: "#DC2626"
  amber-tint: "#FFEDE3"
  amber-text: "#904D00"
  emerald-tint: "#DCFCE7"
  emerald-text: "#005320"
  crimson-tint: "#FFEDEA"
  crimson-text: "#93000B"
  light:
    primary: "#0F172A"
    on-primary: "#FFFFFF"
    secondary: "#D97706"
    on-secondary: "#2F1500"
    surface: "#F8FAFC"
    surface-card: "#FFFFFF"
    surface-muted: "#F1F5F9"
    on-surface: "#0F172A"
    on-surface-variant: "#475569"
    outline: "#E2E8F0"
    outline-strong: "#CBD5E1"
    success: "#16A34A"
    on-success: "#002109"
    error: "#DC2626"
    on-error: "#F9F7F7"
```

## Typography

All Arabic and Latin UI copy uses **Cairo** for its geometric clarity, balanced x-height, and crisp legibility at small mobile sizes. **Spline Sans Mono** is available for SKU codes and tabular identifiers. Currency figures, quantities, and invoice numbers use `tabular-nums` so numbers align cleanly in KPI grids and invoice rows.

```yaml
typography:
  display-lg:
    fontFamily: "Cairo"
    fontSize: 36px
    fontWeight: 800
    lineHeight: 44px
    letterSpacing: 0px
  display-lg-mobile:
    fontFamily: "Cairo"
    fontSize: 28px
    fontWeight: 800
    lineHeight: 36px
    letterSpacing: 0px
  headline-lg:
    fontFamily: "Cairo"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: 0px
  headline-md:
    fontFamily: "Cairo"
    fontSize: 18px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Cairo"
    fontSize: 16px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
  title-sm:
    fontFamily: "Cairo"
    fontSize: 14px
    fontWeight: 700
    lineHeight: 20px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Cairo"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Cairo"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Cairo"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Cairo"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Cairo"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "Spline Sans Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile screens use a single-column **Fluid Grid** (`390px` base width) with `16px` horizontal page margins, `12px` grid gaps for compact 2x2 KPI summaries, and `20px` vertical spacing between major dashboard sections. A strict `4px` base grid keeps all internal card padding (`12px`–`16px`) and button heights aligned.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 20px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy relies on **Crisp Low-Contrast Outlines** rather than heavy drop shadows. Primary cards sit on the `#F8FAFC` canvas with a `#FFFFFF` surface and a `1px` `#E2E8F0` border. Interactive top and bottom bars use subtle `1px` `#E2E8F0` dividers to separate chrome from scrollable content without visual noise.

## Shapes

Corners follow Material 3's approachable industrial geometry: `16px` (`lg`) for KPI and alert cards, `12px` (`md`) for quick-action buttons and invoice rows, and `9999px` (`full`) for status pills, category chips, and quantity badges.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp, mechanical, and restrained. Button presses and tab switches respond in `100ms` with `ease-out`; bottom sheets or modals enter in `220ms` with Material 3 standard deceleration. Respect `prefers-reduced-motion` and animate only `transform`, `opacity`, and color.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Direct, practical, and workshop-ready. Clear Arabic terms used in Egyptian/regional auto parts trade (e.g., `فاتورة بيع`, `فاتورة شراء`, `نواقص المخزون`, `ج.م`).
- **Labels & actions:** Action buttons start with `+` or a clear verb (`+ فاتورة بيع`, `+ إضافة صنف`).
- **Numbers & currency:** Use Western Arabic numerals (`4,850 ج.م`, `متبقي 2`) for instant numeric scanning alongside Arabic copy.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
