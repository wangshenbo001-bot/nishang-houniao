# CH02 Venus《熔压》Art Asset Manifest

- **Branch**: `Dm4ever1997/ch02-venus-art`
- **Project Root**: `01-Godot工程/`
- **Total Assets**: **24 / 24** images (+ 24 Godot 4.8 `.import` sidecars)
- **Generator Channel**: **100% Nano Banana Gemini (`image-generator` subagent)** — the sanctioned channel per `ART_BIBLE.md §8` (0 procedural fallbacks).
- **Cutout Pipeline**: Pure flat `#FFFFFF` generation → `01-Godot工程/tools/cutout_clean.swift --units` (straight-alpha floodfill + multi-ring anti-halo defringe + RGB edge bleed) + targeted interior pure-white pocket cleanup where needed → verified visually on `#1F2630` / `#161B22` dark slate previews via `read_file`.
- **Headless Import Verification**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` — **0 import errors** on all 24 new assets.
- **Taboo Audit (24/24 PASS)**: Zero sun discs, zero blue sky, zero hot-air balloons, zero moons/satellites in sky, zero baked text/letters/numbers/gauge numerals/UI/watermarks/logos/borders; all 4 combat units face strictly **LEFT** with full uncropped silhouettes.

---

## A. 3/4 Top-Down Walkable Exploration Map Backgrounds (2 / 2)

| # | Asset Path | Dimensions | Format | Alpha | Size | Generator | QA & Notes |
|---|---|---|---|---|---|---|---|
| 1 | `01-Godot工程/assets/prologue/map/venus_cloud/background.png` | `1920×1080` | PNG | RGB (no alpha) | 3964.7 KB | Nano Banana Gemini | PASS (1st gen, resumed from approved batch). 40° elevated 3/4 view matching `p1_pipe`/`m2_valles`: riveted floating anchor exterior deck, left K-7 docking airlock, gauge bay, comms mast, supply pod, fuel valve, right sealed bulkhead door, boiling ochre sulfuric cloud sea. |
| 2 | `01-Godot工程/assets/prologue/map/venus_anchor/background.png` | `1920×1080` | PNG | RGB (no alpha) | 3968.7 KB | Nano Banana Gemini | PASS (1st gen, resumed from approved batch). Interior Pressure Valve Corridor & Old Anchor Core chamber: wide unobstructed steel catwalk, 3 brass balancing valves, warm amber pressurized control room bay, right circular Old Anchor A-1 pedestal chamber. |

---

## B. 2D 6×3 Tactical Battle Background (1 / 1)

| # | Asset Path | Dimensions | Format | Alpha | Size | Generator | QA & Notes |
|---|---|---|---|---|---|---|---|
| 3 | `01-Godot工程/assets/art/backgrounds/bg_venus_anchor_2d.png` | `1672×941` | PNG | RGB (no alpha) | 2469.0 KB | Nano Banana Gemini | PASS (1st gen, resumed from approved batch). Exact match to `bg_zone2_smelter_2d.png` (`1672×941`). Lower ~55% unobstructed riveted dark-steel floor for 6×3 grid overlay; upper arched armored observation windows into golden sulfuric cloud vortices and brass manifolds. |

---

## C. Combat Unit Cutout Portraits — Facing LEFT (4 / 4)

| # | Asset Path | Dimensions | Format | Alpha | Size | Generator | QA & Notes |
|---|---|---|---|---|---|---|---|
| 4 | `01-Godot工程/assets/art/units/venus_pressure_valve.png` | `996×854` | PNG | RGBA (`0..255`) | 1131.8 KB | Nano Banana Gemini | PASS (resumed from approved batch). Facing LEFT. Riveted brass-and-iron quad-walker pressure regulator with steam stack, tick-only amber gauge, and left-aimed nozzle cannon. Verified on `#1F2630` dark slate: zero white halo, clean leg truss cutouts. |
| 5 | `01-Godot工程/assets/art/units/venus_furnace_unit.png` | `947×865` | PNG | RGBA (`0..255`) | 1229.2 KB | Nano Banana Gemini | PASS (1st gen). Facing LEFT. Squat armored furnace-drone construct on quad hydraulic legs with hinged left riveted pressure shield, grate-contained molten ember belly, twin copper boiler tanks. `cutout_clean.swift` cleared `3630` interior hole px; verified on dark slate: zero white halo. |
| 6 | `01-Godot工程/assets/art/units/venus_recycler.png` | `826×1011` | PNG | RGBA (`0..255`) | 1129.2 KB | Nano Banana Gemini | PASS (1st gen + interior pocket cleanup). Facing LEFT. Night City dark-gunmetal salvage combat mech with geometric scuffed crimson warning stripes (no text), cold-blue optical slit, hydraulic pincer claw & rotary cutter. Post-`cutout_clean.swift` inspection caught 2 tiny enclosed white pockets (waist cable loop & lower-right ankle piston); both removed with 1px defringe and re-verified clean on dark slate. |
| 7 | `01-Godot工程/assets/art/units/boss_a1.png` | `1098×831` | PNG | RGBA (`0..255`) | 1211.0 KB | Nano Banana Gemini | PASS (succeeded after 2 capacity-503 cooldowns + interior pocket cleanup). Facing LEFT, wide 4:3 2-tile Boss presence. Colossal riveted dark-iron anchor core tower on 4 bolted deck-clamp buttress legs, glowing amber furnace slats, twin lateral brass side-valve cannons, tick-only analog gauge. Post-`cutout_clean.swift` inspection caught 4 enclosed white pipe-arch pockets; all 4 removed with 2px defringe while keeping cream gauge dial intact, re-verified clean on dark slate. |

---

## D. Element Medallion Icons — 128×128 RGBA Transparent (3 / 3)

All 3 icons match the riveted dark-iron/bronze circular industrial medallion silhouette, outer ink weight, and core contrast of `elem_thermal.png`, `elem_gravity.png`, and `elem_electromagnetic.png`. Verified side-by-side at both `128×128` and `48×48` on `#161B22` dark slate.

| # | Asset Path | Dimensions | Format | Alpha | Size | Generator | QA & Notes |
|---|---|---|---|---|---|---|---|
| 8 | `01-Godot工程/assets/icons/elem_pressure.png` | `128×128` | PNG | RGBA (`0..255`) | 31.0 KB | Nano Banana Gemini | PASS (succeeded after 2 capacity-503 retries). Signature warm brass `#E0B04A`: riveted bronze/dark-iron pressure-valve bezel with luminous golden swirling high-pressure vortex core. Crisp at 128px & 48px, zero halo. |
| 9 | `01-Godot工程/assets/icons/elem_radiation.png` | `128×128` | PNG | RGBA (`0..255`) | 30.6 KB | Nano Banana Gemini | PASS (succeeded after 1 capacity-503 cooldown). Signature toxic green `#B7E34A`: riveted dark-gunmetal containment ring with 3 bolted hazard lugs and luminous green radiation trefoil + concentric decay arcs. Crisp at 128px & 48px, zero halo. |
| 10 | `01-Godot工程/assets/icons/elem_biochemical.png` | `128×128` | PNG | RGBA (`0..255`) | 30.9 KB | Nano Banana Gemini | PASS (1st gen). Signature crimson-violet `#C05A8B`: riveted bronze/dark-iron bio-containment ring with luminous magenta-violet DNA double-helix intertwined with biohazard emblem. Crisp at 128px & 48px, zero halo. |

---

## E. Venus Pressure Card Artworks — 4:3 Full-Bleed JPG (8 / 8)

All 8 cards resized via Lanczos cover-crop to `1152×864` RGB JPEG (quality 92, 4:4:4 chroma, matching existing `assets/art/cards/*.jpg` convention), full-bleed with zero borders, frames, or text.

| # | Asset Path | Dimensions | Format | Alpha | Size | Generator | QA & Notes |
|---|---|---|---|---|---|---|---|
| 11 | `01-Godot工程/assets/art/cards/pressure_bullet.jpg` | `1152×864` | JPEG | RGB (no alpha) | 460.9 KB | Nano Banana Gemini | PASS (resumed from approved batch). Condensed brass shock-ring projectile blasting through Venusian deck steam. |
| 12 | `01-Godot工程/assets/art/cards/gale_wall.jpg` | `1152×864` | JPEG | RGB (no alpha) | 455.3 KB | Nano Banana Gemini | PASS (resumed from approved batch). Horizontal compressed golden-amber air wall deflecting riveted shrapnel and steam. |
| 13 | `01-Godot工程/assets/art/cards/compressed_chamber.jpg` | `1152×864` | JPEG | RGB (no alpha) | 460.0 KB | Nano Banana Gemini | PASS (resumed & visually re-verified). Heavy bolted brass cylinder glowing white-amber inside tightening compression bands. |
| 14 | `01-Godot工程/assets/art/cards/high_pressure_tank.jpg` | `1152×864` | JPEG | RGB (no alpha) | 433.0 KB | Nano Banana Gemini | PASS (resumed & visually re-verified). Twin weathered bronze canisters venting twin golden jet plumes, blank tick-only gauges. |
| 15 | `01-Godot工程/assets/art/cards/vacuum_cavity.jpg` | `1152×864` | JPEG | RGB (no alpha) | 446.6 KB | Nano Banana Gemini | PASS (1st gen). Pitch-black imploding obsidian void sphere ripping golden mist, bolts, and buckled iron bulkhead plates inward. |
| 16 | `01-Godot工程/assets/art/cards/pressure_valve.jpg` | `1152×864` | JPEG | RGB (no alpha) | 440.0 KB | Nano Banana Gemini | PASS (succeeded after 1 capacity-503 retry). Prosthetic iron hand cranking giant brass relief wheel; twin symmetrical steam jets forming translucent golden shield arc; tick-only gauge. |
| 17 | `01-Godot工程/assets/art/cards/sonic_cannon.jpg` | `1152×864` | JPEG | RGB (no alpha) | 457.3 KB | Nano Banana Gemini | PASS (1st gen). Wide riveted brass acoustic dish firing serrated concentric golden shockwave arcs down an anchor corridor. |
| 18 | `01-Godot工程/assets/art/cards/asphyxia_field.jpg` | `1152×864` | JPEG | RGB (no alpha) | 431.3 KB | Nano Banana Gemini | PASS (1st gen). Heavy downward-spiraling ochre-gray sulfuric vortex swallowing anchor bay struts, pipes, and brass work lantern. |

---

## F. Venus Arrival Dynamic Comic Panels — 16:9 PNG (6 / 6)

Convention note: Existing comic directories (`assets/prologue/comic/opening/`, `departure/`, `mars/`) store `1920×1080` RGB PNG files with zero baked subtitles/borders. Venus arrival panels are placed at `assets/prologue/comic/venus_arrival/panel_01.png` .. `panel_06.png` (`1920×1080` RGB PNG) per chapter specification and `CH02-VENUS.md §7`.

| # | Asset Path | Dimensions | Format | Alpha | Size | Generator | QA & Notes |
|---|---|---|---|---|---|---|---|
| 19 | `01-Godot工程/assets/prologue/comic/venus_arrival/panel_01.png` | `1920×1080` | PNG | RGB (no alpha) | 3515.7 KB | Nano Banana Gemini | PASS (resumed & visually re-verified). Beat 1: K-7 colony ship diving diagonally into swirling golden-ochre Venusian sulfuric cloud banks (no sun disc, no blue sky). |
| 20 | `01-Godot工程/assets/prologue/comic/venus_arrival/panel_02.png` | `1920×1080` | PNG | RGB (no alpha) | 3412.4 KB | Nano Banana Gemini | PASS (resumed from approved batch). Beat 2: Riveted iron floating Anchor Station A-1 suspended like a monumental nail in golden clouds (no balloons). |
| 21 | `01-Godot工程/assets/prologue/comic/venus_arrival/panel_03.png` | `1920×1080` | PNG | RGB (no alpha) | 3339.2 KB | Nano Banana Gemini | PASS (resumed from approved batch). Beat 3: Dim anchor station bulkhead showing two distinct eras of scratched metallic hull markings and abandoned crew tags (no readable text). |
| 22 | `01-Godot工程/assets/prologue/comic/venus_arrival/panel_04.png` | `1920×1080` | PNG | RGB (no alpha) | 3740.3 KB | Nano Banana Gemini | PASS (resumed from approved batch). Beat 4: Three massive brass balancing valves and trembling tick-only gauges venting hot steam as a prosthetic hand reaches for a wheel. |
| 23 | `01-Godot工程/assets/prologue/comic/venus_arrival/panel_05.png` | `1920×1080` | PNG | RGB (no alpha) | 3883.9 KB | Nano Banana Gemini | PASS (resumed & visually re-verified). Beat 5: Colossal Old Anchor A-1 central machine pedestal roaring awake with deep amber furnace slats and towering steam plumes. |
| 24 | `01-Godot工程/assets/prologue/comic/venus_arrival/panel_06.png` | `1920×1080` | PNG | RGB (no alpha) | 3090.3 KB | Nano Banana Gemini | PASS (1st gen). Beat 6: K-7 (exact hull/fin/beacon match to `m2_01_space.png` & `panel_01.png`) climbing out of Venus's amber cloud ceiling into dark starlit void toward a small distant half-shadowed banded Jupiter (zero moons/satellites, zero sun disc). |
