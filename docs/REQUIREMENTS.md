# Voice Spell Requirements

**Document:** REQUIREMENTS.md  
**Product:** Voice Spell Utility  
**Publisher:** Heldig Lab  
**Source of Truth:** [SPEC.md](./SPEC.md)  
**Related Documents:** [ARCHITECTURE.md](./ARCHITECTURE.md), [NON-FUNCTIONAL-REQUIREMENTS.md](./NON-FUNCTIONAL-REQUIREMENTS.md)

## Purpose

This document enumerates the functional requirements (FR) and high-level non-functional requirements (NFR) for the Voice Spell Utility launch (v1.0). The overriding constraint for all requirements is that **the app uses a freemium one-time purchase model with absolutely no subscriptions, ads, or backend infrastructure.**

---

## 1. Functional Requirements

### 1.1 Core Interaction (The Spell Loop) (FR-001 to FR-010)

| ID | Requirement | Priority |
|---|---|---|
| FR-001 | The system shall provide a large, easily accessible "Cast" button to initiate voice listening. | High |
| FR-002 | The system shall utilize on-device Speech-to-Text APIs to transcribe the user's voice command in real-time. | High |
| FR-003 | The system shall match the transcribed text against a local SQLite database of mapped "Spells". | High |
| FR-004 | Upon a successful match, the system shall trigger the mapped OS-level action (e.g., toggle flashlight). | High |
| FR-005 | The system shall provide distinct haptic feedback for "Spell Cast Success" vs "Spell Fizzled" (unrecognized command). | High |

### 1.2 The Starter Spellbook (Free Tier) (FR-011 to FR-020)

| ID | Requirement | Priority |
|---|---|---|
| FR-011 | The system shall provide a pre-configured "Starter Spellbook" containing up to 5 default spells. | High |
| FR-012 | The Starter Spellbook shall include "Illumina" mapped to toggling the device Flashlight. | High |
| FR-013 | The Starter Spellbook shall include "Obscura" mapped to toggling device Dark/Light mode. | High |
| FR-014 | The Starter Spellbook shall include "Tempus" mapped to starting a 5-minute OS timer. | High |
| FR-015 | Free tier users shall be able to use the 5 default spells infinitely without encountering a paywall. | High |

### 1.3 Premium Customization (FR-021 to FR-030)

| ID | Requirement | Priority |
|---|---|---|
| FR-021 | The system shall allow users to purchase "Premium" via a one-time In-App Purchase ($3.99). | High |
| FR-022 | The system shall expand the spell limit to 20+ active spells for Premium users. | High |
| FR-023 | The system shall allow Premium users to rename the trigger phrases for existing spells. | High |
| FR-024 | The system shall allow Premium users to create custom spells by mapping a unique phrase to an Apple Shortcut or Android Intent URL. | High |
| FR-025 | The system shall present a "Soft Paywall" when a free user attempts to edit a spell name or exceed the 5-spell limit. | High |

### 1.4 Spell Management & UI (FR-031 to FR-040)

| ID | Requirement | Priority |
|---|---|---|
| FR-031 | The system shall display a scrollable "Spellbook" list view showing all active spells and their mapped actions. | High |
| FR-032 | The system shall provide a visual "Listening" state (e.g., an animated magical aura or soundwave) while the microphone is active. | High |
| FR-033 | The system shall allow users to delete custom spells. Default spells can be disabled but not permanently deleted. | Medium |
| FR-034 | The system shall provide an OS Home Screen Widget to instantly trigger the "Listening" state without opening the main app UI. | High |

### 1.5 Export & Data (FR-041 to FR-050)

| ID | Requirement | Priority |
|---|---|---|
| FR-041 | The system shall allow the user to export their custom Spellbook database as a JSON file. | High |
| FR-042 | The system shall allow the user to import a JSON file to restore their custom spells on a new device. | High |
| FR-043 | The system shall provide a "Reset to Starter Spellbook" button to wipe custom mappings. | High |

---

## 2. Non-Functional Requirements (High-Level)

| ID | Category | Requirement |
|---|---|---|
| NFR-001 | **Privacy** | **Zero-Backend:** No audio recordings or transcripts shall ever be saved, logged, or transmitted to any server. |
| NFR-002 | **Monetization** | The app shall be a Freemium app with a one-time $3.99 upgrade. No recurring subscriptions or ads shall exist. |
| NFR-003 | **Offline** | The core speech recognition engine must be configured to work completely offline (Airplane Mode). |
| NFR-004 | **Accessibility** | The UI must support VoiceOver/TalkBack, allowing visually impaired users to use the app as a primary accessibility tool. |
| NFR-005 | **Latency** | The time from finishing the spoken word to the OS action triggering must be < 500ms to maintain the "magical" feel. |
