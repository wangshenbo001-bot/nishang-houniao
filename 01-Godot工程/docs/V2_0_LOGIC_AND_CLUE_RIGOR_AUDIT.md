# 《逆熵：候鸟》v2.0.0 深度逻辑、战斗边缘规则、线索缜密度与商业合规法医级审计报告

**审计分支**：`Dm4ever1997/v200-deep-logic-audit`（基于 `18feb59`）  
**审计日期**：2026-12-29  
**回归守卫测试**：`01-Godot工程/tests/test_v2_story_combat_clue_rigor.gd`

---

## 1. 审计总览

本次审计针对发版前最高质量红线，逐项执行了五大维度的代码级与数据级法医式核验，并对发现的每一处漏洞进行了根治修复与自动化测试锁定：

1. **支柱一 · 线索收集可达性、因果推演图谱与五阶防剧透闸门（CH00–CH14）**
2. **支柱二 · 主线与支线叙事连续性（林砚 CH03 入队时间线、跨星回访状态保持、双星风貌去重与禁用词清零）**
3. **支柱三 · `6×3` 战斗规则引擎、Boss 凡恩 30 卡自由构筑防卡关双轨机制、192 卡全量描述一致与执行健壮性**
4. **附加项 A · 商业发售全仓库版权扫描、三首旧试玩版 BGM 100% 原创重制与 `THIRD_PARTY_LICENSES.md`**
5. **附加项 B · macmini R2 GPU 实测最后 3 处像素级 UI 精修（L-Bracket 零碰撞、8 卡扇形间距、科技树六边形标签净空）与双端签包重出**

---

## 2. 支柱一：线索系统与侦探推演链审计

### 2.1 线索 100% 获取可达性与零死锁核验
- 遍历 `data/prologue/clues.json` 全 12 条线索（`C01`–`C12`）与 `dialogues.json`、`areas.json`、`battles.json`、`config.json`、`events.json`：
  - `C01` / `C02` / `C03`：`p1_pipe` 热点与对话直接发放；
  - `C04`：序章首战胜利后发放；
  - `C05`：`p2_homes` 热点/事件及 7 的漏检回收兜底；
  - `C06`：`p3_bridge` 天幕观景台；
  - `C07`：`p4_market` 7 的情报对话；
  - `C08` / `C10`：`p5_dock` 终端解密与 `config.json` 结算；
  - `C09` / `C11` / `C12`：各区探索、事件与 7 补发回收通道。
- **结论**：12/12 线索 100% 可达，零拼写错误、零顺序死锁。

### 2.2 因果连线图谱与合成配方严密性修复（`src/prologue/ui/clue_board_ui.gd`）
- **发现缺陷 1**：`CAUSAL_EDGES` 原先仅 14 条边，`S01`（`C01+C03+C04`）、`S03`（`C07+C08+C10`）、`S04`（`C02+C05+C09`）缺乏闭合三角边；且 `C11 -> C12` 标签误写为 `"外频同步周期"`（`C11` 为迁徙名册，与外频周期无直接物证对应），`C05 -> C09` 标签模糊。
- **发现缺陷 2**：`SPEAKER_MEMO_QUOTES["C03"]` 原署名为 `"苗岚：..."`，但 `C03` 在 `p1_pipe` 即可拾取，此时苗岚尚未入队！
- **修复**：
  - 将 `CAUSAL_EDGES` 升级为 **19 条高语义精度物证连线**：确保 `S01`、`S02`、`S03`、`S04` 四组合成各自闭合为完整推理三角，补齐 `C01->C04`（312 载体优先级 0 密令）、`C04->C07`（监督凡恩与回收密令）、`C07->C08`（逆熵项目与第七号建档）、`C09->C11`（"保留地"双证互印）、`C09->C12`（外频中继与天幕上方残响），并将 `C11->C12` 修正为 `"保留地外沿封锁中继"`、`C05->C09` 修正为 `"灯盏配额与外频「配额」"`。
  - 将 `C03` 备忘录发言人修正为 `418`（`p1_pipe` 全程在场）。

### 2.3 五阶防剧透闸门（CH00–CH14）
- 通过 `OntologyRegistry.validate_text_spoiler_gate` 对 `CH00` 至 `CH14` 全 15 个章节状态的 `PrologueClueBoard.get_epistemic_cluster_summaries(ch)` 与 `get_current_epistemic_synthesis_text(ch)` 逐章校验：
  - `CH00–CH07` 严格禁止泄露「13 颗被删 / 第 13 颗」；
  - `CH00–CH10` 严格禁止泄露「井」核心真相；
  - `CH00–CH11` 严格禁止泄露「井主 / 永生换体 / 第 13 颗坐标」；
  - `CH00–CH12` 严格禁止泄露「隐藏之王 / 凡恩永生」；
  - `CH14` 解锁完整终局档案。**全 15 章零剧透越界。**

---

## 3. 支柱二：主线 × 支线叙事连续性与跨星回访审计

### 3.1 林砚（`E-04`）CH03 比邻星 b 入队时间线悖论封堵（CRITICAL）
- **发现缺陷 1（支线任务阶段越界）**：`data/crew_side_quests.json` 中 `cq_418_origami_atlas` 阶段 2 与 `cq_miao_cryo_heartbeat` 阶段 1 位于 `proxima_wild` 且文案提及「从低温舱救出林砚」，但原数据仅设 `min_chapter: 1/3`，玩家刚抵达比邻星 b 尚未救出林砚即可进入野区触发！
  - **修复**：为两处阶段增加 `"requires_flag": "ch3_linyan_rescued"`；在 `WorldExpansionRegistry` 新增 `is_story_flag_satisfied()`（兼容 `ch3_linyan_rescued` / `crew_linyan_joined` / `ch3_proxima_complete`）；在 `area_base.gd` 启用 `enforce_story_flags = true`，并在 `area_wild_expedition.gd` 中未满足前置剧情旗标时隐藏对应任务交互点。
- **发现缺陷 2（矩阵棋对手提前暴露）**：`MinigameArcadeHub` / `MatrixDuelView` 未按当前章节与林砚入队状态门控，玩家在 CH00–CH02 即可与林砚对弈！
  - **修复**：`PrologueMain.open_arcade_hub()` 传入 `chapter_num` 与 `linyan_ok`；`MatrixDuelView` 新增 `set_linyan_unlocked()` 与 `get_available_opponent_ids()`，未救出林砚前隐藏按钮并拦截 `"linyan"` 对局启动，同时隐藏大厅卡片说明中的「林砚、」。
- **发现缺陷 3（船员悬赏提前剧透姓名与立绘）**：`CrewCommissionUI` 在 CH00–CH02 提前显示林砚姓名、立绘与委托标题。
  - **修复**：在 `CH00–CH02`（未入队前）将林砚委托脱敏展示为 `待入队船员 · CH05+` / `【未入队船员专长委托】` 并隐藏肖像。
- **312（顾长明）一致性**：矩阵棋明确标示为 `312 · 留声模拟`，与正史中 312 已殉职留声设定完全一致。

### 3.2 跨星回访世界状态单调性 & 一次性动态漫防重播
- **发现缺陷 1（章节号回退）**：`V2MetaUiChrome.infer_chapter_num(p_state)` 原本仅根据 `current_area` 前缀推断章节；若玩家在 CH10 通过星图 `[M]` 回访火星 `m1_sand` 或地球 `p1_pipe` 或任意野区 `*_wild`，推断章节号会暴跌回 CH01/CH00，连带导致线索板防剧透阶位、商铺与悬赏界面误降级！
  - **修复**：综合所有 `*_started` / `*_complete` 主线进度旗标与 `WorldExpansionRegistry.get_sector_by_id(current_area)` 取最高章节进度，确保跨星回访绝不降级主线章节状态。
- **发现缺陷 2（动态漫重复播放）**：`prologue_main.gd` 中 8 个 `_enter_*_chapter_with_comic()`（金星至长庚）未判断是否已开启该章，星图回访可能误触发到达漫画。
  - **修复**：统一以 `not p_state.is_flag_true("chX_..._started")` 门控，仅首次抵达播放，回访直达场景。

### 3.3 粉紫暮光晶星（`TOI-700 d`）与长庚古台（`Kepler-442b`）设定去重
- **发现缺陷**：`planet_materials.json` / `wild_expeditions.json` / `merchant_catalog.json` / `prologue_skill_tree_modal.gd` 将 `Kepler-442b` 特产误命名为「粉紫暮光棱镜」「粉紫晶簇秘窟」，与 CH08 粉紫晶星 `TOI-700 d` 视觉意象冲突；同时 `star_worlds.json` 中 `toi700_night` 残留「冷绿极光」。
- **修复**：保留 `mat_k442_violet_prism` 与 `vein_k442_amethyst_grotto` 存档/测试 ID 零破坏，将展示名与文案统一校核为 K1V 橙矮星专属的「长庚暮光棱镜」「长庚引力晶窟」「琥珀橙金暮光」；`TOI-700 d` 统一为「粉紫极光」。
- **全库禁用词与设定扫描**：覆盖全部 15 章对话、线索、支线、商店、特产、野区与脚本，**0 条**违禁词（`先遣队` / `第一批` / `哈尔登·沃斯` / `外星文明` / `先遣回收`），`418` 严格为 17 岁，`417` 义体严格为右臂（零左臂残留）。

---

## 4. 支柱三：`6×3` 战斗规则引擎与 192 卡边缘逻辑审计

### 4.1 `6×3` 位移与大型 2 格 Boss 不变量加固（`src/core/battle_engine.gd`）
- **发现缺陷 1（`_execute_swap_pos` 越界与忽视锚定）**：玩家带有 `anchor_self` 时仍可执行换位。
  - **修复**：强制校验 `size_x == 1`、`not player_rooted`（`anchor_self`）、`not is_enemy_rooted`（`gravity_well`）、`old_e != old_p`，绝不拆裂 2 格 Boss 或与禁锢目标换位。
- **发现缺陷 2（`_execute_gather_enemies` 阻挡链穿透）**：原聚怪仅检查 `tile != center` 而未检查下一格是否被玩家、障碍、2 格 Boss 或重力井禁锢目标占据，多敌同时聚拢可能发生推挤中心单位或重叠风险。
  - **修复**：采用与 `_execute_pull_to_center` 一致的逐格占用检测与排序移动，保证所有位移算子（`push`/`pull`/`swap_pos`/`gather_enemies`/`scatter_enemies`/`singularity_collapse`）严格保持 `0..5` 边界、零叠格、重力井禁锢一致生效。

### 4.2 CH13 Boss 凡恩 × 30 卡自由构筑防卡关双轨保障（CRITICAL）
- **发现缺陷 1（30 卡智能配卡未优先带入 `inverse_entropy`）**：v2.0 玩家可自组 30 卡，若未在战前配装器推荐并带入 `inverse_entropy`，易错过核心打断卡。
  - **修复（`src/core/deck_builder.gd`）**：当关卡包含 `channel_transfer_shield` Boss（`boss_fann`）且玩家已拥有 `inverse_entropy` 时，智能构筑自动以 `+95` 最高优先级将其纳入 30 张卡组；战前简报无论是否传入 `OntologyRegistry` 均明确展示双轨解法（① `逆熵脉冲` 一击打断，② 任意流派击破 3000 换体护盾照样打断）。
- **发现缺陷 2（副轨 3000 破盾判定遗漏多条破盾路径）**：原先仅在 `_deal_card_damage` 检查 `channeling_transfer` 破盾，若玩家使用 `vacuum_strip`、`strip_shield`、`thermal_shock`、`corrode` 回合末融盾或直接伤害击碎 3000 护盾，换体引导不会被正确打断，导致无 `inverse_entropy` 构筑在高压局卡关！
  - **修复（`src/core/battle_engine.gd`）**：抽离统一方法 `_check_channel_transfer_shield_break(e, sh_before)`，接入全部 6 条扣盾路径（卡牌伤害、直伤、`strip_shield`、`vacuum_strip`、`thermal_shock`、回合末 `corrode` 融盾），全流派 100% 防卡关。

### 4.3 七元素联动、蓄能复位与 192 卡全量核验
- **双温热震（`thermal_shock`）**：验证先火后冰（`ignite -> frostburn`）与先冰后火（`frostburn -> ignite`）双向均准确引爆并消耗双层。
- **酸蚀（`corrode`）破除机械抗性**：修复 `pollution_tick_damage()` 遗漏检查 `corrode` 的问题，确保生化与辐射污染在目标带 `corrode` 时均完整移除机械 `0.5×` 减伤。
- **v2.0 电磁连锁（`chain_count`）**：修复 6 张 v2.0 电磁连锁卡（`em_arc_conductor`、`em_tesla_coil_grid`、`em_overclock_discharge`、`em_storm_lance`、`em_ion_cataclysm`、`ult_em_global_blackout`）被旧版 `ion_storm` 的“必须预带电荷才弹射”逻辑误拦的问题，实现与中文卡面描述 100% 一致。
- **回合蓄能奖励复位（`turn_reserve_bonus`）**：在 `start_turn()` 与 `end_turn()` 蓄能结算后清零，避免单回合临时存能上限永久残留；验证超容上限严格遵守 `min(18, ep_max + 6)`。
- **裂变翻倍（`fission_double`）防溢出**：25 次连发压测严格封顶 `<= 8` 层，零整数溢出。
- **192 卡全量执行扫描**：在 `BattleEngine` 中逐一实测全部 192 张卡牌的 `play_card` 执行与网格不变量，**192/192 全部通过，0 报错**。

---

## 5. 商业发售版权合规审计与旧试玩版 BGM 100% 原创替换

### 5.1 全仓库商业版权扫描
- 扫描 `01-Godot工程/` 全目录：**0 个**第三方 `addons/`、`plugins/`、`.dll/.so/.dylib/.gdextension`，**0 个** GPL / LGPL / AGPL / CC-BY-NC 协议文件。
- 字体：`assets/fonts/NotoSansSC-Regular.otf` & `NotoSansSC-Bold.otf`（SIL OFL-1.1），随包附带 `assets/fonts/OFL-NotoSansSC.txt`。
- 新增 `01-Godot工程/THIRD_PARTY_LICENSES.md`（完整涵盖 Godot 4.8 MIT、FreeType FTL、Noto Sans SC SIL OFL-1.1 及标准静态运行时库），已配置进 `export_presets.cfg` 双端打包白名单，并在 `GrandFinaleOverlay` 演职员表末尾加入开源许可致谢行。

### 5.2 彻底替换旧试玩版提取 BGM（0 旧音频残留）
通过 `git log --stat -- 01-Godot工程/assets/audio/` 溯源定位提交 `1f5f95a` 中来自旧试玩版的 3 个音频文件，全部以自研 C 语言多声部程序化离线合成器（零外部采样、4 声道 Hadamard FDN 混响、4.0s 等功率环形交叉淡化、两遍 `ffmpeg ebur128` 响度校准）100% 原创重制并原地覆盖：

| 曲目文件 | 时长 | 响度（LUFS） | 无缝首尾差 | 旧试玩版禁用 SHA-256（前 16 位） | 新原创成品 SHA-256 |
|---|---|---|---|---|---|
| `assets/audio/bgm/main_bgm.ogg` | `48.00s` | `-18.10 LUFS` | `0.000000` | `bc55920f0f89756c...` | `0baa12ea1a1c693da3ff85329280d14d99a9d27df273765c2bdd6c161aae8bd5` |
| `assets/audio/bgm/planet_ambient.ogg` | `20.00s` | `-18.50 LUFS` | `0.000000` | `185b4ed337eabd02...` | `4dd9e847675866cd43ec7a53c35ab64b8d3028875143ff74fdd33b0cb6cc6c87` |
| `assets/audio/bgm/intro_bgm.wav` | `32.00s` | `-18.50 LUFS` | `0.000000` | `8d11a031bd81f550...` | `bfafc8c2aed1ee6cc5e209db4bf205c0bafae24a3f5083cf481187da1471823c` |

- 已在 `test_v2_story_combat_clue_rigor.gd` 中加入 **SHA-256 黑名单回归断言**，永久防止旧试玩版音频回流。
- `godot --headless --path 01-Godot工程 --import` 验证 **0 Error / 0 Warning**。

---

## 6. macmini R2 GPU 实测最后 3 处像素级 UI 精修

1. **R2-1（`src/ui/commercial_ui_theme.gd` + `src/ui/pre_battle_loadout_ui.gd`）**：
   - 将 `attach_beveled_chrome` 改为直接挂载在 `host.draw` 外框（`inset = 3.5px`、`arm = 9.0px`），解决原先作为 `PanelContainer` 子节点被边距向内压缩后撞击标题首尾字的问题；同步将战前配装器 5 个斜切面板内边距提升至 `pad_h = 24px, pad_v = 15px`。
   - 自动化矩形相交测试覆盖 `1280×720` 与 `1920×1080`，**0 次 L-Bracket 与 Label 相交**。
2. **R2-2（`src/ui/fanned_hand.gd`）**：
   - 当手牌为 `7–10` 张时将水平扇面总跨度拓宽 `+12%`，降低相邻卡牌对正文区的遮挡。
3. **R2-3（`src/prologue/ui/prologue_skill_tree_modal.gd`）**：
   - 优化星图四象限节点纵坐标（`±0.18` / `±0.56`）、微调六边形半径（`28 -> 25px`）、纵向半径系数（`ry = maxf(212, h * 0.45)`）及标签基线偏移（`r + 12px`），确保 `1280×720` 下所有上下相邻节点的上标签底部与下六边形顶角圆点净空均 `>= 12px`（远超 `6px` 红线）。

---

## 7. 全量验证与双端重出构建清单

- **脚本编译扫描**：`184/184` `.gd` 零错误加载，`godot --headless --import` 0 Error / 0 Warning。
- **全量自动化测试**：**47/47** 无头测试套件全部通过，总计 **53,573 passed, 0 failed, 0 SCRIPT ERROR**（含新增 `test_v2_story_combat_clue_rigor.gd` **1,325 passed, 0 failed**）。
- **签包导出产物**（目录 `/Users/lee/Documents/Sembo Games/builds/nishang-v2.0.0-deluxe/`）：
  - **macOS arm64**：`NiShang-HouNiao-v2.0.0-Deluxe-macOS-arm64.zip` — `835,146,732` bytes，`codesign --verify --deep --strict` PASS，SHA-256 `822aa386658d0ae33a8f50a4351730f1fda8ea1f2401f2218263972b6a7ec57e`
  - **Windows x86_64**：`NiShang-HouNiao-v2.0.0-Deluxe-Windows.zip` — `841,663,404` bytes（内含 `NiShang-HouNiao.exe` 与 `THIRD_PARTY_LICENSES.md`），SHA-256 `83c7cf26d9657f36e32b717390be0d471f9dad57a7494f8dae8976b1ee31585d`

