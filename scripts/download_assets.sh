#!/usr/bin/env bash
set -euo pipefail

mkdir -p assets/models assets/licenses

# WRAD ARMS — rigged first-person arms, CC0 1.0.
curl -fL --retry 3 "https://raw.githubusercontent.com/wwwriks/wrad-arms/main/arms.glb" -o assets/models/arms.glb
curl -fL --retry 3 "https://raw.githubusercontent.com/wwwriks/wrad-arms/main/LICENSE" -o assets/licenses/WRAD-ARMS-LICENSE.txt

# The prototype uses a procedural fallback rifle until a Godot 4.3-compatible
# model is selected. Skip GLBs with unsupported extensions or missing textures.

# CC0 audio mirrors hosted on GitHub (Kenney source packs).
# Kenney UI Audio is packaged for Godot; combat mirror contains impact,
# RPG Foley and sci-fi weapon/energy effects with original license files.
mkdir -p assets/audio/ui-audio assets/audio/impact-sounds assets/audio/rpg-audio assets/audio/sci-fi-sounds
git clone --depth 1 https://github.com/Calinou/kenney-ui-audio.git /tmp/kenney-ui-audio
cp -a /tmp/kenney-ui-audio/addons/kenney_ui_audio/. assets/audio/ui-audio/
cp /tmp/kenney-ui-audio/LICENSE.txt assets/licenses/KENNEY-UI-AUDIO-LICENSE.txt

git clone --depth 1 https://github.com/GeorgeQLe/assets-sfx-combat.git /tmp/kenney-combat-audio
cp -a /tmp/kenney-combat-audio/assets/kenney/impact-sounds/. assets/audio/impact-sounds/
cp -a /tmp/kenney-combat-audio/assets/kenney/rpg-audio/. assets/audio/rpg-audio/
cp -a /tmp/kenney-combat-audio/assets/kenney/sci-fi-sounds/. assets/audio/sci-fi-sounds/
cp /tmp/kenney-combat-audio/LICENSES/kenney-impact-sounds-license.txt assets/licenses/
cp /tmp/kenney-combat-audio/LICENSES/kenney-rpg-audio-license.txt assets/licenses/
cp /tmp/kenney-combat-audio/LICENSES/kenney-sci-fi-sounds-license.txt assets/licenses/

find assets/audio -type f \( -iname '*.ogg' -o -iname '*.wav' \) -print -quit | grep -q .
cat > assets/licenses/KENNEY-AUDIO-LICENSE.txt <<'EOF'
Kenney audio packs mirrored from:
- https://github.com/Calinou/kenney-ui-audio
- https://github.com/GeorgeQLe/assets-sfx-combat

Original sources: Kenney.nl. The included original license files identify the
assets as Creative Commons Zero (CC0 1.0). See AUDIO_ASSETS.md.
EOF
