# Voice Spell Non-Functional Requirements

**Document:** NON-FUNCTIONAL-REQUIREMENTS.md  
**Product:** Voice Spell Utility  
**Publisher:** Heldig Lab  
**Source of Truth:** [SPEC.md](./SPEC.md)  
**Related Documents:** [ARCHITECTURE.md](./ARCHITECTURE.md), [REQUIREMENTS.md](./REQUIREMENTS.md)

## Purpose

This document defines the quality attributes, constraints, and operational standards for the Voice Spell app. It strictly enforces the "Zero Backend" rule to ensure absolute privacy for voice data.

---

## 1. Privacy & Security (NFR-100)

| ID | Requirement | Metric / Standard |
|---|---|---|
| NFR-101 | **Zero-Knowledge Architecture** | No audio recordings or transcribed text shall be transmitted to Heldig Lab or any 3rd party analytics provider. |
| NFR-102 | **No Identity Anchor** | The system shall not require email, phone, or social login. The app is completely anonymous. |
| NFR-103 | **Data At Rest** | The local SQLite database containing custom spell phrases and actions shall be stored in the app's protected sandbox directory. |
| NFR-104 | **Permissions** | The app shall only request Microphone and Speech Recognition permissions on the first launch, with a clear explanation that processing happens on-device. |

## 2. Performance & Efficiency (NFR-200)

| ID | Requirement | Metric / Standard |
|---|---|---|
| NFR-201 | **Cold Start Time** | App shall reach the interactable Spellbook dashboard in < 1.0 second. |
| NFR-202 | **Transcription Latency** | The on-device Speech-to-Text engine must process the audio stream and return the normalized string in < 300ms after the user stops speaking. |
| NFR-203 | **Execution Latency** | The total time from the user finishing the word (e.g., "Illumina") to the OS action occurring (Flashlight On) must be < 500ms to preserve the "magical" feel. |

## 3. Reliability & Availability (NFR-300)

| ID | Requirement | Metric / Standard |
|---|---|---|
| NFR-301 | **Offline Autonomy** | 100% of the application's core logic (Speech Recognition, Match Resolution, OS Intent Execution) must remain functional without an internet connection. |
| NFR-302 | **OS Fallback** | If an OS action (like Flashlight) is blocked by another app (e.g., Camera in use), the app must gracefully fail with a "Fizzle" haptic and not crash. |

## 4. Usability & Accessibility (NFR-400)

| ID | Requirement | Metric / Standard |
|---|---|---|
| NFR-401 | **Calm "Magic" UX** | The interface must avoid cartoonish or childish fantasy tropes. The design should feel like a premium, modern utility app with subtle magical undertones (e.g., smooth gradients, crisp haptics). |
| NFR-402 | **VoiceOver/TalkBack** | The app must be fully navigable by visually impaired users, as voice commands are a major accessibility benefit. |
| NFR-403 | **Widget Access** | The core "Listening" state must be accessible via an OS Home Screen Widget or Lock Screen shortcut to avoid friction. |

## 5. Monetization Constraint (NFR-500)

| ID | Requirement | Metric / Standard |
|---|---|---|
| NFR-501 | **Freemium One-Time Paid App** | The app shall be free to download with a $3.99 In-App Purchase to unlock the Premium tier (Custom Spells, 20+ Limit). |
| NFR-502 | **No Subscriptions** | No recurring subscriptions or RevenueCat integrations shall exist in the codebase. Apple/Google native receipt validation is sufficient for a simple boolean unlock. |
| NFR-503 | **No Ads** | No ad SDKs (AdMob, Google Mobile Ads) shall be included in the binary. |
