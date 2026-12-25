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

# Kenney CC0 audio libraries (OGG/WAV), unpacked during CI.
mkdir -p assets/audio
fetch_audio_pack() {
  pack="$1"
  url="$2"
  archive="/tmp/lunaris-$pack.zip"
  target="assets/audio/$pack"
  mkdir -p "$target"
  curl -fL --retry 3 "$url" -o "$archive"
  unzip -oq "$archive" -d "$target"
  rm -f "$archive"
  find "$target" -type f | grep -Ei '\.(ogg|wav)$' | grep -q .
}
fetch_audio_pack "ui-audio" "https://kenney.nl/media/pages/assets/ui-audio/490d233f68-1677590494/kenney_ui-audio.zip"
fetch_audio_pack "interface-sounds" "https://kenney.nl/media/pages/assets/interface-sounds/fa43c1dd4d-1677589452/kenney_interface-sounds.zip"
fetch_audio_pack "impact-sounds" "https://kenney.nl/media/pages/assets/impact-sounds/87b4ddecda-1677589768/kenney_impact-sounds.zip"
fetch_audio_pack "sci-fi-sounds" "https://kenney.nl/media/pages/assets/sci-fi-sounds/6b296f9ecf-1677589334/kenney_sci-fi-sounds.zip"
fetch_audio_pack "digital-audio" "https://kenney.nl/media/pages/assets/digital-audio/216eac4753-1677590265/kenney_digital-audio.zip"
fetch_audio_pack "rpg-audio" "https://kenney.nl/media/pages/assets/rpg-audio/8e99002d76-1677590336/kenney_rpg-audio.zip"
fetch_audio_pack "music-jingles" "https://kenney.nl/media/pages/assets/music-jingles/f37e530b9e-1677590399/kenney_music-jingles.zip"

cat > assets/licenses/KENNEY-AUDIO-LICENSE.txt <<'EOF'
Audio packs downloaded from Kenney.nl:
- ui-audio
- interface-sounds
- impact-sounds
- sci-fi-sounds
- digital-audio
- rpg-audio
- music-jingles

The official Kenney asset pages identify these packs as Creative Commons CC0.
See AUDIO_ASSETS.md and the official pack pages for source links and current terms.
EOF
