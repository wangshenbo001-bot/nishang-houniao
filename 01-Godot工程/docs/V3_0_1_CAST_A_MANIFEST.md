# 《逆熵-候鸟》v3.0.1 Parallel Track B — Core Cast Group A Unified Art & Regional Pose Manifest

- **Track / Branch**: `v301-cast-crew-portraits-a` (`Dm4ever1997/v301-cast-crew-portraits-a`)
- **Asset Root**: `res://assets/art/v301_cast_a/` (`01-Godot工程/assets/art/v301_cast_a/`)
- **Total Delivered Assets**: **18** RGBA PNGs (**9** `896×1152` thigh-up standing portraits + **5** `512×768` full-body head-to-boots 3/4 isometric exploration actors + **4** `256×256` bust avatars) + **18** Godot 4.8 `.import` sidecars
- **Master Visual Style Anchor**: `res://assets/art/v3_flagship/units/hero_417_battle_v3.png`
  - Every single one of the 14 generated PNGs referenced `hero_417_battle_v3.png` directly as its Master Art-Style Reference to lock in **100% art-style unity**: bold variable-weight calligraphic black ink contours, high-contrast cel-gouache chiaroscuro shading with solid black shadow blocks, cool-cyan & warm-amber dual rim lighting, weathered sci-fi fabric textures, and mature gritty 6.5–7-head-tall Seinen proportions.
- **Generation Discipline**: 100% genuine Nano Banana (`image-generator`) strictly sequential 1-by-1 generation on solid `#00FF00` chroma-key green with BFS exterior + interior enclosed-hole extraction, 4 px edge despill, and strict `greenAA = 0` verification. Zero procedural placeholders, zero baked text/letters/numbers/watermarks.
- **Headless Import Gate**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` (`Godot Engine v4.8.stable.official.6b1d9928d`) — warm verification pass exited `0`, **0 errors, 0 warnings**, **18/18** `.import` sidecars verified.

---

## 1. Playtest Directives Addressed

1. **Unified Art Direction with Protagonist `417`'s Battle Model**:
   - Eliminated stylistic mismatch across the old prologue/v3.0.0 character set (soft airbrushed anime shading on `418`, desaturated charcoal pencil-wash on `伊内斯` and `老陈`) by re-rendering all four core cast members (`418` 苏未晞, `老陈` 陈守义, `托马` Toma, `伊内斯` Ines) in the exact calligraphic black-ink cel-gouache chiaroscuro language of `hero_417_battle_v3.png`, while preserving each character's canonical age, face, hair, scars, and iconic gear.
2. **Distinct Regional, Emotional & Scene-Specific Poses (Zero Copy-Paste Swaps)**:
   - Every character variant features a genuinely distinct body silhouette, torso angle, arm/hand gesture, prop interaction, lighting shift, and facial expression tailored to its specific story context (safe ship cabin/hub vs. harsh planetary gale/ruin breach vs. solemn emotional clue revelation vs. emergency lockdown).

---

## 2. Complete 18-Asset Inventory & Verification Matrix

### Group 1 · `418` 苏未晞 (17yo Co-Lead Navigator — 6 Assets)

| # | `res://` Path | Dimensions | Mode | Size | Alpha / Chroma QA Audit | Scene / Pose & Regional Context |
|---|---|---|---|---|---|---|
| 01 | `res://assets/art/v301_cast_a/portraits/418_standing_calm.png` | `896×1152` | 8-bit RGBA | 886.0 KB | `62.1%` trans, `36.7%` opq, `1.2%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Ship Cabin / Bridge Navigation**: Poised 3/4 stance, glowing cyan holographic star-slate on left forearm, right hand raised in assured calm briefing gesture |
| 02 | `res://assets/art/v301_cast_a/portraits/418_standing_alert.png` | `896×1152` | 8-bit RGBA | 905.3 KB | `61.3%` trans, `37.5%` opq, `1.2%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Planetary Field / Combat Warning**: Dynamic wind-braced forward stance, braid & vest straps whipped sideways, both hands bracing amber-crimson hazard waveform scanner, urgent shouted warning |
| 03 | `res://assets/art/v301_cast_a/portraits/418_standing_emotional.png` | `896×1152` | 8-bit RGBA | 823.4 KB | `64.0%` trans, `35.1%` opq, `0.8%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Solemn Clue Revelation / Late-Chapter**: Introspective 3/4 turn, dimmed holo-slate lowered at left side, right hand clutching brass migratory-ark bird badge at collar, poignant resolute gaze |
| 04 | `res://assets/art/v301_cast_a/actors/actor_418_mature.png` | `512×768` | 8-bit RGBA | 258.3 KB | `75.3%` trans, `23.1%` opq, `1.6%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Ship / Safe Hub Exploration Model**: Upright grounded 6.5-head-tall 3/4 isometric stance holding glowing cyan star-slate tablet |
| 05 | `res://assets/art/v301_cast_a/actors/actor_418_hazard_field.png` | `512×768` | 8-bit RGBA | 337.6 KB | `67.4%` trans, `30.2%` opq, `2.4%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Planetary Exterior / Deep-Sector Hazard Model**: Braced low-center-of-gravity wide expedition stride leaning into gale with flying braid & forward-raised amber-crimson holo-scanner |
| 06 | `res://assets/art/v301_cast_a/avatars/418.png` | `256×256` | 8-bit RGBA | 83.6 KB | `51.6%` trans, `44.1%` opq, `4.4%` AA · `greenAA=0` · corners `[0,0,0,0]` | Crisp bust avatar cropped cleanly from `418_standing_calm.png` |

### Group 2 · `老陈` 陈守义 (~60yo Grizzled Veteran Navigator — 4 Assets)

| # | `res://` Path | Dimensions | Mode | Size | Alpha / Chroma QA Audit | Scene / Pose & Regional Context |
|---|---|---|---|---|---|---|
| 07 | `res://assets/art/v301_cast_a/portraits/chen_standing_default.png` | `896×1152` | 8-bit RGBA | 1061.0 KB | `51.4%` trans, `47.6%` opq, `1.0%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Ship Deck / Mentor Briefing**: Relaxed veteran 3/4 stance, weathered steel pipe-wrench slung casually over shoulders, left hand in pocket, seasoned wry mentor half-smile |
| 08 | `res://assets/art/v301_cast_a/portraits/chen_standing_grave.png` | `896×1152` | 8-bit RGBA | 1282.1 KB | `44.2%` trans, `54.5%` opq, `1.2%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Mars Dust-Storm / High-Stakes Crisis**: Dramatic wind-swept stance, void-coat collar popped, left gloved hand gripping strap, right scarred gloved hand thrusting glowing brass astrolabe compass forward, stern clenched jaw |
| 09 | `res://assets/art/v301_cast_a/actors/actor_chen_mature.png` | `512×768` | 8-bit RGBA | 308.0 KB | `68.3%` trans, `30.1%` opq, `1.6%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Full-Body Exploration Model**: 6.5-head-tall grounded 3/4 stance with wrench lowered in right hand and left hand in pocket |
| 10 | `res://assets/art/v301_cast_a/avatars/chen.png` | `256×256` | 8-bit RGBA | 103.3 KB | `39.4%` trans, `56.1%` opq, `4.5%` AA · `greenAA=0` · top corners `[0,0]` | Crisp bust avatar cropped cleanly from `chen_standing_default.png` |

### Group 3 · `托马` Toma (~38yo Burly Cyber-Industrial Heavy Mechanic — 4 Assets)

| # | `res://` Path | Dimensions | Mode | Size | Alpha / Chroma QA Audit | Scene / Pose & Regional Context |
|---|---|---|---|---|---|---|
| 11 | `res://assets/art/v301_cast_a/portraits/toma_standing_default.png` | `896×1152` | 8-bit RGBA | 1114.1 KB | `52.4%` trans, `46.7%` opq, `1.0%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Engineering Bay / Reactor Maintenance**: Broad-shouldered muscular stance wearing exo-harness shoulder plates over rolled-sleeve coveralls, wiping engine oil off heavy pipe-wrench with rag, warm boisterous comrade grin |
| 12 | `res://assets/art/v301_cast_a/portraits/toma_standing_brace.png` | `896×1152` | 8-bit RGBA | 1277.7 KB | `47.0%` trans, `51.6%` opq, `1.4%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Planetary Ruin Collapse / Combat Breach**: High-tension forward-braced diagonal stance, veins & amber-heated exo-pistons straining, both gauntleted hands gripping sparking plasma cutting-lance, fierce shouted warning |
| 13 | `res://assets/art/v301_cast_a/actors/actor_toma_mature.png` | `512×768` | 8-bit RGBA | 323.7 KB | `68.4%` trans, `29.6%` opq, `2.0%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Full-Body Exploration Model**: 6.5–7-head-tall grounded 3/4 stance with heavy pipe-wrench over right shoulder and left hand on utility belt |
| 14 | `res://assets/art/v301_cast_a/avatars/toma.png` | `256×256` | 8-bit RGBA | 97.5 KB | `44.1%` trans, `52.5%` opq, `3.4%` AA · `greenAA=0` · top corners `[0,0]` | Crisp bust avatar cropped cleanly from `toma_standing_default.png` |

### Group 4 · `伊内斯` Ines (~58yo Seasoned Resilient Quartermaster — 4 Assets)

| # | `res://` Path | Dimensions | Mode | Size | Alpha / Chroma QA Audit | Scene / Pose & Regional Context |
|---|---|---|---|---|---|---|
| 15 | `res://assets/art/v301_cast_a/portraits/ines_standing_default.png` | `896×1152` | 8-bit RGBA | 1020.1 KB | `57.3%` trans, `41.9%` opq, `0.8%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Ship Galley / Supply Bay**: Warm grounded 3/4 stance, silver-gray low ponytail, patched rust-burgundy canvas apron over rolled dark-charcoal work shirt, arms folded comfortably with calm maternal toughness |
| 16 | `res://assets/art/v301_cast_a/portraits/ines_standing_stern.png` | `896×1152` | 8-bit RGBA | 1171.1 KB | `49.1%` trans, `50.0%` opq, `0.9%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Ration Shortage / Emergency Lockdown**: Unfolded authoritative stance, left hand raising illuminated amber supply-ration manifest slate (graphic bars only), right hand planted firmly on riveted sealed steel cryo-case, fierce protective glare |
| 17 | `res://assets/art/v301_cast_a/actors/actor_ines_mature.png` | `512×768` | 8-bit RGBA | 331.2 KB | `67.6%` trans, `30.8%` opq, `1.6%` AA · `greenAA=0` · corners `[0,0,0,0]` | **Full-Body Exploration Model**: 6.5-head-tall grounded 3/4 stance, right hand on hip and left hand carrying weathered slate-steel supply crate |
| 18 | `res://assets/art/v301_cast_a/avatars/ines.png` | `256×256` | 8-bit RGBA | 104.0 KB | `41.9%` trans, `54.7%` opq, `3.4%` AA · `greenAA=0` · top corners `[0,0]` | Crisp bust avatar cropped cleanly from `ines_standing_default.png` |

---

## 3. Dual-Matte Visual Inspection, Godot Import & Ownership Gate

1. **Dual-Matte Cutout Inspection (`read_file`)**:
   - Every individual cutout (14 full PNGs + 4 `256×256` avatars) AND two full 15-panel ensemble comparison contact sheets placing `hero_417_battle_v3.png` directly next to all 14 new cutouts on **Dark Obsidian (`#0D111A`)** and **Warm Bronze (`#2A1F18`)** were visually inspected.
   - All 18 files passed programmatic + visual audit with `greenAA = 0`, zero green edge halo, razor-sharp calligraphic ink edges, and 100% ensemble style unity with `hero_417_battle_v3.png`.
2. **Godot 4.8 Headless Import Gate**:
   - `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` completed with exit code `0`; warm verification pass completed with **0 errors, 0 warnings**, and **18/18** `.import` sidecars generated cleanly.
3. **Strict Zero-Overlap File Ownership**:
   - Modified/created files exist **exclusively** inside `01-Godot工程/assets/art/v301_cast_a/**` (18 PNGs + 18 `.import` sidecars) and `01-Godot工程/docs/V3_0_1_CAST_A_MANIFEST.md`.
   - Zero `.gd`, `.tscn`, `.json`, or legacy `assets/` files were touched.

---

## 4. Token Accounting Summary (Worker + All `image-generator` Subagents)

Measured directly from local session transcripts (`dca34e4b-0107-4188-aa7a-58d1bb4b153f` + all 15 sequential `image-generator` runs, including 1 transient HTTP 503 attempt retried cleanly after a 20 s backoff timer):

| Scope | Steps | Input Tokens | Cache Read Tokens | Output Tokens | Non-Cached (`In + Out`) | Total (`In + Cache + Out`) |
|---|---:|---:|---:|---:|---:|---:|
| Parent Worker (`dca34e4b`) | 59+ | 200,372 | 4,802,399 | 48,356 | 248,728 | 5,051,127 |
| 15 `image-generator` Subagents | 78 | 253,843 | 587,079 | 75,801 | 329,644 | 916,723 |
| **Combined Grand Total** | **137+** | **454,215** | **5,389,478** | **124,157** | **578,372** | **5,967,850** |
