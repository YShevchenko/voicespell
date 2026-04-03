#!/bin/bash
# Script to generate Voice Spell UI designs using Google Stitch
# Requires gcloud application-default credentials

set -e

WORK_DIR="/Users/yts/lab/planned/voice-spell/docs/stitch-designs"
mkdir -p "$WORK_DIR"
LOG_FILE="$WORK_DIR/generation.log"

echo "Starting Stitch Generation for Voice Spell..." > "$LOG_FILE"

# Get Token
TOKEN=$(gcloud auth application-default print-access-token)
export STITCH_ACCESS_TOKEN=$TOKEN
export GOOGLE_CLOUD_PROJECT=lab-apps-490222

export PATH="/opt/homebrew/bin:$PATH"

# 1. Create Project
echo "Creating project..." | tee -a "$LOG_FILE"
PROJECT_JSON=$(stitch-mcp tool create_project -d '{"title": "Voice Spell - Vibecodable"}' -o json)
PROJECT_ID=$(echo "$PROJECT_JSON" | grep -o '"name":"projects/[^"]*' | cut -d'/' -f2 | head -1)

echo "Project ID: $PROJECT_ID" | tee -a "$LOG_FILE"

if [ -z "$PROJECT_ID" ]; then
  echo "Failed to create project." | tee -a "$LOG_FILE"
  exit 1
fi

# Define prompts
declare -a PROMPTS=(
  "Mobile app onboarding screen for a voice command app. Dark theme with a deep space aesthetic. Large, elegant serif typography reading 'Turn your phone into a spellbook'. Below it, a single prominent primary button with a purple glowing gradient that says 'Learn your first spell'. Minimalist and premium."
  "Mobile app dashboard for a voice spell app. Deep dark theme. Top area has a subtle greeting 'Ready, caster.' Below is a vertically scrolling list of active spells. Each card shows the trigger phrase in a serif font (e.g., 'Obscura') and the action in sans-serif (e.g., 'Toggle Dark Mode'). In the bottom center, a massive, glowing purple gradient circular floating action button with a spark icon for 'Cast'."
  "Mobile app spell detail and edit modal. Dark theme. Clean inputs for 'Trigger Phrase' (Text Input) and 'Action' (Dropdown selector). A prominent 'Test Spell' button. A small padlock icon appears next to the 'Trigger Phrase' input indicating it is a premium feature."
  "Mobile app premium upgrade paywall modal. Full screen sheet with a subtle dark gradient background. Text reads: 'Expand your spellbook. Create unlimited custom spells and rename defaults for $3.99. Paid once, yours forever.' A large 'Unlock Premium' button and a subtle 'Restore Purchase' link."
  "Mobile app settings screen. Dark theme, clean native list layout. Sections include 'Preferences' with toggles for 'Haptic Feedback' and 'Audio Feedback'. 'Data Management' with buttons for 'Export Spellbook (JSON)', 'Import Spellbook', and 'Reset to Defaults'. Minimalist and legible."
)

declare -a FILENAMES=(
  "01_Onboarding"
  "02_Dashboard"
  "03_SpellDetail"
  "04_PremiumPaywall"
  "05_Settings"
)

# 2. Generate Screens
for i in "${!PROMPTS[@]}"; do
  export STITCH_ACCESS_TOKEN=$(gcloud auth application-default print-access-token)
  PROMPT="${PROMPTS[$i]}"
  FILENAME="${FILENAMES[$i]}"
  
  echo "Generating Screen $((i+1))/5: $FILENAME..." | tee -a "$LOG_FILE"
  
  SCREEN_JSON=$(stitch-mcp tool generate_screen_from_text -d "{\"projectId\": \"$PROJECT_ID\", \"prompt\": \"$PROMPT\"}" -o json || true)
  SCREEN_ID=$(echo "$SCREEN_JSON" | grep -o '"name":"projects/[^"]*/screens/[^"]*' | cut -d'/' -f4 | head -1)
  
  if [ -n "$SCREEN_ID" ]; then
    echo "  Success! Screen ID: $SCREEN_ID" | tee -a "$LOG_FILE"
    echo "  Fetching HTML..." | tee -a "$LOG_FILE"
    CODE_JSON=$(stitch-mcp tool get_screen_code -d "{\"projectId\": \"$PROJECT_ID\", \"screenId\": \"$SCREEN_ID\"}" -o json || true)
    echo "$CODE_JSON" > "$WORK_DIR/$FILENAME.json"
    echo "  Saved to $FILENAME.json" | tee -a "$LOG_FILE"
  else
    echo "  Failed to generate screen. Response: $SCREEN_JSON" | tee -a "$LOG_FILE"
  fi
done

echo "All generation tasks completed!" | tee -a "$LOG_FILE"