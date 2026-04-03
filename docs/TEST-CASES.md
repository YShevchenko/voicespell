# Voice Spell Detailed Test Cases

**Document:** TEST-CASES.md  
**Product:** Voice Spell Utility  
**Publisher:** Heldig Lab  
**Source of Truth:** [REQUIREMENTS.md](./REQUIREMENTS.md)  
**Related Documents:** [TEST-PLAN.md](./TEST-PLAN.md)

## Purpose

This document provides step-by-step test cases for Voice Spell. It focuses on validating the core speech recognition loop, OS-level intent bridging, and the $3.99 premium logic.

---

## 1. The Core Loop (Offline Speech) (TC-100)

### TC-101: Default Spell (Flashlight)
**Objective:** Verify that speech-to-intent works offline.
1. Enable Airplane Mode (Wi-Fi and Cellular off).
2. Launch the app and tap the main "Cast" button.
3. Speak the word "Illumina" clearly.
4. **Expected Result:** The glowing "Listening" aura pulses green (success), plays a subtle success haptic, and the phone's physical flashlight turns on immediately (< 500ms).

### TC-102: Spell Fizzle (Unrecognized Command)
**Objective:** Verify graceful failure for unknown words.
1. Tap the "Cast" button.
2. Speak the word "Avada Kedavra" (a spell not in the DB).
3. **Expected Result:** The glowing aura flashes a dim red, plays a dull "fizzle" haptic, and returns to the default state. No disruptive pop-ups appear.

---

## 2. Premium Paywall & Customization (TC-200)

### TC-201: Freemium Limit Reached
**Objective:** Verify the free tier ceiling.
1. Open the "Add Spell" modal.
2. Attempt to add a 6th custom spell (e.g., "Muto" for Mute Volume).
3. Tap "Save".
4. **Expected Result:** The save fails, and the Premium Upgrade modal slides up presenting the $3.99 one-time purchase option.

### TC-202: Rename Default Spell (Locked)
**Objective:** Verify free users cannot rename default spells without upgrading.
1. Open the "Illumina" spell detail.
2. Tap the "Trigger Phrase" text input.
3. **Expected Result:** The Premium Upgrade modal slides up. The input remains focused but uneditable until unlocked.

---

## 3. Data & Privacy (TC-300)

### TC-301: Local Data Wipe
**Objective:** Verify that "Reset to Defaults" wipes custom data.
1. (Premium required) Add a custom spell "Lumos" mapped to Flashlight.
2. Verify "Lumos" works.
3. Navigate to Settings > "Reset to Defaults". Confirm.
4. Attempt to cast "Lumos".
5. **Expected Result:** The spell fizzles (fails). The Spellbook list only shows the 5 original default spells.

---

## 4. Default Spell Verification (TC-100 continued)

### TC-103: Default Spell — Flashlight ("Illumina")
**Objective:** Verify the "Illumina" spell activates the flashlight within latency requirements.
1. Ensure the device flashlight is OFF.
2. Tap the "Cast" button.
3. Speak "Illumina" clearly.
4. **Expected Result:** The listening aura pulses green (success), a success haptic fires, and the device's physical flashlight turns ON within 500ms of finishing the spoken word. Speaking "Illumina" again toggles the flashlight OFF.

### TC-104: Default Spell — Dark Mode Toggle ("Obscura")
**Objective:** Verify the "Obscura" spell toggles Dark/Light mode.
1. Note the current device appearance mode (e.g., Light Mode).
2. Tap the "Cast" button.
3. Speak "Obscura" clearly.
4. **Expected Result:** The listening aura pulses green, a success haptic fires, and the device toggles from Light Mode to Dark Mode (or vice versa). The app UI and system UI both reflect the change.

### TC-105: Default Spell — Timer ("Tempus")
**Objective:** Verify the "Tempus" spell starts a 5-minute timer.
1. Tap the "Cast" button.
2. Speak "Tempus" clearly.
3. **Expected Result:** The listening aura pulses green, a success haptic fires, and a 5-minute OS timer starts. The user receives a notification or alarm when the timer completes. If a timer app is available on the device, the timer appears there.

---

## 5. Error Handling & Edge Cases (TC-100 continued)

### TC-106: Spell in Noisy Environment — Graceful Failure
**Objective:** Verify the app handles poor audio conditions gracefully.
1. Play loud background music or ambient noise (e.g., crowd noise).
2. Tap the "Cast" button.
3. Speak "Illumina" at a normal volume (not shouting).
4. **Expected Result:** If the speech engine cannot confidently transcribe the word, the aura flashes dim red with a "fizzle" haptic, and a brief "Didn't catch that" message appears on screen. No spell action is triggered. No crash or hang occurs. The app returns to the default ready state.

### TC-107: Completely Unrecognized Word — No Action
**Objective:** Verify that a clearly spoken but unmapped word produces appropriate feedback.
1. Tap the "Cast" button.
2. Speak the word "Refrigerator" clearly (a word not matching any spell).
3. **Expected Result:** The aura flashes dim red with a "fizzle" haptic. An "Unknown spell" message appears briefly. No OS action is triggered. The Spellbook does not change. The app returns to the default ready state within 2 seconds.

### TC-114: Rapid-Fire Casting — Three Spells in Quick Succession
**Objective:** Verify the app handles multiple sequential casts without queuing errors.
1. Tap "Cast" and speak "Illumina" (flashlight ON).
2. Immediately tap "Cast" again and speak "Tempus" (start timer).
3. Immediately tap "Cast" again and speak "Illumina" (flashlight OFF).
4. **Expected Result:** Each spell triggers its correct action in sequence. The flashlight turns ON, a 5-minute timer starts, then the flashlight turns OFF. Each cast produces its own success haptic and green aura animation. No spells are skipped or duplicated.

---

## 6. Premium Paywall & Customization (TC-200 continued)

### TC-208: Premium Gate — Add 6th Spell on Free Tier
**Objective:** Verify the freemium limit is enforced at exactly 5 custom spells.
1. (Free user) Ensure 5 spells are already in the Spellbook (the default set).
2. Open the "Add Spell" modal.
3. Attempt to add a 6th spell: Name "Silencio", Action "Mute Volume".
4. Tap "Save".
5. **Expected Result:** The save fails. The Premium Upgrade modal slides up presenting the $3.99 one-time purchase option. Dismissing the modal returns to the Spellbook with only 5 spells. The 6th spell is not saved.

### TC-209: Purchase Premium — Unlock All Spells
**Objective:** Verify the $3.99 purchase unlocks the full feature set.
1. (Free user) Trigger the Premium Upgrade modal (e.g., attempt to add a 6th spell).
2. Complete the $3.99 In-App Purchase via the App Store/Play Store sheet.
3. **Expected Result:** The modal dismisses with a success animation. The Spellbook now allows up to 20+ spells. The "Add Spell" modal allows saving the 6th spell. The "Trigger Phrase" inputs on default spells become editable. The Premium badge appears in Settings. No recurring charges appear.

### TC-210: Create Custom Spell with Custom Incantation and Action
**Objective:** Verify custom spell creation works end-to-end.
1. (Premium user) Open "Add Spell".
2. Enter Trigger Phrase: "Silencio". Map to Action: "Mute Volume" (or an Apple Shortcut / Android Intent URL).
3. Tap "Save".
4. Tap "Cast" and speak "Silencio".
5. **Expected Result:** The spell saves and appears in the Spellbook with the custom name and action. Speaking "Silencio" triggers the mapped action (volume mutes). The success aura and haptic play as expected.

### TC-211: Rename Default Spell — New Incantation Works
**Objective:** Verify that renaming a default spell updates speech recognition.
1. (Premium user) Open the "Illumina" spell detail.
2. Change the Trigger Phrase from "Illumina" to "Lumos".
3. Tap "Save".
4. Tap "Cast" and speak "Lumos".
5. **Expected Result:** The flashlight toggles successfully. Speaking the old word "Illumina" now results in a spell fizzle (unrecognized). The Spellbook shows "Lumos" as the trigger for the Flashlight action.

---

## 7. Permissions (TC-300 continued)

### TC-312: Microphone Permission Denied — Prompt Displayed
**Objective:** Verify the app handles missing microphone permission gracefully.
1. On first launch, deny the microphone permission prompt.
2. Tap the "Cast" button.
3. **Expected Result:** The app displays a clear message explaining that microphone access is required for spell casting, with a button to open the device's app permission settings. The "Cast" button does not initiate listening. No crash occurs. The Spellbook remains browsable.

---

## 8. Offline & Connectivity (TC-300 continued)

### TC-313: Airplane Mode — All Spells Work Offline
**Objective:** Verify that on-device speech recognition functions without any network.
1. Enable Airplane Mode (Wi-Fi and Cellular off).
2. Launch the app.
3. Cast "Illumina" (flashlight), "Obscura" (dark mode), and "Tempus" (timer).
4. **Expected Result:** All 3 spells recognize and trigger correctly. Latency remains < 500ms per spell. No error messages about connectivity appear. The on-device speech engine does not fall back to a network request.

---

## 9. Purchase Restoration (TC-200 continued)

### TC-215: Restore Purchases on New Device
**Objective:** Verify premium status transfers across devices.
1. (Premium purchased on Device A) Install the app on Device B using the same Apple ID / Google account.
2. Launch the app on Device B. Navigate to Settings > "Restore Purchases".
3. **Expected Result:** The app contacts the App Store / Play Store and verifies the prior purchase. Premium features unlock: spell limit increases to 20+, trigger phrase editing is enabled. Any custom spells from the local database on Device A are *not* restored (they are device-local), but the premium entitlement is active.
