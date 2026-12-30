# 《逆熵：候鸟》Batch 3（CH09–CH11）工程蓝图与硬科幻 / 生化体系 / 剧透闸门深度审计报告

> **版本**：v1.0 · **日期**：2026-12-28 · **分支**：`Dm4ever1997/batch3-ch09-ch11`（切自 `Dm4ever1997/batch2-ch06-ch08` `4b0295f6`）
> **阶段范围**：**Stage 0 蓝图与审计（严禁改动任何 `.gd` / `.json` / 美术 / 音频 / 既有文档）**；覆盖 **CH09 K2-18b《深蓝》**、**CH10 Kepler-186f《寒岸》**、**CH11 Kepler-442b《长庚》**。
> **品质底线**：硬科幻与天体物理 100% 自洽（Hycean 海洋-富氢大气化学、M 矮星 HZ 外缘低辐照辐射平衡、K1V 长寿恒星引力潮汐）、**第 7 元素 `biochemical` 正式解封并闭环 4+3 七元素栏**（确认 `elem_biochemical.png` 已在磁盘高工艺完工）、**CH11 首次合法翻转「井」剧透闸门而 100% 锁死 CH12/CH13**、3 道非平庸 4 档耦合推导解谜（零字面剧透 + 诱饵伪解）、多敌 100% 异列异行、**53 张全新 0 重叠真美术资产**（含 `kepler_186f.png` / `kepler_442b.png` / `kepler_452b.png` 三枚 512×512 真球体）、**3 首无缝环境 BGM**、**130 条 BreezeBlue 真配音（0 新增个人槽位，维持 `12/20`）**、34 套无头门禁 + 11 套件模拟 + 21 个 QA 预设 + 14 帧 `macmini` Metal GPU 实拍验收。

---

## 一、硬科幻、天体物理、生化体系与分章剧透闸门深度审计

> **总审计结论**：共查出并闭环 **10 处官方策划案与现役代码库之间的硬科幻/物理/设定/数据校验/剧透门禁冲突**（含 1 处重大人设部位穿帮、1 处 `DataLoader` 强制消耗门禁雷区、2 处天气 ID 覆写风险、1 处 Boss 与 EP 模块时序倒置、1 处 `is_mechanical` 与生化减伤引擎缺口、1 处 CH11 剧透闸门测试适配预警、3 道谜题字面剧透整改、以及 `star_worlds.json` 副标题与动态漫格数对齐）。所有修复方案均零妥协、可直接交由 Stage 1A/1B/1C 与三路美术并行落地。

### 1.1 三颗真实系外行星：天体物理、宜居度与长期定居失败原因审定

> 全程严守 `01-MASTER-ARC.md` 与 `crew_lore_graph.json` 永久铁律：**0 颗天然卫星**（严禁 `木卫二/土卫六/木卫一/土卫二/海卫一`），**0 旧稿禁词**（严禁 `先遣队/第一批/哈尔登/沃斯/名单受害者/外星人/外星文明/圈养`），CH12 前主线严禁 `牧者/外方/保留地`。

| 章节 / 行星 | 真实观测参数（NASA / JWST 论文近似） | 物理与化学环境硬科幻推导 | S4 宜居度与「为何无法永久定居」闭环 | 审定修正的核心问题 |
|---|---|---|---|---|
| **CH09**<br>**K2-18b**<br>《深蓝》<br>（新历 402 年春） | M2.5V 红矮星（~124 ly）；半径 `2.61 R⊕`、质量 `8.63 M⊕`；周期 `32.94 d`；轨道 `0.1429 AU`；平衡温度 `~265 K`；接收 `~1.17 S⊕`；JWST 2023（Madhusudhan 等）在富氢包层中检出 **CH₄（甲烷）与 CO₂**、未检出 NH₃，伴争议性微弱 **DMS（二甲基硫醚）** 谱线暗示；Hycean 海洋候选（2025 学界仍有深层岩浆/超临界包层争议，游戏内取 Hycean 全海洋玩法假设并声明非观测定论） | $g = 8.63 / 2.61^2 \approx \mathbf{1.27\,g}$（仅略高于地球，**绝非 LHS 1140 b 式极端高重！**）；真正致命的是**亚海王星厚重富 H₂ 还原性大气包层**（海-气界面气压数 bar 至十余 bar、高 CH₄/CO₂、极低游离 O₂，对人类呼吸剧毒）、**100% 全海洋零大陆/零浅滩/零固态岩地**（深海海底为高压冰 VI/VII 相层，根本不存在可供登岸或耕种的土地）、以及暗红矮星加热叠加高压氢包层驱动的**行星尺度巨型热带风暴涡旋**。厌氧化学合成/光养微生物在表层洋流中可产生微量 DMS 代谢线索，但绝无复杂陆生或智慧生态 | **S4 = `12%`**（液态水储量庞大、温度温和、仅 1.27g 重力且检测到原始有机化学代谢线索，漂浮前哨可做生化合成补给站）；但**永久定居 = 死局**：全星零陆地，人类与农田只能永久悬吊在随时被超级气旋撕碎的漂浮环上，且高压 H₂/CH₄ 大气一旦破舱即窒息与爆燃——几十万夜城居民不可能一辈子漂在毒气海面上 | ① **纠正《CH09 细案》「高重」表述**：写明实际为 `1.27 g` 中等超地重力，压迫源是**高压富氢大气 + 全球巨漩 + 零固态陆地**。<br>② **严格禁止任何假大陆/海岛/山崖**：所有地图、战斗底图与 6 格漫均为纯海面漂浮前哨与水下耐压舱。<br>③ **修复重大人设穿帮**：细案 §1 误写「玩家左臂不算」，实为 **417 右臂逆熵义体**！<br>④ **统一章名副标**：现役 `star_worlds.json` 与 `prologue_star_map.gd` 误写 `"深海"`，须统一修正为正式章名 **`《深蓝》`**。 |
| **CH10**<br>**Kepler-186f**<br>《寒岸》<br>（新历 402 年冬） | M1V 红矮星（~580 ly）；半径 `~1.17 R⊕`；周期 `129.9 d`；轨道 `~0.43 AU`；平衡温度 `~188 K`（−85 °C）；接收仅 **`~0.32 S⊕`**（不足地球三分之一，位于保守宜居带外缘）；首颗确认的地球尺寸 HZ 系外行星 | 处于 M1V 恒星宜居带最外缘，峰值光谱偏近红外/深红（猩红低辐照日光，视觉照度近似地球阴沉黄昏）；仅靠 `0.32 S⊕` 恒星辐射地表本应彻底冰封，游戏内取硬科幻温室权衡假设：**需要 ~1.5–3 bar 高 CO₂ 温室大气 + 残余地热泉口**，才能在黑海岸边与地热断裂带维持局部冰间液态黑海；一旦温室气团局部沉降或气旋抽冷，便爆发**极寒寒潮**（极速抽干热量与电池效率），热能与地热暖源成为唯一生命线 | **S4 = `22%`**（前 10 站新高！近地尺寸与温和重力、稳定地热泉与液态水冰资源、M1V 较远轨 `0.43 AU` 耀斑风险显著低于近轨 M 星）；但**依然不可承载全城迁徙**：`0.32 S⊕` 红光远低于陆生主流作物光合需求（即使高 CO₂ 温室也仅靠地热裂谷维持狭窄绿带，且高 CO₂ 浓度超出人类长期直呼吸安全上限），全星 90% 为深蓝冰原与零度黑海——「火种留下来了，却暖不热一座城」 | ① **严禁覆写既有 `cold_snap` 天气**：`cold_snap` 已服务火星与肉鸽区并被老测试断言，CH10 新增独立天气 **`cold_shore`（寒岸极寒）** + 超频 `hyper_cold_shore`。<br>② **规避 `heal` op 强消耗限制**：`warm_core` 通过持续状态 `warm_core`（2 回合免疫寒潮热能减半 + 回合末自愈 250 HP）实现，绝不踩 `DataLoader` `heal ⇒ exhaust:true` 报错雷区。<br>③ **彻底移除原细案谜题字面剧透 `3-1-2-0`**。 |
| **CH11**<br>**Kepler-442b**<br>《长庚》<br>（新历 403 年春） | K1V 橙矮星（~1,196 ly）；半径 `1.34 R⊕`；质量模型 `~2.3 M⊕`；周期 `112.3 d`；轨道 `~0.41 AU`；平衡温度 `~233 K`；高 ESI（~0.84）岩石超级地球；K1V 宿主主序寿命可达 200–300 亿年（远超太阳） | $g \approx 2.3 / 1.34^2 \approx \mathbf{1.28\,g}$（偏重但人类短期耐受良好）；K1V 橙矮星低悬形成温厚**橙紫暮光**，恒星极度安静、几乎无毁灭性超级耀斑，是全作 12 颗真实候选里恒星环境最温和的一颗；但由于轨道 `0.41 AU` 与致密岩石质量耦合，行星处于**强自转-轨道潮汐耗散过渡态**，产生显著固体潮与大气潮汐牵引（战斗表现为回合末周期性潮汐推拉），高原冷而干冽，巨构环形引力观测台横亘山脊 | **S4 = `26%`**（12 颗真实星中最高档！高 ESI、长寿温和 K 型恒星、稳定固态岩石高原、重力与辐射均优于前 10 站）；却仍是**无法立刻让几十万人落地扎根的「差一步」**：平衡温度 233 K（−40 °C）仍偏冷、高原空气稀薄干冷且周期性固体潮应力裂解常规民用建筑基础——更重要的是，312 第 10 段在此揭露了比宜居度更冷的真相：**初航队不是在前面找到了家，而是家和人类之间「多了一口井」** | ① **严禁覆写既有 `heavy_gravity` 天气**：`heavy_gravity` 是位移 ×2 的通用肉鸽天气，与 CH11 引力潮汐/降位移机制相反！CH11 新增独立天气 **`long_dusk`（长庚潮汐）** + 超频 `hyper_long_dusk`，并与已有 `high_gravity` 组成星象池。<br>② **精确翻转 `ch11` 剧透闸门（见 §1.3）**：全作首次合法出现「井」，同时 100% 锁死 CH12/CH13。<br>③ **彻底移除原细案谜题字面剧透 `3-2-1`**。 |

---

### 1.2 第七元素 `biochemical`（生化）深度技术审计与现役引擎对接清单

> **核心核查结论**：前序七元素地基工程已完成 80% 底座（含图标、元素定义、UI 布局、解锁桥、模块、吸血/增殖引擎），**CH09 只需补齐 8 张生化卡牌、1 个地形格 `blight_mat`、1 个机械减伤钩子与 1 套 `no_ground` 浮台规则，即可零风险闭环七元素完全体！**

| 检查项 | 仓库当前实态（已逐行核验） | Batch 3 Stage 1A 精确对接动作 |
|---|---|---|
| **图标资产 `elem_biochemical.png`** | **已存在且高工艺完工！** `01-Godot工程/assets/icons/elem_biochemical.png` 为 **`128×128 RGBA` PNG**（铆接黄铜外圈 + 霓虹品红双螺旋三叶徽章），且 `elem_biochemical.png.import` 已入仓；`ArtRegistry` L52 已映射 `"biochemical": "elem_biochemical"` | **0 需重新生成！** 美术 Worker `ch09-art` **严禁覆写** `assets/icons/elem_biochemical.png`；测试门禁验证其 `ResourceLoader.exists` + `.ctex` |
| **元素定义与解锁 Flag** | `data/elements.json` L131–152 已完整定义 `biochemical`（`color: "#C05A8B"`, `default_locked: true`, `unlock_chapter: 9`, `unlock_flag: "ch9_biochemical_unlocked"`, `trait: lifesteal`, `phase_shift: proliferate`）；`PrologueBattleBridge.element_unlock_flags()` 已**数据驱动自动读取** `ch9_biochemical_unlocked` 传入 `battle_opts.unlocked_elements` | CH09 S2 解开三培养槽谜题后调用 `state.set_flag("ch9_biochemical_unlocked", true)` 并赠予前 4 张生化核心卡（`bite`, `corrode`, `blight`, `spore_burst`），即可即时解封 7 号槽位！ |
| **`4+3` 七元素切换栏 UI** | `src/ui/element_shift_console.gd` 已实现 `MAX_SLOTS = 7`、`ROW_SPLIT = 4`（上行 4 格 1–4 + 下行居中 3 格 5–7），未解锁灰锁 + 锁图标，解锁后亮灯可点且绑定快捷键 `7` | 无需重构 UI！在 `test_prologue_k218b.gd` 与 `macmini` 实拍中专项验证解锁前后第 7 格「生化」由灰锁变为亮品红可点击状态 |
| **`lifesteal_pct` / `proliferate` / `bio_loop` 钩子** | `battle_engine.gd` L579、L915–922、L1067–1071、L3085–3106 **已实装并通过 `test_seven_elements_foundation.gd`**：① `lifesteal_pct` 按实际扣除 HP 比例回血；② 持有 `bio_loop` 模块时生化吸血比例 `+15%`；③ 相变 `proliferate`（增殖）按生命伤害回复 `30%`（溢出转护盾）并给命中目标施加 `20%` 易伤 `2` 回合 | **100% 直接复用，零重造！** 仅需在 `damage` op 增加 2 个轻量条件加成：`bonus_if_vulnerable_pct`（供 `spore_burst` 对腐蚀目标 `+50%`）与 `bonus_lifesteal_if_vulnerable_pct`（供 `parasite` 目标带腐蚀时额外吸血 `+15%`） |
| **`pollution` 联动与 `is_mechanical` 判定** | `battle_state.gd` L400 `enemy_is_mechanical(e)` 已实现（读取 `is_mechanical` 或 `tags` 含 `"mechanical"`）；`pollution_tick_damage()` 对机械减半已实装。**但 `compute_damage()` L1507 尚未对 `biochemical` 攻击 `is_mechanical: true` 敌人扣减 25% 伤害！** | **Stage 1A 必须补齐 4 行钩子**：在 `BattleEngine.compute_damage()` 中，若 `elem == "biochemical"` 且 `state.enemy_is_mechanical(enemy)` 且敌人未标记 `weak == "biochemical"`，应用 `×75%`（`-25%` 机械减伤），与 `elements.json` 描述及 `ELEMENTS_AND_CARDS.md` 完全一致！同时保留 `test_seven_elements_foundation.gd` 兼容性（注意：测试若用机械靶验证吸血精确数值，需同步核对或给 `elements.json` `biochemical.trait.mechanical_pct: 75` 并更新对应单测预期） |
| **生化 `heal` 卡与 `DataLoader` 强制消耗门禁** | `data_loader.gd` L317 与 `test_data_loader.gd` L120 永久强校验：任何 `ops` 含 `"heal"` 的卡牌 **必须 `exhaust: true`** | **`regrow`（再生）显式设为 `exhaust: true`**（回 `500` HP + 抽 1 + 赋 `2` 回合再生护盾/回血，强力单次续航）；`bite` / `parasite` 走 `lifesteal_pct` 保留 `exhaust: false` 支撑日常循环！ |
| **`bio_reactor` 模块与 EP 6→7** | `modules.json` L306–321 已预埋 `bio_reactor`（`ep_max_bonus: 1`），`BattleEngine.sum_module_ep_max_bonus()` 自动累加；`modules.json` L369–383 已预埋 `bio_loop`（`biochemical_lifesteal_bonus_pct: 15`） | **0 新增 `modules.json` 条目！** `D9-O1` 可选战奖励 `bio_loop`；CH09 S4 通关奖励 `bio_reactor`（EP `6 → 7`，跨存档永久继承至 CH10/CH11） |
| **`SfxSynth` 生化音效** | 现有 `SfxSynth` 含 `shift_pressure`/`hit_pressure`、`shift_radiation`/`hit_radiation`，尚缺 `shift_biochemical`/`hit_biochemical` | Stage 1A 补齐 `shift_biochemical` / `hit_biochemical`（3 take 池）+ `PrologueAudio` 探索音效（`bio_bubble` / `vat_mix` / `ocean_surge`） |

---

### 1.3 CH11「井」剧透闸门精确翻转与 CH12/CH13 零泄露锁死方案

> **核心原则**：**CH09、CH10 仍处于 `ch11` 闸门之下，100% 严禁任何剧透语义的「井」**；**CH11 Kepler-442b（312 第 10 段）是全作首次合法提及神秘概念「井」的唯一入口**，且**仅止于「多了一口井」的悬念留白**——CH12（井主 / 永生换体 / 相位迁移 / 第 13 颗坐标 / 守巢者）与 CH13（归巢 / 隐藏之王 / 凡恩永生 / 交易承认）以及 CH12 前主线禁词（牧者 / 外方 / 保留地）在 Batch 3 全程 **100% 死锁**！

#### A. Batch 3 四级闸门逐章通行矩阵

| 概念 / 词群 | Gate ID | CH09 (K2-18b) | CH10 (Kepler-186f) | **CH11 (Kepler-442b)** | CH12 (Kepler-452b) | CH13 (地球) |
|---|---|:-:|:-:|:-:|:-:|:-:|
| 13 颗被删 (`第十三颗/十三颗/第13颗`) | `ch08` | **合法**（继续追查） | **合法**（312 第 9 段核心） | **合法**（星图擦除编号） | 合法 | 合法 |
| 神秘概念「井」(`井/那口井`) | **`ch11`** | **严禁**（仅工业白名单） | **严禁**（仅工业白名单） | **首次合法解锁！**（仅 312 第 10 段 + 418 追问，**严禁扩写为「相位井/收割之井」**） | 合法 | 合法 |
| 井主 / 永生换体 / 相位迁移 / 第 13 颗坐标 / 守巢者 | `ch12` | **死锁** | **死锁** | **死锁** | 解锁 | 合法 |
| 牧者 / 外方 / 保留地（主线对白） | `mainline_pre_ch12` | **死锁** | **死锁** | **死锁** | 解锁 | 合法 |
| 归巢 / 隐藏之王 / 凡恩永生 / 交易承认 | `ch13` | **死锁** | **死锁** | **死锁** | **死锁** | 解锁 |
| 8 个旧稿禁词 + 5 颗天然卫星 | 永久 | **死锁** | **死锁** | **死锁** | **死锁** | **死锁** |

#### B. 必须同步升级的两处测试门禁（防误杀与防漏检）

1. **`01-Godot工程/tests/test_prologue_data.gd`（重大适配预警！）**：
   - 现役 L156 写法 `var is_pre_ch08: bool = not did.begins_with("d_n8_")` 会把 CH09 (`d_k9_`)、CH10 (`d_k10_`)、CH11 (`d_k11_`) 误判为 `pre_ch08`，直接误杀 CH10 312 第 9 段（「第十三颗不是被毁掉的」）！
   - **精确升级**：改为精确分章判定：
     - `is_pre_ch08`：仅对 `CH00–CH07` 对白生效；
     - `is_ch08_to_ch10`（`d_n8_`, `d_k9_`, `d_k10_`）：允许 `十三颗/第十三颗`，仍死锁 `井/那口井/相位井`（白名单工业复合词除外）+ 全量 `ch12/ch13` 词；
     - `is_ch11`（`d_k11_`）：允许 `十三颗` 且**至少 1 处命中 `"一口井"` / `"井"`**（验证 312 第 10 段首次合法揭示），但仍死锁 `相位井/井主/永生换体/换体/相位迁移/第13颗坐标/第十三颗坐标/守巢者/归巢/隐藏之王/凡恩永生/牧者/外方/保留地`！
2. **`01-Godot工程/tests/test_ontology_integrity.gd`**：
   - `_chapter_num_for_dialogue_id(did)` 追加 3 个无歧义章节前缀：`d_k9_` → `9`、`d_k10_` → `10`、`d_k11_` → `11`（注意与已有 `d_l7_`/`d_n8_` 零冲突）；
   - `comic_map` 追加 `"k218b_split": 9`, `"kepler186_arrival": 10`, `"kepler442_arrival": 11`；
   - `test_03_epistemic_spoiler_gates_and_banned_terms` 追加正负向用例：
     - 验证 CH09/CH10 仍拦截 `"多了一口井"` / `"那口井"` / `"井"`；
     - 验证 CH11 放行 `"不是他们找到了家，是家和你们之间，多了一口井。"`；
     - 验证 CH11 **仍严格拦截** `"井主"`、`"永生换体"`、`"相位迁移"`、`"第13颗坐标"`、`"守巢者"`、`"归巢"`、`"隐藏之王"`、`"牧者/外方/保留地"`；
     - CH09/CH10 文案如描述地热井统一使用已有白名单词 `"地热钻井"`（命中 `allowlist_compounds: "钻井"`），无需扩张白名单，保持闸门最紧口径。

---

### 1.4 8 人船员弧光矩阵（新历 402 年春 → 403 年春，含林砚 / E-04）

> 校验基准：`crew_lore_graph.json`。时间由 CH08（401 年冬）推进至 **CH09（402 年春）→ CH10（402 年冬）→ CH11（403 年春）**；417/418 成长至 **21–22 岁**（同龄铁律不变），7 为 **23–24 岁**，老陈 **64–65 岁**，林砚（E-04，生理 **30–31 岁**）已为 K-7 不可或缺的行星科学官。

| 角色 | 既定正史锚点（零偏离） | CH09 K2-18b《深蓝》（402 春） | CH10 Kepler-186f《寒岸》（402 冬） | CH11 Kepler-442b《长庚》（403 春） |
|---|---|---|---|---|
| **417（`{hero}`）** | 312 之子、右臂逆熵核心、CH08 立志寻找第 13 颗 | 面对旧队分裂与 312「想救所有人」，冷静发问「那凡恩呢？」；右臂核心不吃机械浮力惩罚，亲手掌握生化「增殖」与 `bio_reactor` | 在极寒中守住旧工人的热泉炉火，读懂「被删掉的文件还在」意味着真相还在某处等人翻出来 | 听完 312 第 10 段「多了一口井」后不再迷茫，直视星图亮起的第 12 颗 Kepler-452b：「去了就知道。」 |
| **418（`{guide}`）** | 《名字簿》记录者、非 312 子女、与 417 同龄 | 抵达深蓝洋面感叹「这里没有『下船』这回事，我们只能漂着」；在《深蓝裂隙》收束点破「你父亲想救所有人」，替留下守海的旧队员补录名字 | 望见冰原尽头橙色热力站灯火：「这里有火。有人把火留下来了。」指出旧工人把门留给后来人 | 凝视低悬 K1V 恒星：「这颗星老得很慢。我们到这里的时候，它还在。」首次发出全作核心追问：「井？」并在名字簿圈出 Kepler-452b 旁被擦掉的编号 |
| **老陈（陈守义）** | 女儿十年前登名单；第三车间防松焊 | 痛骂漂浮前哨海水高盐蚀穿铆钉，但认出培养舱底架用着和旧船一样的手工补丁焊缝，连夜改接 `bio_reactor` 进主总线 | **全章情感高光**：守在重启后的旧地热炉前看着工人刻字「炉火不断，就还有人」，低声道：「火种留下来了，人没留下来。」 | 在观测台外检视被固体潮扯裂的百年钢锚，看出初航队在此停留修整了很久才飞往第 12 颗 |
| **托马** | 前夜城治安押运；识破回收队编号 | 辨认深海潜航机外壳上的封存印记，指出当年分裂后留下守海的一派甚至改拆了安保机防止后来者误触主机 | 在零下寒岸架设防风掩体、击退冰原回收机，把回收机携带的蒸汽高压阀组件拆给 417（`steam_burst`） | 审视观测台回收机的古老批次号——这是初航队留下的原始警戒型号，比前几站更早、更接近源头 |
| **伊内斯** | 底层食堂厨娘；用「热锅与种菜」度量宜居度 | 看着一望无际的深蓝海面摇头：「水多得漫天，却连一捧能扎根的土都没有，全是氢和臭气——漂一辈子算什么家。」 | 用重启后的地热炉烧开第一壶滚水给大家暖手，却清醒点破 22% 宜居度的死穴：「热泉只够暖几间铁皮屋，红光暗得连豆芽都发不绿」 | 在 26% 最高分高原仍守住现实底线：高原太冷太干、地底天天潮汐发抖，大家心里也明白——真正要找的答案不在第 11 颗，而在前面 |
| **苗岚** | 神经义体兼容科医生；CH07 已坦白 417 排异零波动 | **CH09 科学支柱**：解析三培养槽厌氧菌群与 DMS 代谢酶系，确认 K2-18b 微生物仅具原始细胞活性，帮 417 稳定生化基因接口（解锁 `biochemical` 与 `bio_loop`） | 为全员配发抗失温与高 CO₂ 缓冲滤芯，监测 417 核心在低温下的能耗曲线 | 核对初航队在长庚台留下的最后一张全员体检与合影日志——确认当年 12 人出发到第 11 颗时还**一个不少**（埋下 CH12 献祭悬念，零泄密！） |
| **7** | 黑客；拒称「七号」；收集被划掉的名字 | 破解旧队分裂时期的内部加密通讯，还原当年两派争吵记录（「按名单筛人回地球」vs「绝不抛弃任何人」） | **CH10 技术突破**：从热力站冷备份里挖出**第 13 颗原始文件头哈希**（文件实体被覆盖为空，但索引残留证明「是被人手工删除而非毁灭」） | 校准观测台引力透镜读数时，发现第 12 颗 Kepler-452b 的星图条目旁有一道被强行抹除的第 13 号校验尾标，但坐标扇区全为空白 |
| **林砚（E-04）** | CH03 获救地质勘测员；硬科幻物理校准官 | 实测 K2-18b `1.27g`、H₂/CH₄/CO₂ 还原性大气与微量 DMS 谱线，解释无大陆深海高压冰底结构，为三培养槽提供氧化还原与渗透压约束依据 | 实测 Kepler-186f `0.32 S⊕` 红光辐照与高 CO₂ 温室平衡，测定地热裂谷四阀压差与露点防冻区间，解释 22% 宜居度上限 | 实测 Kepler-442b K1V 恒星年岁与 `1.28g` 固体潮切变梯度，推算引力透镜三环焦距-切变-谐波耦合条件，确认第 12 颗才是初航队航线真正的转折点 |

---

## 二、Stage 1A (CH09) / Stage 1B (CH10) / Stage 1C (CH11) 精确工程增量规格

### 2.1 全系统数据规模增量总表（严格 ×100 整数、50 的倍数）

| 维度 | Batch 2 终态（CH08） | Batch 3 增量（CH09 + CH10 + CH11） | Batch 3 终态 | 需同步更新的既有测试与加载器 |
|---|---:|---|---:|---|
| 元素 `elements.json` | 7（`biochemical` 锁） | **CH09 正式解锁 `biochemical`（7/7 全开！）**；补 `biochemical.trait.mechanical_pct: 75` | **7（全解封）** | `test_seven_elements_foundation.gd` |
| 卡牌 `cards.json` | 89 | **+8 生化（CH09）** + 3 热能（CH10）+ 3 重力（CH11）= **+14 张** | **103** | `test_data_loader.gd`、`test_seven_elements_foundation.gd`、`test_ui_layout.gd` |
| 基础天气 / 超频 `weathers.json` | 19 / 19 | +1（CH09 `deep_sea`）+1（CH10 `cold_shore`）+1（CH11 `long_dusk`）及 3 超频 | **22 / 22** | `test_data_loader.gd`、`test_seven_elements_foundation.gd` |
| 地形格 `tiles.json` | 11 / 2 障碍 | +1 地形格（`blight_mat` 菌毯格），障碍维持 2 | **12 / 2** | `test_data_loader.gd` |
| 模块 `modules.json` | 25 | **0 新增**（`bio_reactor` EP+1 与 `bio_loop` 吸血+15% 均已预埋！） | **25** | 不变 |
| 敌人 `enemies.json` | 35 | +3（CH09：1 机械 + **2 非机械有机/混合**）+3（CH10 机械）+3（CH11 机械）= **+9** | **44** | `test_data_loader.gd`、`test_ontology_integrity.gd` |
| 遭遇 `encounters.json` | 10 标准 + 27 章节 | 新增 `k218b_encounters`(3)、`kepler186_encounters`(3)、`kepler442_encounters`(3) | **10 标准 + 36 章节** | `game_data.gd` & `data_loader.gd` 注册 3 新池 |
| 探索区域 `areas.json` | 23 | +2（CH09）+2（CH10）+2（CH11） | **29** | `test_prologue_data.gd` |
| 剧情战斗 `battles.json` | 31 | +3（CH09）+3（CH10）+3（CH11） | **40** | `test_prologue_data.gd` |
| 星图 `star_worlds.json` | 10（至 `k2_18b`） | 激活 `k2_18b` 落点并修副标 `深蓝`，追加 `kepler_186f`、`kepler_442b`、`kepler_452b`（全 512×512 真球体） | **13 星球** | `test_ontology_integrity.gd` (`test_07`)、`prologue_star_map.gd` |
| 章节模板 `chapter_templates.json` | 9（CH00–CH08） | 追加 `ch09`、`ch10`、`ch11` | **12 章节** | `test_ontology_integrity.gd` (`test_07`) |
| EP 上限进度 | 6（CH06 `resonance_capacitor`） | **CH09 章末发 `bio_reactor`（EP 6 → 7）**；CH10 / CH11 稳定继承 **EP = 7** | **7** | `test_prologue_k218b/kepler186/kepler442.gd` |
| 战斗标签词表 `combat_synergy_tags.json` | 42 | +1 地形标签 `tile_bio`（菌毯地形） | **43** | `test_ontology_integrity.gd` (`test_05`) |

#### 核心战斗引擎低侵入微扩（`src/core/battle_engine.gd` & `battle_state.gd`，零破坏 CH00–CH08）

1. **CH09 生化机制闭环与 `no_ground` 漂浮规则 + `blight_mat` 菌毯格**：
   - **生化对机械 -25%**：在 `compute_damage()` 中，若 `elem == "biochemical"` 且 `state.enemy_is_mechanical(enemy)` 且非目标弱点，乘 `mechanical_pct`（默认 `75%`）。
   - **新条件伤害/吸血参数**（在现有 `damage` op 内增量支持）：
     - `bonus_if_vulnerable_pct`：目标含 `vulnerable` 状态时伤害 `+value%`（供 `spore_burst` `+50%`）；
     - `bonus_lifesteal_if_vulnerable_pct`：目标含 `vulnerable` 时吸血比例额外 `+value%`（供 `parasite` 基础 `30%` → 目标带腐蚀时 `45%`）；
     - `next_turn_draw`（或现有状态 `next_turn_draw`）：下回合开始额外抽 `1` 张（供 `bio_armor`）。
   - **`blight_mat` 地形格（菌毯，2 回合）**：
     - 玩家回合末站立其上自动获 `200` 护盾；
     - 敌人站立其上承受的所有伤害 `+15%`（在 `_deal_card_damage` / `deal_direct_damage_to_enemy` 复用 `emp_field` 易伤判定位）。
   - **CH09 `no_ground` 全海洋浮台规则**（通过 `battle_opts.no_ground = true` 与 `deep_sea` 天气 `displacement_penalty: 1` 协同）：
     - 非生化卡牌的推/拉/位移距离 `-1` 格（敌推拉最低 `0`，玩家自身位移保底 `1` 格以防死锁，并额外 `+500` 过载表现浮台失衡）；**`biochemical` 元素牌完全豁免位移惩罚**！
   - **`boss_d1` 动作支持**：复用已有 `heal_self`（P1 自愈 `1000`）与 `place_tile`（铺 `blight_mat`），新增轻钩子 `absorb_player_shield_pct`（P2 吸取玩家当前护盾的 `50%` 转为自身护盾，上限 `1500`，逼迫玩家用 `bio_armor` / `lifesteal` 控血线与破盾反打）。
2. **CH10 `cold_shore` 寒岸极寒与 `warm_core` 暖核状态 + 蒸汽/火格条件增伤**：
   - **`warm_core` 玩家状态**（持续 2 回合，通过 `apply_status` 施加，不触发 `heal` 消耗校验）：
     - 在 `compute_damage()` 查天气 `element_mult_pct["thermal"]` 时，若 `< 100` 且玩家拥有 `warm_core` 状态，**强制把热能天气倍率拉回 `100%`**（完美抵消 `cold_shore` / `cold_snap` 的热能减半！）；
     - 玩家回合末若持有 `warm_core`，通过 `_heal_player(250, "warm_core")` 回复 `250` 生命。
   - **新条件伤害参数**（复用 `damage` op）：
     - `bonus_if_cold_weather_or_weaken_pct`：处于寒潮/极寒天气或目标带 `weaken`/`chill` 时伤害 `+50%`（供 `frostburn` 霜燃，且命中施加 `weaken` 1 回合）；
     - `bonus_if_near_fire_pct`：目标站立或相邻 1 格存在 `fire` / `lava` 格时伤害 `+50%` 并消耗相邻火格爆发蒸汽溅射（供 `steam_burst` 蒸汽爆）。
   - **`boss_furnace` 动作支持**：P1 守炉（自身加盾 + 己方脚下铺 `fire` 取暖），P2 开炉（重写或切换暖流热格 + `detonate_fire_tiles` 引爆全场火格，玩家可抢先用 `steam_burst` 反向消耗其火格！）。
3. **CH11 `long_dusk` 引力潮汐牵引 + `long_gate` 异位重力井**：
   - **`tidal_pull_per_turn: 1`**（`long_dusk` 天气字段，复用 `wind_push_per_turn` 框架）：奇数回合末全场未锚定敌人向右/远离玩家漂移 1 格，偶数回合末向玩家拉近 1 格（周期潮汐感！）；处于 `gravity_well` / `singularity_well` 或 `anchored` 内的单位免疫潮汐漂移。
   - **`tidal_lash` 连击**：`extra_hits_per_enemy_displaced`（本回合场上每有敌方被位移过 1 次额外 `+1` 段，最多 `+2` 段，复用 `gale_combo` 框架）。
   - **`long_gate` 新 op（注册入 `cards.json` `official_ops` 与 `data_loader.gd`）**：选择目标敌方或空格，在其所在格铺设 `3` 回合 `gravity_well`，并将目标拉向该格或与最近重力井交换位置（若目标是 `size_tiles: 2` 且未锚定则拉近 2 格并施加 `collapse` 1 层，防止 2-tile 换位越界！）。
   - **`boss_k11` 动作支持**：P1 观测锁定（给玩家挂 `vulnerable` 1 回合 + 狙击激光 `1400`），P2 坍缩（铺 2 格 `gravity_well` + 潮汐拉拽 + AOE 重压 `1650`）。

---

### 2.2 全 3 章多敌错列站位表（100% 异列 AND 异行，零重叠）

> 6×3 网格坐标 `tile = row * 6 + col`（`col ∈ [0..5]`, `row ∈ [0..2]`），玩家固定起始 `tile = 7 (col 1, row 1)`。

| 遭遇 ID | 章节 | 档位 | 敌方单位配置与坐标 | `is_mechanical` | `col` 集合 | `row` 集合 | 错列验收 |
|---|---|---|---|:-:|---|---|---|
| `d9_divers` | CH09 | normal（强制） | `k218b_diver` @ `tile 4 (c4,r0)` + `k218b_diver` @ `tile 15 (c3,r2)` | `true` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `d9_biomass` | CH09 | elite（可选） | `k218b_biomass` @ `tile 10 (c4,r1)` | **`false`（有机）** | `{4}` | `{1}` | PASS（单敌） |
| `d9_boss_d1` | CH09 | boss（强制） | `boss_d1`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | **`false`（有机混合）** | `{4..5}` | `{1}` | PASS（2-tile 单 Boss） |
| `k10_coast_guards` | CH10 | normal（强制） | `k186_coast_guard` @ `tile 4 (c4,r0)` + `k186_coast_guard` @ `tile 15 (c3,r2)` | `true` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `k10_reclaimer` | CH10 | elite（可选） | `k186_reclaimer` @ `tile 10 (c4,r1)` | `true` | `{4}` | `{1}` | PASS（单敌） |
| `k10_boss_furnace` | CH10 | boss（强制） | `boss_furnace`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `true` | `{4..5}` | `{1}` | PASS（2-tile 单 Boss） |
| `k11_long_guards` | CH11 | normal（强制） | `k442_long_guard` @ `tile 4 (c4,r0)` + `k442_long_guard` @ `tile 15 (c3,r2)` | `true` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `k11_reclaimer` | CH11 | elite（可选） | `k442_reclaimer` @ `tile 10 (c4,r1)` | `true` | `{4}` | `{1}` | PASS（单敌） |
| `k11_boss_k11` | CH11 | boss（强制） | `boss_k11`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `true` | `{4..5}` | `{1}` | PASS（2-tile 单 Boss） |

---

### 2.3 Stage 1A：第九章 · K2-18b《深蓝》（新历 402 年春）

- **星图解锁与 EP**：由 `ch8_toi700_complete` 解锁 `k2_18b`（真球体 `k2_18b.png` 已就绪，修正 `sub` 为 `"深蓝 · 第九站"`）；入章 **EP = 6**；S2 解谜后解锁 **第 7 元素 `biochemical`（`ch9_biochemical_unlocked`）**，七元素全部亮灯！可选战 `D9-O1` 奖励已有模块 **`bio_loop`（生物循环，生化吸血 +15%）**；S4 通关发放永久模块 **`bio_reactor`（生物反应堆，EP 6 → 7）**。
- **探索区（2 个，全继承 `PrologueAreaBase` 复用 helper，零陆地纯海面漂浮构造）**：
  1. `k218b_sea`（深蓝漂浮前哨外环甲板，8 个热点）：K-7 浮环系泊坪、林砚 Hycean 大气采样桅（实测 1.27g + CH₄/CO₂ 与微弱 DMS 谱线 + 培养槽氧化还原线索）、伊内斯高盐水汽与无土甲板感叹、托马深海封存印记辨认点、老陈旧焊缝检视点、强制战 `D9-01` 深海潜航机×2（奖励 `spore_cloud` + `regrow`）、可选战 `D9-O1` 深海有机物群（奖励 `bio_loop` + `parasite`）、水密升降闸口通往 `k218b_lab`。
  2. `k218b_lab`（前哨水下培养舱 · 深海主机室，8 个热点）：主谜题 **三培养槽配比控制台**（解开后正式解锁 **`biochemical`**，赠予 `bite`/`corrode`/`blight`/`spore_burst` 4 张核心卡并开启主机舱门）、苗岚菌群酶系日志（给出 V1/V2/V3 氧化还原与渗透压工程约束，零字面序列）、7 号破译旧队分裂通讯终端、**312 第 8 段录音 + 触发 6 格动态漫《深蓝裂隙》**、强制 Boss `D9-BOSS` 深海主机 D-1（奖励 `bio_armor`）、S4 抉择台（`s4_spawn = (1335, 645)`，宜居度 **12%**，留下短结局卡 / 启程解锁 **`kepler_186f`** 并发放 **`bio_reactor` EP 6→7**）。
- **加难解谜：三培养槽（`k218b_biovats` · `src/prologue/ui/k218b_biovat_puzzle_ui.gd`）**：
  - **机制**：3 座耐压玻璃培养槽（`V1` 甲烷古菌主槽 / `V2` 碳酸盐缓冲槽 / `V3` 硫化物光养槽）各 **4 档配比**（`1–4` 档），实时绘制液面气泡色带与 3 项唯一线性耦合仪表（行列式 `det = -12 ≠ 0`）：
    - 生物量平衡 `B1 = 2*V1 + V2 + V3`（绿区目标 `= 12`）
    - 氧化还原比 `B2 = V1 + V2 + 2*V3`（绿区目标 `= 11`）
    - 渗透压盐度 `B3 = 4 + V1 - 2*V2 + V3`（绿区目标 `= 9`）
  - **初始态**：`(V1=1, V2=3, V3=1)`（立即确认失败；全 1 档 `(1,1,1)` 失败；含 Reset 按钮）。
  - **唯一真解**：**`(V1=4, V2=1, V3=3)`** → `B1=12, B2=11, B3=9`（彻底淘汰原细案剧透 `A2/B1/C3`）。
  - **双绿诱饵伪解**：**`(3, 4, 2)`** 使 `B1=12, B2=11` 双亮绿但 `B3=1≠9` 触发过渗浑浊警报，提示「缓冲槽 V2 偏高拉垮渗透压，须压低 V2、拉满主槽 V1」，零字面答案剧透，可无限重试。
- **生化完整 8 张新卡（严格 ×100、50 倍数，`regrow` 严格 `exhaust: true`）**：

| id | 名称 | 费 | 类型 | 目标 | 消耗 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|:-:|---|---|---|
| `bite` | 噬咬 | 1 | attack | 敌人 | 否 | 生化伤害 `400`；`lifesteal_pct: 50`（按实际扣血回 50% HP） | `["biochemical", "sustain"]` | 解锁生化赠送 (1/4) |
| `corrode` | 腐蚀 | 1 | attack | 敌人 | 否 | 生化伤害 `250`；施加 `vulnerable`（易伤 `+20%`）`2` 回合 | `["biochemical", "vulnerable"]` | 解锁生化赠送 (2/4) |
| `blight` | 菌毯 | 2 | special | 格子 | 否 | 在目标格及左右相邻格铺 `blight_mat` `2` 回合（己方站上回合末 +200 盾，敌方站上受伤 +15%） | `["biochemical", "tile_bio", "shield", "vulnerable"]` | 解锁生化赠送 (3/4) |
| `spore_burst` | 爆裂孢子 | 3 | attack | 全体 | 否 | 全体生化伤害 `600`；对带 `vulnerable`（腐蚀）目标伤害 `+50%` | `["biochemical", "aoe", "vulnerable"]` | 解锁生化赠送 (4/4) |
| `spore_cloud` | 孢子云 | 2 | attack | 全体 | 否 | 全体生化伤害 `350`；抽 `1` 张 | `["biochemical", "aoe", "draw"]` | `D9-01` 奖励 |
| `regrow` | 再生 | 1 | special | 无 | **是** | 回复 `500` 生命（`heal` op 强守 `exhaust: true`）；获 `300` 护盾；抽 `1` 张 | `["biochemical", "sustain", "shield", "draw"]` | `D9-01` 奖励 |
| `parasite` | 寄生 | 2 | attack | 敌人 | 否 | 生化伤害 `500`；`lifesteal_pct: 30`（若目标带 `vulnerable` 额外 `+15%` 吸血并施加 `vulnerable` 1 回合） | `["biochemical", "sustain", "vulnerable"]` | `D9-O1` 可选奖励 |
| `bio_armor` | 生物护甲 | 2 | defense | 无 | 否 | 护盾 `900`；下回合开始额外抽 `1` 张（`next_turn_draw: 1`） | `["biochemical", "shield", "draw"]` | `D9-BOSS` 奖励 |

- **天气池（`k218b_pool` / `k218b_boss_pool`）**：
  - `deep_sea`（新·深蓝洋面：生化 ×200%、气压 ×120%、`displacement_penalty: 1`（生化牌豁免）、每回合多抽 `1` 张；超频 `hyper_deep_sea`：生化 ×300%、每回合多抽 `2` 张、全生化牌吸血比例额外 `+15%`）
  - 复用 `high_pressure`、`gale`、`aurora`；`k218b_boss_pool` 为 `deep_sea: 6, high_pressure: 4, aurora: 2`。
- **敌人与两阶段 Boss**：
  - `k218b_diver`（深海潜航机，normal，**`is_mechanical: true`**）：HP `3600` / 盾 `1000` / 弱 `electromagnetic` / 抗 `kinetic`；高压水刃 + 声呐减攻。
  - `k218b_biomass`（深海有机物群，elite，**`is_mechanical: false`**）：HP `4200` / 盾 `600` / 弱 `biochemical`（`weak_extra: ["thermal"]`）/ 抗 `pressure`；自愈分泌 + 铺 `blight_mat`。
  - `boss_d1`（深海主机 D-1，boss，`size_tiles: 2`，**`is_mechanical: false`** 有机融合体）：HP `29000` / 盾 `3000` / 弱 `biochemical`（`weak_extra: ["electromagnetic"]`）/ 抗 `thermal`；`tags: ["organic", "heavy_shield", "multi_tile", "phase_boss", "disruptor"]`。
    - **P1「深海呼吸」**：每回合自愈 `1000` + 铺 `blight_mat` + 压水冲击（`1500`）；鼓励玩家用 `corrode` + `bite` / `proliferate` 压制回血并占菌毯。
    - **P2（HP ≤ 50%）「菌群增殖」**：停止自愈，转为吸取玩家当前护盾 50%（上限 `1500`）+ 全场孢子震荡（`1800`）+ 给玩家加 `+1000` 过载，引导玩家以 `spore_burst` + `parasite` + `bio_armor` 强行换血收割。
- **312 第 8 段原话（`d_k9_312_seg8`，零井/井主剧透）**：
  > 「凡恩按名单做事。他觉得名单是公平的。可名单是他写的。」
- **6 格动态漫《深蓝裂隙》（`data/prologue/comics/k218b_split.json`，S2 触发）**：
  1. K2-18b 无尽深蓝全海洋与巨型白色风暴涡旋，戒指状漂浮前哨在暗红矮星薄雾下随波起伏（零陆地/零卫星）；
  2. 水下耐压观察窗外幽深蓝海与泛起微弱青绿荧光的微生物流带，玻璃培养槽排成深廊；
  3. 回忆剪影：旧探索队在泛红应急灯下的前哨走廊分成两列激烈对峙——一侧背向飞船舱门、一侧紧握扳手留在海站；
  4. 暗淡旧投影仪亮起，312 站在培养槽前低声回望（背影+眼镜微光，无文字）：「他们不是坏人。他们只是想救所有人。」；
  5. 投影消散后只剩半浮在海面上的锈蚀旧锚链与一盏坚持未灭的琥珀警示灯；
  6. 画面切回前哨甲板，417 与 418 并肩凝视海平线，全息星图越过深蓝指向冰冷暗红的下一站 Kepler-186f。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`k218b_comic`、`k218b_sea`、`k218b_lab`、`k218b_puzzle`、`k218b_battle_diver`、`k218b_boss_d1`、`k218b_s4`。

---

### 2.4 Stage 1B：第十章 · Kepler-186f《寒岸》（新历 402 年冬）

- **星图解锁与 EP**：由 `ch9_k218b_complete` 解锁 `kepler_186f`（512×512 真球体由 `ch09-art` 预埋）；**EP = 7**（稳定继承 CH09 `bio_reactor`）；主元素 **热能（寒潮减半与暖核/蒸汽反制）**。
- **探索区（2 个，复用 `PrologueAreaBase` helper）**：
  1. `k186_coast`（寒岸冰原 · 黑海旧栈道，8 个热点）：K-7 冻岩停泊坪、林砚 `0.32 S⊕` 猩红低辐照与高 CO₂ 温室测绘桩（提供四阀热压与露点防冻线索）、黑海冰崖观测点（418「这里有火」与伊内斯「红光发不绿豆芽」）、老陈地热管道外检点、强制战 `K10-01` 寒岸守卫×2（奖励 `warm_core`）、可选战 `K10-O1` 冰原回收机（奖励 `steam_burst` + 托马拆检旧阀）、热力站保温巨闸。
  2. `k186_station`（旧热力站 · 地热泉回路室，8 个热点）：主谜题 **热泉四阀回路控制台**（解开后全站供暖复燃）、旧工人防冻记录（无字面序列，给进/冷/回/排耦合关系）、7 号破译冷备份终端（发现第 13 颗文件头哈希被手工覆零）、**312 第 9 段录音终端（`d_k10_312_seg9`）**、老陈与旧工人刻字「炉火不断，就还有人」、强制 Boss `K10-BOSS` 寒岸守炉者（奖励 `frostburn`）、S4 抉择台（`s4_spawn = (1335, 645)`，宜居度 **22%**，留下短结局卡 / 启程解锁 **`kepler_442b`**）。
- **加难解谜：热泉四阀回路（`k186_thermal_loop` · `src/prologue/ui/k186_thermal_puzzle_ui.gd`）**：
  - **机制**：4 组串联阀门（`H` 地热进水阀 / `C` 冰海冷补阀 / `R` 主回流阀 / `E` 蒸汽排压阀）各 **4 档开度**（`1–4`），实时绘制蒸汽管网流线与 4 项唯一线性耦合仪表：
    - 回路压力 `P = H + C + E`（目标 `= 6`）
    - 核芯温差 `T = H - C + R`（目标 `= 6`）
    - 热泉通量 `F = 2*H + R - E`（目标 `= 8`）
    - 露点防冻 `D = 4 + C + 2*R - 2*E`（目标 `= 9`）
  - **初始态**：`(H=1, C=4, R=1, E=4)`（立即确认失败；全 1 档 `(1,1,1,1)` 失败；含 Reset）。
  - **唯一真解**：**`(H=3, C=1, R=4, E=2)`** → `P=6, T=6, F=8, D=9`（彻底淘汰原细案字面剧透 `3-1-2-0`）。
  - **三绿诱饵伪解**：**`(4, 1, 3, 1)`** 令 `P=6, T=6, D=9` 三项亮绿，唯 `F=10≠8` 触发蒸汽超流喷汽警报，提示「进水过猛且排压不足，须退一档进水、拉满回流并补开排压」，零字面剧透，可无限重试。
- **热能 3 张新卡（strict ×100 / 50 倍数，无 `heal` op 冲突）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|---|---|---|
| `warm_core` | 暖核 | 1 | buff | 无 | 施加 `warm_core` 状态 `2` 回合：热能伤害不受寒潮/极寒减半，且玩家每回合末回复 `250` 生命；获 `300` 护盾 | `["thermal", "sustain", "shield"]` | `K10-01` 奖励 |
| `steam_burst` | 蒸汽爆 | 2 | attack | 敌人 | 热能伤害 `700`；若目标脚下或相邻 `1` 格有火格/熔岩格，伤害 `+50%` 并向目标周围 1 格溅射 `350` 蒸汽伤 | `["thermal", "tile_fire", "aoe"]` | `K10-O1` 可选奖励 |
| `frostburn` | 霜燃 | 2 | attack | 敌人 | 热能伤害 `650`；施加 `weaken` `2` 回合；若处于寒岸极寒/寒潮天气或目标带虚弱，伤害 `+50%` | `["thermal", "weaken", "burn"]` | `K10-BOSS` 奖励 |

- **天气池（`kepler186_pool` / `kepler186_boss_pool`）**：
  - `cold_shore`（新·寒岸极寒：热能 ×50%、`ep_delta: -1`、每次出牌过载 `-1000`；玩家持有 `warm_core` 状态时热能倍率回正至 `100%`！超频 `hyper_cold_shore`：热能 ×50%（`warm_core` 回正至 `125%`）、`ep_delta: -1`、每次出牌过载 `-2000`、获盾 ×130%）
  - 复用 `calm`、`aurora`、`heatwave`（热力站局部重启回暖）；`kepler186_boss_pool` 为 `cold_shore: 6, heatwave: 3, aurora: 3`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `k186_coast_guard`（寒岸守卫，normal）：HP `3700` / 盾 `1000` / 弱 `thermal`（`weak_extra: ["gravity"]`）/ 抗 `kinetic`；冰霜撞击 + 寒雾虚弱。
  - `k186_reclaimer`（冰原回收机，elite）：HP `4200` / 盾 `1200` / 弱 `gravity` / 抗 `kinetic`；防冻厚甲叠盾 + 低温牵引。
  - `boss_furnace`（寒岸守炉者，boss，`size_tiles: 2`）：HP `28000` / 盾 `3000` / 弱 `thermal`（`weak_extra: ["gravity"]`）/ 抗 `kinetic`；`tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "tile_fire"]`。
    - **P1「守炉保温」**：向自身及相邻格铺 `fire` 保温 + 叠盾 `1500` + 重钳锤击（`1500`）；玩家趁寒潮开 `warm_core` 后直接用 `steam_burst` 借 Boss 自铺火格反爆！
    - **P2（HP ≤ 50%）「开炉爆汽」**：炉膛全开切换 `heatwave` 2 回合，喷吐全场热浪（`1850`）并在随机 2 格铺 `fire`，引导玩家以 `frostburn` 虚弱控伤 + 氧火/蒸汽爆连锁收尾。
- **312 第 9 段原话（`d_k10_312_seg9`，合法深化第 13 颗被删，零井/井主/坐标/归巢）**：
  > 「第十三颗不是被毁掉的。它是被‘删掉’的。文件还在，只是没人再被允许想起它。」
- **6 格动态漫《寒岸孤火》（`data/prologue/comics/kepler186_arrival.json`）**：
  1. 猩红低悬的 M1V 红矮星擦过冻海地平线，冷蓝冰崖与漆黑冰间海尽头亮着一簇微弱温暖的橙色灯火（无卫星/无字）；
  2. K-7 贴着黑海冰岸降落在结霜的旧地热栈桥旁，地热喷口在寒风中升起笔直白汽；
  3. 旧热力站内部四组巨型铸铁阀门与霜火交织的红热锅炉，管道凝结厚冰与橙色余烬；
  4. 冷备份铁柜屏幕闪烁残缺星图哈希波纹，旧工人用焊枪刻在铁板上的温暖火焰符号（纯图形无文字）；
  5. 寒岸守炉者推开喷涌白汽的炉门，橙红炉心在蓝黑冰雾中沉重迈步苏醒；
  6. 炉火重燃照亮寒岸，K-7 升空离去，星图越过冰原指向橙紫暮光的第 11 站 Kepler-442b。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`kepler186_comic`、`kepler186_coast`、`kepler186_station`、`kepler186_puzzle`、`kepler186_battle_guard`、`kepler186_boss_furnace`、`kepler186_s4`。

---

### 2.5 Stage 1C：第十一章 · Kepler-442b《长庚》（新历 403 年春）

- **星图解锁与 EP**：由 `ch10_kepler186_complete` 解锁 `kepler_442b`（512×512 真球体由 `ch10-art` 预埋）；**EP = 7**；主元素 **重力（引力潮汐周期牵引 + 重力井置换破盾）**。
- **探索区（2 个，复用 `PrologueAreaBase` helper）**：
  1. `k442_plateau`（长庚高原 · 环形观测台外垣，8 个热点）：K-7 高原着陆坪、林砚 K1V 恒星光谱与 `1.28g` 固体潮切变测绘点（提供三环焦距-切变-谐波约束）、倾斜的百年环形观测台外廊（418「这颗星老得很慢」与老陈检查固体潮裂锚）、托马识别初航队原始批次警戒机残骸、强制战 `K11-01` 长庚守卫×2（奖励 `tidal_lash`）、可选战 `K11-O1` 观测台回收机（奖励 `gravity_crush`）、观测台穹顶主闸。
  2. `k442_observatory`（环形引力观测台 · 透镜大厅，8 个热点）：主谜题 **引力透镜三环调焦台**（解开后汇聚 K1V 暮光解锁主轴档案）、初航队最后一次全员到齐的合影/体检日志（苗岚确认 12 人此刻仍全员健在，零 CH12 献祭剧透）、7 号校验第 12 颗旁被擦除的尾标、**312 第 10 段录音终端（`d_k11_312_seg10`，全作首次合法提及「多了一口井」！）**、强制 Boss `K11-BOSS` 长庚台 K-11（奖励 `long_gate`）、S4 抉择台（`s4_spawn = (1335, 645)`，宜居度 **26%**，留下短结局卡 / 启程解锁 **`kepler_452b`**，星图真球体 `kepler_452b.png` 亮起！）。
- **加难解谜：引力透镜三环调焦（`k442_grav_lens` · `src/prologue/ui/k442_lens_puzzle_ui.gd`）**：
  - **机制**：3 组同心巨型引力透镜环（`R1` 内配重环 / `R2` 中折射环 / `R3` 外准直环）各 **4 档角位**（`1–4`），实时绘制三环旋转光路与 3 项唯一线性耦合仪表（行列式 `det = -12 ≠ 0`）：
    - 焦距汇聚 `F = R1 + 2*R2 + R3`（目标 `= 9`）
    - 潮汐切变 `A = 2*R1 - R2 + R3`（目标 `= 9`）
    - 谐波锁相 `S = 4 - R1 + R2 + 2*R3`（目标 `= 10`）
  - **初始态**：`(R1=4, R2=2, R3=1)`（立即确认失败；全 1 档 `(1,1,1)` 失败；含 Reset）。
  - **唯一真解**：**`(R1=3, R2=1, R3=4)`** → `F=9, A=9, S=10`（彻底淘汰原细案字面剧透 `3-2-1`）。
  - **双绿诱饵伪解**：**`(2, 2, 3)`** 令 `F=9, S=10` 双亮绿但 `A=5≠9` 触发潮汐偏焦光斑震荡警告（提示「中环过高拉垮切变，须将中环压至最低并拉高内外双环」），以及 `(1, 3, 2)` 同样双绿偏焦，零字面剧透，可无限重试。
- **重力 3 张新卡（严格 ×100 / 50 倍数）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|---|---|---|
| `tidal_lash` | 潮汐索 | 1 | attack | 敌人 | 重力伤害 `250` 并拉近 `1` 格；本回合每有敌方被位移过 `1` 次额外 `+1` 段（最多 `+2` 段） | `["gravity", "displacement", "collision"]` | `K11-01` 奖励 |
| `gravity_crush` | 重力压榨 | 3 | attack | 敌人 | 重力伤害 `1100`；`pierce_pct: 50`（穿透 50% 护盾）；若目标有护盾或在重力井内伤害 `+30%` | `["gravity", "shield_break", "tile_gravity"]` | `K11-O1` 可选奖励 |
| `long_gate` | 长门 | 2 | special | 敌人 | 在目标所在格铺 `gravity_well` `3` 回合；将其拉近 `2` 格（单格敌且目标格邻近已有重力井时触发换位砸井）并施加 `collapse` 1 层 | `["gravity", "tile_gravity", "displacement", "shield_break"]` | `K11-BOSS` 奖励 |

- **天气池（`kepler442_pool` / `kepler442_boss_pool`）**：
  - `long_dusk`（新·长庚潮汐：重力 ×150%、热能 ×150%、`tidal_pull_per_turn: 1` 回合末周期推/拉未锚定敌方 1 格；超频 `hyper_long_dusk`：重力 ×250%、热能 ×200%、`tidal_pull_per_turn: 1` 且重力井压伤 `+250`）
  - 复用 `high_gravity`、`calm`、`aurora`；`kepler442_boss_pool` 为 `long_dusk: 6, high_gravity: 3, aurora: 3`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `k442_long_guard`（长庚守卫，normal）：HP `3800` / 盾 `1100` / 弱 `gravity`（`weak_extra: ["thermal"]`）/ 抗 `kinetic`；潮汐牵引 + 重力杵压。
  - `k442_reclaimer`（观测台回收机，elite）：HP `4300` / 盾 `1300` / 弱 `electromagnetic` / 抗 `kinetic`；透镜聚焦射线 + 护盾加固。
  - `boss_k11`（长庚台 K-11，boss，`size_tiles: 2`）：HP `29000` / 盾 `3500` / 弱 `gravity`（`weak_extra: ["thermal"]`）/ 抗 `kinetic`；`tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "tile_gravity", "disruptor"]`。
    - **P1「轨道观测」**：给玩家施加 `vulnerable` 1 回合 + 透镜光束狙击（`1500`）+ 叠盾 `1500`；鼓励玩家用 `gravity_crush` 穿盾压血。
    - **P2（HP ≤ 50%）「引力坍缩」**：随机 2 格铺 `gravity_well` + 潮汐拉拽玩家 + 全场重压 AOE（`1850`），玩家用 `long_gate` + `tidal_lash` 反向借井连击收官。
- **312 第 10 段原话（`d_k11_312_seg10` — 全作首次合法提及「井」，严格零 CH12/CH13 泄密）**：
  > 「第十二颗不是终点。他们在那颗星上停下来了，然后回来了。不是他们找到了家，是家和你们之间，多了一口井。」
  - 紧接 418：「井？」417：「去了就知道。」（绝不提及 `井主 / 外方 / 牧者 / 换体 / 归巢 / 第 13 颗坐标`！）
- **6 格动态漫《长庚古台》（`data/prologue/comics/kepler442_arrival.json`）**：
  1. 年老的 K1V 橙矮星像长庚星低悬于紫暮地平线，苍茫岩石高原上矗立着倾斜的巨型环形观测台（无卫星/无字）；
  2. 暮光下的长庚高原裂谷与巨型钢锚遗迹，K-7 沿古台引导灯柱缓缓降落；
  3. 观测台穹顶内三座同心青铜-冷钢引力透镜环悬于空旷石厅，橙紫光束穿过裂隙；
  4. 老旧观测仪投影出十二颗初航队全员剪影站在长庚高原合影的微粒虚影（无面孔细节与文字，纯粹静默肃穆）；
  5. 长庚台 K-11 巨型环形透镜机甲展开双环聚焦翼、引力波纹扭曲空气苏醒；
  6. 暮色褪入深空，星图第 12 颗古铜类日星 Kepler-452b 亮起，旁边留着一道空白擦痕，K-7 义无反顾起航。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`kepler442_comic`、`kepler442_plateau`、`kepler442_observatory`、`kepler442_puzzle`、`kepler442_battle_guard`、`kepler442_boss_k11`、`kepler442_s4`。

---

### 2.6 `star_worlds.json` 3D 防重叠球体坐标与三大 Ontology 同步清单

- **`star_worlds.json` 解锁链（10 → 13 星球，100% 真球体无回退，已数学验证全部 13 颗最小球面夹角 `≥ 35.4°`，3 颗新球最小夹角 `≥ 37.3°`）**：
  - `k2_18b`（已存在 `k2_18b.png`，`pos3: [0.25, 0.7, -0.67]`）→ 修正 `sub: "深蓝 · 第九站"`，补齐 `landing_sites: [k218b_sea, k218b_lab]`；
  - `kepler_186f`（`unlocked_by: "ch9_k218b_complete"`, `pos3: [-0.55, -0.58, -0.60]`, `sprite: "res://assets/prologue/star/kepler_186f.png"`, `landing_sites: [k186_coast, k186_station]`，最近邻 `toi_700_d` `37.3°`）；
  - `kepler_442b`（`unlocked_by: "ch10_kepler186_complete"`, `pos3: [0.85, -0.10, -0.52]`, `sprite: "res://assets/prologue/star/kepler_442b.png"`, `landing_sites: [k442_plateau, k442_observatory]`，最近邻 `k2_18b` `60.7°`）；
  - `kepler_452b`（`unlocked_by: "ch11_kepler442_complete"`, `pos3: [-0.32, 0.28, -0.90]`, `sprite: "res://assets/prologue/star/kepler_452b.png"`, `landing_sites: []`，CH12 预告球体，最近邻 `lhs_1140_b` `39.6°`）。
  - 同步更新 `prologue_star_map.gd` 航线说明、`k2_18b` / `kepler_186f` / `kepler_442b` 可前往入口与 `kepler_452b` 预告文案（含 `UiTheme.wrap_cjk_kinsoku` 避头尾防孤立标点）。
- **`crew_lore_graph.json` 增量**：
  - `calendar_baseline` 追加 `ch09_k2_18b`（新历 402 年春）、`ch10_kepler_186f`（新历 402 年冬）、`ch11_kepler_442b`（新历 403 年春）；
  - `world_survival_invariants` 追加 `k2_18b`（`gravity_g: 1.27`, `solid_land_pct: 0`, `hycean_h2_ch4_co2_atm: true`, `dms_hint_only: true`, `s4_score_pct: 12`）、`kepler_186f`（`insolation_earth_ratio: 0.32`, `eq_temp_k: 188`, `s4_score_pct: 22`）、`kepler_442b`（`gravity_g: 1.28`, `host_spectral_type: "K1V"`, `s4_score_pct: 26`, `first_legal_well_reveal: true`）；
  - `foreshadowing_ledger` 同步：扩展 `fs_312_tapes_1_to_4` 至 1–10 段（追加 `d_k9_312_seg8`, `d_k10_312_seg9`, `d_k11_312_seg10`）、追加 `fs_deleted_13th_planet` 证据（`d_k10_hash_log`, `d_k10_312_seg9`, `d_k11_seven`）、新增条目 **`fs_well_first_mention`**（`planted_chapter: 11`, `payoff_chapter: 12`, `status: "in_progress"`, `planted_refs: ["d_k11_312_seg10", "d_k11_crew_photo"]`）。
- **`combat_synergy_tags.json` 增量**：
  - `tag_vocabulary` 新增 1 词 `tile_bio`（42 → 43 词）；
  - `weather_synergies` 追加 3 条：`deep_sea`、`cold_shore`、`long_dusk`；
  - `boss_counter_profiles` 追加 3 条：`boss_d1`（`required_unlock_flags: ["ch9_biochemical_unlocked"]`, 主克制 `biochemical`/`vulnerable`/`sustain`，避 `thermal`）、`boss_furnace`（主克制 `thermal`/`tile_fire`/`weaken`，避 `kinetic`）、`boss_k11`（主克制 `gravity`/`tile_gravity`/`shield_break`，避 `kinetic`）；
  - `chapter_deck_prep` 追加 `ch09` / `ch10` / `ch11`。
- **`chapter_templates.json` 增量**：追加 `ch09`、`ch10`、`ch11` 完整声明清单与 100% 真美术路径。

---

## 三、Zero-Overlap 三路并行美术资产预留表（共 53 张，0 重叠）

> **文件所有权铁律（0 重叠）**：三路美术 Worker **仅写入**各自保留路径下的 PNG/JPG 与 `.import`（及各章 `docs/CH09_ART_MANIFEST.md` / `CH10_ART_MANIFEST.md` / `CH11_ART_MANIFEST.md`），**严禁触碰** `.gd` / `.json` / `.tscn` / `unit_layout.json` / `assets/audio/`；程序 Worker 负责代码、JSON、`unit_layout.json` 脚底锚点及 `BattleStage.BG_GRID` PIL 像素校准。
> **已存在资产保护红线（严禁覆盖！）**：
> - `01-Godot工程/assets/icons/elem_biochemical.png`（`128×128 RGBA` + `.import`）**已高工艺完工，无需生成！**
> - `01-Godot工程/assets/prologue/star/k2_18b.png`（`512×512 RGBA` + `.import`）**已于 CH08 完工，无需生成！**
> **统一画风与禁忌门禁**：手绘钢笔线稿 + 局部做旧上色，90% 黑白灰 + ≤3 星球点缀色；**绝对禁止**任何画面文字/字母/数字/刻度数字/Logo/UI/边框/水印/月亮或天然卫星/热气球/3D 光滑渲染；全部敌方与 Boss 严格 **朝左（Facing LEFT）**、纯 `#FFFFFF` 出图走 `cutout_clean.swift` 精抠 + 双深灰板查白洞；星球球体纯 `#000000` 出图走 2.5px 内缩 + 4× 超采样圆抗锯齿 `512×512` RGBA PNG。

### 3.1 轨道一 `ch09-art`：CH09 K2-18b《深蓝》— **21 张**（含 8 张生化卡 + `kepler_186f.png`；`elem_biochemical.png` 已就绪免生成）

- **官方概念参考图**：`06-设定集/01-星球设定/world_09_k218b.jpg`、`06-设定集/03-章节照片/CH09/ch09_01.jpg` / `ch09_02.jpg` / `ch09_03.jpg` + `world_10_kepler186.jpg`。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/k218b_sea/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视全海洋漂浮前哨外环甲板：**绝对无陆地/岛屿！** 左铆接浮环 K-7 系泊坪、中锈蚀网格钢桥跨越涌浪深蓝海面与气象采样桅、右水密圆柱升降井闸口；无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/k218b_lab/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视水下耐压培养舱与主机室：左水密气闸廊、上中三座巨型发光青绿/品红玻璃培养槽与管阀、中深海耐压观景窗（窗外幽蓝海流无字）、右开阔铆接防滑甲板 D-1 交战坪；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_k218b_lab_2d.png` | `1672×941` RGB PNG | 下半 ~55% 湿润深钢耐压甲板与浅水沟槽供 6×3 网格贴地叠加；上方弧形潜艇式巨窗外是无尽深蓝海底微光与三座培养槽剪影；无陆地/无字/无卫星 |
| 4 | 左向精抠单位（机械） | `assets/art/units/k218b_diver.png` | `~850–1050px` RGBA PNG | **朝左**：深海潜航机——球形耐压观察罩、双侧螺旋推进器、高压水切臂与锈蚀黄蓝条纹（无字）的深海旧站潜航机兵；白底精抠 |
| 5 | 左向精抠单位（有机） | `assets/art/units/k218b_biomass.png` | `~850–1050px` RGBA PNG | **朝左**：深海有机物群——漂浮聚合的半透明深红品红 `#C05A8B` 与幽青菌丝囊泡群，裹挟残破金属管碎块，硬科幻微观生态质感（非卡通怪物）；白底精抠 |
| 6 | 左向精抠 Boss（有机混合） | `assets/art/units/boss_d1.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch09_03.jpg`，被深海生物菌毯与品红脉络寄生融生的巨型柱状深海主机 D-1，裂开的耐压钛壳内露出脉动发光培养核与触须状耐压缆线；无字 |
| 7 | 生化卡面 (1/8) | `assets/art/cards/bite.jpg` | `1152×864` RGB JPG (q=92) | 噬咬：低饱和暗品红 `#C05A8B` + 青荧光，高速扑咬而出的生物合金钳颚撕裂装甲并吸回发光生机丝缕，全出血无字 |
| 8 | 生化卡面 (2/8) | `assets/art/cards/corrode.jpg` | `1152×864` RGB JPG (q=92) | 腐蚀：暗紫红酸液孢雾泼洒在厚重铆接钢板上，金属瞬间起泡蚀穿冒出灰白酸烟，全出血无字 |
| 9 | 生化卡面 (3/8) | `assets/art/cards/spore_cloud.jpg` | `1152×864` RGB JPG (q=92) | 孢子云：深蓝水下钢廊中弥漫开大片微光品红与青绿浮游孢子云团，吞没远景机械剪影，全出血无字 |
| 10 | 生化卡面 (4/8) | `assets/art/cards/regrow.jpg` | `1152×864` RGB JPG (q=92) | 再生：破裂的耐压接口处沿金属缝隙重新编织出温润粉红与翠青荧光生物纤维膜修复裂痕，全出血无字 |
| 11 | 生化卡面 (5/8) | `assets/art/cards/parasite.jpg` | `1152×864` RGB JPG (q=92) | 寄生：细密荧光暗红菌丝穿透旧机甲缝隙缠绕核心，将淡金能量沿半透明丝线反抽回前景，全出血无字 |
| 12 | 生化卡面 (6/8) | `assets/art/cards/blight.jpg` | `1152×864` RGB JPG (q=92) | 菌毯：金属网格甲板上迅速蔓延出蜂窝状暗紫青荧光耐压菌毯，边缘泛起微弱防御光膜，全出血无字 |
| 13 | 生化卡面 (7/8) | `assets/art/cards/bio_armor.jpg` | `1152×864` RGB JPG (q=92) | 生物护甲：半透明几丁质-荧光菌膜层层包裹在 417 风格的破旧防化肩甲外形成韧性护盾壳，全出血无字 |
| 14 | 生化卡面 (8/8) | `assets/art/cards/spore_burst.jpg` | `1152×864` RGB JPG (q=92) | 爆裂孢子：高压充盈的巨型品红荧光孢囊在腐蚀雾中猛然炸裂，冲击波与孢丝四射席卷全场，全出血无字 |
| 15–20 | 6 格动态漫《深蓝裂隙》 | `assets/prologue/comic/k218b_split/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.3 6 格分镜（全海洋漂浮环→水下培养廊→旧队分裂对峙剪影→312 投影背影→海面孤灯与锈锚链→K-7 启程指向 Kepler-186f）；无陆地/无字/无卫星 |
| 21 | 下站星球真球体 | `assets/prologue/star/kepler_186f.png` | `512×512` RGBA PNG | **CH10 预告真球体**（参考 `world_10_kepler186.jpg`）：透明底圆形 HZ 外缘冷行星——深蓝冻结冰盖、漆黑冰间裂缝海、地热裂谷点点暗橙红微光与边缘低饱和猩红矮星反光，无卫星无环无字 |

### 3.2 轨道二 `ch10-art`：CH10 Kepler-186f《寒岸》— **16 张**（含 `kepler_442b.png`）

- **官方概念参考图**：`06-设定集/01-星球设定/world_10_kepler186.jpg`、`06-设定集/03-章节照片/CH10/ch10_01.jpg` / `ch10_02.jpg` / `ch10_03.jpg` + `world_11_kepler442.jpg`。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/k186_coast/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视寒岸冰原与黑海：左结霜玄武岩 K-7 停泊坪、中泛白地热喷汽裂隙与跨黑海钢栈桥、右橙色暖灯微亮的旧热力站保温巨闸；无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/k186_station/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视旧热力站回路室：左防寒双闸、上中四组巨型铸铁蒸汽阀门与橙红余烬地热主炉、中结霜冷备份铁柜（无字）、右开阔铆接锅炉坪供守炉者交战；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_k186_station_2d.png` | `1672×941` RGB PNG | 下半 ~55% 覆薄霜与热气格栅的旧锅炉钢甲板供 6×3 网格叠加；上方巨型橙红熔炉剪影、蒸汽管网、碎裂观测窗外冷蓝冰崖与地平线暗红 M1V 矮星；无卫星/无字 |
| 4 | 左向精抠单位 | `assets/art/units/k186_coast_guard.png` | `~850–1050px` RGBA PNG | **朝左**：寒岸守卫——厚重防冻保温装甲、覆冰肩盾、背负余热排汽管与冰锤臂的极寒巡防机兵；白底精抠 |
| 5 | 左向精抠单位 | `assets/art/units/k186_reclaimer.png` | `~850–1050px` RGBA PNG | **朝左**：冰原回收机——带雪地履带足、防冻液压切割钳与加热排气管（无编号字样）的夜城寒带回收机；白底精抠 |
| 6 | 左向精抠 Boss | `assets/art/units/boss_furnace.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch10_03.jpg`，厚重铸铁锅炉躯干的寒岸守炉者，胸口栅栏后跳动橙红熔火炉心，双肩喷吐炽白高压蒸汽，重钳护臂；无字 |
| 7 | 热能卡面 (1/3) | `assets/art/cards/warm_core.jpg` | `1152×864` RGB JPG (q=92) | 暖核：冷蓝暴雪冰霜中悬浮运转的便携橙红热核炉芯，散发柔和暖金热浪融化四周冰晶，全出血无字 |
| 8 | 热能卡面 (2/3) | `assets/art/cards/frostburn.jpg` | `1152×864` RGB JPG (q=92) | 霜燃：炽烈橙红烈焰与尖锐冰蓝色寒霜冲击波交错缠绕，将冰封装甲灼出白烟裂纹，全出血无字 |
| 9 | 热能卡面 (3/3) | `assets/art/cards/steam_burst.jpg` | `1152×864` RGB JPG (q=92) | 蒸汽爆：炽热火格遇冰水瞬间爆开冲天雪白高压蒸汽激波，掀飞铆接铁板与霜雾，全出血无字 |
| 10–15 | 6 格动态漫《寒岸孤火》 | `assets/prologue/comic/kepler186_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.4 6 格分镜（猩红矮星+黑海冰崖孤灯→K-7 降落喷汽栈桥→四阀与红热锅炉室→冷备份残缺星图与焊枪火焰图形→守炉者破汽苏醒→星图指向 Kepler-442b）；无字/无卫星 |
| 16 | 下站星球真球体 | `assets/prologue/star/kepler_442b.png` | `512×512` RGBA PNG | **CH11 预告真球体**（参考 `world_11_kepler442.jpg`）：透明底圆形高 ESI 岩石超级地球——暖琥珀与赭红岩石高原、深靛海湾、薄云带与年老 K1V 恒星柔和橙紫暮光边缘，无卫星无环无字 |

### 3.3 轨道三 `ch11-art`：CH11 Kepler-442b《长庚》— **16 张**（含 CH12 `kepler_452b.png` 真球体！）

- **官方概念参考图**：`06-设定集/01-星球设定/world_11_kepler442.jpg`、`06-设定集/03-章节照片/CH11/ch11_01.jpg` / `ch11_02.jpg` / `ch11_03.jpg` + `world_12_kepler452.jpg`。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/k442_plateau/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视长庚岩石高原：左巨石平台 K-7 着陆坪、中固体潮裂缝与拉锚钢缆栈道、右橙紫暮光笼罩的倾斜环形引力观测台巨门；无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/k442_observatory/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视环形引力观测台大厅：左石阶气闸、上中三座同心青铜-冷钢引力透镜调焦环、中全息投影石台（无字）、右开阔圆弧石砖钢坪供 K-11 交战；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_k442_observatory_2d.png` | `1672×941` RGB PNG | 下半 ~55% 刻有同心圆钢轨的观测台石钢甲板供 6×3 网格叠加；上方巨型残破环形透镜穹顶、橙紫暮光天际与低悬温暖 K1V 橙矮星；无卫星/无字 |
| 4 | 左向精抠单位 | `assets/art/units/k442_long_guard.png` | `~850–1050px` RGBA PNG | **朝左**：长庚守卫——覆铜锈与暗铁装甲的古老观测台重步机兵，肩扛环形引力配重轮、手持紫光重力压杵；白底精抠 |
| 5 | 左向精抠单位 | `assets/art/units/k442_reclaimer.png` | `~850–1050px` RGBA PNG | **朝左**：观测台回收机——早期初航年代风格厚重方肩警戒机，背负折镜能量背板与聚焦光束臂（无编号字）；白底精抠 |
| 6 | 左向精抠 Boss | `assets/art/units/boss_k11.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch11_03.jpg`，悬浮于双层同心引力透镜环中心的巨型观测台自律主构 K-11，冷钢-暗铜环翼间跃动靛紫 `#B072FF` 引力折光与橙金暮光残影；无字 |
| 7 | 重力卡面 (1/3) | `assets/art/cards/tidal_lash.jpg` | `1152×864` RGB JPG (q=92) | 潮汐索：重力靛紫 `#B072FF` 扭曲引力波纹化作鞭状牵引光带，将浮空碎岩与钢壳猛力拉扯撞击，全出血无字 |
| 8 | 重力卡面 (2/3) | `assets/art/cards/long_gate.jpg` | `1152×864` RGB JPG (q=92) | 长门：两座遥相呼应的同心紫光引力环在古老石钢甲板上展开空间折跃井口，光线与碎石被吸入扭曲，全出血无字 |
| 9 | 重力卡面 (3/3) | `assets/art/cards/gravity_crush.jpg` | `1152×864` RGB JPG (q=92) | 重力压榨：巨大紫黑引力透镜力场上下合拢，将一面裂开的厚重能量护盾与钢铁躯壳碾压成碎晶，全出血无字 |
| 10–15 | 6 格动态漫《长庚古台》 | `assets/prologue/comic/kepler442_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.5 6 格分镜（低悬 K1V 暮光与环形观测台→K-7 降落钢锚高原→三环引力透镜大厅→十二道初航队静默合影微粒剪影→K-11 展开双环苏醒→星图亮起古铜 Kepler-452b）；无字/无卫星 |
| 16 | **CH12 预告真球体** | **`assets/prologue/star/kepler_452b.png`** | **`512×512` RGBA PNG** | **CH12 Kepler-452b 必含真球体**（参考 `world_12_kepler452.jpg`）：透明底圆形类太阳古老超级地球——厚重暖金琥珀云层、苍老褐绿岩陆与深蓝海洋交错、古日金白边缘光，庄严沉厚，无卫星无环无字 |

> **Batch 3 美术资产总计**：`21 (ch09-art) + 16 (ch10-art) + 16 (ch11-art) = 53 张`全新 100% 真美术资产（零占位、零重叠；`elem_biochemical.png` 与 `k2_18b.png` 已就绪零复工）。

---

## 四、音频（无缝 BGM / SFX）与 BreezeBlue 配音方案

### 4.1 3 首无缝循环环境 BGM（44.1 kHz 立体声 OGG，`-18~-19 LUFS`，`loop=true`，seam delta `< 0.01`）

延续自研离线程序化合成管线（Python + `ffmpeg` `ebur128` 实测线性增益 + `libvorbis` q=5 + 4.0s 等功率环形交叉淡化，100% 原创自产无第三方采样），接入 `PrologueAudio.BGM_PATHS` 与区域路由（Boss 战、动态漫、星图保持 `main_bgm.ogg`），同步登记入 `03-SYSTEMS/MUSIC.md` §5：

| 目标文件（`01-Godot工程/assets/audio/bgm/`） | 路由区域 | 时长 / 目标响度 / Seam | 声学设计与情绪 |
|---|---|---|---|
| `k218b_ambient.ogg` | `k218b_sea`、`k218b_lab` | `28.0s` / `-18.5 LUFS` / `< 0.006` | 水下 48 Hz 心跳式低频潮汐 Drone + 耐压壳体深海低通水流 + 温润水下合成长音 + 极稀疏深渊鲸歌式滑音；无鼓、不压人声 |
| `kepler186_ambient.ogg` | `k186_coast`、`k186_station` | `26.0s` / `-18.5 LUFS` / `< 0.006` | 寒岸 55 Hz 冷风带通呼啸 + 稀疏黑海冰脊清脆微裂声 + 远处地热暖炉低频余温微颤与细腻噼啪；冷暖并存而不喧宾夺主 |
| `kepler442_ambient.ogg` | `k442_plateau`、`k442_observatory` | `28.0s` / `-18.5 LUFS` / `< 0.006` | 高原 46.2 Hz 古老沉稳长音 + 稀疏深沉铜钟般慢谐波泛音（模拟长庚暮光与古老 K1V 恒星）+ 极轻固体潮低频共鸣 |

- **新增程序化 SFX（`SfxSynth` & `PrologueAudio`，严禁重命名任何既有 SFX）**：
  - **CH09**：`shift_biochemical` / `hit_biochemical`（`SfxSynth` 3 take 池，湿润生物脉动+酸蚀声）、`bio_bubble`（培养槽气泡翻涌）、`vat_mix`（培养槽配比调档）、`ocean_surge`（浮台深海浪涌 / `blight_mat` 菌毯铺展）
  - **CH10**：`furnace_ignite`（热泉主炉复燃 / `warm_core` 激活）、`valve_turn`（四阀铸铁手轮转动）、`steam_hiss`（`steam_burst` 蒸汽爆 / 伪解超流喷汽）
  - **CH11**：`lens_ring_shift`（引力透镜三环青铜齿合转动）、`tidal_hum`（`long_dusk` 回合末潮汐牵引低鸣）、`gate_warp`（`long_gate` 空间折跃井开启）

### 4.2 BreezeBlue 配音预算与个人槽位守则（**0 新增个人槽位 · 维持 `12/20` · 0 API Key 入仓**）

- **个人音色槽位现状与锁定**：账号占用严格维持 **`12/20`**（8 个 Phase 0-B 肖像对齐重构配角 + 3 个原版主角/旁白 + 1 个账号既有历史槽位），**Batch 3 新增个人槽位数 = `0`**，保留全部 **`8` 个空位**给 CH12–CH14 的 `井主` / `守巢者`！
- **现役肖像对齐 ID 全表（严禁改号、严禁写任何 `brz_*` 密钥入仓）**：
  - **原版保留（3/4）**：`hero` (`417`)=`voc_548ttgz4v6pd`、`guide` (`418`)=`voc_rw3gy8k6ea72`、`narr` (`旁白/旧终端/站内主机 D-1/守炉者/K-11`)=`voc_dbcqe5r7ua5a`（+ 账号历史槽位 `voc_k79pk9pgb7z8` 零触碰）；
  - **Phase 0-B 肖像重构（8/8）**：`chen` (`老陈`)=`voc_mvhtw9vnmsz8`、`toma` (`托马`)=`voc_fknycf4tmgsc`、`ines` (`伊内斯`)=`voc_gfnujayzu94r`、`miao` (`苗岚`)=`voc_vbgpgayg9rmb`、`seven` (`7`)=`voc_dmygncacknrm`、`v312` (`312`)=`voc_37rfhedn863n`、`fann` (`凡恩`)=`voc_z62npu3sytxz`、`linyan` (`林砚/E-04`)=`voc_mbxnyzdjwqv9`；
  - **杂兵/回收机通讯（非独占公共预设，不占个人槽位）**：`recycler`=`voc_cc9mhfrqw4z2`（`speed=0.94, pitch=0.80`）。
- **逐章精炼配音条数预算（共 `130` 条，100% 原生 BreezeBlue，0 回退）**：

| 章节 | 关键对白 | 6 格动态漫语音 | Boss / 战斗语音 | 章节小计 | 覆盖重点 |
|---|---:|---:|---:|---:|---|
| **CH09 K2-18b《深蓝》** | 38 | 8 | 2 | **48** | 全海洋抵港、林砚 Hycean/DMS 测绘、三培养槽线索与苗岚生化解封、312 第 8 段 +《深蓝裂隙》旧队分裂与 418/417 对白、D-1 两阶段、S4 与 `bio_reactor` (EP 6→7) |
| **CH10 Kepler-186f《寒岸》** | 32 | 6 | 2 | **40** | 寒岸孤火抵港、林砚 `0.32 S⊕` 物理线索、热泉四阀、7 号第 13 颗哈希残迹、312 第 9 段、老陈炉前刻字、守炉者两阶段、S4 解锁 `kepler_442b` |
| **CH11 Kepler-442b《长庚》** | 34 | 6 | 2 | **42** | K1V 暮光高原、林砚固体潮测绘、引力透镜三环、苗岚初航队 12 人合影日志、312 第 10 段首次合法揭示「多了一口井」+ 418/417 追问、K-11 两阶段、S4 解锁 `kepler_452b` |
| **Batch 3 合计** | **104** | **20** | **6** | **130** | 统一登记 `data/prologue/voice_manifest.json`（前缀 `d_k9_` / `d_k10_` / `d_k11_`），通过 `tools/voice/generate_voice_breeze.py --workers 2` 经临时环境变量密钥生成 |

---

## 五、自动化门禁、21 个 QA 预设与 14 帧 `macmini` Metal GPU 实拍验收清单

### 5.1 全量自动化无头门禁（31 套 → **34 套**，0 失败 / 0 `SCRIPT ERROR`）

1. **既有回归测试同步**：
   - `test_data_loader.gd`（103 卡 / 22 天气 / 22 超频 / 12 地形 / 44 敌人 / 3 新遭遇池 + `regrow` `exhaust=true` 自动过检）；
   - `test_seven_elements_foundation.gd`（103 卡 / 22 天气 / 22 超频 + 验证生化 8 卡全功能、对机械 -25% 钩子、`bio_loop` 吸血叠加、`bio_reactor` EP 6→7）；
   - `test_prologue_data.gd`（29 区域 / 40 战斗 + 按章分级剧透校验：CH09/CH10 允许 `十三颗` 死锁 `井`，CH11 首次合法放行 `一口井` 且死锁全部 CH12/CH13 词）；
   - `test_ui_layout.gd`（103 卡 `CardView` 零截断溢出 + `4+3` 七元素全亮布局）；
   - `test_prologue_vfx_bgm_brand.gd`（登记 `k218b_ambient` / `kepler186_ambient` / `kepler442_ambient` 与新增 SFX）。
2. **永久本体论与品质门禁升级（`test_ontology_integrity.gd`）**：
   - `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`（合图收口后强制清空，0 占位别名）；
   - `test_07` 覆盖 CH00–CH11（12 章）全部真美术文件 + 全部 **13 颗**星图真球体 PNG + `.import` + `ResourceLoader.exists`（`earth` .. `kepler_452b`）+ `elem_biochemical.png` 校验；
   - `test_09` OTF `cmap` 零豆腐块扫描全库新增字符串 + CH09/CH10/CH11 长句与 13 星 `[M]` 星图右栏 CJK 避头尾零孤立标点校验；
   - `test_10` 全 **44** 敌人 `.ctex` + `unit_layout.json` 锚点 + 100% 多敌遭遇异列异行校验 + `BattleStage` 实机渲染 `d9_divers`/`d9_boss_d1`/`k10_coast_guards`/`k10_boss_furnace`/`k11_long_guards`/`k11_boss_k11`；
   - `test_11` 反平庸解谜门禁扩至 **12 道谜题**：新增禁用剧透字面串（`"A2/B1/C3"`, `"4-1-3"`, `"V1=4"`, `"3-1-2-0"`, `"3-1-4-2"`, `"H=3"`, `"3-2-1"`, `"3-1-4"`, `"R1=3"`）+ 实机实例化 `K218bBiovatPuzzleUI`、`K186ThermalPuzzleUI`、`K442LensPuzzleUI` 断言「立即确认失败 + 全 1 档失败 + 诱饵伪解失败 + Reset 有效 + 唯一真解成功」。
3. **新增 3 套章节专项无头测试**：
   - `01-Godot工程/tests/test_prologue_k218b.gd`（EP=6 入章、`no_ground` 浮台限制、生化 7 号槽解锁前后桥接、生化 8 卡 + `blight_mat` + `bio_loop`、三培养槽谜题、D-1 两阶段、312 第 8 段 +《深蓝裂隙》、`bio_reactor` 发放后跨存档 EP=7、零 CH11+ 剧透）；
   - `01-Godot工程/tests/test_prologue_kepler186.gd`（EP=7 继承、`cold_shore` 热能减半与 `warm_core` 抵消、`steam_burst`/`frostburn`、四阀谜题、守炉者两阶段、312 第 9 段、零 CH11+ 剧透、S4 解锁 `kepler_442b` 存档读写）；
   - `01-Godot工程/tests/test_prologue_kepler442.gd`（EP=7 继承、`long_dusk` 潮汐牵引、`tidal_lash`/`long_gate`/`gravity_crush`、三环引力透镜谜题、K-11 两阶段、312 第 10 段首次合法揭示「井」且零 CH12/CH13 泄密、S4 解锁 `kepler_452b` 存档读写）。
4. **编译、完整性与无头数值模拟（11 套件）**：
   - `godot --headless --path 01-Godot工程 --import`（0 errors, 0 warnings）；
   - `check_scripts_compile.gd`（0 broken）+ `check_godot_project.py`（0 errors, 0 warnings）；
   - `sim_runner.gd` 扩展至 **11 套件**（原有 8 套件 + **`--ch09`**, **`--ch10`**, **`--ch11`**）：验证基础 4 系卡组胜率 `≥ 55%`（无死锁）、本章主题协同卡组胜率 **`75%–90%`**、Boss 无一击秒杀。

### 5.2 完整 21 个 `CARD_ROGUE_PROLOGUE_STAGE` QA 预设清单（7 / 章）

> 全部预设自动预置前序章教学已读，3 个 S4 预设均落于结算台旁可行走甲板、调用 `camera.reset_smoothing()` 并立即弹出 S4 抉择对白；CH09 战斗预设自动注入 `ch9_biochemical_unlocked = true` + EP=6，CH10/CH11 战斗预设自动注入 `bio_reactor`（EP=7）与七元素全开。

| 章节 | 预设名（7 / 章） | 跳转目标与验收焦点 |
|---|---|---|
| **CH09**<br>K2-18b《深蓝》 | `k218b_comic` | 6 格动态漫 `k218b_split`《深蓝裂隙》（全海洋无陆地、旧队分裂、避头尾折行） |
| | `k218b_sea` | S1 漂浮前哨外甲板（浮环泊坪、钢桥、大气采样桅、水密闸口） |
| | `k218b_lab` | S2/S3 水下培养舱与主机室（三培养槽、深海耐压窗、D-1 交战坪） |
| | `k218b_puzzle` | 三培养槽 4 档耦合解谜 UI（唯一真解 `(4,1,3)` + 伪解 `(3,4,2)` + Reset） |
| | `k218b_battle_diver` | S1 强制战 `D9-01`（潜航机×2 异列异行、`no_ground`、`4+3` 七元素栏全亮含 `elem_biochemical.png`） |
| | `k218b_boss_d1` | Boss 战 `D9-BOSS`（有机混合主机 `boss_d1` 2-tile、`blight_mat` 菌毯、生化 8 卡与吸血/增殖） |
| | `k218b_s4` | S4 结算台旁 `(1335, 645)` 即时弹窗（12% 宜居度、`bio_reactor` EP 6→7、解锁 `kepler_186f`） |
| **CH10**<br>Kepler-186f《寒岸》 | `kepler186_comic` | 6 格动态漫 `kepler186_arrival`《寒岸孤火》（猩红低悬矮星、冰岸孤灯、避头尾折行） |
| | `kepler186_coast` | S1 寒岸冰原与黑海（冻岩停泊坪、喷汽裂隙、黑海栈桥、保温巨闸） |
| | `kepler186_station` | S2/S3 旧热力站回路室（四阀装置、红热主炉、冷备份柜、守炉者坪） |
| | `kepler186_puzzle` | 热泉四阀 4 档耦合解谜 UI（唯一真解 `(3,1,4,2)` + 三绿伪解 `(4,1,3,1)` + Reset） |
| | `kepler186_battle_guard` | S1 强制战 `K10-01`（寒岸守卫×2 异列异行、EP=7、`cold_shore` 与 `warm_core` 抵消） |
| | `kepler186_boss_furnace` | Boss 战 `K10-BOSS`（寒岸守炉者 `boss_furnace` 2-tile、火格/蒸汽爆联动、EP=7） |
| | `kepler186_s4` | S4 结算台旁 `(1335, 645)` 即时弹窗（22% 宜居度、312 第 9 段、解锁 `kepler_442b`） |
| **CH11**<br>Kepler-442b《长庚》 | `kepler442_comic` | 6 格动态漫 `kepler442_arrival`《长庚古台》（K1V 暮光、环形古台、12 人剪影、避头尾折行） |
| | `kepler442_plateau` | S1 长庚高原（巨石泊坪、固体潮钢锚裂隙、倾斜环形观测台外门） |
| | `kepler442_observatory` | S2/S3 环形引力观测台大厅（三环透镜、全息石台、K-11 交战坪） |
| | `kepler442_puzzle` | 引力透镜三环 4 档耦合解谜 UI（唯一真解 `(3,1,4)` + 双绿伪解 `(2,2,3)` + Reset） |
| | `kepler442_battle_guard` | S1 强制战 `K11-01`（长庚守卫×2 异列异行、`long_dusk` 潮汐牵引、EP=7） |
| | `kepler442_boss_k11` | Boss 战 `K11-BOSS`（长庚台 `boss_k11` 2-tile、`long_gate`/`gravity_crush`、EP=7） |
| | `kepler442_s4` | S4 结算台旁 `(1335, 645)` 即时弹窗（26% 宜居度、312 第 10 段首次合法「井」揭示、解锁 `kepler_452b`） |

### 5.3 `macmini` 真机 Metal GPU 14 帧精选实拍验收清单

> **硬件铁律**：绝不在主力 MacBook 弹窗启动 GUI Godot；全部实拍通过 SSH 在 `macmini` 以 `CARD_ROGUE_PROLOGUE_STAGE` 确定性直达执行并逐帧读图人工复核（核查 0 豆腐块、0 孤立行首标点、0 贴图白边/重影、0 敌方重叠、0 星图程序圆、0 HUD 遮挡、0 越界碰撞）。

| 序号 | 截图文件名 | QA 预设 | 核心验收点 |
|---:|---|---|---|
| 1 | `shot_b3_01_ch09_comic.jpg` | `k218b_comic` | CH09 6 格漫《深蓝裂隙》：全海洋无陆地、旧队分裂氛围、CJK 避头尾零孤立标点 |
| 2 | `shot_b3_02_ch09_sea.jpg` | `k218b_sea` | CH09 3/4 俯视漂浮前哨外甲板：无任何陆地、角色脚底落于浮环甲板、热点与 NPC 零遮挡 |
| 3 | `shot_b3_03_ch09_puzzle.jpg` | `k218b_puzzle` | CH09 三培养槽 4 档耦合 UI：三仪表清晰无裁切、Reset 可见、零字面剧透 |
| 4 | `shot_b3_04_ch09_bio_unlock_7bar.jpg` | `k218b_battle_diver` | **核心验收**：`d9_divers` 异列异行零重叠 + **`4+3` 七元素栏全亮（含 7 号键 `elem_biochemical.png` 清晰显示、无灰锁、无 HUD 遮挡）** |
| 5 | `shot_b3_05_ch09_boss_d1.jpg` | `k218b_boss_d1` | `boss_d1` 2-tile 有机混合主机左向精抠、`bg_k218b_lab_2d` 网格贴地对齐、`blight_mat` 菌毯与生化卡面无糊无截断 |
| 6 | `shot_b3_06_ch09_s4_starmap_k186.jpg` | `k218b_s4` → `[M]` 星图 | CH09 S4（12% / `bio_reactor` EP 6→7）+ 星图核验 **`kepler_186f.png` 512×512 透明真球体**与右栏零孤立标点 |
| 7 | `shot_b3_07_ch10_coast.jpg` | `kepler186_coast` | CH10 3/4 寒岸黑海与旧热力站橙灯：红矮星低悬、零卫星、可行走栈桥碰撞齐平 |
| 8 | `shot_b3_08_ch10_puzzle.jpg` | `kepler186_puzzle` | CH10 热泉四阀 4 档耦合 UI：4 组阀门与 4 仪表布局无重叠无裁切、零字面剧透 |
| 9 | `shot_b3_09_ch10_boss_furnace.jpg` | `kepler186_boss_furnace` | `boss_furnace` 2-tile 左向精抠 + **EP=7 稳定继承显示** + `cold_shore` 星象盘 + `warm_core`/`steam_burst`/`frostburn` 卡面 |
| 10 | `shot_b3_10_ch10_s4_starmap_k442.jpg` | `kepler186_s4` → `[M]` 星图 | CH10 S4（22% / 312 第 9 段）+ 星图核验 **`kepler_442b.png` 512×512 透明真球体**与右栏折行 |
| 11 | `shot_b3_11_ch11_plateau.jpg` | `kepler442_plateau` | CH11 3/4 长庚高原与环形观测台：K1V 橙紫暮光、零卫星、角色与热点零遮挡 |
| 12 | `shot_b3_12_ch11_puzzle.jpg` | `kepler442_puzzle` | CH11 引力透镜三环 4 档耦合 UI：同心光路 Canvas 清晰、3 表无裁切、零字面剧透 |
| 13 | `shot_b3_13_ch11_boss_k11.jpg` | `kepler442_boss_k11` | `boss_k11` 2-tile 环形透镜左向精抠 + `long_dusk` 潮汐牵引提示 + `tidal_lash`/`long_gate`/`gravity_crush` + EP=7 零 HUD 遮挡 |
| 14 | `shot_b3_14_ch11_well_starmap_k452.jpg` | `kepler442_s4` → `[M]` 星图 | **核心验收**：CH11 312 第 10 段首次合法揭示「多了一口井」（零 CH12/CH13 泄密）+ 星图全景确认 **全部 13 颗星球（含 `kepler_186f` / `kepler_442b` / `kepler_452b`）全为 512×512 透明真球体、球距无重叠、0 程序圆回退、0 遮挡** |
