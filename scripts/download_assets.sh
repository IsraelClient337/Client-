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
