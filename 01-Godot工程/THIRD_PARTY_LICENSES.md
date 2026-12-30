# Third-Party Licenses & Open-Source Attributions

**《逆熵：候鸟》（Negentropy: Migratory Birds） v2.0.0**
Copyright © Sembo Games. All rights reserved.

This product includes open-source engine software and fonts licensed under permissive commercial-friendly open-source licenses. Zero GPL, LGPL, AGPL, or Non-Commercial (CC-BY-NC) libraries or third-party assets are included in this distribution.

---

## 1. Godot Engine (MIT License)

This game uses **Godot Engine** (v4.8), available under the following license:

Copyright (c) 2014-present Godot Engine contributors.
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

---

## 2. FreeType (The FreeType License / FTL)

Portions of this software are copyright © 1996-present The FreeType Project (www.freetype.org). All rights reserved.

---

## 3. Google Noto Sans Simplified Chinese (SIL Open Font License 1.1)

Bundled font files:
- `assets/fonts/NotoSansSC-Regular.otf`
- `assets/fonts/NotoSansSC-Bold.otf`
- Full license text bundled at `assets/fonts/OFL-NotoSansSC.txt`

Copyright © Adobe Systems Incorporated & Google LLC (Noto Sans CJK / Noto Sans SC).
Licensed under the **SIL Open Font License, Version 1.1** (26 February 2007):

- The fonts may be bundled, embedded, redistributed, and/or sold with any commercial software, provided each copy contains the copyright notice and SIL OFL-1.1 license text (`assets/fonts/OFL-NotoSansSC.txt`), and neither the Font Software nor any individual component is sold by itself.
- Full text: http://scripts.sil.org/OFL

---

## 3B. Bundled Sci-Fi / Cyberpunk Display & Telemetry Fonts (SIL Open Font License 1.1)

All display, tactical HUD, and telemetry typefaces below are sourced from official Google Fonts distributions under the **SIL Open Font License, Version 1.1 (OFL-1.1)**, 100% permissive for commercial embedding and redistribution:

- **Orbitron** (`assets/fonts/Orbitron-Bold.ttf`, license at `assets/fonts/OFL-Orbitron.txt`):
  - Copyright 2018 The Orbitron Project Authors (https://github.com/theleagueof/orbitron), with Reserved Font Name: "Orbitron".
  - Licensed under the SIL Open Font License, Version 1.1 (http://scripts.sil.org/OFL).
- **Chakra Petch** (`assets/fonts/ChakraPetch-Bold.ttf`, `assets/fonts/ChakraPetch-SemiBold.ttf`, license at `assets/fonts/OFL-ChakraPetch.txt`):
  - Copyright 2018 The Chakra Petch Project Authors (https://github.com/m4rc1e/Chakra-Petch.git).
  - Licensed under the SIL Open Font License, Version 1.1 (http://scripts.sil.org/OFL).
- **Share Tech Mono** (`assets/fonts/ShareTechMono-Regular.ttf`, license at `assets/fonts/OFL-ShareTechMono.txt`):
  - Copyright (c) 2012, Carrois Type Design, Ralph du Carrois (post@carrois.com, www.carrois.com), with Reserved Font Name 'Share'.
  - Licensed under the SIL Open Font License, Version 1.1 (http://scripts.sil.org/OFL).

---

## 4. Standard Godot Engine Runtime Libraries

Exported desktop binaries built with Godot Engine 4.x statically incorporate standard permissive runtime components, including:

- **libogg & libvorbis** — Copyright (c) 2002-present Xiph.Org Foundation (BSD 3-Clause License)
- **HarfBuzz** — Copyright (c) 2010-present Google, Inc., Behdad Esfahbod & contributors (MIT License)
- **ICU (International Components for Unicode)** — Copyright (c) 1991-present Unicode, Inc. (Unicode License v3)
- **ENet** — Copyright (c) 2002-present Lee Salzman (MIT License)
- **Mbed TLS** — Copyright (c) The Mbed TLS Contributors (Apache License 2.0)
- **zlib** — Copyright (c) 1995-present Jean-loup Gailly and Mark Adler (zlib License)
- **libpng** — Copyright (c) 1995-present The PNG Reference Library Authors (libpng License)
- **libwebp** — Copyright (c) 2010-present Google Inc. (BSD 3-Clause License)
- **minimp3** — Public Domain / CC0 1.0

For the complete Godot Engine third-party dependency list, see https://godotengine.org/license/.

---

## 5. First-Party Project Asset Provenance Summary (Commercial Release Audit)

- **Code & Shaders (`src/`)**: 100% original GDScript & GDShader authored for this project. Zero external addons or plugins.
- **Visual Artwork & UI (`assets/art/`, `assets/prologue/`, `assets/icons/`, `assets/branding/`)**: 100% project-original authored/generated assets.
- **Original Procedural BGM & SFX (100% First-Party Original Synthesis — Zero Legacy Trial Audio)**:
  - `assets/audio/bgm/main_bgm.ogg` (48.00s flagship D-minor/F-major migratory voyage theme, -18.10 LUFS, seam delta 0.000000, SHA-256 `0baa12ea1a1c693da3ff85329280d14d99a9d27df273765c2bdd6c161aae8bd5`), `assets/audio/bgm/planet_ambient.ogg` (20.00s deep-space exploration loop, -18.50 LUFS, seam delta 0.000000, SHA-256 `4dd9e847675866cd43ec7a53c35ab64b8d3028875143ff74fdd33b0cb6cc6c87`), and `assets/audio/bgm/intro_bgm.wav` (32.00s Night City prelude, -18.50 LUFS, seam delta 0.000000, SHA-256 `bfafc8c2aed1ee6cc5e209db4bf205c0bafae24a3f5083cf481187da1471823c`): 100% original in-house C polyphonic synthesizer masters replacing all legacy trial-build audio with zero external samples.
  - `assets/audio/bgm_v2/*.ogg` (5 tracks) & `assets/audio/sfx_v2/*.ogg` (6 tracks): 100% original in-house C polyphonic synthesizer masters (`ENCODER=NishangHouniao-V2-Audio`).
  - 13 planetary ambient/theme tracks (`venus_ambient.ogg`, `proxima_ambient.ogg`, `tauceti_ambient.ogg`, `teegarden_ambient.ogg`, `trappist_ambient.ogg`, `lhs1140_ambient.ogg`, `toi700_ambient.ogg`, `k218b_ambient.ogg`, `kepler186_ambient.ogg`, `kepler442_ambient.ogg`, `kepler452_ambient.ogg`, `earth_final_ambient.ogg`, `homecoming_theme.ogg`): 100% original procedural offline synthesized project tracks.
  - `src/ui/sfx_synth.gd` & `src/minigames/ui/minigame_sfx.gd`: 100% original runtime procedural synthesis.
- **Voice Lines (`assets/prologue/voice/lines/*.mp3`, 971 files)**: Generated for this project via BreezeBlue TTS (`tools/voice/generate_voice_breeze.py`); publisher confirms commercial API plan coverage prior to store release.
