# Voice Spell Test Plan

**Document:** TEST-PLAN.md  
**Product:** Voice Spell Utility  
**Publisher:** Heldig Lab  
**Source of Truth:** [REQUIREMENTS.md](./REQUIREMENTS.md)  
**Related Documents:** [ARCHITECTURE.md](./ARCHITECTURE.md), [NON-FUNCTIONAL-REQUIREMENTS.md](./NON-FUNCTIONAL-REQUIREMENTS.md)

## 1. Quality Strategy

Voice Spell relies entirely on on-device transcription models. Our QA strategy focuses heavily on **Accuracy under varied accents/environments** and **Latency** (ensuring the OS action triggers instantly after the spell is spoken).

### 1.1 Testing Tiers
- **Unit Tests:** Validating the Levenshtein distance/string matching logic for fuzzy matching.
- **Integration Tests:** SQLite read/writes, App-to-OS Intent bridging.
- **E2E Tests:** Complete flows (Speak -> Transcribe -> Match -> Execute).
- **Manual QA:** Background noise resistance, lock screen widget testing.

---

## 2. Test Environments

| Environment | Description |
|---|---|
| **Jest / Node** | Headless unit testing for the string matching logic. |
| **iOS Simulator** | Limited value. Siri/Speech framework cannot be fully tested here. |
| **Physical iOS Device** | iPhone 13 (or newer) - **Critical** for testing on-device `SFSpeechRecognizer` constraints. |
| **Physical Android Device** | Samsung Galaxy S21 (or newer) - **Critical** for testing `SpeechRecognizer` offline availability and OS Intents. |

---

## 3. Core Test Scenarios

### 3.1 Speech Recognition (Offline)
- Validate that the app correctly transcribes "Illumina" and "Obscura" in Airplane Mode.
- Validate that the app rejects commands completely if they don't match the database (no false positives).
- Validate the "Fizzle" haptic triggers on a failed command.

### 3.2 OS Action Execution
- Validate that "Illumina" successfully toggles the native OS flashlight.
- Validate that "Tempus" successfully starts a 5-minute system timer.
- Validate that a custom spell correctly launches an external app via URL scheme (e.g., Spotify).

### 3.3 Premium & Monetization
- Verify that a free user cannot add a 6th spell.
- Verify that renaming an existing spell triggers the $3.99 Paywall for a free user.
- Mock a successful purchase and verify the premium state is saved locally.

### 3.4 Data Privacy & Erasure
- Monitor network traffic (Charles Proxy) to ensure absolutely zero audio data is sent to external servers.
- Verify that exporting JSON works correctly and contains the spellbook schema.
- Verify that "Reset to Defaults" clears the SQLite database of custom entries.
