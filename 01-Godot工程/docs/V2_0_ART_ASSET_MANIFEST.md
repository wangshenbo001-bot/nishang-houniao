# 《逆熵-候鸟》v2.0.0 Commercial Deluxe Art Asset Manifest (Track B)

- **Track / Branch**: `v200-pinkplanet-ui-art` (Wave 1 · Track B, stacked on `v1.0.0-complete` @ `a19d5ac`)
- **Asset Root**: `res://assets/art/v2_commercial/` (`01-Godot工程/assets/art/v2_commercial/`)
- **Total Delivered Assets**: **25** genuine painted commercial PNGs (24 baseline deliverables + 1 bonus 9th Mythic Ultimate `ult_universal_migratory_ark.png`) + **25** Godot `.import` sidecars
- **Art Pipeline**: 100% Nano Banana (`image-generator`) sequential generation — **0 procedural placeholders**
- **Visual Direction**: *Hades* × *Slay the Spire* × dark hard-sci-fi graphic novel — crisp hand-inked outlines, weathered metallic crosshatching, dramatic rim lighting, deep atmospheric contrast, **zero baked UI text/letters/watermarks**
- **Headless Import Gate**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` (Godot 4.8.stable) — **0 errors, 0 warnings**, 25/25 `.import` sidecars verified

---

## 1. Pink-Purple Planet Mapping Decision (Requirement ⑭)

- **Selected Chapter & Planet**:
  - `chapter_id`: `ch08`
  - `planet_id`: `toi_700_d`
  - **Title**: 第八章 · TOI-700 d《长夜》 (`新历 401 年冬`)
- **Why CH08 (`toi_700_d`)**:
  - Mid-journey tidally-locked M-dwarf exoplanet with an eternal twilight terminator, crimson red-dwarf horizon light, and aurora-draped ice/basalt horizons (`toi700_night`, `toi700_tower`).
  - Elevating `toi_700_d` into the flagship **Amethyst-Magenta-Violet Exotic Exoplanet** creates an unmistakable mid-campaign visual signature with zero narrative or color-canon contradiction against early Solar System chapters (`CH00`–`CH02`) or late-game Earth/Homecoming chapters (`CH13`–`CH14`).
- **Wave 2 Integration Mapping**:
  - **Star Map Sphere** (`src/prologue/ui/prologue_star_map.gd` / `prologue_star_globe.gd`): upgrade `toi_700_d` star-node icon (`res://assets/prologue/star/toi_700_d.png`) → `res://assets/art/v2_commercial/pink_planet/pink_planet_sphere.png`
  - **Main Exploration Map** (`src/prologue/world/area_toi700_night.gd` & `area_toi700_tower.gd`): upgrade/overlay `res://assets/art/v2_commercial/pink_planet/pink_planet_explore_main.png`
  - **Expanded Wild Expedition Canyon** (v2.0.0 expanded planetary exploration & specialty mineral/merchant node): `res://assets/art/v2_commercial/pink_planet/pink_planet_explore_wild.png`
  - **Tactical Battle Arena Deck** (`src/ui/art_registry.gd` / `src/ui/battle_stage.gd` for `ch08` / `toi_700_d` encounters): upgrade `res://assets/art/backgrounds/bg_toi700_tower_2d.png` → `res://assets/art/v2_commercial/pink_planet/pink_planet_battle_deck.png`

---

## 2. Complete 25-Asset Inventory & Wave 2 Integration Targets

### Group 1 · Signature Pink-Purple Planet Visual Suite (4 Assets)

| # | `res://` Path | Resolution | Mode & Alpha Check | Size | Recommended Wave 2 Target |
|---|---|---|---|---|---|
| 01 | `res://assets/art/v2_commercial/pink_planet/pink_planet_sphere.png` | `512×512` | RGBA clean cutout (26.5% trans, 71.6% opaque, 1.9% AA, corners `[0,0,0,0]`) | 431.4 KB | `prologue_star_map.gd` / `prologue_star_globe.gd` (`toi_700_d`) |
| 02 | `res://assets/art/v2_commercial/pink_planet/pink_planet_explore_main.png` | `1920×1080` | RGB opaque | 3378.5 KB | `area_toi700_night.gd` / `area_toi700_tower.gd` walkable plateau |
| 03 | `res://assets/art/v2_commercial/pink_planet/pink_planet_explore_wild.png` | `1920×1080` | RGB opaque | 3297.8 KB | CH08 Wild Expedition Canyon (mineral veins, patrol, monolith, beacon pad) |
| 04 | `res://assets/art/v2_commercial/pink_planet/pink_planet_battle_deck.png` | `1920×1080` | RGB opaque | 2903.0 KB | `battle_stage.gd` / `art_registry.gd` (`ch08` 6×3 tactical arena deck) |

### Group 2 · Commercial ¥268 Diegetic Sci-Fi Full-Screen UI Backdrops & Ceremony Art (6 Assets)

| # | `res://` Path | Resolution | Mode & Alpha Check | Size | Recommended Wave 2 Target |
|---|---|---|---|---|---|
| 05 | `res://assets/art/v2_commercial/ui/prebattle_holotable_bg.png` | `1920×1080` | RGB opaque | 2522.4 KB | Pre-Battle Loadout & Enemy Briefing screen (`prologue_battle_bridge.gd` / pre-battle modal) |
| 06 | `res://assets/art/v2_commercial/ui/tech_tree_matrix_bg.png` | `1920×1080` | RGB opaque | 2353.9 KB | 4-Branch Constellation Tech Tree (`prologue_skill_tree_modal.gd`) |
| 07 | `res://assets/art/v2_commercial/ui/backpack_armory_bg.png` | `1920×1080` | RGB opaque | 2190.3 KB | Redesigned Backpack & 30-Card Deck Builder (`prologue_crafting_modal.gd` / deck builder UI) |
| 08 | `res://assets/art/v2_commercial/ui/clue_board_deduction_bg.png` | `1920×1080` | RGB opaque | 2244.7 KB | Interactive Detective Clue Board (`clue_board_ui.gd`) |
| 09 | `res://assets/art/v2_commercial/ui/merchant_bazaar_bg.png` | `1920×1080` | RGB opaque (left-third merchant focal, right two-thirds clean for shop UI) | 2583.6 KB | Interstellar Drifter Merchant / Shop screen (`shop_recovery_ui.gd`) |
| 10 | `res://assets/art/v2_commercial/ui/ep_breakthrough_core.png` | `1024×1024` | RGBA clean cutout (58.8% trans, 40.6% opaque, 0.6% AA, corners `[0,0,0,0]`) | 1073.2 KB | 2-Chapter **Entropy Cap Breakthrough Ceremony** centerpiece (`chapter_end_overlay.gd` / breakthrough overlay) |

### Group 3 · Arcade Lounge Backdrop & Ornate Elemental Card Frames (6 Assets)

| # | `res://` Path | Resolution | Mode & Alpha Check | Size | Recommended Wave 2 Target |
|---|---|---|---|---|---|
| 11 | `res://assets/art/v2_commercial/ui/minigame_lounge_bg.png` | `1920×1080` | RGB opaque | 2643.5 KB | Migrant Spacecraft Crew Lounge & Minigame Arcade hub |
| 12 | `res://assets/art/v2_commercial/frames/card_frame_universal.png` | `512×768` | RGBA clean cutout (37.3% trans, 59.6% opaque, 3.1% AA, corners `[0,0,0,0]`) | 415.7 KB | `card_view.gd` / `card_preview_popup.gd` — Universal / Neutral cards |
| 13 | `res://assets/art/v2_commercial/frames/card_frame_kinetic_gravity.png` | `512×768` | RGBA clean cutout (41.4% trans, 55.7% opaque, 2.9% AA, corners `[0,0,0,0]`) | 416.0 KB | `card_view.gd` — Kinetic & Gravity elemental cards |
| 14 | `res://assets/art/v2_commercial/frames/card_frame_thermal_pressure.png` | `512×768` | RGBA clean cutout (43.8% trans, 53.0% opaque, 3.2% AA, corners `[0,0,0,0]`) | 453.0 KB | `card_view.gd` — Thermal & Pressure elemental cards |
| 15 | `res://assets/art/v2_commercial/frames/card_frame_em_radiation_bio.png` | `512×768` | RGBA clean cutout (44.1% trans, 52.8% opaque, 3.1% AA, corners `[0,0,0,0]`) | 427.8 KB | `card_view.gd` — Electromagnetic, Radiation & Biochemical cards |
| 16 | `res://assets/art/v2_commercial/frames/card_frame_overcap_mythic.png` | `512×768` | RGBA clean cutout (45.0% trans, 51.8% opaque, 3.2% AA, corners `[0,0,0,0]`) | 440.4 KB | `card_view.gd` — **Mythic Overcap Ultimate (`突破熵限`, 11–14 EP)** luxury black-gold & cosmic-violet frame |

### Group 4 · Mythic Overcap Ultimate Card Illustrations (9 Assets — 8 Required + Bonus #25)

All 9 card illustrations are pixel-exact `1152×864` (4:3 landscape, matching existing commercial card artwork proportions) RGB PNGs with zero baked text, zero borders, and consistent hand-inked dark sci-fi graphic-novel art direction.

| # | `res://` Path | Resolution | Element / Archetype | Size | Subject Summary |
|---|---|---|---|---|---|
| 17 | `res://assets/art/v2_commercial/cards/ult_kinetic_starlight_pierce.png` | `1152×864` | Kinetic Ultimate | 1781.3 KB | Sub-lightspeed rail-lance shockwave shattering enemies into a focal collision vortex |
| 18 | `res://assets/art/v2_commercial/cards/ult_thermal_zero_supernova.png` | `1152×864` | Thermal Dual-State Ultimate | 1947.2 KB | Half absolute-zero cryo glacier, half white-hot thermonuclear plasma supernova collision |
| 19 | `res://assets/art/v2_commercial/cards/ult_gravity_event_horizon.png` | `1152×864` | Gravity Ultimate | 1895.4 KB | Event horizon black-hole singularity crushing armored mechs into a luminous accretion ring |
| 20 | `res://assets/art/v2_commercial/cards/ult_em_skyfall_thundergrid.png` | `1152×864` | Electromagnetic Ultimate | 1848.5 KB | Orbital electromagnetic lightning matrix chaining across paralyzed war machines |
| 21 | `res://assets/art/v2_commercial/cards/ult_pressure_atmospheric_collapse.png` | `1152×864` | Pressure Ultimate | 1823.6 KB | Hyper-compressed cyan atmospheric shock-dome imploding into a supersonic cyclone hammer |
| 22 | `res://assets/art/v2_commercial/cards/ult_radiation_gamma_burst.png` | `1152×864` | Radiation Ultimate | 1857.0 KB | Blinding emerald-gold gamma-ray pulsar beam triggering chain half-life fission cores |
| 23 | `res://assets/art/v2_commercial/cards/ult_bio_gaia_overgrowth.png` | `1152×864` | Biochemical Ultimate | 1990.2 KB | Bioluminescent crimson-violet leviathan spore tendrils erupting through steel deck plates to crush and dissolve armored mechs |
| 24 | `res://assets/art/v2_commercial/cards/ult_universal_negentropy_awakening.png` | `1152×864` | Universal Overcap Ultimate | 1947.5 KB | Migrant ship's golden-violet Reverse-Entropy Core shattering its titanium containment clamps in a transcendent time-reversal burst |
| 25 | `res://assets/art/v2_commercial/cards/ult_universal_migratory_ark.png` | `1152×864` | Universal Overcap Ultimate (Bonus 9th) | 1847.7 KB | Colossal Migrant Ark starship unfurling golden-cyan solar-entropy wings piercing a collapsing violet void storm |

---

## 3. Quality & Import Verification Gate

1. **Visual Inspection (`read_file`)**: All 25 assets visually inspected — zero baked text/gibberish/watermarks, strong silhouette clarity, cohesive color grading and dark hard-sci-fi ink linework across all 4 groups.
2. **Alpha Cutout Verification**: All 7 RGBA assets (`pink_planet_sphere.png`, `ep_breakthrough_core.png`, and all 5 `card_frame_*.png`) verified via PIL channel inspection with clean `[0, 0, 0, 0]` transparent corners and anti-aliased silhouettes (no white halo, no checkerboard bleed).
3. **Headless Godot 4.8 Import**: Executed `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` — verified exit code `0`, **0 errors / 0 warnings** on warm pass, and **25/25** `.import` sidecars generated under `01-Godot工程/assets/art/v2_commercial/`.
4. **Zero-Overlap Compliance**: Only files inside `01-Godot工程/assets/art/v2_commercial/` and `01-Godot工程/docs/V2_0_ART_ASSET_MANIFEST.md` were created; zero existing `.gd`, `.tscn`, `.json`, or legacy `assets/art/` files were modified.
