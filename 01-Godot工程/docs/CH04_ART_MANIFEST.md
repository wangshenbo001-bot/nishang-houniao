# CH04 Tau Ceti e《碎环》Art Asset Manifest

- **Branch**: `Dm4ever1997/ch04-art` (branched from `feature/ch03-ch05-batch1` @ `022e7548`)
- **Project Root**: `01-Godot工程/`
- **Total Assets**: **16 / 16** images (+ **16 / 16** Godot 4.8 `.import` sidecars)
- **Generator Channel**: **100% Nano Banana Gemini (`image-generator` subagent)** — zero procedural/Pillow fallbacks.
- **Official Concept Art References Followed**:
  - `03-全流程总策划与接力包/06-设定集/01-星球设定/world_04_tauceti.jpg`
  - `03-全流程总策划与接力包/06-设定集/03-章节照片/CH04/ch04_01.jpg`, `ch04_02.jpg`, `ch04_03.jpg`
  - `03-全流程总策划与接力包/06-设定集/05-美术规范.md`
  - `01-Godot工程/docs/CH03_CH05_BATCH1_BLUEPRINT.md` (§4.2)
- **Cutout Pipeline**:
  - Combat units (`tauceti_sweeper`, `tauceti_reclaimer`, `boss_c1`): generated strictly **facing LEFT** on pure flat `#FFFFFF` background → straight-alpha flood-fill + enclosed white-pocket cleanup + multi-ring anti-halo defringe + RGB edge-bleed (identical algorithm to `01-Godot工程/tools/cutout_clean.swift`, run without touching `unit_layout.json`) → verified at high resolution on split `#161B22` / `#1F2630` dark-slate previews via `read_file`.
  - Star-map planet sphere (`tau_ceti_e.png`): generated on pure `#000000` pitch-black background → outer space & twin inner ring-loop black-gap transparent alpha matting with soft dust feathering → verified at high resolution on split `#161B22` / `#1F2630` dark-slate preview via `read_file`.
- **Headless Import Verification**: `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` — **0 errors, 0 warnings**; all **16 / 16** `.import` sidecars verified present.
- **Taboo & Quality Floor Audit (16 / 16 PASS)**:
  - Strictly higher craft than Prologue《断光》 and aligned with CH02 Venus《熔压》;
  - Zero baked-in text, letters, numbers (`C-1`/`K-7` stenciling cleanly omitted), logos, UI chrome, speech bubbles, watermarks, or panel borders;
  - Zero forbidden moons/satellites (`木卫二`/`海卫一`/`土卫六` or lunar discs) — sky features exclusively Tau Ceti's pale G8V sun-like star and tilted circumstellar rocky/dusty debris disk;
  - Zero human figures on exploration maps or battle background; K-7 hull silhouette consistent with `venus_arrival/panel_01.png` across all comic panels;
  - Zero shared-file edits (`unit_layout.json`, `art_registry.gd`, `.gd`, `.json`, audio untouched).

---

## Complete 16-Asset Inventory & Verification Table

| # | Category | Asset Path (relative to `01-Godot工程/`) | Pixel Size | Format | File Size | Alpha / Cutout Bounds (`alpha > 16`) | Verification Status |
|---|---|---|---|---|---:|---|---|
| 1 | Exploration Map (3/4 Top-Down) | `assets/prologue/map/tauceti_ring/background.png` | `1920×1080` | PNG (RGB) | 3437.4 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). 40° 3/4 orbital catapult deck, left damaged K-7 docking airlock + welding gear, central blank ballistic console + 3 giant deflector cannons, right octagonal drop hatch, asteroid void + distant G8V star, unobstructed walking lanes, zero people/text/moons. |
| 2 | Exploration Map (3/4 Top-Down) | `assets/prologue/map/tauceti_surface/background.png` | `1920×1080` | PNG (RGB) | 3568.5 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). 40° 3/4 grey-taupe crater plain, left punctured geodesic dome + rusted dish/comms terminal, upper-center two distinct eras of old landing pads + geological trench, right reinforced Boss C-1 combat plaza + departure beacon, clear walkways, zero people/text/moons. |
| 3 | 2D Tactical Battle BG | `assets/art/backgrounds/bg_tauceti_ring_2d.png` | `1672×941` | PNG (RGB) | 2491.1 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Exact match to `bg_venus_anchor_2d.png` (`1672×941`): lower ~55% flat unobstructed perspective riveted steel deck plates for 6×3 grid; upper ~45% broken orbital catapult trusses framing pale G8V star & sweeping rocky debris disk, zero moons/people/text. |
| 4 | Combat Unit Cutout (Normal, Facing LEFT) | `assets/art/units/tauceti_sweeper.png` | `739×657` | PNG (RGBA `0..255`) | 835.6 KB | `bbox=(10,10)-(728,646)` `[719×637]`, `transp=44.6%`, `foot_row_norm=0.9848`, `aspect=1.125` | **PASS** — Dark-slate preview inspected (`read_file` high). Strictly facing LEFT. Armored crawler-tread debris sweeper with hazard-chevron bulldozer scoop, hydraulic rams, amber optic slit, dorsal rock hopper. Zero white halos, zero enclosed white pockets, uncropped silhouette. |
| 5 | Combat Unit Cutout (Elite, Facing LEFT) | `assets/art/units/tauceti_reclaimer.png` | `904×869` | PNG (RGBA `0..255`) | 1065.5 KB | `bbox=(10,10)-(893,858)` `[884×849]`, `transp=52.3%`, `foot_row_norm=0.9885`, `aspect=1.040` | **PASS** — Dark-slate preview inspected (`read_file` high). Strictly facing LEFT. Night City orbital salvage mech with glowing `#58A6FF` optic slit, tractor grappling claw, and plasma rotary saw. Caught & removed 2 tiny enclosed white pockets (claw cable arch `439 px` + chest guard bar `53 px`); re-verified 100% spotless on dark slate. |
| 6 | Boss Cutout (2-Tile Boss, Facing LEFT) | `assets/art/units/boss_c1.png` | `909×681` | PNG (RGBA `0..255`) | 860.4 KB | `bbox=(10,10)-(898,670)` `[889×661]`, `transp=51.8%`, `foot_row_norm=0.9853`, `aspect=1.335` | **PASS** — Dark-slate preview inspected (`read_file` high). Strictly facing LEFT, wide 4:3 2-tile Boss presence. Colossal 4-legged unmanned Scavenger dreadnought with crane pincer arm, grasping claw, twin amber/cyan cutting emitters, rear thruster pods, zero text. Swept 17 enclosed hose/strut white pockets (`4615 px`) while preserving beam tips; re-verified 100% spotless on dark slate. |
| 7 | Kinetic Card Art (4:3 Full-Bleed) | `assets/art/cards/debris_sling.jpg` | `1152×864` | JPEG (RGB, q=92) | 593.8 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Full-bleed orbital magnetic catapult rail-slingshot with caution-yellow clamps and `#58A6FF` rail lightning hurling an iron-strapped asteroid chunk through shockwave rings. Zero borders/text. |
| 8 | Kinetic Card Art (4:3 Full-Bleed) | `assets/art/cards/impact_plate.jpg` | `1152×864` | JPEG (RGB, q=92) | 567.6 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Full-bleed riveted steel reactive blast shield with caution-yellow rim on hydraulic pistons repelling a shattering meteorite with `#58A6FF` repulsion shockwave ring and venting steam. Zero borders/text. |
| 9 | Kinetic Card Art (4:3 Full-Bleed) | `assets/art/cards/mass_driver.jpg` | `1152×864` | JPEG (RGB, q=92) | 526.5 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Full-bleed diagonal low-angle orbital mass-driver twin rails crackling with `#58A6FF` arcs firing a hyper-velocity kinetic tungsten-iron slug through white-blue Mach cones into space debris. Zero borders/text. |
| 10 | Dynamic Comic Beat 1 | `assets/prologue/comic/tauceti_arrival/panel_01.png` | `1920×1080` | PNG (RGB) | 3194.4 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). K-7 approaching sweeping golden-dust rocky debris disk around scarred Tau Ceti e backlit by G8V star. Zero text/borders/moons. |
| 11 | Dynamic Comic Beat 2 | `assets/prologue/comic/tauceti_arrival/panel_02.png` | `1920×1080` | PNG (RGB) | 3180.5 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). K-7 (exact hull/beacon/fins match, blank hull) banking through asteroid swarm as a rock grazes starboard armor with sparks, red warning strobes, and vented vapor. Zero text/borders/moons. |
| 12 | Dynamic Comic Beat 3 | `assets/prologue/comic/tauceti_arrival/panel_03.png` | `1920×1080` | PNG (RGB) | 3496.6 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Three monumental riveted deflector cannon barrels on shattered orbital ring trusses backlit by G8V star through asteroid dust, amber catwalk lamps. Zero text/borders/moons. |
| 13 | Dynamic Comic Beat 4 | `assets/prologue/comic/tauceti_arrival/panel_04.png` | `1920×1080` | PNG (RGB) | 3109.4 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Meteorite-punctured geodesic dome with broken crates and half-buried rusted dish antenna on Tau Ceti e impact plain under G8V star & tilted debris ring. Zero text/borders/moons. |
| 14 | Dynamic Comic Beat 5 | `assets/prologue/comic/tauceti_arrival/panel_05.png` | `1920×1080` | PNG (RGB) | 3336.1 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). Unmanned Scavenger dreadnought lunging through rocky dust storm with massive salvage claw & twin amber/cyan cutting beams, ruined orbital arc in distance. Zero text/humans/borders. |
| 15 | Dynamic Comic Beat 6 | `assets/prologue/comic/tauceti_arrival/panel_06.png` | `1920×1080` | PNG (RGB) | 3386.9 KB | N/A (`hasAlpha: no`) | **PASS** — Visually inspected (`read_file` high). K-7 diving diagonally along bright cyan mass-probe light trail through parted debris-ring corridor toward Tau Ceti e's cratered surface. Zero text/borders/moons. |
| 16 | Star Map Planet Sphere | `assets/prologue/star/tau_ceti_e.png` | `512×512` | PNG (RGBA `0..255`) | 209.3 KB | `bbox=(21,115)-(489,395)` `[469×281]`, `transp=70.2%`, `foot_row_norm=0.7730` | **PASS** — Dark-slate preview inspected (`read_file` high). Scarred grey-brown rocky super-Earth with sunlit upper-left limb and tilted translucent dusty rocky debris halo ring; both inner ring-loop space gaps (`671 px` + `787 px`) cleanly matted transparent. Zero moons, zero black/white halo. |

---

## Integration Notes for Downstream Code Worker (Zero Overlap Handover)

- All 16 images and all 16 Godot `.import` sidecars are committed cleanly on `Dm4ever1997/ch04-art`.
- Downstream code worker can register the 3 new CH04 combat units into `01-Godot工程/assets/art/units/unit_layout.json` using the verified metrics above:
  - `tauceti_sweeper`: `739×657`, `aspect: 1.125`, `foot_row_norm: 0.9848`
  - `tauceti_reclaimer`: `904×869`, `aspect: 1.040`, `foot_row_norm: 0.9885`
  - `boss_c1`: `909×681`, `aspect: 1.335`, `foot_row_norm: 0.9853`
