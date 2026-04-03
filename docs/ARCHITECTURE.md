# Voice Spell Architecture

**Document:** ARCHITECTURE.md  
**Product:** Voice Spell Utility  
**Publisher:** Heldig Lab  
**Price:** Free (5 spells) / $3.99 Paid Upfront (Unlimited + Custom). No Subscriptions.  
**Source of Truth:** [SPEC.md](./SPEC.md)  
**Related Documents:** [REQUIREMENTS.md](./REQUIREMENTS.md), [NON-FUNCTIONAL-REQUIREMENTS.md](./NON-FUNCTIONAL-REQUIREMENTS.md)

## Purpose

This document defines the architecture for "Voice Spell". It covers:

- Expo / React Native app structure
- On-Device Speech Recognition
- OS-Level Intent/Shortcut execution
- Local SQLite data model for the Spellbook
- **The Zero-Backend Constraint**

## Architectural Principles & Competitive Edge

- **Strictly No Backend:** The app operates entirely offline. Voice data is processed exclusively on-device. There are no servers or cloud accounts.
- **Native OS Execution:** Spells trigger native OS actions (Flashlight, Dark Mode, Timers, Shortcuts/Intents) via Expo native modules.
- **Freemium One-Time:** The business model is a simple $3.99 App Store / Play Store In-App Purchase to unlock the Premium tier permanently. No RevenueCat subscriptions, no ads.
- **Zero-Latency Speech:** By relying on on-device transcription (e.g., Apple Speech framework, Android SpeechRecognizer), the "spellcasting" feels instantaneous.

## System Context

```mermaid
flowchart TD
    A[Expo / React Native App] --> B[Device Microphone]
    A --> C[On-Device Speech Recognition API]
    A --> D[SQLite - Local Spellbook]
    A --> E[OS Actions: Flashlight, Settings, Timers]
    A --> F[Apple Shortcuts / Android Intents]
    D --> G[spells table]
    D --> H[user_settings table]
```

## High-Level Component Model

### Client Layer

The client is an Expo-managed React Native app using:

- **React Navigation:** Stack navigation (Spellbook Home, Spell Detail, Settings).
- **Zustand:** Centralized state for listening status and premium entitlement.
- **SQLite (expo-sqlite):** Persistent storage for the user's custom spell mappings.
- **Expo Speech:** Native modules bridging to iOS `SFSpeechRecognizer` and Android `SpeechRecognizer` configured for on-device/offline mode.
- **Expo IntentLauncher / Linking:** For triggering deep OS actions.

### The "No Backend" Reality

There is absolutely no backend infrastructure.
- No analytics tracking that leaks voice data.
- No cloud processing for speech-to-text.
- Premium unlocking is managed via local device receipt validation (StoreKit/BillingClient).

## Data Model (SQLite)

### Core Tables

#### `spells`
- `id`: UUID (Primary Key)
- `trigger_phrase`: String (e.g., "Illumina")
- `action_type`: String (e.g., "FLASHLIGHT_TOGGLE", "SHORTCUT_RUN")
- `action_payload`: String (Optional data like timer duration or shortcut name)
- `is_custom`: Boolean
- `created_at`: Timestamp

#### `user_settings`
- `premium_unlocked`: Boolean
- `haptic_feedback`: Boolean
- `voice_feedback`: Boolean

### SQLite Schema

```sql
-- The Spellbook: each row maps a voice trigger phrase to an OS action
CREATE TABLE spells (
    id              TEXT PRIMARY KEY,                        -- UUID
    name            TEXT NOT NULL,                           -- display name, e.g. "Toggle Flashlight"
    incantation     TEXT NOT NULL,                           -- trigger phrase, e.g. "Illumina"
    action_type     TEXT NOT NULL,                           -- e.g. "FLASHLIGHT_TOGGLE", "SHORTCUT_RUN", "TIMER_START"
    action_params   TEXT,                                    -- JSON blob for action-specific data (duration, shortcut name, intent URI)
    is_custom       INTEGER NOT NULL DEFAULT 0,              -- 0 = starter spell, 1 = user-created (Premium)
    is_active       INTEGER NOT NULL DEFAULT 1,              -- 0/1 — disabled spells are skipped during matching
    sort_order      INTEGER NOT NULL DEFAULT 0,              -- user-defined display order in Spellbook list
    created_at      TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Key-value store for app preferences and premium state
CREATE TABLE user_settings (
    key             TEXT PRIMARY KEY,                        -- e.g. "premium_unlocked", "haptic_feedback", "voice_feedback", "theme"
    value           TEXT NOT NULL
);

-- Tracks every cast attempt for usage stats
CREATE TABLE cast_history (
    id              TEXT PRIMARY KEY,                        -- UUID
    spell_id        TEXT REFERENCES spells(id) ON DELETE SET NULL,  -- NULL if spell was deleted after cast
    success         INTEGER NOT NULL,                        -- 1 = matched & executed, 0 = fizzled
    timestamp       TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Indexes
CREATE INDEX idx_spells_active            ON spells(is_active);            -- filter active spells for matching
CREATE INDEX idx_cast_history_spell       ON cast_history(spell_id);
CREATE INDEX idx_cast_history_timestamp   ON cast_history(timestamp);      -- recent usage queries
```

## Processing Pipeline

### 1. Listening Phase
- User taps the "Cast" button or uses an OS widget to trigger listening.
- On-device speech recognition begins transcribing.

### 2. Match Resolution
- The transcribed string is normalized (lowercased, stripped of punctuation).
- The string is matched against the `trigger_phrase` column in the `spells` table.

### 3. Execution & Feedback
- If matched, the mapped `action_type` is executed via native modules.
- Haptic and optional audio feedback (a subtle "chime") confirms the spell was successful.
- If not matched, a subtle "fizzle" haptic indicates failure without intrusive error popups.
