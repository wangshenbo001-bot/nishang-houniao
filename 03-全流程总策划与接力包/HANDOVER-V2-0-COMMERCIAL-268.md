# 《逆熵：候鸟》`v2.0.0` 商业旗舰版（¥268 标准）总控交付与接力文档（2026-12-29）

> 本文档为《逆熵：候鸟》**`v2.0.0` 商业旗舰版（Commercial Deluxe Edition · ¥268 标准）**的权威工程、策划、数值、美术、音频与双端打包总控交付文档。
> 本版本在 `v1.0.0` 全 15 章完结基线（`a19d5ac`）之上，通过 4 个波次、10 条并行/集成工程轨道全面升级：引入 **战前敌情简报与三元素 30 张卡组构筑**、**192 张商业级卡牌矩阵（含 9 张 11–14 EP 神话超容终极卡）**、**5,664 场冠军级蒙特卡洛无头平衡调优**、**14 星三阶叙事经济与类银河城返航探索**、**CH08 TOI-700 d 标志性粉紫晶星视觉套件**、**3 款独立科幻小游戏**、**25 张 Nano Banana 商业精绘美术资产**、**6 格动态漫 P0 矛盾重绘 + 3 格无损镜像修正**、**5 首原创无缝立体声配乐 + 6 条高冲击力战斗/仪式音效** 与 **106 条广播级语音声学精修**。

---

## 1. `v2.0.0` 商业旗舰版质量门禁快照

- **集成工作分支**：`Dm4ever1997/v210-merge-calibrate-export`（合并全 4 条 v2.1 宇宙赛博手绘 UI & 字体轨道：`v210-cyber-fonts-battle-ui` @ `cd44ac2`、`v210-cyber-meta-explore-ui` @ `64b20b1`、`v210-cyber-minigames-ui` @ `b330e7d`、`v210-cyber-ui-art-kit` @ `3bca554`，基于 v2.0.0 全量深度逻辑审计基线 `cc83942`）
- **核心架构红线（100% 保持）**：
  - 三层严格解耦：`src/core/` 纯 `RefCounted` 确定性规则核 / `data/*.json` 纯数据表 / `src/ui/` 与 `src/prologue/` 表现与叙事层；
  - 全部战斗数值维持 `×100` 整数标度（HP / 伤害 / 护盾 / 过载），EP 与卡牌费用为未缩放整数；
  - 五阶分章剧透认知门禁（CH08 / CH11 / CH12 / CH13 / CH14）零提前泄密；417/418 同龄 17 岁起步、417 机械义肢严格位于右臂；
  - **零密钥入库**：仓库、脚本与文档中无任何 API Key、Token 或 `.env` 敏感凭据。
- **全量无头验收门禁（100% 全绿）**：
  - 无头资源导入：`/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` → **0 errors, 0 warnings**；
  - 全量无头测试：**47/47 套测试脚本 / 53,736 断言，0 失败，0 `SCRIPT ERROR`，0 warnings**；
  - 全项目脚本编译：`check_scripts_compile.gd` → **186/186 脚本，0 broken**；
  - 静态资源与场景完整性：`check_godot_project.py` → **0 errors, 0 warnings**（`1,961` 文件全检）；
  - 无头平衡模拟：`sim_runner.gd` 全套（`--trials=50`、`--prologue --trials=20`、`--ch08`、`--ch13`、`--ch14`）→ **0 errors**；
  - 商业美术与 v2.1 赛博字体/金属饰板全量实绑：`test_v2_grand_e2e_integration.gd`（289/289 断言）锁定 **25/25 `res://assets/art/v2_commercial/**`**、**8/8 `res://assets/art/v21_cyber_ui/*.png`**、**4/4 SIL OFL-1.1 科幻字体（`Orbitron-Bold` / `ChakraPetch-Bold` / `ChakraPetch-SemiBold` / `ShareTechMono-Regular`）**、**9/9 神话超容终极卡插画**、**5/5 商业浮雕卡框**、**4/4 CH08 TOI-700 d 粉紫晶星全场景实绑** 及 **18/18 `v2_*` GPU QA 预设**。

---

## 2. 192 张卡牌矩阵、三元素构筑与超容熵能引擎（5 → 12 EP）

### 2.1 卡牌总库结构（精确 192 张，0 死卡）

| 分类 | 数量 | 构成说明 |
|---|---:|---|
| 通用卡 (`universal`) | **32** | 含 1 张不可收藏状态卡 `overheat_residue`、2 张通用 13–14 EP 神话超容终极卡（`ult_uni_entropy_reversal`、`ult_uni_migratory_ark`）、电容蓄能/位移/过牌/反制底座 |
| 形态适配卡 (`form`) | **20** | 每张均具备完整 7 元素 `by_element` 分支，随主元素切态实时变换战术效果 |
| 七元素专属卡 (`element`) | **140** | 动能 / 热能 / 重力 / 电磁 / 气压 / 辐射 / 生化，每系精确 **20 张**（各含 1 张 11–12 EP 神话终极卡） |
| **合计** | **192** | 保留全部 111 张 v1 剧情/系统卡 ID 零断链，新增 81 张商业级深度卡牌；`desc` 与 `ops` 数值一致性 **192/192 (100%)** |

### 2.2 战前整备、三元素挂载与 5×30 张预设卡组

- **战前敌情简报（`PreBattleLoadoutUi`）**：遇敌后展示敌方血/盾/弱点/抗性/首回合与二阶段核心意图、星象地形规则，并提供一键智能推荐构筑（`DeckBuilder.build_recommended_loadout`）。
- **三元素挂载限制**：已解锁 `>= 3` 种元素时，战前任选 **3 种元素**带入本场战斗；战斗内 `BattleEngine.can_shift_element` 强制校验已挂载元素，深化三元素协同博弈。
- **5 套 30 张构筑预设**：持久化牌库收藏 `card_collection` + 5 套可命名预设 `deck_presets`（`starter`/`common` 最多 3 张，`uncommon`/`rare` 最多 2 张，`mythic` 最多 1 张；支持 v1 存档无损自动迁移）。
- **剧情绑定 EP 上限成长（`4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12 EP`）**：每约 2 章触发专属全屏突破演出（`EpBreakthroughCeremonyUi` + `ep_breakthrough_core.png` + `ep_cap_breakthrough.ogg`），配合回合末自动电容留存与蓄能卡牌可超容突破至 `min(18, ep_max + 6)`（最高 **18 EP**），在 3.7–4.7 回合稳定引爆 11–14 EP 神话超容终极卡。

---

## 3. 5,664 场冠军级无头蒙特卡洛平衡指标

详表见 [`01-Godot工程/docs/V2_0_CHAMPIONSHIP_BALANCE_REPORT.md`](../01-Godot工程/docs/V2_0_CHAMPIONSHIP_BALANCE_REPORT.md) 与回归门禁 `tests/test_v2_championship_balance.gd`：

| 核心平衡指标 | Gold 终版实测 | 设计目标与验证结论 |
|---|---:|---|
| 蒙特卡洛总模拟对局数 | **5,664 场** | 覆盖全部 15 章 Boss、15 场杂兵/精英、21 组三元素组合与 5 大速度流派 |
| 牌区不变量与运行时错误 | **0** | 5,664 场 0 异常、0 崩溃 |
| 死卡数量（可负担打出率 `< 12%`） | **0 / 191 (0%)** | 全部 191 张可收集卡具备清晰战术定位与上场价值 |
| 9 张 11–14 EP 神话终极卡 T1 偷跑率 | **0%** | 诚实 T1 蓄能预热锁，实测平均 **3.7–4.7 回合**蓄能释放 |
| 七大元素后期 Boss 竞技胜率带 | **51.5% – 73.1%** | 电磁 73.1% / 生化 65.7% / 气压 64.8% / 动能 58.4% / 重力 54.1% / 热能 53.5% / 辐射 51.5%，无边缘废系 |
| CH13 高潮双 Boss（凡恩 / 牧者） | Smart **70.9% / 67.3%** vs Naive **0.0% / 0.0%** | 杜绝无脑乱按通关，保留凡恩双轨零软锁打断与牧者 26% 残血决战张力 |
| 根除的 5 大机制漏洞 | **5/5 清零** | 闪避单层封顶与跨回合清零、通用蓄容永动机改为消耗、神话卡 T1 预热、Boss 2T 眩晕韧性、构筑器攻防过牌骨架 |

---

## 4. 14 星三阶叙事经济、粉紫晶星与 3 款科幻小游戏

### 4.1 三阶叙事化资源分层与动态返航

- **Tier 1 航行通货**：`star_credits`（星际信用点，兼容同步 `shards`）与 `entropy_dust`（逆熵晶尘），纯主线自然供给约 65%–75% 战力基准，**0 强制硬刷卡关**。
- **Tier 2 14 星独占特产（`data/planet_materials.json`）**：CH00–CH14 共 14 种硬科幻地质/生态特产，跨星合成进阶卡与中阶科技节点。
- **Tier 3 逆熵奇点母核（`singularity_cores`）**：严格限定高光成就产出（隐秘机关、异变悬赏精英、船员羁绊委托、小游戏 S 级大师里程碑），用于铸造 9 张神话终极卡与终阶 12 EP 突破节点。
- **动态返航钩子**：类银河城元素/科技 **密封矿脉（`sealed_veins`）** + 每推进 1 章在 2 颗已访星球刷新的 **星象丰产潮（`star_tide_surge` 2×产出）** 与 **异变悬赏信标（`elite_bounty`）** + **8 项船员军需委托（`crew_commissions`）** + **7 条船员深度支线（`crew_side_quests.json`）**。
- **标志性粉紫晶星（CH08 TOI-700 d《长夜》）**：全套升级 4 件紫晶极光商业美术资产——星图球体 `pink_planet_sphere.png`、主探索台地 `pink_planet_explore_main.png`（已 PIL 像素校准全部热点/NPC/采集点/传送门）、`2560×1440` 野外晶谷 `pink_planet_explore_wild.png`（`toi700_wild`）与 6×3 战斗甲板 `pink_planet_battle_deck.png`（已校准 `BattleStage.BG_GRID` 地平线与站位锚点）。

### 4.2 3 款原创科幻休整室小游戏（`src/minigames/`）

入口挂载于候鸟船员休整室终端（`MinigameArcadeHub` + `minigame_lounge_bg.png` + `crew_arcade_lounge_theme.ogg`），零侵入核心战斗引擎，S 级大师里程碑直通 Tier 1–3 奖励与专属卡牌：

1. **`星际疾驰（Stardrift Runner）`**：高速轨道陨石带穿梭与能量晶环收集；
2. **`逆熵矩阵对弈（Entropy Matrix Duel）`**：高策略网格元素连携微型棋局；
3. **`引力共振调谐（Harmonic Resonance）`**：多频段星体潮汐波形精密对齐挑战。

---

## 5. 商业美术（25+6）、原创配乐（5+6）与语音精修总览

### 5.1 25 张商业精绘 PNG（`res://assets/art/v2_commercial/`）与 6 格动态漫重绘

- **25 张全新 Nano Banana 商业精绘资产**（完整清单见 [`V2_0_ART_ASSET_MANIFEST.md`](../01-Godot工程/docs/V2_0_ART_ASSET_MANIFEST.md)）：
  - **粉紫晶星视觉套件（4 张）**：`pink_planet_sphere.png` (512×512 RGBA)、`pink_planet_explore_main.png`、`pink_planet_explore_wild.png`、`pink_planet_battle_deck.png` (1920×1080)；
  - **商业级全屏 UI 底图与仪式核心（7 张）**：`prebattle_holotable_bg.png`、`tech_tree_matrix_bg.png`、`backpack_armory_bg.png`、`clue_board_deduction_bg.png`、`merchant_bazaar_bg.png`、`minigame_lounge_bg.png` (1920×1080) + `ep_breakthrough_core.png` (1024×1024 RGBA)；
  - **5 套浮雕级商业卡框（5 张，512×768 RGBA）**：`card_frame_universal.png`、`card_frame_kinetic_gravity.png`、`card_frame_thermal_pressure.png`、`card_frame_em_radiation_bio.png`、`card_frame_overcap_mythic.png`，经 `V2_FRAME_SOCKETS` 与 `CardView` 像素级校准，全 192 卡 0 裁切、0 重叠、0 文本溢出；
  - **9 张神话超容终极卡专属插画（9 张，1152×864 RGB）**：全 7 元素 + 2 通用终极卡（含第 25 号奖励插画 `ult_universal_migratory_ark.png`）100% 实绑 `ArtRegistry.V2_CARD_ART_MAP`。
- **动态漫视觉连贯性清零（6 张 P0 重绘 + 3 张无损翻转）**：
  - 6 张 Nano Banana 精准重绘/局修（均 `1920×1080` RGB PNG，0 乱码文字，417 义肢严格位于右臂）：`mars/m2_09_nav.png`、`departure/08_leave.png`、`departure/03_launch.png`、`departure/01_cockpit.png`、`departure/07_earth.png`、`departure/04_crew.png`（精准清除 417 胸口错印 `418` 与脸颊误印 `417`）；
  - 3 张无损镜像翻转修正：`departure/05_core.png`、`mars/m2_10_throttle.png`、`tauceti_arrival/panel_02.png`；并修复 `opening.json` S06/S07 倒置及 CH06–CH11 六章星图编号 1→12 严丝合缝。

### 5.2 原创立体声配乐（5 首 BGM + 6 条 SFX）与 971 条语音精修

详表见 [`V2_0_CONTINUITY_AND_AUDIO_POLISH.md`](../01-Godot工程/docs/V2_0_CONTINUITY_AND_AUDIO_POLISH.md)：
- **5 首无缝循环立体声配乐（`assets/audio/bgm_v2/*.ogg`，`-18.0 LUFS`，接缝误差 `< 0.005`）**：`tactical_warroom_theme.ogg`、`pink_purple_twilight_ambient.ogg`、`interstellar_bazaar_theme.ogg`、`crew_arcade_lounge_theme.ogg`、`boss_overdrive_climax.ogg`；
- **6 条高冲击力战斗/仪式音效（`assets/audio/sfx_v2/*.ogg`，`-15.5 LUFS`）**：`overcap_ultimate_awaken.ogg`、`thermal_shock_shatter.ogg`、`singularity_implode.ogg`、`kinetic_gather_vortex.ogg`、`ep_cap_breakthrough.ogg`、`sealed_vein_crack.ogg`；
- **971 条全工程语音精修**：对 106 条重点/异常语音完成 `-17.5 LUFS / -1.5 dBTP` 广播级精修与静音裁剪，动态漫语音异常 **0 条**，全工程 P0 故障 **0 条**，尾部死静音与语速失配 **0 条**，CH14 守巢者 7 条确立专属空灵女中音（`173.9 Hz`）。

### 5.3 `v2.1` 宇宙赛博手绘漫画 UI 体系与 SIL OFL-1.1 科幻复合字体引擎

在 `v2.0.0` 全内容之上，`v2.1` 完成全 UI 视觉语言与排版系统升级（详见 [`V2_1_CYBER_UI_ART_MANIFEST.md`](../01-Godot工程/docs/V2_1_CYBER_UI_ART_MANIFEST.md)）：

- **SIL OFL-1.1 商业合规科幻复合字体套件（`res://assets/fonts/`，4 套 TTF + 完整 `OFL-*.txt` 随 `export_presets.cfg` 打包）**：
  - **主标题 / 数值字体**：`Orbitron-Bold.ttf` 链式回退加粗 `NotoSansSC-Bold.otf`（`variation_embolden = 0.42..0.48` + `3–4px` 漫画墨线描边 `#05070E` + 霓虹微投影）；
  - **战术正文 / 按钮字体**：`ChakraPetch-Bold.ttf` / `ChakraPetch-SemiBold.ttf` 链式回退加粗 `NotoSansSC`；
  - **星际遥测等宽字体**：`ShareTechMono-Regular.ttf` 驱动所有 `// TACTICAL.BRIEFING`、`// ARK.ARMORY.SYS`、`// ARC.01` 终端坐标标签。
- **8 张 Nano Banana 精绘手绘漫画风宇宙赛博 UI 金属饰板与街机横幅（`res://assets/art/v21_cyber_ui/*.png`）**：
  - **5 张 RGBA 模块化装甲饰板（比例 9-Patch / 固定长宽比精确校准，零拉伸畸变、零边框遮字）**：
    - `cyber_engage_button_plate.png` (`512×144`, 3-Slice 边距 `136/44/136/44`) — 驱动战前出击、EP 觉醒、星际商人、军械库与街机启动 CTA 按钮；
    - `cyber_header_banner_plate.png` (`1024×128`, 3-Slice 边距 `180/32/180/32`) — 驱动战前顶栏、战斗 HUD 顶栏与 Meta 面板页眉；
    - `cyber_hud_unit_frame.png` (`640×192`, 9-Patch 边距 `140/48/140/48`) — 驱动 `BattleScreen` 417 与敌方阵营信息卡框；
    - `cyber_holo_pedestal_ring.png` (`512×256`, 严守 `2:1` 比例，光锥基点锚定 `y=57.8%`) — 驱动战前 Boss 全息投影台与 192 卡图鉴全息展示底座；
    - `cyber_element_hex_socket.png` (`256×256`, 严守 `1:1` 比例，内腔圆径 `48.4%` 安全方框 `34.4%`) — 驱动三元素反应堆插槽、星座科技树节点与特产晶石底座。
  - **3 张 `640×360` (`16:9`) 精绘街机厅横幅**：`banner_stardrift.png`、`banner_matrix_duel.png`、`banner_harmonic.png`，全量实绑 `MinigameArcadeHub` 三台全息街机橱窗。
- **全界面 45° 不对称切角装甲与安全三角化渲染**：`CommercialUiTheme`、`V2MetaUiChrome`、`MinigameCyberTheme` 全线统一黑曜石钛金暗板、深空星云玻璃、黄铜铆钉、45° 警戒斜纹与全量 `safe_draw_polygon` 保护（0 三角化错误），覆盖战前简报、战斗 HUD、星座科技树、军械库（特产/图鉴/全景卡条构筑器）、激光线索板、星际商人、船员委托、星图、暂停设置、探索 HUD 与 3 款小游戏。

---

## 6. 全量 `CARD_ROGUE_PROLOGUE_STAGE` GPU QA 预设（共 137 个 = v1 119 个 + v2 新增 18 个）

Wave 4 `macmini` 真 Metal GPU 截图验收直接调用下列 **18 个确定性 v2.0 预设**（其余 119 个 CH00–CH14 预设清单见 [`HANDOVER-V1-0-COMPLETE.md`](HANDOVER-V1-0-COMPLETE.md) §6）：

| 分组 | 预设名 | 验收焦点 |
|---|---|---|
| 战前与战斗 (3) | `v2_prebattle_briefing` | 全屏战术全息桌 `prebattle_holotable_bg.png` + 敌情简报 + 3 元素挂载 + 30 张卡组选择 |
| | `v2_battle_3elem_overcap` | 3 元素切换栏 + 超容 EP 槽 + 11–14 EP 神话卡流光紫金卡框（`card_frame_overcap_mythic.png`） |
| | `v2_ep_ceremony` | 2 章共鸣 EP 突破全屏仪式（`ep_breakthrough_core.png` + `ep_cap_breakthrough.ogg`） |
| 商业 Meta UI (6) | `v2_tech_constellation` | 4 分支星图科技树（`tech_tree_matrix_bg.png`） |
| | `v2_armory_specialties` | 军械背包 · 14 星特产材料页签（`backpack_armory_bg.png`） |
| | `v2_armory_codex` | 军械背包 · 192 卡牌图鉴与收藏页签 |
| | `v2_armory_deckbuilder` | 军械背包 · 5 套 30 张预设卡组构筑器与费用曲线柱图 |
| | `v2_clue_deduction` | 侦探线索推理板（`clue_board_deduction_bg.png`） |
| | `v2_merchant_bazaar` | 星际行商黑市货栈（`merchant_bazaar_bg.png`） |
| 世界与粉紫星 (5) | `v2_crew_commissions` | 8 项船员军需委托界面 |
| | `v2_starmap_alerts` | 3D 星图聚焦 CH08 粉紫晶球（`pink_planet_sphere.png`）与星象丰产潮/悬赏告警 |
| | `v2_pink_planet_main` | CH08 TOI-700 d 粉紫主星探索台地（`pink_planet_explore_main.png`） |
| | `v2_pink_planet_wild` | CH08 野外紫晶峡谷 `toi700_wild`（`pink_planet_explore_wild.png` + 密封矿脉/悬赏怪） |
| | `v2_pink_planet_battle` | CH08 粉紫晶星 6×3 合金战棋甲板（`pink_planet_battle_deck.png` + 贴地站位校准） |
| 科幻小游戏 (4) | `v2_minigame_hub` | 候鸟船员休整室街机大厅（`minigame_lounge_bg.png`） |
| | `v2_minigame_stardrift` | 小游戏 1：星际疾驰实时画面 |
| | `v2_minigame_matrix` | 小游戏 2：逆熵矩阵对弈实时画面 |
| | `v2_minigame_harmonic` | 小游戏 3：引力共振调谐实时画面 |

---

## 7. 无头全量验证与 `v2.0.0` 双端导出命令参考

```bash
GODOT=/Users/lee/.local/bin/godot
PROJ="$PWD/01-Godot工程"

# 1) 无头资源导入（0 errors, 0 warnings）
"$GODOT" --headless --path "$PROJ" --import

# 2) 全量 47 套无头测试（v2.1 终态基线：53,736 断言，0 失败，0 SCRIPT ERROR，0 warnings）
TMP_HOME="$(mktemp -d)"
for t in "$PROJ"/tests/test_*.gd; do
  HOME="$TMP_HOME" "$GODOT" --headless --path "$PROJ" --script "res://tests/$(basename "$t")" || exit 1
done
rm -rf "$TMP_HOME"

# 3) 全脚本编译门禁（186/186, 0 broken）& 静态工程完整性（1,961 文件，0 errors / 0 warnings）
"$GODOT" --headless --path "$PROJ" --script \
  "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd" --quit
/usr/bin/python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"

# 4) 无头数值仿真快速回归（0 errors）
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=50
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --prologue --trials=20
for flag in --ch08 --ch13 --ch14; do
  "$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- "$flag"
done

# 5) 双平台 v2.0.0 仓库外导出（严禁在本机启动 GUI Godot 或 .app！）
OUT="/Users/lee/Documents/Sembo Games/builds/nishang-v2.0.0-deluxe"
mkdir -p "$OUT"
"$GODOT" --headless --path "$PROJ" --export-release "macOS" "$OUT/NiShang-HouNiao.app"
codesign --force --deep --sign - "$OUT/NiShang-HouNiao.app"
codesign --verify --deep --strict "$OUT/NiShang-HouNiao.app"
ditto -c -k --sequesterRsrc --keepParent "$OUT/NiShang-HouNiao.app" "$OUT/NiShang-HouNiao-v2.0.0-Deluxe-macOS-arm64.zip"
"$GODOT" --headless --path "$PROJ" --export-release "Windows Desktop" "$OUT/NiShang-HouNiao.exe"
```
