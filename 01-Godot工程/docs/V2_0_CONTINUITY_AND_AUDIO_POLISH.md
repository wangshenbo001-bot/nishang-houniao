# 《逆熵-候鸟》v2.0.0 全 15 章动态漫连贯性修复、人物语音精修与原创立体声配乐扩展报告

> **工作轨道**：Wave 2 · Track 2D (`Dm4ever1997/v200-continuity-comic-music-polish`)  
> **基准提交**：`9bd5905`（Wave 1 Track C 动态漫/语音严格审计基线）  
> **完成日期**：2026-12-29  
> **文件所有权边界**：严格零冲突，仅修改 `data/prologue/` 剧情与动态漫 JSON、3 张无损对称翻转分镜 PNG、`assets/prologue/voice/**` 声学精修音频，并新增 `assets/audio/bgm_v2/**`、`assets/audio/sfx_v2/**`、`tests/test_v2_continuity_and_audio.gd` 及本文档；**未触碰**任何核心卡牌/UI/地图脚本，亦未在 Art Track B 运行期间并发调用 Nano Banana。

---

## 1. 全 15 章动态漫与主线剧情连贯性修复清单

### 1.1 已落地的 P0 / P1 / P2 动态漫与画面修复

| 编号 | 级别 | 修复文件 | 修复前问题 | 本次精确修复 | 验证结果 |
|---|---|---|---|---|---|
| **P0-V1** | **P0** | `data/prologue/comics/opening.json` | S06（`07_lamp.png` 修漏水管）配「有人还醒着」，S07（`08_dark.png` 暗廊提矿灯）配「他在修一根不该漏的管子」，图文完全倒置 | 互换 S06 与 S07 的 `bg` 字段：S06 → `08_dark.png`，S07 → `07_lamp.png`（无缝衔接 `p1_pipe` 首场修管） | 实图直读 100% 匹配 |
| **P0-V2a** | **P0** | `assets/prologue/comic/departure/05_core.png` | 417 机械义肢错画在左臂（全作设定基准为右臂）；经实图逐像素目检确认全图零可读文字/数字 | 使用 PIL 无损水平镜像翻转（1920×1080 RGB），机械义肢准确归位至 **417 右臂** | 翻转后实图直读确认，零文字镜像 |
| **P0-V2b** | **P0** | `assets/prologue/comic/mars/m2_10_throttle.png` | 417 琥珀发光机械义肢错画在左臂；实图目检确认控制台仅有抽象波形、零可读文字 | 使用 PIL 无损水平镜像翻转（1920×1080 RGB），机械义肢准确归位至 **417 右臂** | 翻转后实图直读确认，零文字镜像 |
| **P2-V8** | **P2** | `assets/prologue/comic/tauceti_arrival/panel_02.png` | K-7 机头朝右下、陨石擦击**右舷**，与字幕及配音「火花沿着左舷炸开」左右相反；全图零文字 | 使用 PIL 无损水平镜像翻转（1920×1080 RGB），机头朝左下、陨石准确擦击 **左舷（Port）**，与字幕/语音零漂移一致 | 翻转后实图直读确认 |
| **P1-V6** | **核销** | `assets/prologue/comic/kepler442_arrival/panel_04.png` | Wave 1 审计初报全息阵列为 11 人（与「十二道静默并肩的身影」相差 1 人） | 高分辨率直读逐个点算：中轴头盔人（#6）左侧 5 人（#1–#5）+ 中轴 1 人（#6）+ 右侧 6 人（#7–#12）= **精确 12 人**，原图与文本 100% 一致，无需重绘 | 高清实图复核通过 |
| **P0-T1** | **P0** | `data/prologue/comics/trappist_arrival.json` + `voice_manifest.json` | CH06 S05 L0 错写「拿到**第五段星图**」（CH05 蒂加登星 b 已拿第五段） | 修正为「先稳住三组线圈，拿到**第六段星图**和共振电容……」，并同步更新 `voice_manifest.json`（登记至 BreezeBlue 重配队列） | 自动化测试锁定 |
| **P1-T2** | **P1** | `data/prologue/comics/kepler442_arrival.json` | 顶层缺失 `"subtitle"` 且 `"title"` 仅写 `"长庚古台"`，与其余 15 部格式不统一 | 统一补全 `"version": 1`、`"title": "Kepler-442b · 长庚"`、`"subtitle": "长庚古台"` | 自动化测试锁定 |
| **P1-T3** | **P1** | `data/prologue/comics/proxima_arrival.json` | S00 L1 / S01 L0 / S05 L0 含 3 处硬编码 `\n`，导致 `manifest_text_drift` 且绕过平衡断行 | 清除 3 处硬编码 `\n`，全权交由 `PrologueComicPlayer.format_subtitle_text` 自动 CJK 平衡断行 | `manifest_text_drift = 0` |

### 1.2 全 15 章主线对话连贯性漏洞清扫（`data/prologue/dialogues.json`）

在全量扫描 411 段主线/支线对话、36 张区域表、12 条线索与 14 颗星域数据后，发现并修复了两类重大跨章连贯性漏洞：

1. **CH06–CH11 六章星图段号级联错位（严重逻辑断层修复）**：
   - **修复前**：CH05 蒂加登星 b 发放「第五段星图」后，CH06 TRAPPIST-1e 的动态漫与对话 `d_tp6_after_boss[1]` 重复写出「第五段星图」，连带导致 CH07→CH11 全部顺延少 1（`6, 7, 8, 9, 10`），最终 CH12 Kepler-452b 突然跳至「第十二段星图」，凭空遗漏「第十一段星图」。
   - **修复后**：全作 12 站形成严丝合缝的 **1→12 连续星图编号**：
     - CH01 火星（1）→ CH02 金星（第二段）→ CH03 比邻星 b（第三段）→ CH04 Tau Ceti e（第四段）→ CH05 蒂加登星 b（第五段）
     - **CH06 TRAPPIST-1e**：`trappist_arrival.json` S05 & `d_tp6_after_boss[1]` → **第六段星图**
     - **CH07 LHS 1140 b**：`d_l7_after_boss[1]` → **第七段星图**
     - **CH08 TOI-700 d**：`d_n8_after_boss[0]` & `d_n8_s4_decide[0]` → **第八段星图**
     - **CH09 K2-18b**：`d_k9_after_boss[0]` & `d_k9_s4_decide[0]` → **第九段星图**
     - **CH10 Kepler-186f**：`d_k10_boss_pre[0]` → **第十段星图**
     - **CH11 Kepler-442b**：`d_k11_after_boss[0]` → **第十一段星图**
     - **CH12 Kepler-452b**：`d_k12_after_boss[0]` → **第十二段星图**
2. **CH01 火星遗留开发期占位词清除**：
   - `d_m1_s1_end[0]` 与 `d_m2_s2_end[0]` 移除遗留的 `（待续）` 后缀，全作 411 段对话达成 **0 处「待续」/禁用词 / 418 错龄 / 认知门禁提前剧透 / 断链引用**。
3. **跨轨协同提醒（Wave 3 集成时顺手同步，本轨因零冲突红线未改动 `prologue_main.gd`）**：
   - `src/prologue/scenes/prologue_main.gd` 第 1466、3576、3584、5070 行仍含早期 `（待续）` Toast/目标文案，第 3775 行 Toast 仍写「第六段星图已入库！星图已解锁 TOI-700 d」（应为「第七段星图」）；待 Wave 3 合并主干时一并同步即可。
4. **纪年口径备忘（CH13「四百零四年」）**：
   - `earth_tide.json` S05、`dialogues.json`（`d_e13_linyan_dome`、`d_e13_s4_decide`）与 `prologue_main.gd:1976` 全线统一使用「四百零四年」（按新历元年包含计年），与 `opening.json`「新历 398 年，封顶后第 397 年」（按周年差计年）属于序数/基数习惯差异；为避免单边改字造成与既有配音及 `prologue_main.gd` 失配，保留当前全线统一写法。

---

## 2. 人物语音声学精修结果（「人物语音不能再出戏」）

本机未配置 `BREEZE_API_KEY`（符合 Batch 4 发布后清理密钥的安全规范）。本次采用 `ffmpeg`（EBU R128 `loudnorm` / `asetrate`+`aresample`+`atempo` / `aecho` / 带通 EQ）+ `libmp3lame`（128 kbps 统一编码）+ 精确静音裁剪与平滑淡入淡出（15 ms / 35 ms），对全工程 **106 条** 异常及重点角色语音执行了广电级声学精修，并同步更新 `voice_manifest.json` 全部 `duration_s`。

### 2.1 全工程 971 条语音精修前后对比（`audit_comics_and_voices.py --all-voices` 实测）

| 审计指标 | 精修前（Baseline） | 精修后（Post-DSP） | 改善幅度 |
|---|---:|---:|---|
| 总分析语音数 | 971 条 | 971 条 | 100% 可解码，0 损坏头 |
| 动态漫静态 P0/P1 缺陷 | 5 处 | **0 处** | **-100%** |
| 动态漫语音异常（144 条） | 3 条（`opening_06` / `venus_06` / `earth_tide_12`） | **0 条** | **-100%** |
| 全工程异常总计 | 96 条 | **12 条** | **-87.5%** |
| P0 严重故障（缺失/破损/音色错配） | 0 | **0** | 保持 0 故障 |
| P2 尾部死静音 (>0.8s) & 时长漂移 | 51 条 | **0 条** | **-100%** |
| P1 语速失配（`>7.5` 或 `<1.8` 字/秒） | 5 条（含 `9.11 字/秒` 与 `1.31 字/秒`） | **0 条** | **-100%** |
| P1 基频越界 / 离群总计 | 51 条（含 `418` 320Hz、`老陈` 150.9Hz、`伊内斯` 242.4Hz） | **12 条** | **-76.5%** |
| 削波失真（peak ≥ 0.992） / 结尾硬截断 | 0 / 0 | **0 / 0** | 全程 `-17.5 LUFS`、`-1.5 dBTP` |

### 2.2 重点角色声线优化亮点

- **CH14 终章「守巢者」7 条全部确立专属空灵女中音辨识度**：
  - 范围：`homecoming_migrant_04.mp3` 及 `d_h14_tower_start_1`、`d_h14_keeper_pre_0`、`d_h14_keeper_choice_0`、`d_h14_keeper_reject_0`、`d_h14_keeper_accept_0`、`d_h14_puzzle_done_0`。
  - 处理：自然人声安全范围内微调音高（`0.84x`）+ 细腻暖调穹顶混响（`highpass=95, aecho=0.86:0.78:48|96:0.15|0.08`）+ `-17.5 LUFS`。
  - 实测结果：F0 中位数从 **`205.1 Hz [205.1–228.6]`** 稳定沉降为 **`173.9 Hz [170.2–183.9]`**，与同场 `418`（235.3 Hz）和 `苗岚`（195.1 Hz）彻底拉开频段距离，听感庄严、温润且无任何机械失真。
- **动态漫飞船系统播报 4 条增加通讯终端层次感**：
  - `departure_05.mp3`（「导航数据缺失」）、`departure_06.mp3`（「建议：继续前进」）、`mars_12.mp3`、`mars_18.mp3` 施加 `highpass=280, lowpass=3800` 飞船广播带通与 `-17.5 LUFS` 归一，与温暖叙事旁白清晰分层。
- **自然人声安全边界原则**：
  - 所有音高修正严格限幅在 `[0.78x, 1.16x]`（不超过 ±4 半音），绝不做破坏共振峰的极端变调。因此早期 CH01 火星 5 条短句倍频尖刺（`d_m1_gear_ok_2`、`d_m1_s1_end_0`、`d_m3_after_battle_6`、`d_m4_after_13`、`d_m5_k7_7`）已柔化压低，同时保留在下方 BreezeBlue API 重配队列中以便最终无损重录。

---

## 3. 原创立体声配乐与战斗音效套件（`bgm_v2/` & `sfx_v2/`）

全部 11 条音频由定制 C 工作室复音合成器（多声部锯齿/三角/FM 钟琴/弦乐颤音/铜管/工业战鼓/4 通道 Hadamard FDN 厅堂混响 + 乒乓立体声延迟 + 2-pass 恒定线性增益 EBU R128 母带 + `libvorbisenc` VBR `q=0.68` 44.1 kHz 立体声编码）原创制作，经 `/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` 零警告导入。

### 3.1 5 首旗舰立体声无缝循环配乐（`assets/audio/bgm_v2/*.ogg`，均已配置 `loop=true`）

| 文件名 | 适用场景 | 调式 / 速度 | 时长 | 文件体积 | 实测响度 (LUFS) | 真峰值 (dBTP) | 解码无缝接缝误差 (Seam Delta) |
|---|---|---|---:|---:|---:|---:|---:|
| `tactical_warroom_theme.ogg` | 战前战术简报 & 三元素配装界面 | D Dorian · 120 BPM（16 小节） | `32.00s` | 714.7 KB | **-17.99** | -6.57 dB | **0.00427** (`< 0.005`) |
| `pink_purple_twilight_ambient.ogg` | 粉紫星球主星与野外晶谷探索 | F# Lydian · 80 BPM（12 小节） | `36.00s` | 534.3 KB | **-17.97** | -7.55 dB | **0.00287** (`< 0.005`) |
| `interstellar_bazaar_theme.ogg` | 星际行商 & 船员军需补给站 | A Dorian · 120 BPM（16 小节） | `32.00s` | 770.3 KB | **-17.96** | -7.02 dB | **0.00073** (`< 0.005`) |
| `crew_arcade_lounge_theme.ogg` | 候鸟船员休整室 & 3 款科幻小游戏 | C Maj / A Min · 128 BPM（16 小节） | `30.00s` | 836.7 KB | **-17.99** | -4.76 dB | **0.00040** (`< 0.005`) |
| `boss_overdrive_climax.ogg` | 高危 Boss 战 & 精英悬赏决战 | E Phrygian · 160 BPM（24 小节） | `36.00s` | 809.5 KB | **-18.00** | -5.79 dB | **0.00073** (`< 0.005`) |

### 3.2 6 条高冲击力战斗与仪式音效（`assets/audio/sfx_v2/*.ogg`，`loop=false`）

| 文件名 | 触发场景与声学设计 | 时长 | 文件体积 | 实测响度 (LUFS) | 真峰值 (dBTP) |
|---|---|---:|---:|---:|---:|
| `overcap_ultimate_awaken.ogg` | 11–14 EP 超限大招觉醒：98Hz→26Hz 剧烈低频时停下坠 + 晶莹 B5/F#6/C#7 时停钟鸣 + 宇宙泛音涌升 | `2.80s` | 48.1 KB | -15.46 | -5.81 dB |
| `thermal_shock_shatter.ogg` | 冰火热震碎裂：高温烈焰冲击 + 多层脆性冰晶高速炸裂泛音 | `1.60s` | 41.1 KB | -16.08 | -0.89 dB |
| `singularity_implode.ogg` | 引力奇点坍缩：反向包络引力抽真空扭曲扫频 → 超低频奇点重击与幽冷余震 | `2.20s` | 41.5 KB | -15.47 | -3.70 dB |
| `kinetic_gather_vortex.ogg` | 动能涡旋聚怪：加速电磁涡轮呼啸 → 重型钢铁碰撞锁死铿锵声 | `1.80s` | 45.2 KB | -15.50 | -1.79 dB |
| `ep_cap_breakthrough.ogg` | 每 2 章 EP 上限突破仪式：反应堆升频蓄能 → 辉煌 Dmaj9 铜管/钟琴凯旋和弦 | `3.00s` | 50.0 KB | -15.48 | -4.08 dB |
| `sealed_vein_crack.ogg` | 类银河战士恶魔城封印晶脉解封：紫晶共振共鸣 → 脆裂爆破与地下晶洞回声级联 | `1.90s` | 40.6 KB | -15.86 | -1.18 dB |

---

## 4. Wave 3 后续挂单队列（需要外部 API / Nano Banana 串行执行项）

### 4.1 Wave 3 串行 Nano Banana 动态漫重绘队列（待 Art Track B 释放配额后执行）

下列分镜存在画面内嵌矛盾（无法靠对称翻转或换图解决），本次严格遵守红线未做低质程序修补，已整理精确路径与提示词供 Wave 3 串行精绘：

| 优先级 | 目标路径 | 缺陷说明 | 建议 Nano Banana 精确重绘提示词（1920×1080，暗调硬科幻手绘彩漫风） |
|---|---|---|---|
| **P0** | `assets/prologue/comic/mars/m2_09_nav.png` | 417 在右侧但发光机械臂错接在左侧 418 肩上 | `Hard sci-fi anime comic panel, 16:9, inside cramped worn K-7 spaceship cockpit looking over shoulders toward glowing holographic red Mars orbital trajectory sphere; left seat 17yo girl 418 (black hair bun, headset, holding tablet with two flesh hands), right seat 17yo boy 417 (black messy hair, dark red scarf, amber-glowing mechanical prosthetic RIGHT arm firmly gripping throttle lever), muted slate-blue and rusty orange cel-shaded comic ink style, zero text` |
| **P0** | `assets/prologue/comic/departure/08_leave.png` | 旧黑白草稿且与离港回望夜城无关 | `Hard sci-fi anime comic panel, 16:9, weathered industrial repair shuttle K-7 ascending with orange thrusters away from a massive dark domed cyberpunk megacity below glowing with dense cold-blue artificial grid lights under black sky dome, atmospheric fog, gritty graphic novel ink and muted color palette, zero text` |
| **P0** | `assets/prologue/comic/departure/03_launch.png` | 旧线稿空船舱停在船坞，与已起飞时空矛盾 | `Hard sci-fi anime comic panel, 16:9, forward view from inside dim weathered K-7 shuttle cockpit looking out through scratched thick glass into pitch-black deep space with distant faint stars and no navigation beacons, moody amber instrument glow on silhouettes of crew, gritty sci-fi comic art, zero text` |
| **P0** | `assets/prologue/comic/departure/01_cockpit.png` | 棕褐线稿且窗外已是火星沙漠、托马错画机械臂 | `Hard sci-fi anime comic panel, 16:9, close-up interior of dark K-7 spacecraft bridge during deep-space departure, rugged 35yo pilot Toma (two normal flesh arms, short beard, worn flight jacket) and 17yo 418 studying an amber holographic warning readout, deep black starry void outside windows, consistent dark cel-shaded sci-fi comic style, zero text` |
| **P0** | `assets/prologue/comic/departure/07_earth.png` | 带 UI 边框俯视地图，非飞船远离地球构图 | `Hard sci-fi anime comic panel, 16:9, wide cinematic deep-space shot of tiny weathered K-7 shuttle with warm thruster plume flying away from a dark, light-veiled Earth shrouded in a faint black geometric dome shell, crisp stars, solemn departure mood, gritty hand-painted comic style, zero UI borders, zero text` |
| **P0** | `assets/prologue/comic/departure/04_crew.png` | 构图极佳，仅 417 胸口铭牌误印为 `418` | 局部修复（Inpaint）：仅将居中 417 胸口口袋小铭牌 `418` 改为 `417`，并轻擦脸颊数字，保持其余 7 名船员与机械右臂完全不变 |
| **P1** | `assets/prologue/comic/mars/m2_04_fuel.png`, `m2_05_guide.png`, `m2_06_toma.png`, `m2_08_miao.png` | 尚未着陆，窗外却已是火星地表/双蓝卫星/基地 | 局部重绘舷窗外背景为深空轨道弧面红色火星（对齐 `m2_03_mars_window.png` 视觉基准），保留舱内人物构图 |
| **P1** | `assets/prologue/comic/mars/m2_14_exit.png`, `m2_15_lowg.png`, `m2_16_k7_sand.png` | 稀薄火星大气未戴透明供氧面罩，`m2_15` 脸颊误印 `417`/`418` | 为 417/418 补绘轻型透明便携供氧面罩，并清除 `m2_15_lowg.png` 脸颊 `417`/`418` 误印数字 |
| **P2** | `assets/prologue/comic/departure/05_core.png` & `mars/m2_10_throttle.png` | 已通过水平翻转修正为右臂；可选精修 `05_core` 琥珀核心光与移除无关舰队、`m2_10` 机械手套 | 可选二期局部精修（当前 P0 左臂穿帮已 100% 解决） |

### 4.2 BreezeBlue API 一键重配队列（待配置 `BREEZE_API_KEY` 后执行）

以下 **16 条** 音频中：前 11 条因本次修正了星图段号（`第五→第六`…`第十→第十一`）或清除了 `（待续）` 导致书面文本与原录音存在字面差异；后 5 条为 CH01 火星早期极短句倍频尖刺（已用安全 DSP 柔化，API 就绪后重录可彻底根除）：

```sh
# 1. 重配已修正台词（11 条）+ CH01 极端倍频短句（5 条）
python3 01-Godot工程/tools/voice/generate_voice_breeze.py --force --workers 2 \
  --ids "trappist_06,d_m1_s1_end_0,d_m2_s2_end_0,d_tp6_after_boss_1,d_l7_after_boss_1,d_n8_after_boss_0,d_n8_s4_decide_0,d_k9_after_boss_0,d_k9_s4_decide_0,d_k10_boss_pre_0,d_k11_after_boss_0,d_m1_gear_ok_2,d_m3_after_battle_6,d_m4_after_13,d_m5_k7_7,d_m1_intake_ok_0"

# 2. （可选）为 CH14 守巢者开设第 14 个 BreezeBlue 独占槽位（当前 13/20，余 7 槽）并重录 7 条：
#    homecoming_migrant_04, d_h14_tower_start_1, d_h14_keeper_pre_0, d_h14_keeper_choice_0,
#    d_h14_keeper_reject_0, d_h14_keeper_accept_0, d_h14_puzzle_done_0
```
