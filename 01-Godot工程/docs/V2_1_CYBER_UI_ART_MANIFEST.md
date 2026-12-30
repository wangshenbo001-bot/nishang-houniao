# 《逆熵-候鸟》v2.1 Cosmic-Cyberpunk Modular UI Plates & Arcade Key-Art Manifest (Track D)

- **Track / Branch**: `v210-cyber-ui-art-kit` (`Dm4ever1997/v210-cyber-ui-art-kit`)
- **Asset Root**: `res://assets/art/v21_cyber_ui/` (`01-Godot工程/assets/art/v21_cyber_ui/`)
- **Total Delivered Assets**: **8** genuine hand-inked Nano Banana PNGs (5 RGBA modular UI plates + 3 `16:9` RGB arcade key-art banners) + **8** Godot `.import` sidecars
- **Art Pipeline**: 100% genuine Nano Banana (`image-generator`) strictly sequential 1-by-1 generation — **0 procedural placeholders**, **0 baked text / letters / numbers / watermarks**
- **Stylistic Unity Reference**: Anchored directly to `res://assets/art/v2_commercial/frames/card_frame_universal.png`, `card_frame_overcap_mythic.png`, `ui/minigame_lounge_bg.png`, and `ui/prebattle_holotable_bg.png` — crisp tapering black calligraphic ink linework, weathered dark obsidian-titanium & brushed gunmetal armor plates, burnished antique brass/gold accents & micro-rivets, and restrained glowing electric-cyan (`#46E8FF`), cosmic-violet/magenta (`#A855FF` / `#E055FF`), and molten-amber (`#F5A623`) energy conduits.
- **Headless Import Gate**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` (Godot `4.8.stable.official.6b1d9928d`) — **0 errors, 0 warnings** on warm pass; **8/8** `.import` sidecars verified.

---

## 1. Complete 8-Asset Inventory & Alpha / Channel Verification

### Group A · Modular Hand-Inked Cosmic-Cyberpunk RGBA UI Plates (5 Assets)

All 5 RGBA plates were visually verified on a **3-way backdrop QA sheet** (Pure Black `#000000`, Pure White `#FFFFFF`, and Deep Starship Slate `#121622`) and channel-audited for `[0, 0, 0, 0]` transparent corners, zero green chroma spill (`greenAA = 0` on all 4 chroma-keyed plates), and zero white/dark edge halo.

| # | `res://` Path | Dimensions | Mode | Size | Alpha Channel Profile | Cutout / Fit Pipeline |
|---|---|---|---|---|---|---|
| 01 | `res://assets/art/v21_cyber_ui/cyber_engage_button_plate.png` | `512×144` | 8-bit RGBA | 113.8 KB | `12.9%` trans, `84.4%` opaque, `2.7%` AA · `greenAA=0` · corners `[0,0,0,0]` | `#00FF00` BFS flood-fill + interior clasp-loop hole extraction + despill + undistorted 1:1 end-cap 3-slice center-rail fit |
| 02 | `res://assets/art/v21_cyber_ui/cyber_header_banner_plate.png` | `1024×128` | 8-bit RGBA | 153.5 KB | `17.0%` trans, `80.5%` opaque, `2.5%` AA · `greenAA=0` · corners `[0,0,0,0]` | `#00FF00` BFS flood-fill + despill + undistorted 1:1 end-cap 3-slice center-rail expansion to exact `8:1` masthead |
| 03 | `res://assets/art/v21_cyber_ui/cyber_holo_pedestal_ring.png` | `512×256` | 8-bit RGBA | 151.3 KB | `57.3%` trans, `19.4%` opaque, `23.3%` AA · corners `[0,0,0,0]` | `#000000` black-to-alpha hybrid matte (opaque hand-inked titanium/brass projector disc + luminance-unpremultiplied cyan/magenta holo rings & smooth-feathered upward volumetric beam) |
| 04 | `res://assets/art/v21_cyber_ui/cyber_element_hex_socket.png` | `256×256` | 8-bit RGBA | 103.0 KB | `32.0%` trans, `66.3%` opaque, `1.8%` AA · `greenAA=0` · corners `[0,0,0,0]` | `#00FF00` BFS flood-fill + despill + centered aspect-preserving `1:1` fit |
| 05 | `res://assets/art/v21_cyber_ui/cyber_hud_unit_frame.png` | `640×192` | 8-bit RGBA | 181.9 KB | `9.4%` trans, `88.8%` opaque, `1.9%` AA · `greenAA=0` · corners `[0,0,0,0]` | `#00FF00` BFS flood-fill + despill + undistorted 1:1 corner 3-slice fit |

### Group B · Full-Bleed `16:9` Painted Arcade Key-Art Banners (3 Assets)

All 3 banners are opaque 24-bit RGB `640×360` (`16:9`) full-bleed hand-inked graphic-novel paintings with zero baked text, zero borders, and direct continuity with `minigame_lounge_bg.png`.

| # | `res://` Path | Dimensions | Mode | Size | Mini-Game Subject Summary |
|---|---|---|---|---|---|
| 06 | `res://assets/art/v21_cyber_ui/banner_stardrift.png` | `640×360` | 8-bit RGB | 410.8 KB | **Mini-Game 1 · Star-Drift Pulse Scanner (`星漂脉冲扫图`)**: Weathered gunmetal-and-brass micro-shuttle banking through an asteroid belt while firing a pulsing cyan magnetic tractor beam to reel in glowing pink-purple amethyst nebula crystals |
| 07 | `res://assets/art/v21_cyber_ui/banner_matrix_duel.png` | `640×360` | 8-bit RGB | 415.2 KB | **Mini-Game 2 · Negentropy Matrix Duel (`逆熵矩阵对弈`)**: Inside the Migrant starship lounge, a gloved articulated cybernetic hand lowers a glowing neon-cyan & gold hexagonal quantum chip onto an illuminated 3×3 holographic cyberpunk astrolabe board |
| 08 | `res://assets/art/v21_cyber_ui/banner_harmonic.png` | `640×360` | 8-bit RGB | 443.1 KB | **Mini-Game 3 · Core Harmonic Calibration (`核心谐波校准`)**: Radiant obsidian-and-gold gyroscopic Reverse-Entropy Reactor Core suspended inside a riveted dark starship engine vault, orbited by concentric golden-cyan & cosmic-violet holographic waveform rings and oscilloscope arcs |

---

## 2. Exact RGBA Interior Cavity Rects, Patch Margins & Anchor Specs

Measured directly from the final delivered PNG pixel buffers so downstream Godot UI scripts (`StyleBoxTexture`, `NinePatchRect`, `TextureButton`, `TextureRect`) can overlay dynamic typography, HP bars, icons, and holograms with zero bezel overlap:

| Asset | Outer Alpha BBox `(x, y, w, h)` | Safe Overlay Cavity Rect `(x, y, w, h)` | Safe Content Margins `(L, T, R, B)` | Recommended `StyleBoxTexture` / `NinePatchRect` Texture Margins `(L, T, R, B)` | Interior Base Tone (Avg RGB) |
|---|---|---|---|---|---|
| `cyber_engage_button_plate.png` (`512×144`) | `(2, 2, 507, 140)` | `(47, 46, 419, 62)` | `(47, 46, 46, 36)` | `(136, 44, 136, 44)` *(horizontal stretch only on straight center rail)* | `#20242D` (`32, 36, 45`) |
| `cyber_header_banner_plate.png` (`1024×128`) | `(3, 3, 1018, 122)` | `(41, 29, 942, 68)` | `(41, 29, 41, 31)` | `(180, 32, 180, 32)` *(horizontal stretch only on straight center rail)* | `#171B27` (`23, 27, 39`) |
| `cyber_element_hex_socket.png` (`256×256`) | `(11, 4, 234, 247)` | Circular recess center `(128, 127)`, diameter `124 px` (`r = 62 px`); inscribed square `(84, 83, 88, 88)` | `(65, 65, 65, 67)` full recess; `(84, 83, 84, 85)` safe square | Fixed `1:1` aspect (`TextureRect` `STRETCH_KEEP_ASPECT_CENTERED`) | `#1A1F2A` (`26, 31, 42`) |
| `cyber_hud_unit_frame.png` (`640×192`) | `(3, 3, 634, 186)` | `(39, 32, 562, 128)` | `(39, 32, 39, 32)` | `(140, 48, 140, 48)` *(clean horizontal/vertical stretch on straight rails)* | `#161A24` (`22, 26, 36`) |
| `cyber_holo_pedestal_ring.png` (`512×256`) | `(113, 4, 286, 247)` | Emitter disc base: `(113, 134, 286, 117)` · Projection cone anchor center: `(256, 148)` · Upward beam field: `y = 4..160` | Anchor projected Boss/Card feet or bottom edge at `y ≈ 148` (`58%` height) | Fixed `2:1` aspect (`TextureRect`, normal alpha blend or optional additive pass for extra bloom) | Transparent glow over dark UI |

---

## 3. Target Godot UI Integration Bindings (v2.1 UI Upgrade Tracks)

| Asset (`res://assets/art/v21_cyber_ui/...`) | Primary Target Screens & Scripts | Intended Usage |
|---|---|---|
| `cyber_engage_button_plate.png` | `src/ui/commercial_ui_theme.gd`, `src/prologue/ui/v2_meta_ui_chrome.gd`, `src/ui/battle_screen.gd`, `src/prologue/ui/prologue_title_overlay.gd` | Hero primary CTA button plate ("开始作战 / ENGAGE / 出击 / 确认构筑 / 结束回合" with `StyleBoxTexture` hover/pressed brightness/gold modulate) |
| `cyber_header_banner_plate.png` | `src/prologue/ui/v2_meta_ui_chrome.gd`, `src/prologue/ui/armory_backpack_ui.gd`, `src/prologue/ui/prologue_skill_tree_modal.gd`, `src/minigames/ui/minigame_arcade_hub.gd` | Full-width top screen masthead bar housing dynamic Chinese/English titles, currency readouts, and chapter telemetry |
| `cyber_holo_pedestal_ring.png` | `src/prologue/prologue_battle_bridge.gd` (Pre-Battle Briefing), `src/prologue/ui/armory_backpack_ui.gd` (Codex / Card Magnifier), `src/ui/card_preview_popup.gd` | Holographic projection emitter placed directly beneath Enemy/Boss briefing silhouettes and magnified inspected cards |
| `cyber_element_hex_socket.png` | `src/prologue/ui/armory_backpack_ui.gd` (3-Element Triad Reactor Rack), `src/prologue/ui/prologue_skill_tree_modal.gd` (Constellation Tech Tree keystones), `src/ui/battle_screen.gd` (Active Element Core badge) | Sculptural socket bezel behind dynamic element glyphs and unlocked constellation keystone icons |
| `cyber_hud_unit_frame.png` | `src/ui/battle_screen.gd`, `src/ui/ui_theme.gd`, `src/prologue/ui/prologue_hud.gd` | Tactical combat unit status frame housing Player `417` and Boss nameplates, HP/Armor bars, Overdrive gauges, and status badges |
| `banner_stardrift.png` | `src/minigames/ui/minigame_arcade_hub.gd`, `src/minigames/ui/stardrift_view.gd` | Mini-Game 1 (*Star-Drift Pulse Scanner*) Arcade Hub selection card key-art & loading/intro header |
| `banner_matrix_duel.png` | `src/minigames/ui/minigame_arcade_hub.gd`, `src/minigames/ui/matrix_duel_view.gd` | Mini-Game 2 (*Negentropy Matrix Duel*) Arcade Hub selection card key-art & match intro header |
| `banner_harmonic.png` | `src/minigames/ui/minigame_arcade_hub.gd`, `src/minigames/ui/harmonic_view.gd` | Mini-Game 3 (*Core Harmonic Calibration*) Arcade Hub selection card key-art & calibration intro header |

---

## 4. Verification & Zero-Overlap Audit Summary

1. **100% Genuine Nano Banana Art**: All 8 assets were painted sequentially 1-by-1 via `image-generator` (handling intermittent HTTP 503 capacity windows with clean scheduled backoff timers; zero procedural fallback).
2. **Visual & Dual-Backdrop Inspection**: All 8 final PNGs and the 3-way RGBA backdrop QA contact sheet (Black / White / Starship Slate) were visually inspected via `read_file` — zero baked text/numbers/watermarks, zero chroma-green fringe, zero white/dark edge halo, and exact visual consistency with `v2_commercial/frames/card_frame_*.png`.
3. **Headless Godot 4.8 Import**: Executed `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` (warm verification pass exited `0` with **0 errors and 0 warnings**, generating **8/8** `.import` sidecars).
4. **Strict Zero-Overlap File Ownership**: Only `01-Godot工程/assets/art/v21_cyber_ui/*` (8 PNGs + 8 `.import`s) and `01-Godot工程/docs/V2_1_CYBER_UI_ART_MANIFEST.md` were added; zero existing project files were modified.
