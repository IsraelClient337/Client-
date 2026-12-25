# Lunaris FPS — visual and gameplay direction

Lunaris is an original mobile tactical FPS inspired by the pacing and readability of competitive bomb-defusal shooters. It must not copy Counter-Strike 2 branding, maps, weapon skins, sounds, UI, or proprietary assets.

## Target experience
- First-person tactical gunplay with deliberate movement, recoil, reloads, weapon switching, and readable hit feedback.
- Competitive round structure: attacker/defender roles, bomb plant/defuse objective, round timer, economy and buy phase.
- Original compact urban, industrial and training maps with clear lanes, cover, sightlines and callout locations.
- Distinct original weapon set: rifle, sidearm, SMG, shotgun and precision rifle.
- Animated, rigged player and bot characters; original tactical uniforms and weapon handling.
- Clean competitive HUD, crosshair customization, kill feed, team/round status and mobile-friendly controls.

## Android performance target
Primary target: Tecno Spark 40 Pro Plus, aiming for 80–90 FPS where thermals and scene complexity permit. This is a target, not a guarantee; it must be profiled on the actual device.

Current mobile baseline:
- Godot Compatibility renderer.
- 90 FPS engine cap and 60 physics ticks per second.
- Dynamic/low-cost scene setup; directional sun shadows disabled.
- Keep draw calls, active lights, particles, physics bodies and bot AI budgets low.
- Add scalable Low/Medium/High presets, resolution scaling, LOD and occlusion after profiling.

## Important current status
The repository is still an early 3D prototype with primitive character geometry and one test arena. It is not yet visually equivalent to CS2. The next major work is licensed original environment/character/weapon assets, animation, tactical round systems, and device profiling.
