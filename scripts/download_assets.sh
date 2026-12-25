#!/usr/bin/env bash
set -euo pipefail

mkdir -p assets/models assets/licenses

# WRAD ARMS — rigged first-person arms, CC0 1.0.
curl -fL --retry 3 "https://raw.githubusercontent.com/wwwriks/wrad-arms/main/arms.glb" -o assets/models/arms.glb
curl -fL --retry 3 "https://raw.githubusercontent.com/wwwriks/wrad-arms/main/LICENSE" -o assets/licenses/WRAD-ARMS-LICENSE.txt

# Light machine gun model — CC0 1.0, 3DAssets.dev.
curl -fL --retry 3 "https://cdn.3dassets.dev/assets/19440/v1/model.glb" -o assets/models/rifle.glb
cat > assets/licenses/3DASSETS-LMG.txt <<'EOF'
Asset: Light machine gun — FPS Guns and Shooting Range
Source: https://3dassets.dev/assets/fps-weapon-set-and-firing-range-lmg-d458abb4
Model: https://cdn.3dassets.dev/assets/19440/v1/model.glb
License: CC0 1.0 Universal
The model is included as a game asset under its stated CC0 license.
EOF

test -s assets/models/arms.glb
test -s assets/models/rifle.glb

# Kenney City Kit Suburban + City Kit Roads — CC0, selected lightweight GLB models.
# Source collection: https://github.com/petroulacl/fps-buildings-env-kit
mkdir -p assets/maps
BASE="https://raw.githubusercontent.com/petroulacl/fps-buildings-env-kit/main"
BUILDINGS="$BASE/buildings/kenney-city-kit-suburban/Models/GLB%20format"
ROADS="$BASE/props/kenney-city-kit-roads/Models/GLB%20format"
for model in building-type-a building-type-d building-type-g building-type-j tree-large tree-small; do
  curl -fL --retry 3 "$BUILDINGS/$model.glb" -o "assets/maps/$model.glb"
done
for model in construction-barrier road-straight road-crossroad light-square; do
  curl -fL --retry 3 "$ROADS/$model.glb" -o "assets/maps/$model.glb"
done
curl -fL --retry 3 "$BASE/buildings/kenney-city-kit-suburban/License.txt" -o assets/licenses/KENNEY-CITY-KIT-LICENSE.txt
test -s assets/maps/building-type-a.glb
test -s assets/maps/tree-large.glb
test -s assets/maps/construction-barrier.glb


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
