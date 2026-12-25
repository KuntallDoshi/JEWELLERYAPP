# ADR-002: Feature-first folders with `AppStore` (`ChangeNotifier`) data layer

- **Status:** Accepted
- **Date:** 2026-12-23

## Context
The demo has shared mutable state across tabs: authenticated user, live metal rates, wishlist, shopping bag, Digital Gold/Silver vault balance, Jewel Coins, active SIP enrollments, price alerts, and transaction ledger.

## Decision
Use feature-first folders (`lib/features/<feature>/`) paired with a single typed `AppStore extends ChangeNotifier` provided through an `InheritedNotifier` (`AppScope`), cleanly delegating price fetching and catalog fixtures to `lib/data/`.

## Alternatives considered
- **Riverpod / Bloc:** rejected for the demo to keep zero extra dependencies and minimal boilerplate while staying idiomatic.
- **Screen-local `setState` only:** rejected because buying Digital Gold or adding to bag must instantly reflect in Vault, Wallet, Home badge, and Transactions.

## Consequences
- **Good:** Clean separation of models, services, store, and screens; instant cross-screen reactivity; straightforward swap to backend API repositories later.
- **Cost / trade-off:** For a much larger multi-team app, split `AppStore` into per-feature controllers/notifiers.
- **Revisit when:** Adding live backend sync, offline persistence (Drift/Hive), or > 15 screens with independent polling.
