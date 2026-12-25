# ADR-004: Bundled studio photography & dual-tone obsidian/ivory luxury theme

- **Status:** Accepted
- **Date:** 2026-12-23

## Context
The reference video (`DPR Jewellery`) uses a plain red-and-white template UI with low-contrast cards and small stock banners. The user explicitly asked for **reference-video functionality ONLY, NOT its UI** — wanting a jaw-dropping, heavily animated modern jewellery UI that delights clients.

## Decision
Adopt a dual-tone luxury editorial aesthetic:
- **Dark Canvas** (`#0E0D0B` obsidian velvet, `#181612` warm charcoal) for Splash, OTP Login, Hero spotlights, Live Rate card, Digital Gold Vault, and floating pill Navigation Bar.
- **Light Canvas** (`#FAF7F2` warm alabaster ivory, `#F2ECE1` silk cream, `#FFFFFF` cards) for editorial browsing, Catalog, Product Detail, Calculators, and Wallet.
- **Accents:** Champagne Gold gradient (`#E8CE82` → `#C9A24B` → `#9E7A2A`), Emerald Heritage (`#145243`) for trust/positive ticks, Ruby (`#9E2A2B`) for negative ticks.
- **Imagery:** Cohesive studio-grade generated jewellery photography bundled locally under `assets/images/` so every card renders instantaneously offline.

## Alternatives considered
- **Copying DPR Jewellery's red/white UI:** rejected per explicit user instruction.
- **Remote Unsplash/placeholder URLs:** rejected due to broken-image risk during live client demos and inconsistent color grading.

## Consequences
- **Good:** Immediate luxury brand impression, offline-proof visuals, crisp editorial typography contrast, WCAG AA+ legibility.
- **Cost / trade-off:** Bundled PNGs add a few MB to app binary size (can optimize to WebP for production store release).
- **Revisit when:** Client supplies their own high-res product catalog photos via CDN.
