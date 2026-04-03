# Voice Spell UI/UX Specification

**Document:** UI-UX-SPEC.md  
**Product:** Voice Spell Utility  
**Publisher:** Heldig Lab  
**Source of Truth:** [SPEC.md](./SPEC.md)  
**Related Documents:** [ARCHITECTURE.md](./ARCHITECTURE.md), [REQUIREMENTS.md](./REQUIREMENTS.md)

## 1. Design Philosophy

Voice Spell's user interface is built for speed and delight.

- **Speed:** The app must open and be ready to listen immediately. The core action ("Cast") is prominent.
- **Delight:** The visual language uses smooth, ethereal animations (blur, glows) to represent the "magic" without feeling like a children's game. It should feel like a premium, modern utility.
- **Trust (Zero-Backend):** No accounts, no sign-ins, no "upgrade to Pro" subscriptions.

---

## 2. Visual Identity

### 2.1 Color Palette

| Name | Hex Code | Usage |
|---|---|---|
| **Primary (Aura)** | `#8E2DE2` to `#4A00E0` | The primary gradient used for the "Listening" state and main buttons |
| **Success (Glow)**| `#00FFA3` | Brief border flash on successful spell match |
| **Fizzle (Dim)** | `#E74C3C` | Brief dull red pulse on unrecognized command |
| **Background (Dark)** | `#0D0E15` | The app uses a deep space dark theme natively to enhance the glowing elements |
| **Surface (Dark)** | `#1A1C29` | Cards, spell list items |
| **Text (Primary)** | `#FFFFFF` | Main headings, large numbers |

### 2.2 Typography

- **Headings:** System Serif (e.g., Apple New York / Roboto Serif) - For the spell names (e.g., *Illumina*) to give them weight and character.
- **Body:** System Sans-Serif - Regular for utility descriptions and settings.

---

## 3. Motion & Interaction

### 3.1 Gesture Language
- **Long Press "Cast":** Immediate listening. Release to execute. (Walkie-talkie style).
- **Tap "Cast":** Toggle listening mode on/off.
- **Swipe to Delete:** Remove a custom spell from the Spellbook.

### 3.2 Transitions
- **The Listening State:** When the mic is active, the central "Cast" button expands into a smooth, animated, glowing aura that responds slightly to voice volume.
- **Screen Transitions:** Standard horizontal slides.

---

## 4. Screen Specifications (Vibecodable 5-Screen Architecture)

### 4.1 Onboarding
- **Welcome Screen:** Large, elegant serif typography: "Turn your phone into a spellbook." A single primary button: "Learn your first spell".
- **Permission Modal:** A clear, non-intrusive modal explaining that "Your voice never leaves this device."

### 4.2 Spellbook Dashboard (Home)
- **Top Area:** A greeting (e.g., "Ready, caster.") and a prominent settings icon.
- **Middle Area:** A vertically scrolling list of the user's active spells. Each card shows the trigger phrase in serif (e.g., *Obscura*) and the mapped action in sans-serif (e.g., Toggle Dark Mode).
- **FAB (Floating Action Button):** A massive, glowing gradient circle in the bottom center with a microphone or spark icon. This is the "Cast" button.

### 4.3 Spell Detail / Edit Modal
- **Form Layout:** Clean inputs. "Trigger Phrase" (Text Input), "Action" (Dropdown selector of OS Intents/Shortcuts), and "Test Spell" button.
- **Premium Lock:** If a free user attempts to edit the phrase, a padlock icon appears, triggering the Premium upgrade modal.

### 4.4 Premium Upgrade Modal
- **Visuals:** A full-screen sheet with a subtle gradient background.
- **Copy:** "Expand your spellbook. Create unlimited custom spells and rename defaults for $3.99. Paid once, yours forever."
- **Actions:** Large "Unlock Premium" button and a subtle "Restore Purchase" link.

### 4.5 Settings
- **List Layout:** Clean, standard native list.
- **Sections:**
  - Preferences: Haptic Feedback toggle, Audio Feedback toggle.
  - Data Management: Export Spellbook (JSON), Import Spellbook, Reset to Defaults.
  - About: Version, Privacy Policy.

---

## Error & Edge States

- **Empty spellbook:** "Your spellbook is ready. Tap a spell to learn the incantation, then try casting it." Shown on the Spellbook Dashboard when no spells are active. The Cast FAB remains visible but pulses gently to invite interaction.
- **Microphone permission denied:** Full-screen prompt replacing the dashboard: "Voice Spell needs microphone access to hear your spells. Tap to enable in Settings." A primary "Open Settings" button links to the system permissions page. The Cast button is disabled and dimmed.
- **Speech not recognized:** The wand/aura animation fizzles with a brief dull red pulse (`#E74C3C`). Message appears briefly: "Didn't catch that. Try speaking clearly and closer to the phone." The app returns to the ready state automatically after 2 seconds.
- **Unknown word spoken:** "That's not in your spellbook. Check your spell list or create a custom spell (Premium)." The "Premium" text is a tappable link that opens the Premium Upgrade Modal for free users.
- **Action failed (e.g., flashlight already on):** Graceful acknowledgment instead of an error. Example: "Illumina is already active." The success glow still plays briefly to confirm the spell was recognized, even though no state change occurred.
- **Rapid casting cooldown:** If the user speaks faster than actions can complete, spells are queued. A brief "Casting..." indicator appears below the Cast button showing a small queue count. Actions execute sequentially with minimal delay between them.
- **Premium paywall:** "Your spellbook has room for more. Unlock 20+ spells and custom creation for $3.99." Triggered when a free user tries to create a custom spell or edit a trigger phrase. Uses the existing Premium Upgrade Modal style.
- **Offline mode:** No functional change -- all speech recognition is on-device. A small "Offline" chip appears in the top corner of the dashboard for awareness only. No degraded functionality or warning dialogs.
