# ADR-001: Flutter 3.50 + `material_ui` zero-bloat demo stack

- **Status:** Accepted
- **Date:** 2026-12-23

## Context
The repository is an existing Flutter 3.50.3 / Dart 3.14.3 project pre-configured with `material_ui: ^1.1.0` and `cupertino_icons: ^1.0.8`. The goal is a smooth, 60fps animated client-demo app runnable on iOS, Android, and Web with minimal setup friction.

## Decision
Keep the existing `material_ui` package and avoid adding heavy third-party UI/animation/state packages (`lottie`, `riverpod`, `bloc`, `google_fonts`, `http`, `fl_chart`). Build bespoke animations, sparkline charts, ring sizer painter, metallic shimmer, and INR number formatting directly with Flutter core APIs.

## Alternatives considered
- **Adding `google_fonts`, `http`, `fl_chart`, `lottie`:** rejected for demo phase because it increases network/pub dependency risk, bundle size, and offline failure modes; Flutter native fonts (`Georgia` / serif + clean sans-serif with `tabularFigures`) and `CustomPainter` render crisply with zero runtime fetches.
- **Rebuilding in React Native / Web:** rejected because the user already created this Flutter project.

## Consequences
- **Good:** Zero extra package resolution, instant offline startup, silky 60fps custom animations, guaranteed Flutter 3.50 / `material_ui` compatibility.
- **Cost / trade-off:** Slightly more hand-written UI/chart painter code inside `lib/core/widgets/`.
- **Revisit when:** Moving to production (add `dio`/`http`, `go_router`, `flutter_secure_storage`, `firebase_messaging`, and payment SDKs).
