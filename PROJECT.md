# Project: Startup Simulator v1.8.0 — Touret, Mole Antonelliana, Miniera Overhaul, OGR Alignment & Windows Release

## Architecture
Startup Simulator is built in **Godot Engine 4.3 Stable** (`GL Compatibility` renderer, `1280x720` stretch `canvas_items`, `project.godot` + `export_presets.cfg`).
Key subsystems for v1.8.0:
- **Core / Singletons (`scripts/core/`)**: `GameManager`, `EventBus`, `NeedsManager` (`apply_effects(hunger, energy)` clamped `[0, 100]`), `TechOpsManager` (extraction, upgrades, pickaxe ownership/equip state), `SaveManager`, `SoundManager` (44.1 kHz procedural `AudioStreamWAV` synthesizer), `DayNightController`.
- **World & Procedural Geometry (`scripts/world/`)**:
  - `VillageBuilder` (`village_builder.gd`) constructs Borgo San Carlo, Parco Valentino Ovest, Miniera Alpina · Val di Susa, Borgo Valdocco, Mercato Nord & Polo OGR, and Borgo Po / Lungo Po (ground `Y = 0.0`, OGR interior floor `Y = 0.04`).
  - `VillageProps` (`village_props.gd`) + `StyleMesh` (`style_mesh.gd`) + `VillageMaterials` (`village_materials.gd`) using `toon.gdshader`, `water_torino.gdshader`, `alpine_terrain.gdshader`, `sky_torino.gdshader`, and `char_pbr`.
  - `VillageCharacters` (`village_characters.gd`) loads MakeHuman `.glb` characters built by `tools/build_makehuman_characters.py` and drives procedural `AnimationPlayer` tracks (`Sit_Typing`, etc.).
  - `Interactable3D` (`interactable_3d.gd`), `TechOpsInteractable` (`tech_ops_interactable.gd`), `TouretInteractable` (new `touret_interactable.gd`), `WorldMapData` (`world_map_data.gd` — invariant `get_pois().size() == 20`).
- **Player & UI (`scripts/player/`, `scripts/ui/`)**: `PlayerController` (`player_character.tscn`: `Neck/Camera3D`, `InteractionRay` mask `3`, `BikeCockpit`, new `FirstPersonToolRig`), `HUD` (`hud.gd`), `InventoryMenu` (`inventory_menu.gd`).
- **Automated Tests & Visual QA (`tests/`, `scenes/`, `tools/`)**:
  - 7 core headless suites (`test_runner`, `needs_runner`, `v1_expansion_runner`, `v1_1_gameplay_runner`, `v1_2_overhaul_runner`, `v1_4_overhaul_runner`, `v1_5_post_ogr_runner`) + adversarial runners + new v1.8.0 4-Tier E2E Suite (`scenes/v1_8_e2e_runner.tscn` / `tests/v1_8_e2e_tests.gd`).
  - Visual screenshot QA via `xvfb-run` + `scenes/capture_runner.tscn` (`tools/capture_screenshot.gd`).
- **Windows Release Packaging (`build/`)**: `export_presets.cfg` (`"Windows Desktop"`, `x86_64`, `embed_pck=false`) → `build/StartupSimulator.exe`, `build/StartupSimulator.pck`, `build/README_PLAYABLE.txt`, `build/StartupSimulator_Windows_x86_64.zip`.

---

## Feature Inventory (v1.8.0 Scope)
Every feature from `ORIGINAL_REQUEST.md` and Step 0 Survey is assigned to an active milestone below (none unassigned).

| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Godot 4.3 & Windows Export Toolchain | Provision Godot 4.3 Stable Linux x86_64 (`/home/antigravity/bin/godot`) and `4.3.stable` export templates (`~/.local/share/godot/export_templates/4.3.stable/`), plus baseline test check. | M0 | Survey Explorer 3 |
| 2 | `toret.glb` Preprocessing & Headless Import | Decode `KHR_draco_mesh_compression`, convert `EXT_texture_webp` → PNG (`1024x1024`), decimate `293,737` tris → game-ready (~10k–20k tris), run `--headless --editor --quit` to generate `.import`, and verify exact local bounds + bull spout orientation. | M0 | Survey Explorer 1 & 3 |
| 3 | Touret Fountains Across Borghetti | Place 1 grounded (`Y=0.0`) Touret fountain in each of the 6 outdoor borghetti (`Borgo San Carlo`, `Parco Valentino`, `Miniera Alpina`, `Borgo Valdocco`, `Mercato Nord/OGR`, `Borgo Po`) clear of corridors/pedestrians, with `water_circles` map markers (keeping `get_pois().size() == 20`). | M1 | ORIGINAL_REQUEST, Survey Explorer 1 |
| 4 | Touret Flowing Water VFX & Drink SFX | Curved water jet (`water_torino.gdshader` `water_spray`) + catch basin (`water`) + active `CPUParticles3D` droplets aligned to the bull spout nozzle, plus procedural 44.1 kHz `SoundManager.play_drink_water()`. | M1 | ORIGINAL_REQUEST, Survey Explorer 1 |
| 5 | Touret Drink Interaction (+10 Energy) | `TouretInteractable` (`Interactable3D` layer 2 trigger + inner layer 1 collider) calling `NeedsManager.apply_effects(0.0, 10.0)` with `[0, 100]` clamp, full-energy guard, anti-spam cooldown, HUD prompt & toast notification. | M1 | ORIGINAL_REQUEST, Survey Explorer 1 |
| 6 | Distant Mole Antonelliana Landmark | Stylized ~68m `StyleMesh` Mole Antonelliana (`toon.gdshader` + night lantern/spire glow) across the Po River at `(44.0, 0.0, 140.0)` on extended non-floating southern ground (`Z` to `190.0`), visible in fog (`0.0038`) and `Camera3D.far=4000.0` from Turin streets day & night. | M1 | ORIGINAL_REQUEST, Survey Explorer 1 |
| 7 | Miniera Helmets Overhaul ("caschi") | Fix inverted triangle winding in `tools/build_makehuman_characters.py:add_lathe_pleated()`, rebuild anatomical miner helmet (integrated brim, rubber rim trim/strap, glowing forehead headlamp, sealed hairline), glossy ABS material (`village_materials.gd` + test sync), regenerate `mh_*.glb`, stage spare helmets on mine rack. | M2 | ORIGINAL_REQUEST, Survey Explorer 2 |
| 8 | Pickaxe Pickup & First-Person Held Tool Rig | `TechOpsManager` `has_pickaxe`/`pickaxe_equipped` + `SaveManager` persistence, physical `PickaxePickup_Miniera` rack near Ferrero, `FirstPersonToolRig` (forearm + hand + upgraded `PickaxeMesh`) attached to `PlayerCharacter/Neck/Camera3D`, `[Q]`/`[1]` equip toggle, `InventoryMenu` & HUD integration, bike/state auto-holster. | M3 | ORIGINAL_REQUEST, Survey Explorer 2 |
| 9 | First-Person Pickaxe Swing & Mineral Smashing | Eased overhead chop swing (`WINDUP -> STRIKE -> RECOIL -> RECOVER`) + camera punch on click/`[E]`, raycast strike at `hit.position`, 3-hit breakable `CrystalCluster_0..2` veins replacing floating `PickaxeAnim`, rock/crystal fracture debris + sparks + sound, timed/shatter bonus & respawn cooldown (`interact(null)` preserved). | M3 | ORIGINAL_REQUEST, Survey Explorer 2 |
| 10 | OGR Typing Girl Height & Pose Alignment | Center `CoworkerSeated` at `(107.234, 0.04, -2.32)` aligned with Keyboard #1 & swivel chair (`Z=-2.41`), tune chair ergonomics, update `Sit_Typing` `pelvis_seat` + leg/arm/hand Euler tracks so shoes rest on `Y=0.04m` floor, thighs clear desk (`0.7675m`), and hands type directly over `Y=0.859m` keys + bone-pose test. | M4 | ORIGINAL_REQUEST, Survey Explorer 2 & 3 |
| 11 | Opaque-Box 4-Tier E2E Test Suite (`v1.8.0`) | Independent requirement-driven E2E suite (`TEST_INFRA.md`, `TEST_READY.md`, `scenes/v1_8_e2e_runner.tscn`, `tests/v1_8_e2e_tests.gd`) covering all 10 features across Tiers 1–4 (>=115 test cases) with progressive/strict modes. | E2E Track | ORIGINAL_REQUEST, Project Pattern |
| 12 | Final E2E Verification, Tier 5 Hardening & Windows `.exe` Release | Pass 100% of `v1_8_e2e_runner.tscn` (strict) + all 7+ legacy suites + `xvfb-run` screenshot QA; run Tier 5 adversarial coverage hardening; bump version to `1.8.0`; export `build/StartupSimulator.exe` + `.pck` + `StartupSimulator_Windows_x86_64.zip`. | M5 | ORIGINAL_REQUEST, Survey Explorer 3 |

---

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M0 | Toolchain Setup & `toret.glb` Prep | Install Godot 4.3 Linux + `4.3.stable` Windows export templates; decode/decimate/convert `assets/environments/toret.glb` to uncompressed PNG GLB; run headless editor import; verify exact local spout vector & baseline suites. | none | DONE (`b7f754ae6e2b59a2c336a8f1d688351b`, `958/958` PASS) |
| M1 | Borghetti Tourets & Distant Mole Antonelliana | `TouretInteractable`, 6 borghetti placements + water jet/particles + `SoundManager.play_drink_water()` + `+10` energy + `water_circles`; `StyleMesh` Mole Antonelliana across Po + extended southern terrain; unit/corridor/screenshot checks. | M0 | IN_PROGRESS (`534df6372c4188eb3e5d34027c6221f0`) |
| E2E | E2E Testing Track (Opaque-Box Suite) | Design & implement independent 4-tier E2E suite (`TEST_INFRA.md`, `TEST_READY.md`, `scenes/v1_8_e2e_runner.tscn`, `tests/v1_8_e2e_tests.gd`, >=115 cases) against Interface Contracts. Runs in parallel with M1–M4. | M0 | IN_PROGRESS (`68d29b473107bfc030e913c62ff08d99`) |
| M2 | Miniera Helmets Overhaul & MakeHuman Winding Fix | Fix `add_lathe_pleated()` inward winding & `OUT_DIR` in `tools/build_makehuman_characters.py`, sculpt high-detail miner helmet + headlamp + hairline fix, update `VillageMaterials` + `v1_4_overhaul_tests.gd`, regenerate `mh_*.glb` & reimport, add spare mine helmet rack. | M1 | PLANNED |
| M3 | Pickaxe-in-Hand & Breakable Mineral Smashing | `TechOpsManager`/`SaveManager` pickaxe state, `PickaxePickup_Miniera`, `FirstPersonToolRig` on `Camera3D`, `[Q]`/`[1]` & `InventoryMenu` equip, eased chop swing + camera punch, 3-hit breakable crystal veins replacing `PickaxeAnim`, update `v1_5_post_ogr_tests.gd`. | M2 | PLANNED |
| M4 | OGR Typing Girl Height & Pose Alignment | Center `CoworkerSeated` at `(107.234, 0.04, -2.32)`, chair/seat ergonomics, update `_ensure_sit_typing_animation()` tracks, add `Skeleton3D` world-bone-pose kinematic assertions + OGR screenshot verification. | M3 | PLANNED |
| M5 | Final Milestone: E2E Pass, Tier 5 Hardening & Windows `.exe` Release | Phase 1: Pass 100% of `v1_8_e2e_runner` + all legacy suites + `STRICT_MODE=1` + visual screenshot inspection. Phase 2: Tier 5 Challenger-driven adversarial hardening. Release: export `build/StartupSimulator.exe`, `.pck`, `README_PLAYABLE.txt`, `StartupSimulator_Windows_x86_64.zip`. | M4, E2E | PLANNED |

---

## Interface Contracts

### `assets/environments/toret.glb` ↔ `VillageProps` (`M0` → `M1`, `E2E`)
- Format: Uncompressed glTF 2.0 `.glb` (`15,274` tris, `16,595` glTF / `17,399` Godot verts, `0` flipped normals, NO `KHR_draco_mesh_compression` / `EXT_texture_webp`), `2× 1024x1024` PNG textures (`toret_0.png`, `toret_1.png`), `assets/environments/toret.glb.import` generated.
- Raw AABB: `min = (-0.448844, -0.500806, -0.398392)`, `max = (0.447335, 0.500905, 0.397572)`, raw height `1.001712 m`.
- **Outward Spout Axis**: **`+X`** (`rotation.y = theta` aims spout along `Vector3(cos(theta), 0.0, -sin(theta))`: `0` → East `+X`, `+PI*0.5` → North `-Z`, `PI` → West `-X`, `-PI*0.5` → South `+Z`).
- **Grounding & Spout Offsets at `target_height = 1.30 m` (`scale = 1.297779`)**:
  - `GlbInstance.position = Vector3(0.0, 0.649936, 0.0)` (flush plinth at `Y = 0.0`).
  - Underside mouth orifice (curved `WaterStream` start, initial downward slope `>= 0.10`): `Vector3(0.0130, 0.9926, 0.000)`.
  - Free-air horizontal particle spawn (if zero initial `-Y` vel): `Vector3(0.0180, 0.9880, 0.000)`.
  - Circular drain grate target (`WaterBasin` `"water"` disc): `Vector3(0.183..0.195, 0.050..0.052, 0.000)`.

### `TouretInteractable` ↔ `NeedsManager` / `SoundManager` / `WorldMapData` (`M1` ↔ `E2E`)
- Script: `res://scripts/world/touret_interactable.gd` (`class_name TouretInteractable extends Interactable3D`).
- Spawned nodes under `Street/Props` (discoverable via `find_child("<Name>", true, false)` — note `game_world.tscn` mounts `Street`, NOT `Village`): `Touret_SanCarlo`, `Touret_Parco`, `Touret_Miniera`, `Touret_Valdocco`, `Touret_Mercato`, `Touret_BorgoPo` (1 per borghetto, placed outside all pedestrian segments & physics test raycast corridors).
- Each Touret has: `GlbInstance`, inner solid `StaticBody3D` (`collision_layer = 1`), `TouretInteractable` (`collision_layer = 2`, outer trigger radius `<= 0.48 m` to preserve `X = -4.8` unmasked corridor raycast), `WaterStream` (`water_torino.gdshader` `water_spray`), `WaterBasin` (`water`), `WaterParticles` (`CPUParticles3D`, `emitting == true`).
- Methods/Properties: `fountain_id: String`, `energy_restore: float = 10.0`, `cooldown_seconds: float = 15.0`, `get_prompt() -> String`, `get_cooldown_remaining() -> float`, `_on_interact(player)`.
- Effects: `NeedsManager.apply_effects(0.0, 10.0)` (`clampf(energy + 10.0, 0.0, 100.0)`), hunger unchanged, full-energy guard (`energy >= 99.9`, no cooldown consumed), per-fountain cooldown anti-spam, `SoundManager.play_drink_water()`, toast feedback.
- `WorldMapData`: `get_pois().size()` MUST remain `20`; Tourets added only to `water_circles`.

### `MoleAntonelliana` ↔ `VillageBuilder` / `DayNightController` (`M1` ↔ `E2E`)
- Method: `VillageProps.add_mole_antonelliana(sm: StyleMesh, pos: Vector3, rot_y: float, total_height: float)` placing `MoleAntonelliana` under `Street` (discoverable via `find_child("MoleAntonelliana", true, false)`) at `Vector3(44.0, 0.0, 140.0)` (`total_height >= 60.0m`, e.g. `68.0m`), outside walkable perimeter, resting on extended southern grass terrain (`Z` extended to `>= 190.0`) + esplanade terrace so base `Y = 0.0` is grounded.
- Visible across fog (`0.0038`) within `Camera3D.far` (`4000.0`) with subtle night lantern/spire illumination compatible with `DayNightController`.

### Miniera Helmets ↔ `VillageMaterials` / `v1_4_overhaul_tests.gd` (`M2` ↔ `E2E`)
- `tools/build_makehuman_characters.py`: `add_lathe_pleated()` fixed (`0` inward triangles on `mh_male_engineer_hardhat.glb` dome and all `mh_*.glb`), `OUT_DIR` parameterized to repository root, `hardhat` rebuilt with anatomical dome + integrated brim + rubber edge trim/strap + glowing headlamp, `hair_cap_mask` raised under helmet.
- `VillageMaterials.enforce_character_material_rules()` and `tests/v1_4_overhaul_tests.gd` kept mutually consistent for any updated `"hat"` / `"hat_trim"` / `"hat_lamp"` surface properties on `FerreroNPC`, `Pedestrian_Miniera_7`, and `BelliniNPC`.
- `MineSafetyRack` staged near `FerreroNPC` under `Street` with spare detailed helmets.

### Pickaxe-in-Hand & Breakable Minerals ↔ `TechOpsManager` / `PlayerController` / `TechOpsInteractable` (`M3` ↔ `E2E`)
- `TechOpsManager`: `has_pickaxe: bool = false`, `pickaxe_equipped: bool = false`, `acquire_pickaxe()`, `set_pickaxe_equipped(val: bool)`, `toggle_pickaxe_equipped() -> bool`, `is_pickaxe_equipped() -> bool`, `has_pickaxe` saved/loaded in `SaveManager`.
- `PickaxePickup_Miniera` (`Interactable3D`, under `Street/Props` / `Street` near mine entrance / `FerreroNPC`) grants `has_pickaxe = true` & equips it on `[E]`.
- `PlayerCharacter/Neck/Camera3D/FirstPersonToolRig`: first-person forearm + hand + upgraded `PickaxeMesh` (`SHADOW_CASTING_SETTING_OFF`), visible iff `TechOpsManager.is_pickaxe_equipped()` (auto-holstered on bike or outside `FIRST_PERSON`), toggled via `[Q]` / `[1]` or `InventoryMenu`.
- `PlayerController`: `trigger_pickaxe_swing()` starts eased swing state machine (`WINDUP -> STRIKE -> RECOIL -> RECOVER`) on Left Click (`pickaxe_equipped`) or `[E]` on extraction node; strike raycast (`mask = 3`) invokes `ExtractionNode_*.strike_with_pickaxe(hit_pos, hit_normal, player)`.
- `TechOpsInteractable`: removes floating `PickaxeAnim`; 3-hit breakable `CrystalCluster_0..2` (`max_hits = 3`, `hits_remaining`), debris + `MiningSparks` at `hit_pos`, yield per hit + shatter/sweet-spot bonus, `15–20s` respawn cooldown, `interact(null)` preserved.

### OGR `CoworkerSeated` ↔ `VillageCharacters` / `VillageBuilder` (`M4` ↔ `E2E`)
- `OGRCoworkers/CoworkerSeated` at `Vector3(107.234, 0.04, -2.32)`, `rotation.y = 0.0`, paired with Keyboard #1 (`X=107.234, Z=-1.89, Y_keys_top=0.859`) and Swivel Chair (`Z=-2.41`, seat top adjusted `-0.04m` if needed).
- `Sit_Typing` (`_ensure_sit_typing_animation()`): `pelvis_seat` + leg/arm/hand tracks keep shoes at floor `Y ≈ 0.04m`, thighs `< 0.7675m`, and `hand_l`/`hand_r` world positions directly above Keyboard #1 keys (`X ∈ [107.03, 107.44], Z ∈ [-2.00, -1.80], Y ∈ [0.855, 0.960]`).

---

## Code Layout
- `tools/`: Asset & visual capture utilities (`build_makehuman_characters.py`, `capture_screenshot.gd`, `generate_village_textures.py`, etc.).
- `assets/environments/`: Environment GLBs including `toret.glb` (+ `.import`).
- `assets/models/characters/`: MakeHuman GLBs (`mh_male_engineer_hardhat.glb`, `mh_female_seated.glb`, etc.).
- `assets/shaders/`: `toon.gdshader`, `water_torino.gdshader`, `alpine_terrain.gdshader`, `sky_torino.gdshader`, `foliage.gdshader`, `hologram.gdshader`.
- `scripts/core/`: Singletons (`needs_manager.gd`, `sound_manager.gd`, `tech_ops_manager.gd`, `save_manager.gd`, `day_night_controller.gd`, etc.).
- `scripts/player/`: `player_controller.gd` (`scenes/player/player_character.tscn`).
- `scripts/world/`: `village_builder.gd`, `village_props.gd`, `village_materials.gd`, `village_characters.gd`, `touret_interactable.gd`, `tech_ops_interactable.gd`, `world_map_data.gd`, `interactable_3d.gd`.
- `scripts/ui/`: `hud.gd`, `inventory_menu.gd`.
- `tests/` & `scenes/`: Automated test suites & runner scenes (`test_runner`, `needs_runner`, `v1_*_runner`, `v1_8_e2e_runner`, `adversarial_*`).
- `build/`: Windows release artifacts (`StartupSimulator.exe`, `StartupSimulator.pck`, `README_PLAYABLE.txt`, `StartupSimulator_Windows_x86_64.zip`).

---

## Prior History (v0.1 – v1.7.0)
- `v0.1 – v0.8` (M1–M6): Procedural PBR pipeline, Turin boulevard & Piazza San Carlo, interior staging, physics navigation corridors, initial 4-tier E2E suite, Windows release.
- `v0.9.0 – v1.7.0`: Borgo San Carlo toon shader & 23 procedural textures, Borgo Valdocco & Officina Bellini, Inventory/WorldMap/44.1kHz footsteps, Parco Valentino & Mercato Nord, TO-OS 26.4 & OGR Tech Hub, MakeHuman CC0 characters, `DayNightController`, Miniera Alpina Val di Susa, `TechOpsManager`, 3D e-bike, Mario custom GLB, `v1.7.0` 821/821 tests passing.
