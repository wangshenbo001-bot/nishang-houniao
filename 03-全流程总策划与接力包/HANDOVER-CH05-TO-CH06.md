# CH05 → CH06 跨 AI 接力交接文档（2026-12-27）

> 本文档为《逆熵：候鸟》**Batch 1（CH02 P2 收口 + CH03 比邻星 b《永昼》+ CH04 Tau Ceti e《碎环》+ CH05 蒂加登星 b《灼缘》+ 三大游戏本体论底座 + 首轮 `macmini` Metal GPU QA 全缺陷清零）→ 第六章·TRAPPIST-1e《磁暴》启动**的跨 AI 接力基准。
> 接手 CH06 前请完整阅读本文；所有文件路径、音色 ID、资产数量与测试基准均已按仓库实态核验。

---

## 1. Batch 1 进度快照（2026-12-27）

- **上游仓库（只读，严禁直推）**：`https://github.com/wangshenbo001-bot/nishang-houniao`
- **工作 Fork**：`https://github.com/Dm4ever1997/nishang-houniao`
- **当前分支**：`feature/ch03-ch05-batch1`
- **当前已完工主线**：序章《断光》+ CH01 火星《赤沙》+ 7 元素底座 + CH02 金星《熔压》（含 CH02 P2 提示条边距收口）+ **CH03 比邻星 b《永昼》+ CH04 Tau Ceti e《碎环》+ CH05 蒂加登星 b《灼缘》**，星图已解锁并实装真球体贴图至 **TRAPPIST-1e（第六站）**。
- **质量与回归基线**：
  - 全量无头测试：**27/27 套测试脚本 / 9,332 断言，0 失败，0 `SCRIPT ERROR`**；
  - 全项目编译门禁：`check_scripts_compile.gd`（**111/111 脚本，0 broken**）；
  - 资源路径与场景完整性：`check_godot_project.py`（**0 errors, 0 warnings**）；
  - 数值平衡与章内模拟：`sim_runner.gd` 全 5 套件（`--trials=100`、`--prologue`、`--ch03`、`--ch04`、`--ch05`）均 **0 errors**；
  - 资产与音频交付：**55 张新增真美术资产**（CH03 22 张 + CH04 16 张 + CH05 16 张 + `trappist_1e.png` 星球真球体，0 程序回退）、**3 首无缝循环环境 BGM**（`proxima_ambient.ogg` / `tauceti_ambient.ogg` / `teegarden_ambient.ogg`）、**132 条 BreezeBlue 真人感配音**（CH03 48 条 + CH04 42 条 + CH05 42 条）；
  - 首轮 `macmini` Metal GPU QA 全部 **3 P1 + 3 P2 缺陷已清零**（缺字豆腐块根治 + 全局 OTF `cmap` 字库审计门禁、`trappist_1e.png` 真球体实装、CH03 昼夜半场与 CH04 碎环横幅移至上空无遮挡安全走廊 + CH03+ 预设预置 CH02 教学已读、CJK 避头尾折行工具根治动态漫与对白行首孤立标点、`proxima_base` 出生点与 CRT 控制台碰撞净距校准）。

### Batch 1 里程碑交付一览

| 阶段 | 核心交付 |
|---|---|
| CH02 P2 + 策划定稿 | 修复 CH02 选格提示条边缘轻微碰角；沉淀 `01-Godot工程/docs/CH03_CH05_BATCH1_BLUEPRINT.md` 与 E-04 硬科幻逻辑审计 |
| CH03 比邻星 b《永昼》 | `proxima_term` / `proxima_base` 双区、晨昏镜谜题、辐射系 8 卡解锁、昼夜半场翻转机制、Boss `boss_b1`、`phase_battery`（EP 4→5）、林砚 / E-04 正式转正入队、6 格动态漫、`proxima_ambient.ogg`、48 条配音、22 张真资产 |
| CH04 Tau Ceti e《碎环》 | `tauceti_ring` / `tauceti_surface` 双区、轨道弹道偏转谜题、动能 3 新卡（`debris_sling` / `impact_plate` / `mass_driver`）、碎环碰撞 ×150% 机制、Boss `boss_c1`、312 第 3 段录音、6 格动态漫、`tauceti_ambient.ogg`、42 条配音、16 张真资产 |
| CH05 蒂加登星 b《灼缘》 | `teegarden_hot` / `teegarden_station` 双区、三联热交换回路谜题、灼缘热浪/地热裂隙机制、Boss `boss_t1`、`solar_furnace` 模块、312 第 4 段录音、6 格动态漫、`teegarden_ambient.ogg`、42 条配音、16 张真资产、星图解锁 `trappist_1e` |
| 三大游戏本体论底座 | 新增 `crew_lore_graph.json`、`combat_synergy_tags.json`、`chapter_templates.json`、`OntologyRegistry`、`ONTOLOGY_AUTHORING_GUIDE.md`、`PrologueAreaBase` 通用辅助与 `test_ontology_integrity.gd` 门禁 |
| Stage 4A GPU QA 收口 | 清零首轮 GPU QA 全 3 P1 + 3 P2 缺陷；新增 `trappist_1e.png` 512×512 透明 RGBA 真球体、CJK 避头尾换行器（`UiTheme.wrap_cjk_kinsoku`）与永久 OTF 字库覆盖率门禁；双端重新导出 |

### 已拍板正史：林砚 / E-04 硬科幻生存铁律（永久锁定）

> 以下铁律已写入 `01-Godot工程/data/ontology/crew_lore_graph.json` 并由 `test_ontology_integrity.gd` 自动门禁校验，CH06–CH14 创作任何对白不得违背：

- **身份与入队**：林砚（工牌 `E-04`），CH02 金星锚站墙面仅埋入非剧透工牌伏笔（`d_v2_logs`），**CH00–CH02 严格 0 台词**，**CH03（`join_chapter = 3`）**于比邻星 b 地下 18 米铅衬医疗隔离舱正式获救并入队（`d_p3_linyan_rescue`）。
- **硬科幻生存边界**：
  - 低温休眠历时 **7 个日历年**，休眠温度 **`-196°C`**；
  - 7 年间累计清醒时间 **`≤ 48 小时`**；
  - 获救时同位素电池（RTG）余电 **`1.7%`**，剩余液氧 **`≤ 42 小时`**；
  - **比邻星 b 开阔地表宜居度 = `0%`**（绝不可写成"人类能在比邻星 b 长期居住"）；
  - **金星活人数量 = `0`**（绝不可改写金星存在幸存者）。
- **独占 BreezeBlue 音色**：`linyan` → **`voc_bhb3j9r3hjfx`**（`林砚·勘测员`，`speed=0.94`, `pitch=0.97`）。

---

## 2. 新 AI 5 分钟上手必读顺序

按以下顺序读取（路径相对 `03-全流程总策划与接力包/`）：

1. [`START-HERE.md`](START-HERE.md) — 总览与锁定 13 星球表
2. [`HANDOVER-CH05-TO-CH06.md`](HANDOVER-CH05-TO-CH06.md) — 本文（Batch 1 完结快照、本体论底座、音色台账与 CH06 起点）
3. [`../01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md`](../01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md) — **新增核心必读**：CH06–CH14 标准 5 步接入工作流与三大本体用法
4. [`SKILL.md`](SKILL.md) — 接力开发规范、剧透红线与 DoD 检查表
5. [`01-MASTER-ARC.md`](01-MASTER-ARC.md) — 全作 13 颗星球总纲、EP/元素成长曲线与剧透节点
6. [`02-CHAPTERS/CH06-TRAPPIST-1E.md`](02-CHAPTERS/CH06-TRAPPIST-1E.md) — **下一章开工细案：第六章 · TRAPPIST-1e《磁暴》**
7. [`../01-Godot工程/docs/CH03_ART_MANIFEST.md`](../01-Godot工程/docs/CH03_ART_MANIFEST.md) / [`CH04_ART_MANIFEST.md`](../01-Godot工程/docs/CH04_ART_MANIFEST.md) / [`CH05_ART_MANIFEST.md`](../01-Godot工程/docs/CH05_ART_MANIFEST.md) — 55 张真美术资产规格与精抠规范
8. [`03-SYSTEMS/VOICE_API.md`](03-SYSTEMS/VOICE_API.md) & [`03-SYSTEMS/MUSIC.md`](03-SYSTEMS/MUSIC.md) — 配音与无缝循环 BGM 规范

---

## 3. 三大游戏本体论底座与永久自动门禁

CH06–CH14 无需从零翻找历史对白与样板代码，统一以 `01-Godot工程/data/ontology/` 为单一真相源（Single Source of Truth），通过只读查询类 `01-Godot工程/src/core/ontology_registry.gd`（`class_name OntologyRegistry`）访问，并由 `01-Godot工程/tests/test_ontology_integrity.gd`（**9 项检查 / 1,105 断言**）自动把关：

| 组件 | 路径 | 职责与门禁覆盖 |
|---|---|---|
| 人物与剧透本体 | `01-Godot工程/data/ontology/crew_lore_graph.json` | 10 位核心角色正史（年龄、独占 `voice_id`、`join_chapter`、`survival_invariants`）、世界观铁律、分章剧透闸门（CH08/11/12/13）与伏笔回收账本 |
| 战斗协同本体 | `01-Godot工程/data/ontology/combat_synergy_tags.json` | 42 个规范战斗 `tags`、14 天气协同边、Boss 破局档案与章节备战提示；强制 100% 卡牌/模块/天气/敌人带规范 `tags` 且每位 Boss 至少有 `≥2` 张已解锁克制牌 |
| 章节声明模板 | `01-Godot工程/data/ontology/chapter_templates.json` | CH00–CH05 声明式清单（星球、区域、谜题、Boss、动态漫、BGM、S4 落点、星图解锁、QA 预设、配音前缀、`required_art_paths`）；CH06 直接复制 `ch05` 条目扩展 |
| 运行时注册表 | `01-Godot工程/src/core/ontology_registry.gd` | 纯只读查询接口（`get_crew_entry` / `validate_text_spoiler_gate` / `get_weather_synergies` / `get_enemy_counters` / `get_chapter_template`） |
| 创作指南 | `01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md` | CH06–CH14 标准 5 步接入规范与 `PrologueAreaBase` 公共辅助调用范例 |
| 完整性门禁 | `01-Godot工程/tests/test_ontology_integrity.gd` | 校验音色一致、林砚 CH00–CH02 零台词、全量剧透闸门、伏笔 ID、100% 战斗标签、Boss 克制牌、章节真美术与 **星图解锁球体 PNG + `.import`**、以及 **全局内置字体 OTF `cmap` 字形覆盖率 + CJK 避头尾折行门禁**（永久杜绝豆腐块 `[XXXX]` 与孤立行首标点） |

### 已补强的全局 UI 基础设施（CH06 直接受益）

- **零豆腐块字库门禁**：`NotoSansSC-Regular.otf` 与 `NotoSansSC-Bold.otf` 均含 30,890 共享字形，`test_ontology_integrity.gd` (`test_09`) 直接解析两份 OTF 的 `cmap`（Format 4 + 12）并扫描 `res://src/` 与 `res://data/` 全部字符串，任何未收录符号（如 `☾` `U+263E`、`✦` `U+2726`、`🔒` `U+1F512`）都会立刻红灯拦截。
- **CJK 避头尾换行器**：`UiTheme.wrap_cjk_kinsoku(text, font, font_size, max_width)` 已接入 `PrologueDialogueBox` 与 `PrologueComicPlayer`，自动禁止 `。，！？；：、》」』】）”’—…` 落到新行行首，且不拆分 `TRAPPIST-1e`、`B-1`、`E-04` 等 ASCII 编号。
- **战场地带横幅安全位**：`BattleStage._draw_front_terrain_fx()` 将区域机制横幅绘制于顶栏 `_headline_pill` 下方、后排单位剪影上方的无遮挡安全走廊（`y=90..112`），后续章节的磁暴/高重场地横幅可直接沿用。
- **探索区通用辅助**：`PrologueAreaBase` 已提供 `register_s4_spawn()`、`place_player_at_spawn()`、`sync_modal_visibility()`、`register_marker_hotspot()`、`register_npc_hotspot()`、`sync_hotspot_state()`，大幅减少新章样板代码。

---

## 4. BreezeBlue 音色注册表（个人槽位 `12/20` 已用，空余 `8` 槽位）

> 工程内已绑定 **11 个核心角色独占个人音色**（含 CH03 新增林砚 `voc_bhb3j9r3hjfx`），连同账号原有 1 个历史个人槽位共计占用 **`12/20`**，剩余 **`8` 个个人槽位**留给 CH06–CH14 后续核心人物。普通杂兵、一次性终端与回收机兵严禁占用个人槽位。
> 来源核验：`01-Godot工程/tools/voice/generate_voice_breeze.py` 与 `01-Godot工程/data/ontology/crew_lore_graph.json`。

| 内部 key | 角色 / 路由 speaker | BreezeBlue 音色名 | `voice_id` | Speed | Pitch | 用途与定位 |
|---|---|---|---|---:|---:|---|
| `hero` | `417` | 男主·417 | `voc_548ttgz4v6pd` | `0.94` | `0.97` | 主角（17–18 岁），独占 |
| `guide` | `418` / `418（通讯器）` | 女主·418 | `voc_rw3gy8k6ea72` | `0.97` | `0.98` | 女主（17–18 岁），独占 |
| `narr` | `旁白` / `系统` / `逆熵核心` / `旧终端` / `旧锚 A-1` 等 | 夜城旁白·男声 | `voc_dbcqe5r7ua5a` | `0.95` | `0.97` | 旁白、动态漫解说、系统与旧终端统一声线，独占 |
| `chen` | `老陈` | 老陈·陈守义 | `voc_xwmjujhpvdat` | `0.92` | `0.97` | 核心船员，独占 |
| `toma` | `托马` | 托马·机械师 | `voc_x7jzrjq348nv` | `0.95` | `0.98` | 核心船员，独占 |
| `ines` | `伊内斯` | 伊内斯·厨娘 | `voc_r56mm3qf8mav` | `0.95` | `0.98` | 核心船员，独占 |
| `miao` | `苗岚` | 苗岚·医生 | `voc_u93rq7pk78pz` | `0.95` | `0.99` | 核心船员，独占 |
| `seven` | `7` | 七·黑客少年 | `voc_fsx7vwbfax8y` | `1.02` | `1.00` | 核心船员，独占 |
| `v312` | `312` / `312（旧终端）` / `312（旧录音）` / `顾长明` | 三一二·顾长明 | `voc_xyatp4cmsvxx` | `0.92` | `0.98` | 关键历史录音，独占 |
| `fann` | `凡恩` / `凡恩（通讯器）` | 凡恩·隐藏之王 | `voc_u2s8fspdxs9a` | `0.93` | `0.97` | 核心反派，独占 |
| `linyan` | `林砚` / `林砚（E-04）` | 林砚·勘测员 | `voc_bhb3j9r3hjfx` | `0.94` | `0.97` | CH03 入队勘测员，独占 |

- **非独占中文公共预设（杂兵 / 回收机兵通讯）**：
  - `translator` / `recycler`：`voc_cc9mhfrqw4z2`（`speed=0.86/0.94`, `pitch=0.86/0.80`）
  - `xiangnong`（备用清冷女声）：`voc_b86bfwct4cjn`（`speed=0.90`, `pitch=0.98`）
- **密钥安全铁律（0 API Key 入仓）**：仓库与本文档绝不存放任何 `BREEZE_API_KEY`、Token 或 `.env`。生成 CH06 语音时向 Sembo 索取密钥并通过当前 shell 环境变量传入，完成后确保无任何临时 `.env` 残留。

---

## 5. Batch 1 美术 / 音乐 / 配音资产统计

- **新增真美术资产（55 张，0 占位回退）**：
  - **CH03 比邻星 b（22 张）**：见 `01-Godot工程/docs/CH03_ART_MANIFEST.md`（2 探索图 + 1 战斗底图 + 3 左向精抠单位 + 1 辐射徽章 + 8 辐射卡面 + 6 动态漫分镜 + `proxima_b.png` 星球球体）。
  - **CH04 Tau Ceti e（16 张）**：见 `01-Godot工程/docs/CH04_ART_MANIFEST.md`（2 探索图 + 1 战斗底图 + 3 左向精抠单位 + 3 动能卡面 + 6 动态漫分镜 + `tau_ceti_e.png` 星球球体）。
  - **CH05 蒂加登星 b（16 张）**：见 `01-Godot工程/docs/CH05_ART_MANIFEST.md`（2 探索图 + 1 战斗底图 + 3 左向精抠单位 + 3 热能/地热卡面 + 6 动态漫分镜 + `teegarden_b.png` 星球球体）。
  - **CH06 星图预告球体（1 张）**：`01-Godot工程/assets/prologue/star/trappist_1e.png`（512×512 透明 RGBA 圆形手绘真球体，含 `.import` 与 `.ctex`，已在 `star_worlds.json` 与 `chapter_templates.json` 接线）。
- **新增无缝循环环境 BGM（3 首）**：
  - `01-Godot工程/assets/audio/bgm/proxima_ambient.ogg`（`loop=true`）
  - `01-Godot工程/assets/audio/bgm/tauceti_ambient.ogg`（`loop=true`）
  - `01-Godot工程/assets/audio/bgm/teegarden_ambient.ogg`（`loop=true`）
- **新增 BreezeBlue 真配音（132 条）**：CH03 `48` 条（含林砚首秀）+ CH04 `42` 条 + CH05 `42` 条，全部落盘并登记于 `01-Godot工程/data/prologue/voice_manifest.json`。

---

## 6. 下一章精确起点：CH06 TRAPPIST-1e《磁暴》

- **权威策划细案**：[`02-CHAPTERS/CH06-TRAPPIST-1E.md`](02-CHAPTERS/CH06-TRAPPIST-1E.md)
- **参考设定图**：`06-设定集/01-星球设定/world_06_trappist.jpg`、`06-设定集/03-章节照片/CH06/ch06_01..03.jpg`（概念参考，不可直接充当 3/4 俯视探索图）
- **星图前置已完成**：CH05 完结标志 `ch5_teegarden_complete` 已解锁 `star_worlds.json` 中的 `trappist_1e`，且真球体 `res://assets/prologue/star/trappist_1e.png` 已就绪。
- **核心规格速查**：
  - **时间与主元素**：新历 400 年冬；主元素 **电磁**（无新元素解锁）；环境为稀薄大气、磁暴脉冲格与蓄力翻倍；宜居度 18%；
  - **EP 与模块成长**：入章 EP = 5，章末发放 **`resonance_capacitor`（EP 5 → 6）**，同时在章内奖励 `entropy_capacitor`（余熵电容，引导存熵）；
  - **双探索区**：`trappist_plain`（黑岩原野 / 磁暴脉冲区）与 `trappist_relay`（旧磁层天线控制室 / 中继塔）；
  - **主谜题**：**磁层天线**（X/Y/Z 三组线圈三档相位同相，错则烧保险丝）；
  - **战斗与 Boss**：强制战 `trappist_mag_guard`（磁暴守卫×2）→ Boss `boss_e1`（磁暴中继 E-1，HP 26000 / 盾 2500，弱电磁抗热能，P1 蓄电 / P2 全场放电削 EP）；可选战 `trappist_reclaimer`（回收队）；
  - **3 张电磁新卡**：`charge_primer`（起电）、`ion_storm`（离子风暴）、`surge_coil`（超导线圈），全部须附带 `combat_synergy_tags.json` 规范 `tags`；
  - **312 第 5 段录音**：「不要相信名单。名单不是写给你的，是写给收走你的人看的。」（严守剧透红线：CH06 绝不出现"第 13 颗/井/外方/牧者/卫星"）；
  - **演出与音频**：静态档案卡 + 418 约 20s 旁白（或视 Batch 2 策略定）、新环境曲 `trappist_ambient.ogg`、约 36–44 条 BreezeBlue 配音（复用现有 11 独占音色，不新增槽位）；
  - **下一站解锁**：`lhs_1140_b`（第七章 · LHS 1140 b），同步生成 `lhs_1140_b.png` 真球体以通过 `test_ontology_integrity.gd` 门禁。

---

## 7. 质量门禁与验证命令

> **硬件铁律**：严禁在本机主力 MacBook 上弹窗启动 GUI 版 Godot 或双击 `.app`；本机仅跑 `--headless` 导入、测试、编译与模拟，实机 Metal GPU 实拍 QA 一律在测试机（`macmini`）通过 `CARD_ROGUE_PROLOGUE_STAGE` 执行。

```bash
GODOT=/Users/lee/.local/bin/godot
PROJ="$PWD/01-Godot工程"

# 1) 无头资源导入（0 errors, 0 warnings）
"$GODOT" --headless --path "$PROJ" --import

# 2) 全量 27 套无头测试（当前基线：9,332 断言，0 失败，0 SCRIPT ERROR）
TMP_HOME="$(mktemp -d)"
for t in "$PROJ"/tests/test_*.gd; do
  HOME="$TMP_HOME" "$GODOT" --headless --path "$PROJ" --script "res://tests/$(basename "$t")" || exit 1
done
rm -rf "$TMP_HOME"

# 3) 全脚本编译检查 & 工程静态完整性检查
"$GODOT" --headless --path "$PROJ" --script \
  "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd" --quit
python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"

# 4) 5 套无头平衡模拟（0 errors）
for flag in "--trials=100" "--prologue" "--ch03" "--ch04" "--ch05"; do
  "$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- $flag
done
```
