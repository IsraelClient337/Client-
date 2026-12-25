# Lunaris FPS — audio assets

The downloaded sound library is mirrored from GitHub repositories that retain Kenney's original CC0 license files. The source packs are credited to Kenney and are free to reuse under CC0 1.0.

| Pack | Count in mirror | In-game purpose | Source |
|---|---:|---|---|
| Kenney UI Audio | 50 | Menu clicks, switches, confirmations | https://github.com/Calinou/kenney-ui-audio |
| Kenney Impact Sounds | 130 | Impacts, punches, footsteps | https://kenney.nl/assets/impact-sounds |
| Kenney RPG Audio | 52 | Foley and movement | https://kenney.nl/assets/rpg-audio |
| Kenney Sci-Fi Sounds | 73 | Lasers, energy shots and effects | https://kenney.nl/assets/sci-fi-sounds |

The combat mirror and its original license files are at https://github.com/GeorgeQLe/assets-sfx-combat. The UI mirror includes its CC0 license at https://github.com/Calinou/kenney-ui-audio/blob/master/LICENSE.txt.

The downloader copies the sound files into `assets/audio/` and the corresponding license notes into `assets/licenses/`. GitHub Actions packages the downloaded `assets/` folder as the `lunaris-game-assets` artifact after successful Godot import validation.
