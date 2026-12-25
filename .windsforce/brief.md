---
project: aurelia-jewellery-app
root: /Users/avantikainfotech/Documents/IOS APPS/jewelleryapp
remote: none
created: 2026-12-23
updated: 2026-12-23
---

# Aurelia Jewels: Project Brief

## Product
**Aurelia Jewels** is a luxury client-demo Flutter mobile application for a fine jewellery showroom (inspired functionally by the user's DPR Jewellery walkthrough video, with an elevated Cartier × Tanishq obsidian-and-ivory editorial UI). It showcases mobile OTP onboarding, live gold & silver rates, full product catalog with live weight-based price breakup, Digital Gold (Buy/Lease/Redeem with 5-min locked rate timer), Gold SIP savings schemes (11+1 / 7+1 / 18+1), Jewel Coins wallet, transactions ledger, shopping bag, jewellery rate calculator, interactive ring & bangle sizer, store locator, gift cards, and custom order inquiry.
- **Type:** customer-facing mobile storefront & showroom companion app (demo with dummy data + live spot-rate feed with offline fallback)
- **Users:** retail jewellery buyers, bridal shoppers, digital gold investors, and showroom clients previewing the white-label demo
- **Core flows:**
  1. Animated Splash → Mobile OTP Login (`+91` + 6-digit OTP; demo code `123456` or Guest Explore) → Home
  2. Home editorial discovery → Live Gold/Silver Rate Ticker (24KT/22KT/18KT/Silver 999) → Rate Trends & Price Alerts
  3. Product Catalog → Category/Metal Filters → Product Detail (karat switch, live price breakup, size picker) → Wishlist / Bag → Demo Checkout
  4. Digital Gold (Buy in ₹ / g, 5:00 locked rate timer, Lease/Redeem FAQs) → Instant Vault Credit & Transaction entry
  5. Gold SIP Schemes (interactive return calculator, enrollment passbook) → Jewel Coins Wallet → Utility Tools (Rate Calculator, Ring/Bangle Sizer, Book My Gold, Gift Cards, Custom Order, Store Locator)

## Load
| Metric | Average | Peak | 12-month | Source |
|---|---|---|---|---|
| Concurrent users | 50 | 500 | 5,000 | assumption (single/multi-branch showroom launch) |
| Requests/sec (API) | 5 rps | 50 rps | 500 rps | derived (peak × 6 actions/min ÷ 60 × 1 req) |
| Bullion rate polls/min | 1 (cached) | 2 (cached) | 60 (WS/SSE push) | assumption (shared server cache in prod; client poll in demo) |
| Orders / SIP txns/day | 20 | 150 (festive) | 1,200 | assumption (Akshaya Tritiya / Dhanteras spike ~7–10×) |
| Data growth/year | — | — | ~2 GB DB + ~25 GB media | assumption (catalog photos, invoices, KYC docs) |

### Assumptions
- **Brand name & copy:** "Aurelia Jewels" is a placeholder luxury demo brand for client pitching; replace via `AppBrand` config when onboarding a real jeweller.
- **Demo data vs production backend:** This deliverable is a self-contained client-demo app (no backend deployed yet) using typed repository services backed by realistic dummy data + optional live XAU/XAG spot fetch from a public endpoint (`api.gold-api.com`) with safe INR conversion and graceful micro-tick fallback when offline.
- **Rates baseline (Dec 2026 Indian retail estimate, matching reference video scale):** 24KT ₹1,25,360 / 10g, 22KT ₹1,14,874 / 10g, 18KT ₹94,772 / 10g, Silver 999 ₹1,55,371 / kg.
- **OTP verification:** Any valid 6-digit code (highlighted hint `123456`) succeeds locally in demo mode; production swaps in SMS/WhatsApp OTP provider behind `AuthRepository`.
- **Festive traffic spike:** Indian jewellery apps see sharp Akshaya Tritiya / Dhanteras bursts (up to 10× baseline).

### Capacity math
```
demo_peak_rps   = 500 × 6 / 60 × 1.0  = 50 rps (12-mo target: 5,000 × 6 / 60 × 1.0 = 500 rps)
write_rps       = 500 × 0.08          = 40 writes/s at 12-mo peak
ws_connections  = 5,000 × 1.0         = 5,000 mobile clients (if live rate broadcast added)
headroom_3x     = 1,500 rps read / 120 writes/s
```
- **First bottleneck at scale:** External bullion rate API rate limits (solved by server-side poll + Redis/CDN cache broadcasting to clients) and SMS OTP provider throughput (solved by queue + rate-limited worker). A single well-tuned API instance handles ~1.5k rps easily; PostgreSQL handles ~5k reads/s and ~1k writes/s.

## Stack
| Layer | Choice | ADR |
|---|---|---|
| Mobile Client | Flutter 3.50.3 / Dart 3.14.3 with `material_ui` (`^1.1.0`) | 001 |
| State & Data Layer | Typed repositories + `ChangeNotifier` `AppStore` (`ListenableBuilder`) with resource-style service separation | 002 |
| Live Metal Rates | Public spot API (`dart:io` HTTP with web stub) + 30s rate-lock simulation + offline fallback | 003 |
| Media & Design System | Bundled high-res local studio assets (`assets/images/`), bespoke obsidian/ivory/champagne design tokens, native serif + tabular numerals | 004 |
| Backend (future prod) | Not built yet — NestJS/FastAPI + PostgreSQL + Redis cache + MSG91/Twilio OTP | — |

## Architecture
```mermaid
flowchart LR
  UI["Flutter Feature Screens\n(Splash, OTP, Home, Catalog, DigiGold, SIP, Tools)"] --> Store["AppStore (ChangeNotifier)\nAuth • Rates • Catalog • Bag • Vault • SIP • Wallet • Txns"]
  Store --> RateRepo["GoldRateService\n(Spot HTTP + Safe Fallback + 5-min Rate Lock)"]
  Store --> DataRepo["Catalog & Demo Data Repository\n(Typed Models, Pure INR Math)"]
  RateRepo --> Spot["Public Bullion Feed\n(XAU/XAG → INR, cached)"]
  UI --> Assets["Bundled Studio Assets\n(assets/images/*.png)"]
```

### Deliberately not built yet → triggers
- **Backend API & PostgreSQL ledger:** Build before accepting real money, storing KYC/PAN, or persisting multi-device orders.
- **Redis-backed live rate broadcaster (SSE/WebSocket):** Add when concurrent active users exceed 500 or external rate API hits 60 req/min.
- **Payment gateway (Razorpay/PhonePe) + Vault partner (Augmont/SafeGold):** Required for live Digital Gold & SIP settlement.
- **Real SMS/WhatsApp OTP (MSG91/Twilio Verify) + rate limiter:** Add for production auth; enforce per-phone/IP cooldowns and DPDP consent logs.
- **Push notifications (FCM):** Add when server-side price alerts and SIP due reminders go live.

## Constraints
- **Budget:** Zero external infra / paid APIs for demo phase.
- **Compliance (production):** India DPDP Act consent for phone/KYC, BIS Hallmark/HUID transparency, 3% GST invoice breakdown, KYC/PAN thresholds for gold purchases.
- **Regions:** India primary (`en-IN`, INR `₹` formatting).
- **Offline readiness:** Demo must look complete and instant even on unreliable showroom Wi-Fi.
- **Platform:** iOS, Android, and Web (existing Flutter workspace).

## Open questions
- Final client brand name, logo mark, showroom addresses, phone/WhatsApp number, and preferred brand accent (currently Champagne Gold on Obsidian/Ivory).
- Which bullion provider & Digital Gold custodian API will power production (Augmont, SafeGold, MMTC-PAMP, or custom in-house rate desk).
