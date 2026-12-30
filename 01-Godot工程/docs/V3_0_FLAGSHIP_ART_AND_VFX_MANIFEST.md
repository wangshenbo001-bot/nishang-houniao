# 《逆熵-候鸟》v3.0 Flagship Commercial Art, Mature Actors & Combat VFX Flipbook Manifest (Track 1D)

- **Track / Branch**: `v300-aaa-vfx-sprites-maps-art` (`Dm4ever1997/v300-aaa-vfx-sprites-maps-art`)
- **Asset Root**: `res://assets/art/v3_flagship/` (`01-Godot工程/assets/art/v3_flagship/`)
- **Total Delivered Assets**: **25** genuine painted commercial PNGs (24 required baseline deliverables + 1 bonus companion sprite so both `actor_toma_mature.png` and `actor_ines_mature.png` are delivered cleanly) + **25** Godot 4.8 `.import` sidecars
- **Art Pipeline**: 100% genuine Nano Banana (`image-generator`) strictly sequential 1-by-1 generation — **0 procedural placeholders**, **0 baked text / letters / numbers / watermarks**
- **Visual Direction**: Mature, gritty **Seinen Hard-Sci-Fi Hand-Inked Graphic Novel** (*Hades* × *Darkest Dungeon* × *Cyberpunk Edgerunners* × Moebius) — crisp calligraphic black ink outlines, weathered ink crosshatching, chiaroscuro rim lighting, realistic 6.5–7 head-tall proportions (zero cute chibi proportions!), and painterly sakuga-grade animated VFX flipbooks.
- **Headless Import Gate**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` (Godot `4.8.stable.official.6b1d9928d`) — warm verification pass exited `0`, **0 errors, 0 warnings**, **25/25** `.import` sidecars verified.

---

## 1. Playtest Fixes Addressed (Requirements ⑦ & ⑩)

1. **Front-Facing `417` Combat Avatar & Heroic Battle Stance (Requirement ⑦)**:
   - Replaces the cropped back-of-head avatar in `BattleScreen` with a dedicated `896×896` front-3/4 combat bust (`portraits/hero_417_combat_avatar.png`) and a `1024×1024` front-3/4 heroic battle stance (`units/hero_417_battle_v3.png`) clearly showcasing 417's determined face, crimson scarf, and glowing titanium-and-amber **right mechanical prosthetic arm**.
2. **Mature 6.5-Head-Tall Seinen Exploration & Roaming Monster Sprites (Requirement ⑩)**:
   - Banishes the 2.5-head-tall "kids' game" chibi exploration dolls across all key crew actors (`417`, `418`, `老陈`, `托马`, `伊内斯`, `苗岚`, `七`) and planetary wild roaming monsters (`roaming_mech_hunter`, `roaming_xeno_behemoth`) with cohesive `512×768` mature hand-inked RGBA cutouts matching the canonical dialogue portraits.
3. **10 Painted Multi-Frame Combat VFX Flipbooks (Requirement ⑦)**:
   - Replaces flat procedural `draw_arc` / `draw_rect` shape-splicing with 10 `1024×1024` 2×2 4-frame (`512×512` per frame) genuine hand-painted combat VFX flipbooks covering 417's right-arm prosthetic attack, all 7 elements (Kinetic, Thermal Fire, Thermal Cryo, Gravity, Electromagnetic, Pressure, Radiation, Biochemical), and 11–14 EP Mythic Overcap Ultimates.
4. **4 Gritty Mature Deep-Sector Maps & Battle Decks (Requirement ⑩)**:
   - Expands campaign exploration and combat visual variety with 2 `1920×1080` 3/4 top-down walkable deep-sector exploration maps and 2 `1920×1080` 2D side-perspective 6×3 tactical battle decks matching `v2_commercial` layout geometry.

---

## 2. Complete 25-Asset Inventory & Verification Matrix

### Group A · Front-Facing `417` Combat Avatar & Heroic Battle Stance (2 Assets)

| # | `res://` Path | Dimensions | Mode | Size | Alpha / QA Audit | Wave 2 Target Binding |
|---|---|---|---|---|---|---|
| 01 | `res://assets/art/v3_flagship/portraits/hero_417_combat_avatar.png` | `896×896` | 8-bit RGB | 1373.2 KB | Full-bleed front-3/4 bust; face & right mechanical fist crystal-clear at `96×96` HUD scale | `src/ui/battle_screen.gd` (top-left `417 · 熔炉核心` HUD combat avatar) |
| 02 | `res://assets/art/v3_flagship/units/hero_417_battle_v3.png` | `1024×1024` | 8-bit RGBA | 669.9 KB | `74.2%` trans, `24.3%` opq, `1.5%` AA · `greenAA=0` · corners `[0,0,0,0]` | `src/ui/art_registry.gd` / `src/ui/battle_stage.gd` (Player `417` battle unit sprite; anchor bottom-center `y ≈ 993 px`) |

### Group B · Mature 6.5-Head-Tall Seinen Exploration Actor & Roaming Monster Sprites (9 Assets: 8 Required + 1 Bonus)

All 9 RGBA cutouts were extracted from `#00FF00` chroma-key backgrounds with BFS exterior + interior hole extraction and edge despill, bottom-aligned (`3%` bottom margin) for crisp ground-shadow anchoring, and visually verified on a **3-way backdrop QA sheet** (Pure Black `#000000`, Pure White `#FFFFFF`, Deep Starship Slate `#121622`) with `greenAA = 0` on every single file.

| # | `res://` Path | Dimensions | Mode | Size | Alpha Profile | Character / Entity & Wave 2 Binding |
|---|---|---|---|---|---|---|
| 03 | `res://assets/art/v3_flagship/actors/actor_417_mature.png` | `512×768` | 8-bit RGBA | 272.6 KB | `74.4%` trans, `23.7%` opq, `1.9%` AA · `greenAA=0` · corners ok | `417` (江渡) — `MapActor` / player exploration controller (`hero_417`) |
| 04 | `res://assets/art/v3_flagship/actors/actor_418_mature.png` | `512×768` | 8-bit RGBA | 257.7 KB | `76.4%` trans, `22.0%` opq, `1.6%` AA · `greenAA=0` · corners ok | `418` (苏未晞) — `MapActor` companion & dialogue NPC (`npc_418`) |
| 05 | `res://assets/art/v3_flagship/actors/actor_chen_mature.png` | `512×768` | 8-bit RGBA | 356.6 KB | `66.7%` trans, `31.7%` opq, `1.6%` AA · `greenAA=0` · corners ok | `老陈` (陈守义) — `MapActor` crew NPC (`npc_chen`) |
| 06 | `res://assets/art/v3_flagship/actors/actor_toma_mature.png` | `512×768` | 8-bit RGBA | 319.4 KB | `69.0%` trans, `29.1%` opq, `1.9%` AA · `greenAA=0` · corners ok | `托马` (Toma) — `MapActor` heavy mechanic NPC (`npc_toma`) |
| 06b | `res://assets/art/v3_flagship/actors/actor_ines_mature.png` | `512×768` | 8-bit RGBA | 393.0 KB | `63.1%` trans, `35.0%` opq, `1.9%` AA · `greenAA=0` · corners ok | `伊内斯` (Ines, bonus deliverable) — `MapActor` quartermaster NPC (`npc_ines`) |
| 07 | `res://assets/art/v3_flagship/actors/actor_miao_mature.png` | `512×768` | 8-bit RGBA | 267.4 KB | `74.4%` trans, `24.0%` opq, `1.6%` AA · `greenAA=0` · corners ok | `苗岚` (Miao Lan) — `MapActor` field-medic NPC (`npc_miao`) |
| 08 | `res://assets/art/v3_flagship/actors/actor_qi_mature.png` | `512×768` | 8-bit RGBA | 293.3 KB | `74.4%` trans, `23.4%` opq, `2.2%` AA · `greenAA=0` · corners ok | `七` (Qi / Seven) — `MapActor` teen hacker NPC (`npc_seven` / `npc_qi`) |
| 09 | `res://assets/art/v3_flagship/actors/roaming_mech_hunter.png` | `512×768` | 8-bit RGBA | 269.9 KB | `75.5%` trans, `21.5%` opq, `3.0%` AA · `greenAA=0` · corners ok | Planetary Roaming Wild Monster (Mechanical derelict war-stalker drone) |
| 10 | `res://assets/art/v3_flagship/actors/roaming_xeno_behemoth.png` | `512×768` | 8-bit RGBA | 357.3 KB | `66.9%` trans, `29.7%` opq, `3.4%` AA · `greenAA=0` · corners ok | Planetary Roaming Wild Monster (Organic crystalline-chitin void predator) |

### Group C · 10 Genuine Painted 2×2 Multi-Frame Combat VFX Flipbook Sheets (10 Assets)

- **Sheet Geometry**: Every sheet is `1024×1024` 8-bit RGBA arranged in a strict **2×2 grid** (`hframes = 2`, `vframes = 2`, exact **`512×512` per frame**):
  - `Frame 0` (Top-Left `0, 0, 512, 512`): Ignition / Charge / Anticipation
  - `Frame 1` (Top-Right `512, 0, 512, 512`): Cast / Strike / Eruption
  - `Frame 2` (Bottom-Left `0, 512, 512, 512`): Apex Detonation / Impact Climax
  - `Frame 3` (Bottom-Right `512, 512, 512, 512`): Shatter / Dissipation / Aftermath
- **Alpha & Blend Contract**: Extracted from pure pitch-black (`#000000`) via unpremultiplied luminance-to-alpha (`black_floor = 12`, smooth edge feathering, `10 px` inner quadrant safety padding). **All 10 sheets verified `seam_max_alpha = (v:0, h:0)`** (zero bleed across `x = 512` or `y = 512`) and `corners = [0, 0, 0, 0]`. Works cleanly in Godot under **both** `CanvasItemMaterial.BLEND_MODE_ADD` (recommended for maximum neon bloom) and default `BLEND_MODE_MIX` (zero dark box artifacts).
- **Recommended Playback**: `10–14 FPS` (`0.07–0.10 s/frame`, total `0.28–0.40 s` impact burst with slight scale-up curve `0.85 → 1.15` and brief frame-2 hitstop).

| # | `res://` Path | Dimensions | Size | Seam Audit | Combat Element / Card VFX Binding (`CardVfxDirector`) |
|---|---|---|---|---|---|
| 11 | `res://assets/art/v3_flagship/vfx/vfx_prosthetic_mecha_cannon.png` | `1024×1024` (2×2 × `512×512`) | 1218.2 KB | `seam=(0,0)` · corners ok | 417 Right-Arm Mechanical Prosthetic Elemental Cannon / Rocket Punch / Heavy Strike |
| 12 | `res://assets/art/v3_flagship/vfx/vfx_kinetic_rail_slash.png` | `1024×1024` (2×2 × `512×512`) | 893.9 KB | `seam=(0,0)` · corners ok | Kinetic (`动能`) — Rail slashes, momentum rushes, high-velocity lances |
| 13 | `res://assets/art/v3_flagship/vfx/vfx_thermal_supernova_blast.png` | `1024×1024` (2×2 × `512×512`) | 1083.0 KB | `seam=(0,0)` · corners ok | Thermal High-Temp (`热能·高温`) — Deflagration, stellar burn, supernova blasts |
| 14 | `res://assets/art/v3_flagship/vfx/vfx_cryo_frost_shatter.png` | `1024×1024` (2×2 × `512×512`) | 1149.9 KB | `seam=(0,0)` · corners ok | Thermal Cryo (`热能·低温`) — `frostburn`, `thermal_shock`, cryo-shatter combos |
| 15 | `res://assets/art/v3_flagship/vfx/vfx_gravity_singularity_hole.png` | `1024×1024` (2×2 × `512×512`) | 1143.7 KB | `seam=(0,0)` · corners ok | Gravity (`引力`) — Black-hole singularities, gravity wells, crushing drops |
| 16 | `res://assets/art/v3_flagship/vfx/vfx_em_thunder_chain.png` | `1024×1024` (2×2 × `512×512`) | 681.1 KB | `seam=(0,0)` · corners ok | Electromagnetic (`电磁`) — Ion storms, chain lightning, EMP overload arcs |
| 17 | `res://assets/art/v3_flagship/vfx/vfx_pressure_cyclone_burst.png` | `1024×1024` (2×2 × `512×512`) | 1159.5 KB | `seam=(0,0)` · corners ok | Pressure (`气压`) — Wind shear, supersonic Mach cyclones, atmospheric collapse |
| 18 | `res://assets/art/v3_flagship/vfx/vfx_radiation_gamma_fission.png` | `1024×1024` (2×2 × `512×512`) | 901.4 KB | `seam=(0,0)` · corners ok | Radiation (`辐射`) — Gamma beams, half-life fission, Cherenkov decay fields |
| 19 | `res://assets/art/v3_flagship/vfx/vfx_bio_abyssal_tendrils.png` | `1024×1024` (2×2 × `512×512`) | 790.0 KB | `seam=(0,0)` · corners ok | Biochemical (`生化`) — Spore bursts, abyssal tendrils, corrosive acid venom |
| 20 | `res://assets/art/v3_flagship/vfx/vfx_overcap_cosmic_cataclysm.png` | `1024×1024` (2×2 × `512×512`) | 1448.4 KB | `seam=(0,0)` · corners ok | Mythic Overcap Ultimates (`突破熵限`, 11–14 EP) — Reverse-Entropy Astrolabe space-time shatter |

### Group D · 4 Gritty Mature Deep-Sector Exploration & Battle Environments (4 Assets)

All 4 environments are full-bleed `1920×1080` (`16:9`) 24-bit RGB PNGs with zero baked characters, zero UI, zero text, and direct stylistic/perspective continuity with `v2_commercial/pink_planet/`.

| # | `res://` Path | Dimensions | Mode | Size | Environment Summary & Wave 2 Target Binding |
|---|---|---|---|---|---|
| 21 | `res://assets/art/v3_flagship/maps/deep_sector_industrial_ruin_explore.png` | `1920×1080` | 8-bit RGB | 3614.0 KB | 3/4 top-down walkable derelict reactor & catwalk complex with broad central grated bridges, octagonal junction deck, ruined relay deck, turbines & amber/cyan conduits — Deep-Sector industrial exploration areas |
| 22 | `res://assets/art/v3_flagship/maps/deep_sector_crystalline_abyss_explore.png` | `1920×1080` | 8-bit RGB | 3265.5 KB | 3/4 top-down walkable subterranean alien crystal & monolith excavation trench with broad basalt-and-alloy bridges, sunken relay dais, teal-emerald & violet crystals — Deep-Sector xeno-abyss exploration areas |
| 23 | `res://assets/art/v3_flagship/maps/battle_deck_derelict_reactor.png` | `1920×1080` | 8-bit RGB | 2908.8 KB | 2D side-perspective unobstructed flat riveted dark-alloy 6×3 battle deck (lower ~42%) inside a smoking derelict Fusion Reactor Core Vault with amber/cyan plasma coils — Deep-Sector industrial battle arenas |
| 24 | `res://assets/art/v3_flagship/maps/battle_deck_void_sanctum.png` | `1920×1080` | 8-bit RGB | 2839.7 KB | 2D side-perspective unobstructed flat dark-alloy starbridge 6×3 battle deck (lower ~42%) framed by Void Sanctum columns overlooking a golden-violet black-hole event horizon & ancient relay spires — Endgame / Boss Void Sanctum arenas |

---

## 3. Quality, Alpha & Zero-Overlap Verification Summary

1. **100% Genuine Nano Banana Art**: All 25 assets were generated sequentially 1-by-1 via `image-generator` (exponential backoff timers applied cleanly on intermittent HTTP 503 capacity errors; zero procedural fallbacks).
2. **Full Visual Inspection (`read_file`)**: Every single one of the 25 final assets PLUS two complete 3-way backdrop QA sheets (Black `#000000` / White `#FFFFFF` / Deep Slate `#121622`) covering all 10 character/monster RGBA cutouts and all 10 2×2 VFX flipbooks were visually inspected:
   - `hero_417_combat_avatar.png` and `hero_417_battle_v3.png` clearly present 417's front-3/4 face, crimson scarf, and right mechanical prosthetic arm.
   - All 9 Group B sprites match canonical portraits in mature 6.5-head-tall Seinen proportions with `greenAA = 0` and clean `[0,0,0,0]` corners.
   - All 10 Group C 2×2 flipbooks have `seam_max_alpha = (0, 0)`, zero dark-box edges, and vibrant hand-painted animation progression.
   - All 4 Group D environments are clean `1920×1080` empty stages with unobstructed walkable routes / flat 6×3 tactical combat decks.
3. **Headless Godot 4.8 Import Gate**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` completed with exit code `0`, **0 errors / 0 warnings** on the warm verification pass, and **25/25** `.import` sidecars generated.
4. **Strict Zero-Overlap File Ownership**: Only files inside `01-Godot工程/assets/art/v3_flagship/` (25 PNGs + 25 `.import`s) and `01-Godot工程/docs/V3_0_FLAGSHIP_ART_AND_VFX_MANIFEST.md` were created; zero existing `.gd`, `.tscn`, `.json`, or legacy `assets/` files were modified.
