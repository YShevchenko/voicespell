# Codex Review — Voice Spell Utility — 2026-04-03

## Documentation

Voice Spell Utility is a Flutter app (not Expo/React Native as ARCHITECTURE.md states) that maps spoken Latin-inspired trigger phrases to on-device phone actions — flashlight, brightness, timer, mute, and custom intent URLs. The concept is a personal "spellbook" where voice commands feel like casting spells. All speech recognition is on-device; there is no backend, no analytics, no accounts.

The docs folder is thorough — eight documents covering SPEC, REQUIREMENTS, ARCHITECTURE, NON-FUNCTIONAL-REQUIREMENTS, UI-UX-SPEC, MARKETING, TEST-PLAN, and TEST-CASES. However:

- **ARCHITECTURE.md is stale.** It describes an "Expo / React Native" stack with Zustand state management and `expo-sqlite`. The actual codebase is native Flutter using Provider for state and `sqflite` for local storage. The mermaid diagram, component list, and "Client Layer" section need a full rewrite to match the implemented stack.
- **SPEC.md describes "Obscura" as toggling Dark Mode.** The implementation (`SpellExecutor`) maps Obscura to a screen brightness toggle (10% vs 100%), not an OS-level dark/light mode switch. Either the spec or the implementation needs to be aligned.
- **ARCHITECTURE.md schema diverges from implementation.** The doc defines a `cast_history` table and fields like `sort_order`, `incantation`, `action_params`. The implemented `DatabaseHelper` creates a simpler schema with `trigger_phrase`, `intent_url`, `is_premium_required`, and no `cast_history` table. The doc's `user_settings` is key-value in both but the real schema lacks the `cast_history` analytics entirely.
- **TEST-PLAN.md references Jest/Node.** Testing tiers mention "Jest / Node" for unit tests, which has no relevance to a Flutter project. Should reference `flutter_test` / `flutter test`.
- **MARKETING.md is minimal but honest.** It correctly classifies this as Tier 4 Novelty (organic only), targets TikTok/Reels virality, and acknowledges the $3.99 one-time purchase economics. No inflated projections. No budget or CPI/LTV numbers are given, which is appropriate since the strategy is zero paid ads.

## Code & Monetization

- **Framework:** Flutter (Dart), v1.0.1+1. Uses Provider for state management, `sqflite` for local storage, `speech_to_text` for on-device STT, `in_app_purchase` for IAP.
- **IAP service: fully implemented.** `lib/core/services/iap_service.dart` exists and is functional. It handles product ID `voicespell_premium` as a one-time $3.99 non-consumable purchase via the official `in_app_purchase` package. Supports purchase, restore, and purchase-stream listening. Premium state is tracked in memory (`_isPremium` boolean) and gated via `IAPService.instance.isPremium` throughout the UI.
- **Premium gating is enforced in three places:** (1) SpellbookScreen blocks adding a 6th spell for free users, (2) editing trigger phrases requires premium, (3) CastProvider blocks casting spells flagged `isPremiumRequired`. The paywall is a bottom-sheet modal with upgrade/restore options.
- **Starter spellbook seeds 5 spells:** Illumina (flashlight toggle), Obscura (brightness toggle), Tempus (5-min timer via local notification), Silencio (mute/unmute volume), Revelio (3-second flash then off). All are free-tier.
- **Spell executor covers 6 action types:** `toggleFlashlight`, `revelio`, `adjustBrightness`, `setTimer`, `muteUnmute`, `customIntent` (URL launch). Timer uses `flutter_local_notifications` with `zonedSchedule`.
- **Speech service** wraps `speech_to_text` with offline/dictation mode. Supports configurable STT locale via `LanguageProvider` persisted in `SharedPreferences`.
- **Screens:** CastScreen (main orb UI with starfield background, ripple animations, spell hint chips), SpellbookScreen (spell list with free/premium/custom sections, add/edit/delete dialogs), SettingsScreen (language picker, premium management, export/import/reset, about section).
- **Export/Import:** JSON-based spellbook export via `share_plus` and import via `file_picker`. Reset-to-defaults wipes custom spells and re-enables starter set.

## Stability & Revenue Risks

1. **Stale scaffold directories.** `lib/{core` is an empty brace-expansion artifact (nested empty directories like `{constants,database,theme},features/...`). `lib/features/spellbook/domain/entities/spell.dart` contains a dead `Spell` entity class that is never imported — the real model lives at `lib/domain/models/spell.dart`. These should be deleted to avoid confusion.
2. **Premium state is memory-only.** `IAPService._isPremium` resets to `false` on every cold start. The service calls `restorePurchases()` during `initialize()`, but `initialize()` is never called in `main.dart`. The IAP service is registered as a provider but its `initialize()` method is not awaited at startup, so premium state may not be restored until the user manually triggers a purchase or restore flow.
3. **No fuzzy/Levenshtein matching.** TEST-PLAN.md and REQUIREMENTS reference "Levenshtein distance/string matching logic for fuzzy matching." The actual `CastProvider._fuzzyMatch` only tries the first word of a multi-word transcription against exact DB lookups. There is no edit-distance calculation. A user saying "illumina please" would match, but "ilumina" (one L) would not.
4. **Obscura action mismatch.** The spec and test cases describe toggling OS dark/light mode. The executor toggles screen brightness between 10% and 100% instead. This will confuse testers running TC-104.
5. **Timer implementation is notification-only.** The Tempus spell fires a local notification after 5 minutes but does not start an OS-level timer. On iOS, the `flutter_local_notifications` `zonedSchedule` approach does not show a live countdown in the Clock app. Test case TC-105 expects "the timer appears in the timer app," which will not happen with the current implementation.
6. **No onboarding screen.** UI-UX-SPEC defines a Welcome Screen and Permission Modal for first launch. The app launches directly into CastScreen with no onboarding flow.
7. **No home screen widget.** FR-034 and NFR-403 require an OS home screen widget for instant spell casting. No widget implementation exists (no `WidgetKit` / Android widget configuration).
8. **Single test file.** `test/widget_test.dart` contains one assertion: `expect(VoiceSpellApp, isNotNull)`. This confirms compilation only. There are no unit tests for `DatabaseHelper`, `SpellExecutor`, `CastProvider._fuzzyMatch`, `IAPService` purchase flow, or `SpellProvider` CRUD operations. TEST-PLAN.md calls for unit tests on string-matching logic and integration tests on SQLite operations — none exist.
9. **iOS notification setup missing.** `SpellExecutor.initNotifications()` only configures Android initialization settings. There is no `DarwinInitializationSettings` for iOS, so timer notifications will silently fail on iPhone.
10. **No ad SDKs present (correct).** NFR-503 mandates no ad SDKs. The `pubspec.yaml` confirms zero ad dependencies. The monetization model is purely one-time IAP as designed.

## Next Steps

1. **Fix IAP initialization.** Call `await IAPService.instance.initialize()` in `main()` before `runApp()` so premium state is restored on cold start. Without this, paying users see free-tier limits every time they reopen the app.
2. **Delete dead code.** Remove `lib/{core` (brace-expansion directory tree) and `lib/features/spellbook/domain/entities/spell.dart` (unused stale entity). These are confusing scaffolding leftovers.
3. **Rewrite ARCHITECTURE.md.** Replace the Expo/React Native/Zustand/expo-sqlite references with Flutter/Provider/sqflite. Update the schema section to match the implemented `DatabaseHelper._onCreate` tables. Remove `cast_history` references or implement the table.
4. **Fix ARCHITECTURE.md test references.** Replace "Jest / Node" in TEST-PLAN.md with `flutter_test` / `flutter test`.
5. **Align Obscura behavior.** Either update `SpellExecutor._toggleBrightness` to actually toggle OS dark mode (requires platform channel on iOS), or update SPEC.md and TEST-CASES.md to describe a brightness toggle instead of dark mode.
6. **Add iOS notification setup.** Add `DarwinInitializationSettings` to `SpellExecutor.initNotifications()` so Tempus timer notifications work on iPhone.
7. **Implement real fuzzy matching.** Add Levenshtein distance or similar edit-distance logic in `CastProvider` to handle common transcription errors (e.g., "ilumina" matching "illumina"). The current first-word fallback is insufficient.
8. **Add unit and integration tests.** Priority targets: `DatabaseHelper` CRUD, `CastProvider` spell matching logic, `SpellProvider` import/export, `IAPService` purchase-stream handling (mockable via `InAppPurchase` test stubs).
9. **Build the onboarding flow.** Implement the Welcome Screen and microphone permission modal described in UI-UX-SPEC sections 4.1.
10. **Plan the home screen widget.** FR-034 is a high-priority requirement. Investigate `home_widget` Flutter package or native WidgetKit/Android widget implementation for launching the listening state without opening the app.
