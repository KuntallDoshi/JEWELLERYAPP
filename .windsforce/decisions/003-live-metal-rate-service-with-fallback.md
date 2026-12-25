# ADR-003: Live XAU/XAG spot fetch with graceful INR fallback and rate-lock

- **Status:** Accepted
- **Date:** 2026-12-23

## Context
The user requested real gold and silver prices in a demo app that must also work reliably during client presentations (including poor/offline Wi-Fi or web preview).

## Decision
Implement `GoldRateService` with a conditional `dart:io` HTTP fetcher targeting free public spot endpoints (`api.gold-api.com/price/XAU`, `/XAG`, and USD→INR FX via `open.er-api.com`) applying Indian retail parity factor to compute 24KT/22KT/18KT gold (per 10g) and Silver 999 (per kg). If the network request times out, fails, or runs on Web without CORS, fall back seamlessly to realistic baseline Indian rates and show a subtle source tag (`Live Market` vs `Live Demo Feed`). Add gentle periodic micro-ticks and a 5-minute rate lock countdown on Digital Gold checkout.

## Alternatives considered
- **Paid bullion API with bundled secret key:** rejected — never embed paid API keys in client apps.
- **Static hardcoded numbers only:** rejected — user explicitly asked for real gold/silver pricing and a lively market feel.

## Consequences
- **Good:** Real spot prices when online on mobile, never crashes or shows blank rates when offline, crisp `tabularFigures` tick animations.
- **Cost / trade-off:** Public spot endpoints return troy ounce USD prices and do not include local showroom premiums or live MCX spreads.
- **Revisit when:** Launching to real customers (move rate fetching to a backend service polling MCX/bullion partner and broadcasting cached rates).
