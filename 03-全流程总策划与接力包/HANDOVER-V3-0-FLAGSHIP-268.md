# 《逆熵：候鸟》`v3.0.0` 旗舰终极版（Flagship Edition · ¥268 标准）总控交付与接力文档（2026-12-30）

> 本文档为《逆熵：候鸟》**`v3.0.0` 旗舰终极版（Flagship Edition · ¥268 标准）**的权威工程、策划、数值、美术、音频、实机 QA 脚手架与双端签名打包总控交付文档。
> 本版本在 `v2.1.0` 商业旗舰版基线之上，完整合入 **Wave 1 (`1A + 1B + 1C + 1D`) + Wave 2 (`2A + 2B + 2C + 2D + 2E`) + Wave 3 (`v300-grand-integration-and-export`)** 全部 10 条轨道：全面交付 **224 张商业卡牌矩阵（+32 张通用高燃进攻/连击/义体/无人机卡）**、**右臂义体免费普攻 `[F]`（空手/无牌可出触发 `+35%` 应急超载）+ 14 枚章节副首领掉落义体战术核心（3 槽装配）**、**起手战术调度（Mulligan）+ 紧急撤退与【熵蚀虚弱】→ 星际商人医疗补给闭环**、**152 场完整遭遇战与 14 小时+ 28 张纵深战区地图（78 张全校准 A* NavMesh）**、**1,140 条 100.0% 全角色配音**、**61 张全新 Nano Banana 商业精绘美术（含 417 正面战斗头像/立绘、9 张 6.5 头身青年向成熟探索立绘与巡游野怪、10 套 1024×1024 `2×2` 手绘战斗特效帧表 + HDR 加色/冲击波着色器、14/14 100% 独立章节副首领立绘、18 张新卡插画与 8 张深层探索/战斗场景）**、**20 首全新 `bgm_v3`/`sfx_v3` 音轨**、**AAA 五分页系统设置（含 75%–150% 清晰度超采样、5 独立音频总线、14 自定义键位、3 手动存档槽）** 与 **22 阶段确定性 Metal GPU & 实机交互探针脚手架**。

---

## 1. `v3.0.0` 旗舰终极版质量门禁快照

- **集成工作分支**：`Dm4ever1997/v300-grand-integration-and-export`（整合 `1A + 1B + 1C + 1D + 2A + 2B + 2C + 2D + 2E` 全量提交）
- **核心架构红线（100% 保持）**：
  - 三层严格解耦：`src/core/` 纯 `RefCounted` 确定性规则核 / `data/*.json` 纯数据表 / `src/ui/` 与 `src/prologue/` 表现与叙事层；
  - 全部战斗数值维持 `×100` 整数标度；五阶分章剧透认知门禁（CH08 / CH11 / CH12 / CH13 / CH14）零提前泄密；417/418 同龄 17 岁起步、417 机械义肢严格位于右臂；CH00 序章《断光》保持清爽教学原貌；
  - **本机零窗口红线**：本机严格仅运行 `--headless` 测试、导入、静态检查与双端导出；实机 Metal 3.2 GPU 视觉与交互 QA 交由 Wave 4 `macmini` 执行；
  - **零密钥入库**：仓库、脚本与文档无任何 API Key、Token 或 `.env` 凭据。
- **全量无头验收门禁（100% 全绿）**：
  - 无头资源导入：`/Users/lee/.local/bin/godot --headless --path 01-Godot工程 --import` → **0 errors, 0 warnings**（温检零输出）；
  - 全量无头测试：**54 / 54 套测试脚本全部通过，0 失败，0 `SCRIPT ERROR`**（含新增总集成套件 #54 `tests/test_v3_flagship_grand_e2e.gd`：**614/614 断言 100% 通过**）；
  - 全项目脚本编译：`check_scripts_compile.gd` → **207 / 207 脚本，0 broken**；
  - 静态资源与场景完整性：`check_godot_project.py` → **0 errors, 0 warnings**（`2,454` 文件全检）；
  - 全量 78 地图 NavMesh 校准：`calibrate_all_map_navmasks.py --calibrate-deep-v3` → **78/78 地图、698/698 热点 100.0% A* 可达、0 天空行走**。

---

## 2. 61 张全新 `v3.0` 商业精绘美术与实绑矩阵（`61 / 61` 零未绑）

| 资产包 / 轨道 | 资产数 | 目录根路径 | 核心内容与实绑验证 |
|---|---:|---|---|
| **Track 1D · `v3_flagship`** | **25** | `res://assets/art/v3_flagship/` | `hero_417_combat_avatar.png` (`896×896` 正面 3/4 战斗头像)、`hero_417_battle_v3.png` (`1024×1024` 1:1 比例锚定)、**9 张 6.5 头身成熟青年向立绘与巡游野怪**（`actor_417/418/chen/toma/ines/miao/qi_mature.png` + `roaming_mech_hunter.png` + `roaming_xeno_behemoth.png`）、**10 张 `1024×1024` `2×2` 手绘战斗特效帧表**（`prosthetic/kinetic/thermal/cryo/gravity/em/pressure/radiation/bio/overcap`，单帧精确 `512×512`，着色器象限严格夹紧零接缝渗漏）、**4 张深层工业废墟/晶渊探索与战斗甲板** |
| **Track 2C · `v3_expansion`** | **20** | `res://assets/art/v3_expansion/` | 首批 **6 名章节副首领**（CH01 火星 / CH02 金星 / CH03 比邻星 / CH04 天仓五 / CH08 TOI-700 d / CH13 地球，`1024×1024` RGBA 1:1 比例）、**10 张 v3 进攻原型卡牌插画**（`1152×864` 4:3 全出血）、**4 张星球纵深探索图与暮光晶渊战斗甲板** |
| **Track 2E · `v3_expansion_b2`** | **16** | `res://assets/art/v3_expansion_b2/` | 补齐剩余 **8 名章节副首领**（蒂加登 / TRAPPIST-1e / LHS-1140b / 罗斯 128b / K2-18b / 开普勒-186f / 开普勒-442b / 开普勒-452b → **实现 14/14 100% 独立副首领立绘**）+ **8 张进攻/义体/无人机/反击/超容卡牌插画**（`1152×864`） |
| **合计** | **61** | `v3_flagship + v3_expansion + v3_expansion_b2` | **61/61 PNG 100% 实绑且均经 `ResourceLoader.load` 校验有效像素尺寸**；`enemies.json` 与 `ArtRegistry` 14/14 副首领零复用；`cards.json` 与 `ArtRegistry` 18/18 新卡插画覆盖全部 32 张新卡；`UnitToken` 与 `ArtRegistry.get_unit_meta` 精准锁定 `1:1` 纵横比与脚底锚点（`foot_row_norm = 0.970..0.971`）零拉伸裁切 |

---

## 3. 核心玩法、数值平衡、音频与 78 地图 NavMesh 架构

1. **224 张商业卡池 + 右臂义体战斗系统（`ProstheticArmSystem`）**：
   - 在 192 卡基础上新增 32 张通用高燃进攻/连击/穿甲/警戒陷阱/义体改装/自律无人机卡牌；
   - 战斗内按 `[F]` 或点击 `ProstheticArmHudWidget` 即可释放免费元素义体普攻，手牌耗尽或无牌可出时自动激活 **`+35% 义体应急超载`**；
   - 击败 CH01–CH14 全部 14 位章节副首领分别解锁 14 枚专属**右臂义体战术核心**（`core_ch01_mars_ram` → `core_ch14_ark_harmonic`），支持战前整备与军械库 **3 槽自由装配**；
   - 首回合支持 **起手战术调度（`MulliganOverlay`）**；战斗中支持 **紧急脱离战斗（`TacticalRetreatConfirmModal`）**，承受可叠层 `【熵蚀虚弱】` 并在星际商人 **`医疗与战术补给`** 页购买 `《逆熵活性修复剂》` / `《深空义体全维重构剂》` 解除并回血。
2. **152 场遭遇战与 78 地图 100% 像素级 A* NavMesh**：
   - CH01–CH14 每章扩展 Stage A（前哨突破带 + 巡游野怪 + 探险抉择终端）与 Stage B（行商补给信标 + 深层抉择终端 + 章节副首领）共 **28 张纵深战区地图**，加上 36 主线与 14 野外图总计 **78 张地图**；
   - 经 `calibrate_all_map_navmasks.py` 像素级校准（含 Track 1D 新合入的 `deep_sector_industrial_ruin_explore.png` 与 `deep_sector_crystalline_abyss_explore.png` 精准栈桥/晶渊平台多边形），**78/78 地图、698/698 热点 100.0% A* 可达、0 天空行走、0 交互后卡死**；
   - 152 场遭遇战平衡详见 [`V3_0_CHAMPIONSHIP_152ENC_BALANCE_REPORT.md`](../01-Godot工程/docs/V3_0_CHAMPIONSHIP_152ENC_BALANCE_REPORT.md)。
3. **100.0% 全角色配音（1,140 条）+ 20 首 `v3` 原创配乐/音效**：
   - 全作 **1,140 条**配音条目（`895` 主线对话 + `49` 船员支线 + `168` 纵深战役与抉择事件 + `28` 行商/委托/副首领语音）100% 解析为有效 `AudioStream`；
   - 新增 **8 首 `bgm_v3` 立体声配乐 + 12 条 `sfx_v3` 战斗/义体/医疗音效**，全走独立 5 音频总线（Master / BGM / SFX / Voice / UI）。
4. **AAA 五分页系统设置（`GameSettingsV3` + `SettingsPanelContent`）**：
   - Tab 1 `画面与清晰度`（75%–150% 清晰度超采样、分辨率、显示模式、2D MSAA、粒子质量、泛光）、Tab 2 `音频混音`（5 总线独立滑条）、Tab 3 `玩法与体验`、Tab 4 `键位绑定`（14 自定义快捷键含 `[F]` 右臂义体普攻）、Tab 5 `存档与脱离`（自动存档 + **3 个独立手动存档槽** / 战斗内紧急脱离入口）。

---

## 4. 22 阶段确定性 Metal GPU & 实机交互 QA 脚手架（Wave 4 `macmini` 专用）

支持命令行 `--v3-qa-stage=<stage_id>` 或环境变量 `NISHANG_QA_STAGE=<stage_id>` 直达任意阶段并打印 `[V3_QA_READY]` 结构化遥测 JSON：

| # | Stage ID | 验证目标 |
|---:|---|---|
| 01 | `v3_01_battle_front417_prosthetic_overdrive` | 417 正面战斗头像 + 3/4 立绘 + `+35%` 义体应急超载发光态 |
| 02 | `v3_02_battle_flipbook_prosthetic_cannon` | `vfx_prosthetic_mecha_cannon.png` 峰值定格帧 + 冲击波着色器 |
| 03 | `v3_03_battle_flipbook_thermal_supernova` | `vfx_thermal_supernova_blast.png` 峰值定格帧 |
| 04 | `v3_04_battle_subboss_mars_gravity_vfx` | `warden_mars_siege.png` + `battle_deck_derelict_reactor.png` + 黑洞帧表 |
| 05 | `v3_05_battle_mulligan_overlay` | 首回合 `MulliganOverlay`（224 卡池新卡进攻手牌） |
| 06 | `v3_06_settings_tab1_clarity_display` | AAA 5 分页设置 Tab 1（清晰度 75%–150% / 分辨率 / MSAA / 粒子 / 泛光） |
| 07 | `v3_07_settings_tab2_audio_5bus` | AAA 5 分页设置 Tab 2（5 音频总线滑条） |
| 08 | `v3_08_settings_tab4_keybinds` | AAA 5 分页设置 Tab 4（14 自定义键位含 `[F]` 右臂义体普攻） |
| 09 | `v3_09_battle_tactical_retreat_modal` | 战斗内 `TacticalRetreatConfirmModal`（熵蚀虚弱与医疗药剂指引） |
| 10 | `v3_10_explore_mature_seinen_actors_weakness` | 火星枢纽 6.5 头身成熟 417/老陈/418 + `【熵蚀虚弱 ×1 · 生命 -20%】` HUD 徽章 |
| 11 | `v3_11_merchant_medical_recovery_potions` | 星际商人 `医疗与战术补给` 页（逆熵活性修复剂 / 全维重构剂） |
| 12 | `v3_12_prebattle_3elem_prosthetic_cores` | 战前简报（敌情 + 三元素六角反应堆 + 3 槽右臂义体核心满装 + 30 张卡组） |
| 13 | `v3_13_armory_224_codex_new_card_art` | 军械库 224 卡图鉴全息底座展示 `v3_card_prosthetic_overdrive.png` |
| 14 | `v3_14_deep_sector_mars_foundry_roaming` | 火星铸造深坑（`deep_mars_foundry_explore.png`）成熟 417 + `roaming_mech_hunter.png` |
| 15 | `v3_15_deep_sector_venus_subboss_warden` | 金星副首领 `warden_venus_furnace.png` + 动能/冰晶帧表特效 |
| 16 | `v3_16_deep_sector_toi700_violet_sanctum` | TOI-700 d 粉紫晶渊圣殿 + 巡游 `roaming_xeno_behemoth.png` + 刷新倒计时信标 |
| 17 | `v3_17_subboss_pink_crystal_archon` | `battle_deck_pink_crystal_abyss.png` 对战 `warden_toi700_crystal_archon.png` + 超容帧表 |
| 18 | `v3_18_expedition_mature_dilemma_voiced` | `ExpeditionDilemmaModal` 浮于 `deep_sector_industrial_ruin_explore.png` |
| 19 | `v3_19_voiced_dialogue_mature_crew` | 实音战役对话（`VOICE_STREAM_ACTIVE=true`）+ 成熟船员场景 |
| 20 | `v3_20_pause_3slot_manual_saves` | 暂停设置 Tab 5（3 个已写入手动存档槽 + 自动存档元数据） |
| 21 | `v3_21_subboss_chronos_void_sanctum` | `battle_deck_void_sanctum.png` 对战 `warden_kepler452_chronos.png` + 电磁雷链帧表 |
| 22 | `v3_22_interactive_live_probe` | 全自动实机交互探针：A* 移动 → 悬崖拦截 → 对话/军械库/设置开关 → 再次移动（0 卡死）→ 清晰度 `100%→125%` → 无缝切图（`V3_INTERACTIVE_PROBE_ALL_PASS=true`） |

---

## 5. 双端签名发布包（`/Users/lee/Documents/Sembo Games/builds/nishang-v3.0.0-flagship/`）

| 平台 | 文件名 | 精确字节数 | SHA-256 | 验签 / PCK 完整性 |
|---|---|---:|---|---|
| **macOS (`arm64`)** | `NiShang-HouNiao-v3.0.0-Flagship-macOS-arm64.zip` | `921,920,792` | `21d4a16143ed14f3fcdb1cf5992b623d33bc12ccd526f1bad1f3378fad134f4a` | `codesign --force --deep --sign -` + `codesign --verify --deep --strict` **PASS**；`ditto` 封包；`.pck` 全量检出 `v3_flagship` / `v3_expansion` / `v3_expansion_b2` / `voices_v3` / `bgm_v3` / `sfx_v3` / `shaders` |
| **Windows (`x86_64`)** | `NiShang-HouNiao-v3.0.0-Flagship-Windows.zip` | `928,846,972` | `ceb9ce6271718950167e482621d7fbc82bcd4b7a3307a04c993c61bc63211589` | 内嵌 `.pck` (`NiShang-HouNiao.exe` `1,013,023,088` bytes)；全量检出 `v3_flagship` (51) / `v3_expansion` (119) / `v3_expansion_b2` (53) / `voices_v3` (1,841) / `bgm_v3` (16) / `sfx_v3` (24) / `vfx_additive_flipbook` (2) |

---

## 6. `v3.0.1` 全员青年向画风统一、区域/情绪立绘导演与自定义命名升级（Wave 2 合入）

在 `v3.0.0` 基线之上，`v3.0.1` 合入 **Track A (`2122f38`, 12 张 417 美术 + 全员导演/命名引擎) + Track B (`v301_cast_a`, 18 张 418/老陈/托马/伊内斯) + Track C (`v301_cast_b`, 21 张 苗岚/七/林砚/312/凡恩/井主/守巢者)**，共计 **51 张**以 `hero_417_battle_v3.png` 为唯一视觉母版的统一硬科幻青年向精绘资产：

- **全员 12/12 角色零回退统一（0 遗留方框/旧画风立绘）**：
  - `PrologueTheme.normalize_character_id` 完整覆盖全部 12 角色与历史别名（`417/jiangdu/江渡`、`418/suweixi/苏未晞`、`chen/old_chen/老陈`、`toma/托马`、`ines/伊内斯`、`miao/miaolan/苗岚`、`seven/qi/7/七`、`linyan/lin_yan/林砚`、`312/v312/p312/p_312`、`fann/凡恩`、`well_master/shepherd/井主/天幕·牧者`、`keeper/守巢者`）；
  - 全 12 角色对话立绘（`896×1152` 透明去底无外框）、全 12 角色头像（含 `CrewCommissionUI` 与 `ArmoryBackpackUI` 的 `312` 档案头像）、以及全 9 名地图探索模型（`512×768` 含 `417`/`418` 安全舰舱 vs 行星野外双姿态切换）100% 指向 `v3.0.1` 统一资产，所有透明去底图 `greenAA == 0`；
  - 6 张核心起手牌（`相位闪`、`战术滑步`、`聚焦`、`硬壳`、`绝缘胶带`、`前冲打击`）全部实绑 `v301_417_*.png`（`1152×864`）。
- **命名仪式后全局自定义姓名 + 反派冷漠编号 `417`/`418` 例外规则**：
  - 玩家完成游戏内命名仪式（`PrologueNameInputModal`）后，男女主自定义姓名即时生效并覆盖探索 HUD（含目标栏/血量栏/交互提示/通讯器）、对话、战斗 HUD（`<男主名> · 熔炉核心`）、暂停与存档槽、军需库、线索板、船员委托、矩阵博弈台词、动态漫字幕与真结局船员标签页；
  - 反派/敌对执法体发言（`凡恩`、`井主`/`天幕·牧者`、`守巢者`、守卫与回收系统）严格保留冰冷编号 `417`/`418`，不承认人类姓名。
- **新增 6 个 `v3.0.1` Metal GPU 视觉与命名验证阶段（总计 `28` 阶段 `v3_01`–`v3_28`）**：
  - `v3_23_unify_417_dialogue_standing`（安全港 `p5_dock` 站姿 `actor_417_mature` + `actor_418_mature` + `417_standing_default` + `星河`/`挽月`）
  - `v3_24_unify_417_dialogue_combat_mood`（行星危区 `deep_ch01_a` 逆风姿态 `actor_417_hazard_field` + `actor_418_hazard_field` + `417_standing_combat`）
  - `v3_25_unify_417_battle_and_starter_cards`（战斗 `星河 · 熔炉核心` + `hero_417_combat_avatar` + `hero_417_battle_v3` + 6 张重绘起手牌同屏）
  - `v3_26_unify_cast_418_alert_and_chen`（行星野外 `actor_418_hazard_field` + `actor_chen_mature` + `418_standing_alert` 警报立绘 + 名牌 `挽月`）
  - `v3_27_unify_cast_crew_ensemble`（`CrewCommissionUI` CH14 全解锁 8 船员同屏：老陈/托马/林砚/7/伊内斯/苗岚/挽月/312 统一 `v3.0.1` 画风）
  - `v3_28_unify_villain_fann_417_exception`（CH13 `earth_tower` 凡恩对峙：`fann_standing_default` 发言冷称 `417`/`418`，左上 HUD 同步显示 `星河`）
- **无头验收门禁（100% 全绿）**：
  - `--import`：**0 errors, 0 warnings**；
  - `check_scripts_compile.gd`：**207 / 207 脚本，0 broken**；
  - `check_godot_project.py`：**0 errors, 0 warnings**（`2,505` 文件全检）；
  - 全量无头测试：**54 / 54 套全部通过，0 失败，0 `SCRIPT ERROR`**（Suite #54 `test_v3_flagship_grand_e2e.gd`：**1,493 / 1,493 断言 100% 通过**）。
- **双端签名发布包（`/Users/lee/Documents/Sembo Games/builds/nishang-v3.0.1-flagship/`）**：

| 平台 | 文件名 | 精确字节数 | SHA-256 | 验签 / PCK 完整性 |
|---|---|---:|---|---|
| **macOS (`arm64`)** | `NiShang-HouNiao-v3.0.1-Flagship-macOS-arm64.zip` | `949,431,166` | `7fc6afd5b5d73e37e499f703e03c49cf52b59100cbc09f8de74f535f538e8577` | `codesign --force --deep --sign -` + `codesign --verify --deep --strict` **PASS**；`ditto` 封包；`.pck` 检出 `v301_cast_a` (36) / `v301_cast_b` (42) / `v301_417_` (35) / `417_standing_` (16) |
| **Windows (`x86_64`)** | `NiShang-HouNiao-v3.0.1-Flagship-Windows.zip` | `955,876,491` | `53a90d647004086242bfc8770318e00ca997adaa100e7add78f4c282d6983b06` | 内嵌 `.pck` (`NiShang-HouNiao.exe` `1,040,542,464` bytes)；全量检出 `v301_cast_a` (36) / `v301_cast_b` (42) / `v301_417_` (35) / `417_standing_` (16) |

- **一键无头复验命令**：
  ```bash
  GODOT=/Users/lee/.local/bin/godot
  PROJ=01-Godot工程
  "$GODOT" --headless --path "$PROJ" --import
  "$GODOT" --headless --path "$PROJ" --script res://tests/test_v3_flagship_grand_e2e.gd
  "$GODOT" --headless --path "$PROJ" --script "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd" --quit
  /usr/bin/python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"
  ```
