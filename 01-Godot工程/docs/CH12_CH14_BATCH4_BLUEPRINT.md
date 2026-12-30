# 《逆熵：候鸟》Batch 4 Grand Finale（CH12–CH14 · `v1.0.0`）工程蓝图与硬科幻 / 剧透闸门 / 双终局 Boss / 多重结局深度审计报告

> **版本**：v1.0（`v1.0.0` 收官蓝图） · **日期**：2026-12-28 · **分支**：`Dm4ever1997/batch4-ch12-ch14`（切自 `Dm4ever1997/batch3-ch09-ch11` `8676f12`）
> **阶段范围**：**Stage 0 蓝图与审计（严禁改动任何 `.gd` / `.json` / 美术 / 音频 / 既有文档）**；覆盖 **CH12 Kepler-452b《古表》**、**CH13 地球《逆潮》（凡恩·王 & 天幕·牧者双终局 Boss）**、**CH14 终章 · 第 13 颗「归巢」《候鸟》**。
> **品质底线**：硬科幻与天体物理 100% 自洽（G2V 老年类太阳星湿温室云层与 1.88g 高重、寂光穹顶光学/电磁遮蔽与地表生态崩塌后仍须迁徙的闭环逻辑、逆熵静区物理定义）、**四级→五级分章剧透闸门精准翻转**（CH00–CH11 永久死锁 CH12+ 词；CH12 首次合法解封 `井主 / 永生换体 / 第13颗坐标 / 外方 / 牧者`；CH13 解封 `隐藏之王 / 凡恩永生 / 交易承认`；**`归巢` 与 `守巢者` 严格锁至 CH14 首次合法揭示**）、**EP 4→8（含 `entropy_expander` 最高 `9`）全系均衡**、双终局 Boss 零软锁机制（打断换体提供通用破盾兜底 + 牧者七系弱点轮换）、3 道数学穷举唯一解 4 档耦合推导解谜（立即确认/全 1 档/首选项必败 + 零字面剧透 + 高工艺诱饵伪解）、多敌 100% 异列异行、**48 张全新 0 重叠真美术资产**（含 `portraits/well_master.png`、`portraits/keeper.png` 与 `star/guichao.png` 512×512 真球体，零覆写已有 `earth.png`/`kepler_452b.png`/`fann.png`）、**3 首无缝环境/终章 BGM**、**170 条 BreezeBlue 真配音（为井主新开 1 枚独占槽位至 `13/20`，保留 7 空位，现有 12 槽位零触碰）**、37 套无头门禁 + 14 套件模拟 + 23 个 QA 预设 + 14 帧 `macmini` Metal GPU 终局实拍验收。

---

## 一、硬科幻、剧透闸门翻转、双终局 Boss 与多结局深度审计

> **总审计结论（PASS WITH 12 EXACT FIXES）**：对照 `01-MASTER-ARC.md`、`CH12/CH13/CH14` 官方细案、`ELEMENTS_AND_CARDS.md` 与现役代码库逐行核验，共精准定位 **12 处策划草稿矛盾 / 错字 / 物理缺口 / 引擎类型陷阱 / 软锁风险 / 剧透闸门越界隐患**，全部给出确定性工程修复方案，可直接交由 Stage 1A / 1B / 1C 与三路美术并行零冲突落地。

### 1.1 12 项关键审计发现与精确修复表

| # | 所属领域 | 实态问题 / 文档矛盾定位 | 严重度 | 精确工程修复方案 |
|---:|---|---|:-:|---|
| 1 | **永久禁词雷区** | `CH12-KEPLER-452B.md` §5 L65 写「本章首次出现『井主』『外方/外星文明』等词」，且 §0 L11 写「夜城先遣回收」——而 **`外星文明`、`外星人`、`圈养`、`先遣队`、`第一批`、`哈尔登`、`沃斯`、`名单受害者`** 属于 `crew_lore_graph.json` 与 `test_prologue_data.gd` 的**全作永久禁词（CH00–CH14 永不解锁）**！ | **P0** | CH12–CH14 全量文本**严禁出现** `外星人 / 外星文明 / 圈养 / 先遣队`；统一使用正史术语 **`井主 / 外方 / 牧者 / 跨星系网络存在 / 夜城深空回收队`**。 |
| 2 | **原稿笔误穿帮** | `CH12-KEPLER-452B.md` §5 L61 残存作者未删草稿错字：`317?（不，别人）最后一句：“第 13 颗不在名单里不是因为它不好；是因为井吃不到它。”` | **P0** | 永久清除不存在的编号 `317`，将该核心收束句正式归属 **`418`**（在读完井心账本后低声点破，呼应其解码导航员弧光）。 |
| 3 | **剧透闸门精细切分 (`归巢` & `守巢者` 锁至 CH14)** | 现役 `crew_lore_graph.json` 将 `守巢者` 错放进 `ch12` 闸门（CH12 根本未见守巢者！）、将 `归巢` 放进 `ch13` 闸门；而 `CH12` 细案严禁在 CH12 给出第 13 颗完整坐标与「归巢」之名，且 Batch 4 收官验收要求 **`归巢` 严格锁至 CH14 首次合法揭示**。 | **P0** | 在 `crew_lore_graph.json` 升级为 **五级分章闸门**（`ch08` / `ch11` / `ch12` / `ch13` / **`ch14`**）：<br>• `ch12`：解锁 `井主 / 永生换体 / 相位迁移 / 换体 / 第13颗坐标 / 第十三颗坐标` + 放行 `mainline_restricted_pre_ch12`（`牧者 / 外方 / 保留地`）；CH12 内仅合法提及「第 13 颗坐标被抹缺/不完整」，不泄露完整坐标；<br>• `ch13`：解锁 `隐藏之王 / 凡恩永生 / 每任王都是凡恩 / 凡恩与井主交易 / 凡恩亲口承认`；击败天幕·牧者后解锁星图第 14 节点，CH13 对白称其为 **`第 13 颗 · 逆熵静区完整坐标`**；<br>• **`ch14`（新增）**：解锁 **`归巢 / 守巢者`**，CH00–CH13 全部对白/漫画/线索 100% 严禁提前泄露！ |
| 4 | **`DataLoader` `heal` 强制消耗与 ×50 整数门禁** | `data_loader.gd` L328 强制：`ops` 含 `heal` 的卡牌 **必须 `exhaust: true`**，且 `heal.value` 必须是 **50 的倍数**。`ELEMENTS_AND_CARDS.md` 写 CH13 `sunrise` 回 20% HP（`6500×20%=1300`）、CH14 `homecoming` 回 15% HP（`6500×15%=975` **非 50 倍数！**）、`nest` 0 费回血，直接触发 `DataLoader` 校验失败！ | **P0** | ① `sunrise`：`heal: 1300` + **`exhaust: true`**；<br>② `homecoming`：`heal: 1000`（整 50，`~15.4%`）+ **`exhaust: true`**；<br>③ `nest`：0 费终章仪式牌，改为 `shield: 500` + `vent_overload: 2000` + `free_shift` + `draw: 1`（无 `heal` op，`exhaust: true` 防止 0 费抽牌无限循环）。 |
| 5 | **`quiet_star` 无限抽牌/EP 循环漏洞** | `ELEMENTS_AND_CARDS.md` 拟 `quiet_star` 为 `1 费，回 1 EP（每场限 2 次），抽 1`——`gain_ep` op 目前无每场次数上限，若不限次或无消耗会形成零费净赚无限过牌循环。 | **P0** | 规范为 **`cost: 1`, `exhaust: true`, `ops: [shield 500, gain_ep 2, vent_overload 1500, draw 1]`**（净 `+1 EP` + 防御 + 降温 + 过牌，单场限用 1 次，0 无限循环、0 新增无意义计数状态）。 |
| 6 | **Boss 1 `凡恩·王` 换体打断软锁风险** | `CH13-EARTH-FINAL.md` §3 要求「至少一次强制用 `inverse_entropy` 打断换体才能进 P2」——若玩家未将其编入卡组或当回合未抽到，将彻底软锁并违反 `IMPLEMENTATION_ROADMAP.md` §4「新手 4 系卡组必须可过」铁律！ | **P0** | 双轨零软锁设计：① 在进王座厅前的强制战 `E13-01` 必奖 `inverse_entropy`；② 凡恩 P2 进入「相位换体蓄力」（获得 `3000` 蓄力盾 + `channel_transfer` 状态）：打出 `inverse_entropy` 可**瞬间击碎蓄力并造成护盾 50% 真伤 + 眩晕 1 回合**（高光爽点）；**未摸到时，玩家用任意七系输出打破 3000 蓄力盾同样打断换体**！若未打破则凡恩仅自愈 `2500` HP + `1500` 盾（绝不回满 34,000 HP），彻底杜绝死局。 |
| 7 | **`homecoming` 天气 `phase_bonus_mult: 1.5` 类型截断** | `CH14-HOMECOMING.md` 写「相变红利 ×1.5」，但实测 `battle_engine.gd` L273 `var w_mult: int = int(roundf(float(weather.get("phase_bonus_mult", 1))))` 为**整数**（`1.5` 会被强转为 `2`），且 `01-MASTER-ARC.md` §5 亦定为「相变红利翻倍」。 | **P1** | `homecoming` 天气显式设为整数 **`phase_bonus_mult: 2`**（与 `aurora` 及 `01-MASTER-ARC` 对齐），超频 `hyper_homecoming` 设为 `phase_bonus_mult: 3`，零隐式四舍五入漂移。 |
| 8 | **日历年份与 `crew_lore_graph.json` 缺项矛盾** | `crew_lore_graph.json` 缺少 `ch12_kepler_452b` 与 `ch13_earth_final`，且误写 `ch14_homecoming: "新历 404 年春"`；而官方三章细案为 `CH12=403冬`、`CH13=404春`、`CH14=404夏`。 | **P1** | 同步补全 `calendar_baseline`：`ch12_kepler_452b: "新历 403 年冬"`、`ch13_earth_final: "新历 404 年春"`、`ch14_homecoming: "新历 404 年夏"`（全员年龄跨度 398 冬 → 404 夏，417/418 成长至 23 岁、7 为 25 岁、老陈 66 岁、林砚生理 32 岁）。 |
| 9 | **CH12 凡恩音色旧引用过时** | `CH12-KEPLER-452B.md` §7 L77 写「凡恩音色用 `fann`（Breeze 深思先生）」——旧预设 `voc_reys5un5t4ed` 已在 Phase 0-B 永久替换为肖像对齐定制音色 **`voc_z62npu3sytxz`（凡恩·隐藏之王）**！ | **P1** | 全程强制使用现役 **`voc_z62npu3sytxz`**，绝不回退旧预设。 |
| 10 | **动态漫格数与 Batch 1–3 工程管线对齐** | 策划旧稿写 CH12 12 格 / CH13 10 格 / CH14 8 格，与 Batch 1–3 已验证的高密度 **6 格 1920×1080 电影分镜管线**（如 CH03/CH09 由 8 格凝练为 6 格 × 多句配音）不一致。 | **P1** | 统一采用 **每章 6 格 1920×1080 精绘分镜**（`k452_truth` / `earth_tide` / `homecoming_migrant`），在关键高潮格承载 **2 句连贯配音字幕**（`PrologueComicPlayer` 原生支持单场景多 `lines`！），100% 完整保留全部 12/10/8 拍剧情节点且严守 `test_07` `>= 6 scenes` 门禁。 |
| 11 | **地球天幕破开后为何仍须迁徙（硬科幻闭环）** | 若 CH13 结尾太阳重返夜城，玩家可能追问「太阳回来了为什么不直接留在地球？」。 | **P1** | 在 CH13 S4 经苗岚与林砚点破硬科幻生态账：**404 年寂光穹顶彻底断绝了地表光合作用与耕作生态链，土壤、海洋表层与碳氧循环需要数个世纪才能恢复**；打破穹顶夺回的是尊严与自由（不再做井主的矿场），而让几十万夜城人今年冬天就能活下去并种出青菜的地方，是完整宜居的**第 13 颗逆熵静区**！ |
| 12 | **CH12/CH13/CH14 谜题防剧透与防重复** | 官方细案 CH12「七元素按解锁顺序」、CH13「三节点调成释放」、CH14「三符号」均未给出不可盲点的数学耦合方程，极易退化为平庸试错。 | **P1** | 全面升级为 **3 道数学穷举验证唯一解的 4 档耦合推导谜题**（CH12 256 态唯一解 `(2,4,1,3)`、CH13 64 态唯一解 `(2,3,4)`、CH14 64 态唯一解 `(4,3,1)`），全数与前 12 谜题答案零重复、立即确认与全 1 档必败、附高工艺 `N-1` 绿灯诱饵伪解，纳入 `test_11`。 |

---

### 1.2 CH12–CH14 硬科幻、天体物理与宜居度闭环审定

> 全程严守 `01-MASTER-ARC.md` 与 `crew_lore_graph.json` 永久铁律：**0 颗天然卫星**（严禁 `木卫二/土卫六/木卫一/土卫二/海卫一`），**0 旧稿禁词**（严禁 `先遣队/第一批/哈尔登/沃斯/名单受害者/外星人/外星文明/圈养`）。

| 章节 / 舞台 | 真实天体物理 / 硬科幻底座 | 环境与战斗规则闭环 | 叙事落点与「为什么不能停在这里」 |
|---|---|---|---|
| **CH12**<br>**Kepler-452b**<br>《古表》<br>（新历 403 年冬） | **G2V 老年类太阳恒星**（约 60 亿年，比太阳老 ~15 亿年，光度 `~1.2 L☉`；2015 发现口径 `~1,402 ly`，Gaia DR2/DR3 修正 `~1,800 ly`，游戏星图统一沿用 `约 1400 光年`）；半径 `1.63 R⊕`（处于 Fulton 半径谷上沿，质量未测；岩石模型 `~5 M⊕` → 表面重力 $g \approx 5 / 1.63^2 \approx \mathbf{1.88\,g}$）；周期 `384.8 d`；半长轴 `1.046 AU`；平衡温度 `~265 K`；接收 `~1.10 S⊕` | 老年 G2V 恒星 `1.10 S⊕` 稍高于地球辐照，驱动**厚重水汽云层与近失控湿温室边缘热压**，叠加 `~1.88 g` 高重岩石地壳；每 3 回合古日穿透云层引发全场高热辐射脉冲（`ancient_sun` 天气）。主元素为 **重力**，七元素全开 | **S4 = `33%`**（12 颗真实候选星最高分，但**严禁留下**）：① 1.88g 高重 + 趋近湿温室边缘的厚云只算勉强栖身；② **致命真相**——初航队 12 人正是在此接入相位井节点、凡恩献祭其余 11 人换取永生换体与外方技术！留下即走入井主的食盘（短结局卡「古表的梦」）。**唯一正途：回航地球，拆掉夜城头顶的接收层！** |
| **CH13**<br>**地球**<br>《逆潮》<br>（新历 404 年春） | **寂光穹顶（Silenced-Light Dome）**覆盖夜城与地球高层大气：太阳从未熄灭（CH00 线索 `C02/C04/C06/C07/C12` 终极回收），穹顶是以 12 枚外频中继节点维系的轨道光学-电磁遮蔽网，将人类在恐惧、配额与筛选下产生的逆熵波动上传至穹顶之上的**接收层（Receiver Layer）**并跨星系传回井主网络 | 下层回廊与王座厅受天幕压制（`receiver_veil` 天气每 2 回合吸取护盾/削减 1 EP）；解开三节点谜题与反击天幕·牧者时切换 **`solar_wind`（破幕日光）**，全系 ×125%、0 熵切态，真实太阳光撕破穹顶照进战场！**天幕·牧者严格设定为跨星系网络投影，非 1,400 光年外实体肉身瞬移** | 击败凡恩·王与天幕·牧者后，太阳 404 年来首次直射夜城，但**地表生态链与耕作层已被四百年黑夜彻底摧毁，重建生态需数百年**；此时从崩溃的接收层冷库中夺回被抹除的**第 13 颗完整坐标**，全城立即启程迁徙！ |
| **CH14**<br>**第 13 颗「归巢」**<br>《候鸟》<br>（新历 404 年夏） | **虚构第 13 颗行星**（不在真实星表）：处于天然**逆熵静区（Negentropy Quiet Zone）**——局部时空/相位背景噪声天然屏蔽井主网络的收割耦合，使其对井主完全「不可消化、不可接入」，因此被井主从人类原始星表中手工抹零。液态蓝海、富氧温和大气、白色耐辐射古树林、上一代候鸟文明留下的守巢者塔与相位迁徙门 | 奖励型高仪式感终章：`homecoming` 静区天气（七系全 ×125%、切态 0 熵、相变红利 `×2`）；0 杂兵战斗，仅 1 场非恶意试炼 Boss **`守巢者`**；用 312 逆熵核心 + 第 12 颗解析的相位锚定技术稳定迁徙门 12 小时，不是「30 个座位」，而是**带走夜城所有人** | **真结局「候鸟」**：全城穿门抵达，417 锚定门户最后一步跨入（**绝不杀死 417**），守巢者成为新园丁。主题句定格：**「候鸟不是找到了一块陆地。它们是学会了把整片天空带在身上。」** |

---

### 1.3 五级分章剧透闸门翻转矩阵（CH00–CH14 全闭环）

| 概念 / 词群 | Gate ID | CH00–CH07 | CH08–CH10 | CH11 | **CH12 (古表)** | **CH13 (地球)** | **CH14 (归巢)** |
|---|---|:-:|:-:|:-:|:-:|:-:|:-:|
| 被删第 13 颗 (`第十三颗/十三颗/第13颗`) | `ch08` | 死锁 | **合法** | 合法 | 合法 | 合法 | 合法 |
| 神秘概念「井」(`井/那口井`) | `ch11` | 死锁 | 死锁 | **合法** | 合法 | 合法 | 合法 |
| `井主 / 永生换体 / 相位迁移 / 换体 / 第13颗坐标 / 第十三颗坐标` | **`ch12`** | 死锁 | 死锁 | 死锁 | **首次合法解锁！** | 合法 | 合法 |
| `牧者 / 外方 / 保留地`（主线对白） | `mainline_pre_ch12` | 死锁 | 死锁 | 死锁 | **首次合法解锁！** | 合法 | 合法 |
| `隐藏之王 / 凡恩永生 / 每任王都是凡恩 / 凡恩与井主交易 / 凡恩亲口承认` | **`ch13`** | 死锁 | 死锁 | 死锁 | **死锁** | **首次合法解锁！** | 合法 |
| **`归巢 / 守巢者`** | **`ch14`（新增）** | 死锁 | 死锁 | 死锁 | **死锁** | **死锁** | **首次合法解锁！** |
| 8 个旧稿禁词 + 5 颗天然卫星 | **永久** | **死锁** | **死锁** | **死锁** | **死锁** | **死锁** | **死锁** |

> **关键测试门禁同步要求（Stage 1A/1B/1C 必做）**：
> 1. `crew_lore_graph.json`：将 `守巢者` 从 `ch12` 迁出、将 `归巢` 从 `ch13` 迁出，新建 **`ch14` 闸门**（`unlock_chapter: 14`, `forbidden_before_terms: ["归巢", "守巢者"]`）；
> 2. `test_ontology_integrity.gd`：`_chapter_num_for_dialogue_id` 追加 `d_k12_` → `12`、`d_e13_` → `13`、`d_h14_` → `14`；`comic_map` 追加 `k452_truth: 12`, `earth_tide: 13`, `homecoming_migrant: 14`；新增正负向闸门翻转断言（验证 CH00–CH11 仍死锁 CH12 词、CH12 放行 `井主/永生换体/第13颗坐标` 但仍死锁 `隐藏之王/归巢/守巢者`、CH13 放行 `隐藏之王/凡恩永生` 但仍死锁 `归巢/守巢者`、CH14 首次合法放行 `归巢/守巢者`、全 15 章永久死锁 8 旧稿禁词 + 5 天然卫星！）；
> 3. `test_prologue_data.gd`：按 `d_k12_` / `d_e13_` / `d_h14_` 精确扩展分章剧透边界，禁止粗暴放宽 CH00–CH11 的既有锁。
> 4. **星图防剧透同步**：在 `star_worlds.json` 中第 14 节点 `id` 为 `"guichao"`，其在 **CH13 通关解锁、尚未进入 CH14 前**，`prologue_star_map.gd` 侧栏显示名称为 **`"第 13 颗 · 静区坐标"`**（零泄露 `归巢` 二字！），进入 CH14 激活 `ch14_guichao_named` 旗标后星图自动切换为正式名 **`"归巢"`**！

---

### 1.4 7 元素协同与最终 EP 上限（`4 → 8`，含 `entropy_expander` 最高 `9`）数值平衡审计

| 阶段 | 永久 EP 模块累计 | 默认 EP 上限 | 携带 `entropy_expander` 上限 | 战斗 HUD / 平衡核验 |
|---|---|---:|---:|---|
| 序章 – CH03 | 无 | `4` | `5` | 基线（已验证） |
| CH04 – CH06 | `+ phase_battery` (CH03) | `5` | `6` | 已验证 |
| CH07 – CH09 | `+ resonance_capacitor` (CH06) | `6` | `7` | 已验证 |
| CH10 – CH12 | `+ bio_reactor` (CH09) | `7` | `8` | CH12 `boss_p12` 按 `EP=7` 配平（HP `31000` / 盾 `4000`） |
| **CH13 – CH14** | **`+ phase_sink` (CH12 S4)** | **`8`** | **`9`** | `EpReactorWidget` 显示 `"8/8"` 或 `"9/9"`（22pt 居中于 96×96 表盘，3 字符零溢出）；`BattleEngine.sum_module_ep_max_bonus()` 自动累加 5 枚模块（`4 + 4 = 8`，`+ entropy_expander = 9`），**零硬编码上限截断**！ |

- **七元素终局协同闭环验证**：
  - **CH12（重力主场 + 七系全开）**：`ancient_sun` 强化重力/热能 ×150%；`phase_anchor` 提供 2 回合防推拉免疫（直接复用引擎已有 `anchor_self` 状态）抵御 P-12 井口拉拽；`quiet_star` 提供单场稳态与 EP 爆发；`phase_anchor_kit`（CH12 可选战奖励，**`modules.json` 与 `battle_engine.gd` L3348 已内置！**）为 CH13 双终局 Boss 削减首次 AOE 伤害 20%。
  - **CH13（双终局七系大考）**：
    - `boss_fann`（凡恩·王，**无固定抗性**，弱 `electromagnetic` 兼全七系可破）：P1 王座权柄封锁单元素 + 削 EP，鼓励多元素轮切；P2 换体蓄力由 `inverse_entropy` 破盾瞬断或七系集火破 3000 盾稳过；
    - `boss_shepherd`（天幕·牧者，**非机械投影 + 每 2 回合轮换七系弱点**，顺序确定性循环：`kinetic → thermal → gravity → electromagnetic → pressure → radiation → biochemical`）：命中当前弱点元素触发 ×150% 并使当回合牧者吸取效果减半！配合 `solar_wind` 0 费切态，让玩家七系齐发打满全作最高潮爽感！
  - **CH14（逆熵静区奖励大考）**：`homecoming` 天气全系 ×125% + 0 费切态 + 相变红利 ×2；`boss_keeper` 无抗性、轮换观测七系，`all_hands` / `homecoming` / `nest` 三张收束牌带来高仪式感、零卡关的终局体验。

---

### 1.5 多重结局、抉择延续与 8 人船员完整尾声设计（含林砚 / E-04！）

> **总则**：绝不做「只带 30 人走」的坏结局，绝不杀死 417，不洗白也不鞭尸凡恩。全作形成「**1 条不可锁死的短留守分歧（CH12） + 2 条凡恩命运延续分支（CH13→CH14） + 1 条全城迁徙真结局《候鸟》（含完整 8 人船员尾声与 100% 名字簿彩蛋）**」的立体多结局结构！

| 抉择节点 | 旗标 / 选项 | 延续影响与视觉/文本呈现 |
|---|---|---|
| **CH12 S4 留守分歧** | `stay`（短结局卡「古表的梦」） / `leave`（正史：回航地球） | 选「留下」弹出短结局面板：看似 33% 最像地球的古表平原在三个月内被相位井无声抽干，K-7 的灯光熄灭在空椅之间；点击「回到决定」无损返回 S4 选择回航地球。 |
| **CH13 S4 凡恩命运抉择** | `ch13_fann_fate = "witness_sun"`（留他活着看太阳）<br>vs<br>`ch13_fann_fate = "let_fall"`（让他留在旧王座下） | **跨章写入存档，直接改变 CH14 终章尾声与门边镜头！**<br>• `witness_sun`：失去换体系统的老人凡恩被带出王座厅，在四百年后第一次抬头看见真正的太阳；CH14 尾声中，他远远站在迁徙门外侧看着人群穿过，一言不发。<br>• `let_fall`：凡恩随崩裂的旧王座和四百年躯壳一起倒下；CH14 尾声中，迁徙门边的纪念石旁留着一把空椅子和一件旧深灰大衣。 |
| **CH14 S2 守巢者试炼抉择** | 伪选项（`仅带 K-7 船员` / `按名单筛选`）vs 真选项（**`带所有人走——把门打开`**） | 选伪选项时守巢者拒绝开门（「上一代也是按名单挑的。门不会为名单打开。」）并允许重新作答；选真选项即终止试炼，守巢者化作新园丁开启迁徙巨门！ |
| **CH14 真结局「候鸟」与完整档案变体** | `ending_migrant = true` + 可选全收集判定 `all_names_complete`（集齐序章 12 线索 + 全程可选战/档案） | 播放 6 格终章动态漫《候鸟归巢》→ 展开 **`GrandFinaleOverlay`（终局真结局与 8 人船员尾声/致谢界面）**；若达成 `all_names_complete`，在 418《名字簿》页脚亮起金字尾声「**没有一个编号被留在黑暗里**」；提供 `[重温 8 人尾声]` / `[巡览全 14 星图]` / `[返回标题 / 二周目]`。 |

#### 完整 8 人船员尾声卡规划（`GrandFinaleOverlay` 逐卡展示 + 8 条专属 BreezeBlue 尾声收官语音！）

| # | 船员（新历 404 年夏） | 尾声弧光收束（与全作伏笔 100% 闭环） | 尾声代表台词（拟定方向） |
|---:|---|---|---|
| 1 | **417（`{hero}` / 江渡，23 岁）** | 以右臂逆熵核心稳住迁徙门 12 小时，直到最后一名夜城居民踏过门槛才收回手掌、回头望一眼太阳后跨入归巢（**活着迟到一步，绝不牺牲**）。 | 「门撑住了。爸爸，我把他们全带来了。」 |
| 2 | **418（`{guide}` / 苏未晞，23 岁）** | 站在迁徙门旁把《名字簿》从第一页念到最后一页，第一个念出 **「顾长明」**；把本子最后一页留给所有将在新天空下出生的孩子。 | 「顾长明、老陈的女儿、还有没来得及领号的人——名字都带过来了。」 |
| 3 | **老陈（陈守义，66 岁）** | 用第三车间防松焊亲手焊牢归巢第一座净水塔与海岸码头，终于把十年前那张没送出去的女儿名字牌挂在了有风和阳光的廊柱上。 | 「这回不用再拿废铁凑合了。三道并排，最后一道往回勾，能用一百年。」 |
| 4 | **托马（41 岁）** | 卸下旧治安队配枪与臂章，在白树林外缘替大家搭起第一排木屋梁架——不再替别人守锁，只替所有人留门。 | 「以后这儿不需要封锁线了。谁想推门出去看海，就尽管推。」 |
| 5 | **伊内斯（56 岁）** | 在归巢海岸的真正黑土里埋下从 K-7 带了一路的青菜种子，架起一口真正烧着柴火与海风的热汤大锅——全作 12 颗星的宜居底线终于兑现！ | 「泥是温的，水是甜的，葱芽冒头了——这回，总算能开饭了。」 |
| 6 | **苗岚（46 岁）** | 合上记满 417 核心读数的厚病历本，在归巢建起第一座不再做排异筛选、只给人治病的阳光诊所；确认 417 义体在逆熵静区彻底归于平稳。 | 「排异曲线归零了。从今天起，你不用再当谁的载体，只要当个普通人。」 |
| 7 | **7（25 岁）** | 把装满历代探索队与被划掉编号的记忆卡接入守巢者塔公共碑林，把所有曾被抹零的名字刻在阳光照得到的石面上——同时彻底选定「7」为自己的真名。 | 「这回谁也删不掉了。叫我 7 就行，这是我自己挑的名字。」 |
| 8 | **林砚（E-04，生理 32 岁）** | 从比邻星 b 地下 18 米冰冷低温棺走出、陪 K-7 走完 10 颗星的地质勘测员，在归巢白色森林边缘插下全作最后一把无辐射警报的测绘标尺，写下人类第一份真正的《归巢地质志》。 | 「大气氧氮比合格，辐射本底接近地球海平面，宜居度——这一次，是百分之百。」 |

---

## 二、Stage 1A (CH12) / Stage 1B (CH13) / Stage 1C (CH14) 精确工程增量规格

### 2.1 全系统数据规模增量总表（严格 ×100 整数、50 的倍数）

| 维度 | Batch 3 终态（CH11） | Batch 4 增量（CH12 + CH13 + CH14） | **`v1.0.0` 终态** | 需同步更新的既有测试与加载器 |
|---|---:|---|---:|---|
| 元素 `elements.json` | 7（全解封） | 0 新增（七元素终局完全体） | **7** | 不变 |
| 卡牌 `cards.json` | 103 | +3 重力（CH12）+2 终局通用（CH13）+3 归巢通用（CH14）= **+8 张** | **111** | `test_data_loader.gd`、`test_seven_elements_foundation.gd`、`test_ui_layout.gd` |
| 基础天气 / 超频 `weathers.json` | 22 / 22 | +1（CH12 `ancient_sun`）+2（CH13 `receiver_veil` / `solar_wind`）+1（CH14 `homecoming`）及 4 超频 | **26 / 26** | `test_data_loader.gd`、`test_seven_elements_foundation.gd` |
| 地形格 / 障碍 `tiles.json` | 12 / 2 | 0 新增（完整复用 `gravity_well` / `emp_field` / `fire` / `blight_mat`） | **12 / 2** | 不变 |
| 模块 `modules.json` | 25 | **0 新增**（`phase_sink` EP+1 与 `phase_anchor_kit` 首次 AOE −20% **均已预埋并实装于 `battle_engine.gd`！**） | **25** | 不变 |
| 敌人 `enemies.json` | 44 | +3（CH12 全机械）+4（CH13：2 机械 + **2 非机械 `boss_fann`/`boss_shepherd`**）+1（CH14 机械 `boss_keeper`）= **+8** | **52** | `test_data_loader.gd`、`test_ontology_integrity.gd` |
| 遭遇 `encounters.json` | 10 标准 + 36 章节 | 新增 `kepler452_encounters`(3)、`earth_final_encounters`(4)、`homecoming_encounters`(1) = **+8** | **10 标准 + 44 章节** | `game_data.gd` & `data_loader.gd` 注册 3 新池 |
| 探索区域 `areas.json` | 29 | +2（CH12）+3（CH13 终局三区）+2（CH14）= **+7** | **36** | `test_prologue_data.gd` |
| 剧情战斗 `battles.json` | 40 | +3（CH12）+4（CH13：1 守卫 + 1 可选 + **2 终局 Boss**）+1（CH14 试炼 Boss）= **+8** | **48** | `test_prologue_data.gd` |
| 星图 `star_worlds.json` | 13（至 `kepler_452b`） | 激活 `kepler_452b` 落点、补充 `earth` 回航路由逻辑、追加第 14 节点 **`guichao`（归巢，512×512 真球体）** | **14 节点** | `test_ontology_integrity.gd`、`test_prologue_worldmap_and_portals.gd`、`prologue_star_map.gd` |
| 章节模板 `chapter_templates.json` | 12（CH00–CH11） | 追加 `ch12`、`ch13`、`ch14` | **15 章节** | `test_ontology_integrity.gd` (`test_07`) |
| EP 上限进度 | 7（CH09 `bio_reactor`） | **CH12 S4 发放 `phase_sink`（EP 7 → 8；含 `entropy_expander` 为 9）**；CH13/CH14 继承 `EP = 8` | **8（最高 9）** | `test_prologue_kepler452/earth_final/homecoming.gd` |
| 战斗标签词表 `combat_synergy_tags.json` | 43 | +1 敌方特性标签 `weak_rotate`（七系弱点轮换） | **44** | `test_ontology_integrity.gd` (`test_05`) |

#### 核心战斗引擎低侵入微扩（`src/core/battle_engine.gd` & `data_loader.gd`，零破坏 CH00–CH11）

1. **`ancient_sun` 周期古日灼烧（CH12）**：
   - 天气字段 `periodic_hazard_period: 3`、`periodic_hazard_dmg: 300`（超频 `hyper_ancient_sun`：`period: 2, dmg: 400`）：每第 `N` 回合末对全场单位（含玩家与敌人）施加无视护盾的古日高热脉冲（同时触发 `thermal_shield_vent` 等已有减伤钩子）。
2. **`receiver_veil` 天幕汲取（CH13）**：
   - 天气字段 `receiver_drain_period: 2`、`receiver_drain_shield_pct: 25`、`receiver_drain_ep: 1`：每第 2 回合末吸取玩家 25% 当前护盾并施加下回合 `pending_ep_drain += 1`；当战局携带 `battle_opts.receiver_disabled = true`（玩家已解开三节点谜题）时自动抑制汲取！
3. **`boss_fann` 换体蓄力与零软锁打断（CH13 Boss 1）**：
   - Boss 动作新增字段 `channel_transfer_shield: 3000`、`channel_transfer_heal: 2500`：凡恩 P2 蓄力回合给自己套 `3000` 护盾并挂 `channel_transfer` 状态（1 回合）；
   - **打断途径 A（最佳爽点）**：玩家打出 `inverse_entropy`（新 op 字段 `interrupt_channel: true` + `bonus_target_shield_pct: 50`：消耗 40% 过载，对目标造成等同其当前护盾 `50%` 的无视盾穿甲伤，直接清除 `channel_transfer` 并对 Boss 施加 `stun` 1 回合！）；
   - **打断途径 B（通用零软锁）**：在蓄力回合结束前用任意七系攻击将凡恩护盾归零，同样立即清除 `channel_transfer` 并触发打断视觉反馈！
   - 若回合末 `channel_transfer` 仍存续，凡恩完成一次换体续命（自愈 `2500` HP + 叠 `1500` 盾，绝不回满血，不死循环）。
4. **`boss_shepherd` 七系弱点轮换（CH13 Boss 2）**：
   - 敌人定义新增字段 `weak_rotate_period: 2`、`weak_rotate_order: ["kinetic","thermal","gravity","electromagnetic","pressure","radiation","biochemical"]`：每 2 回合按确定性顺序切下一弱点并推送视觉事件 `{ "type": "weak_rotate", "element": next_elem }`（UI 顶部单位信息条实时显示当前弱点徽章！）；
   - 当回合内玩家用当前弱点元素命中 `boss_shepherd` 时，本回合末牧者护盾吸取 / EP 削减自动削半（鼓励玩家切态破招）。
5. **新卡牌 op 微扩（注册入 `cards.json` `official_ops` 与 `data_loader.gd`）**：
   - `cleanse_player`：清除玩家身上负面状态（`burn` / `pollution` / `weaken` / `vulnerable`），供 `sunrise` 使用；
   - `inverse_entropy` 复用已有 `vent_overload`（mode=`pct`, value=`40`）+ `damage`（新增 `bonus_target_shield_pct: 50`, `ignore_shield: true`, `interrupt_channel: true`）；
   - `phase_anchor` 复用已有 `apply_status`（`status: "anchor_self", turns: 2`）+ `shield: 800`——**引擎 `anchor_self` 状态早已就绪，零新代码！**

---

### 2.2 全 3 章多敌错列站位表（100% 异列 AND 异行，零重叠）

> 6×3 网格坐标 `tile = row * 6 + col`（`col ∈ [0..5]`, `row ∈ [0..2]`），玩家固定起始 `tile = 7 (col 1, row 1)`。

| 遭遇 ID | 章节 | 档位 | 敌方单位配置与坐标 | `is_mechanical` | `col` 集合 | `row` 集合 | 错列验收 |
|---|---|---|---|:-:|---|---|---|
| `k12_guards` | CH12 | normal（强制） | `k452_guard` @ `tile 4 (c4,r0)` + `k452_guard` @ `tile 15 (c3,r2)` | `true` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `k12_reclaimer` | CH12 | elite（可选） | `k452_reclaimer` @ `tile 10 (c4,r1)` | `true` | `{4}` | `{1}` | PASS（单敌） |
| `k12_boss_p12` | CH12 | boss（强制） | `boss_p12`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `true` | `{4..5}` | `{1}` | PASS（2-tile Boss） |
| `e13_guards` | CH13 | normal（强制） | `earth_guard` @ `tile 4 (c4,r0)` + `earth_guard` @ `tile 15 (c3,r2)` | `true` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `e13_reclaimer` | CH13 | elite（可选） | `earth_reclaimer` @ `tile 10 (c4,r1)` | `true` | `{4}` | `{1}` | PASS（单敌） |
| `e13_boss_fann` | CH13 | boss（强制 1） | `boss_fann`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | **`false`（人类载体）** | `{4..5}` | `{1}` | PASS（2-tile Boss 1） |
| `e13_boss_shepherd` | CH13 | boss（强制 2） | `boss_shepherd`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | **`false`（井主投影）** | `{4..5}` | `{1}` | PASS（2-tile Boss 2） |
| `h14_boss_keeper` | CH14 | boss（试炼） | `boss_keeper`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `true` | `{4..5}` | `{1}` | PASS（2-tile 试炼） |

---

### 2.3 Stage 1A：第十二章 · Kepler-452b《古表》（新历 403 年冬）

- **星图解锁与 EP**：由 `ch11_kepler442_complete` 解锁 `kepler_452b`（真球体 `kepler_452b.png` 已就绪，补齐 `landing_sites: [k452_plain, k452_well]`）；入章 **EP = 7**；可选战 `K12-O1` 奖励已有模块 **`phase_anchor_kit`（相位锚套件，首次 AOE 伤 −20%）**；S4 回航发放永久模块 **`phase_sink`（相位沉井，EP 7 → 8！）**。
- **探索区（2 个，复用 `PrologueAreaBase` helper）**：
  1. `k452_plain`（古表平原 · 初航营地，8 个热点）：K-7 着陆坪、十二把围成一圈的空铁椅（418「这里看起来最好，好得不像真的」）、初航队旧登陆舱与磨损合照、林砚 `1.88g` 古日湿温室测绘桩（给出井口四通道谐波物理约束）、老陈与托马核验初航队残余装备、强制战 `K12-01` 初航守卫×2（奖励 `quiet_star`）、可选战 `K12-O1` 深空回收机（奖励 `phase_anchor_kit`）、通往相位井外沿的古道石闸。
  2. `k452_well`（相位井外环 · 初航之锚，8 个热点）：主谜题 **相位井四通道谐波解析台**（解开后井心原始档案解封，触发 **6 格高密度真相动态漫《古表真相》**，全作首次合法揭示 **井主 / 初航十一人献祭 / 凡恩永生换体 / 相位迁移 / 第 13 颗被抹除的残缺坐标**！）、**312 第 11 段录音终端（`d_k12_312_seg11`）**、7 号与苗岚交叉核对四百年换体账本、强制 Boss `K12-BOSS` 初航之锚 P-12（奖励 `phase_anchor` + `ancient_sun`）、S4 抉择台（`s4_spawn = (1335, 645)`，宜居度 **33%**，留下=短结局卡「古表的梦」 / 启程=**回航地球解锁 CH13 `ch12_kepler452_complete` 并发放 `phase_sink` EP 7→8**）。
- **数学唯一解谜题：相位井四通道谐波解析（`k452_phase_well` · `src/prologue/ui/k452_well_puzzle_ui.gd`）**：
  - **机制**：4 组耦合相位调谐通道（`A` 引力锚 / `B` 热寂滤波 / `C` 磁相位 / `D` 生化基线）各 **4 档（`1–4`）**，共 `256` 态；实时绘制倒扣日晷井口相位环与 4 项线性耦合仪表：
    - 井口相位和 `M1 = A + B + D`（目标 `= 9`）
    - 七系谱线差 `M2 = B - C + D`（目标 `= 6`）
    - 相位锚定矩 `M3 = 2*A + C + D`（目标 `= 8`）
    - 逆熵残差校验 `M4 = 4 + A + B - 2*C - D`（目标 `= 5`）
  - **初始态**：`(A=4, B=1, C=4, D=1)`（立即确认失败；全 1 档 `(1,1,1,1)` 失败；Reset 恢复初始态）。
  - **数学穷举唯一真解**：**`(A=2, B=4, C=1, D=3)`** → `M1=9, M2=6, M3=8, M4=5`。
  - **三绿诱饵伪解**：**`(1, 4, 2, 4)`** 使 `M1=9, M2=6, M3=8` 三项亮绿，唯 `M4=1≠5` 触发井口逆熵反冲警报，提示「磁相位与生化基线偏高拉垮逆熵残差，须压低 C 至 1 档并回调 D、拉升引力锚 A」，零字面剧透。
- **重力 3 张新卡（严格 ×100 / 50 倍数）**：

| id | 名称 | 费 | 类型 | 目标 | 消耗 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|:-:|---|---|---|
| `quiet_star` | 静星 | 1 | defense | 无 | **是** | 护盾 `500`；回复 `2` EP（净 `+1 EP`）；清除 `15%` 过载；抽 `1` 张 | `["gravity", "shield", "ep_economy", "overload_vent", "draw"]` | `K12-01` 奖励 |
| `phase_anchor` | 相位锚 | 2 | defense | 无 | 否 | 护盾 `800`；施加 `anchor_self` `2` 回合（免疫所有推拉/潮汐位移） | `["gravity", "shield", "sustain"]` | `K12-BOSS` 奖励 (1/2) |
| `ancient_sun` | 古日 | 3 | attack | 全体 | 否 | 全体重力伤害 `750`；目标处于重力井内额外 `+300` 伤；自身过载 `+1000` | `["gravity", "aoe", "tile_gravity", "overload_build"]` | `K12-BOSS` 奖励 (2/2) |

- **天气池（`kepler452_pool` / `kepler452_boss_pool`）**：
  - `ancient_sun`（新·古日：重力 ×150%、热能 ×150%、每 `3` 回合末全场古日灼烧 `300` 无视盾；超频 `hyper_ancient_sun`：重力 ×250%、热能 ×200%、每 `2` 回合末全场灼烧 `400` 且重力井压伤 `+250`）
  - 复用 `high_gravity`、`aurora`、`calm`；`kepler452_boss_pool` 为 `ancient_sun: 6, high_gravity: 4, aurora: 2`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `k452_guard`（初航守卫，normal）：HP `3900` / 盾 `1200` / 弱 `gravity`（`weak_extra: ["electromagnetic"]`）/ 抗 `thermal`；重盾推进 + 相位脉冲。
  - `k452_reclaimer`（深空回收机，elite）：HP `4500` / 盾 `1400` / 弱 `radiation` / 抗 `thermal`；高频抽盾 + 激光束。
  - `boss_p12`（初航之锚 P-12，boss，`size_tiles: 2`）：HP `31000` / 盾 `4000` / 弱 `gravity`（`weak_extra: ["radiation"]`）/ 抗 `thermal`；`tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "overload_pressure", "disruptor"]`。
    - **P1「初航锚定」**：自挂 `anchored` + 叠盾 `1500` + 重力井锁格 + 单体压击（`1550`）；
    - **P2（HP ≤ 50%）「井口潮涌」**：解除锚定，改为吸取玩家 40% 护盾（上限 `1500`）+ 强行拉拽玩家 + 全场井啸 AOE（`1900`）+ 灌注 `+1000` 过载；玩家以 `phase_anchor` 防拉 + `phase_anchor_kit` 减伤 + 重力/辐射穿盾收官！
- **312 第 11 段原话（`d_k12_312_seg11`）**：
  > 「我偷到的不是技术，是账本。每一页都是他们换命的名字。我把账本分成两半，一半给我儿子，一半留给后来的人。别替我报仇。先活着，然后把门打开。」
- **6 格高密度真相动态漫《古表真相》（`data/prologue/comics/k452_truth.json`，S2 触发，12 条配音完整承载 12 拍核心真相！）**：
  1. 初航十二人抵达厚云金日的古表平原，围坐十二把铁椅，远方倒扣巨型日晷般的相位井缓缓张开（2 句）；
  2. 井心几何星瞳亮起——井主回应凡恩的独自谈判，展现永生换体与穹顶技术的交易价码（2 句）；
  3. 其余十一人步入冷白井光中消散，凡恩独自背对井口回头，苍白光线切过他的侧脸（2 句）；
  4. 地球上空合拢漆黑的寂光穹顶，夜城霓虹亮起，凡恩加冕为王、新历元年开启（2 句）；
  5. 四百年轮回：病榻上的老王在冷光下完成相位迁移换入新躯，一页页探索队与迁徙名单化作送往井口的货款（2 句）；
  6. 画面回到空荡的十二把铁椅与井口，417 与 418 并肩而立，417 右臂琥珀核心灼亮；418 低声点破「第 13 颗不在名单里不是因为它不好；是因为井吃不到它」（2 句；**零 `归巢`/`守巢者`/`隐藏之王` 泄露**）。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`kepler452_comic`、`kepler452_plain`、`kepler452_well`、`kepler452_puzzle`、`kepler452_battle_guard`、`kepler452_boss_p12`、`kepler452_s4`。

---

### 2.4 Stage 1B：第十三章 · 地球《逆潮》（新历 404 年春）

- **星图回航与 EP**：由 `ch12_kepler452_complete` 激活地球回航路由（`earth` 节点切换为「地球 · 逆潮终局」可直入 CH13！）；入章继承 **`EP = 8`**（持有 `phase_sink`，携带 `entropy_expander` 为 **`9`**）；**正式解封 `ch13` 剧透闸门**（`隐藏之王 / 凡恩永生 / 每任王都是凡恩 / 凡恩与井主交易 / 凡恩亲口承认`），**`归巢` 与 `守巢者` 仍严格锁死至 CH14！**
- **探索区（3 个终局三幕架构，全继承 `PrologueAreaBase`）**：
  1. `earth_return`（夜城下层回廊 · 归航暗街，7 个热点）：K-7 穿幕迫降口、被拆除的 312 第九层旧门残骸、暗市旧广播塔（7 号截断夜城洗脑播报）、名单核对终端（托马砸开封锁链）、强制战 `E13-01` 夜城禁卫机兵×2（**必奖 `inverse_entropy` 逆熵脉冲！**）、可选战 `E13-O1` 中央塔回收机、直通中央塔王座厅的高压电梯。
  2. `earth_tower`（中央塔 · 王座厅，5 个热点）：宏伟冷铁旧王座长廊（参考 `ch13_03.jpg`）、**凡恩长对话（`d_e13_fann_confront`，20+ 句高潮辩论）**——凡恩以 `voc_z62npu3sytxz` 冷静承认四百年换体、初航队与 312 之死，418 **首次点破 312 真名「顾长明」**、凡恩抛出灵魂拷问「你带得走所有人吗？」417 回应「带得走」、**强制 Boss 1 `E13-BOSS-FANN` 凡恩·王**、战后凡恩倒退指向穹顶「井在天上。你要带所有人走，得先把它弄瞎」、通往天幕外壳接收层的升降井。
  3. `earth_receiver`（天幕之上 · 接收层甲板，6 个热点）：主谜题 **接收层三节点释放台**（解开后关闭天幕吸取并暴露井主投影核心）、**312 最终留言终端（`d_e13_312_final`）**、417 念出全队名字、**强制 Boss 2 `E13-BOSS-SHEPHERD` 天幕·牧者（井主投影，使用新音色槽位 `13/20` + 新立绘 `well_master.png`！奖励 `sunrise` 日出）**、**触发 6 格终局动态漫《逆潮日出》**（天幕崩裂、太阳四百年来第一次照亮夜城）、S4 尾声抉择台（`s4_spawn = (1335, 645)`：**凡恩命运抉择 `ch13_fann_fate`（`witness_sun` / `let_fall`）** + 苗岚/林砚阐明地球生态需数百年恢复，立即启程奔赴夺回的**第 13 颗完整静区坐标** → 设置 `ch13_earth_complete`，星图解锁第 14 节点 `guichao`！）。
- **数学唯一解谜题：接收层三节点释放（`earth_receiver_nodes` · `src/prologue/ui/earth_receiver_puzzle_ui.gd`）**：
  - **机制**：3 座穹顶中继节点（`DOME` 天幕遮光 / `LIST` 名单收割 / `SUN` 太阳光通）各 **4 档相位（`1–4`）**，共 `64` 态；实时绘制天幕光通波形与 3 项耦合仪表：
    - 穹顶谐振 `R1 = DOME + LIST + SUN`（目标 `= 9`）
    - 光通反演 `R2 = 2*SUN - DOME + LIST`（目标 `= 9`）
    - 收割链路差 `R3 = 4 + DOME - 2*LIST + SUN`（目标 `= 4`）
  - **初始态**：`(DOME=4, LIST=1, SUN=1)`（立即确认失败；全 1 档 `(1,1,1)` 失败；Reset 恢复初始态）。
  - **数学穷举唯一真解**：**`(DOME=2, LIST=3, SUN=4)`** → `R1=9, R2=9, R3=4`。
  - **双绿诱饵伪解**：**`(3, 3, 3)`** 与 **`(4, 3, 2)`** 均使 `R1=9, R3=4` 双亮绿而 `R2=6/3≠9` 触发「天幕仍截断日光」警报，提示「须拉满太阳光通 SUN 并压低天幕遮光 DOME」，零字面剧透。
- **终局 2 张新卡（严格 ×100 / 50 倍数，`sunrise` 严格 `exhaust: true`）**：

| id | 名称 | 费 | 类型 | 目标 | 消耗 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|:-:|---|---|---|
| `inverse_entropy` | 逆熵脉冲 | 2 | attack | 敌人 | 否 | 清除自身 `40%` 过载；无视盾造成 `600` + 目标当前护盾 `50%` 的穿甲伤害；**立即打断 Boss 相位换体/蓄力并附加眩晕 1 回合** | `["universal", "overload_vent", "shield_break", "stun"]` | `E13-01` 强制奖励 |
| `sunrise` | 日出 | 3 | special | 全体 | **是** | 回复 `1300` 生命（20% 上限，`exhaust: true`）；清除自身全部负面状态；全体敌人施加点燃 `500×2` 回合；将当前星象改写为 `solar_wind` `2` 回合 | `["universal", "sustain", "burn", "aoe", "weather_control"]` | `E13-BOSS-SHEPHERD` 奖励 |

- **天气池（`earth_final_pool` / `earth_fann_pool` / `earth_shepherd_pool`）**：
  - `receiver_veil`（新·天幕接收：全系 ×100%、每 `2` 回合末吸取玩家 25% 护盾并令下回合 EP −1 [解开三节点后自动抑制]；超频 `hyper_receiver_veil`：全系 ×110%、每回合末吸盾 25% 且己方出牌过载 +5%）
  - `solar_wind`（新·破幕日光：七系全 ×125%、切态 0 熵、回合末过载 `+500`；超频 `hyper_solar_wind`：七系全 ×160%、切态 0 熵、相变红利 `×2`、每回合多抽 1 张）
  - `earth_final_pool`: `receiver_veil: 6, calm: 3, aurora: 3`；`earth_fann_pool`: `receiver_veil: 7, aurora: 3, calm: 2`；`earth_shepherd_pool`: `receiver_veil: 5, solar_wind: 4, aurora: 3`（Boss 2 P2 强制切入 `solar_wind` 迎向日出！）。
- **敌人与双终局 Boss**：
  - `earth_guard`（夜城禁卫机兵，normal，`is_mechanical: true`）：HP `4000` / 盾 `1300` / 弱 `electromagnetic` / 抗 `kinetic`；高压警棍 + 封锁盾阵。
  - `earth_reclaimer`（中央塔回收机，elite，`is_mechanical: true`）：HP `4600` / 盾 `1500` / 弱 `radiation` / 抗 `kinetic`；过载脉冲 + 夺盾射线。
  - **Boss 1：`boss_fann`（凡恩·王，`size_tiles: 2`，`is_mechanical: false`）**：HP `34000` / 盾 `4500` / 弱 `electromagnetic`（**无任何抗性 `resist: ""`**，七系全通！）/ `tags: ["organic", "heavy_shield", "multi_tile", "phase_boss", "overload_pressure", "disruptor"]`。
    - **P1「夜城王座」**：权柄锁元素（`lock_element_turns: 1`）+ 削 1 EP + 裁决打击（`1650`）+ 叠盾 `1500`；
    - **P2（HP ≤ 50%）「相位换体」**：每 3 回合进入**换体蓄力（`3000` 蓄力盾 + `channel_transfer`）**——用 `inverse_entropy` 瞬断眩晕，或任意七系破 3000 盾打断；穿插双格扫击（`1950`）+ `+1000` 过载。
  - **Boss 2：`boss_shepherd`（天幕·牧者 / 井主投影，`size_tiles: 2`，`is_mechanical: false`）**：HP `40000` / 盾 `5000` / **七系弱点每 2 回合确定性轮换**（初始弱 `kinetic`，无抗性 `resist: ""`）/ `tags: ["organic", "heavy_shield", "multi_tile", "phase_boss", "weak_rotate", "overload_pressure"]`。
    - **P1「天幕收割」**：每 2 回合切换弱点；吸取玩家 40% 护盾（上限 `1500`）+ 削 1 EP + 轨道光束（`1750`）；命中当前弱点即令当回合收割减半！
    - **P2（HP ≤ 50%）「破幕决战」**：天幕开始崩裂自动切入 **`solar_wind`**（全系 ×125%、0 费切态），牧者倾泻全场相位震荡（`2100`）+ `+1000` 过载，让玩家在阳光破云下七系连切完成终结！
- **312 最终留言原话（`d_e13_312_final`）**：
  > 「我不后悔逃回来。我只后悔没能早一点把门打开。现在，轮到你了。别替我复仇，替他们把门打开。」
- **6 格终局动态漫《逆潮日出》（`data/prologue/comics/earth_tide.json`，12 条配音完整承载 10 拍剧情）**：
  1. K-7 逆流刺穿漆黑寂光穹顶，下方夜城密密麻麻的冷蓝霓虹灯火迎面扑来（2 句）；
  2. 夜城下层回廊与被拆毁的 312 旧门，7 号与人群抬头望向直插天幕的中央塔（2 句）；
  3. 中央塔王座厅中，凡恩独自坐在铁架王座上第一次显露四百年的疲惫，身后浮现新旧躯壳换体冷影（2 句）；
  4. 417 亮起右臂琥珀核心与凡恩正面立于王座阶前对峙，418 在通讯屏后轻声说出「顾长明」（2 句）；
  5. 天幕外壳之上，三座接收节点同时反转向天空释放光束，井主的巨型几何星环投影在云海上方碎裂（2 句）；
  6. 漆黑穹顶裂开金色长缝，四百年来第一束真正温暖的朝阳倾泻进夜城街道，417 与 418 站在塔顶望向亮起的第 13 颗静区坐标（2 句；**零 `归巢`/`守巢者` 泄露**）。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（9 个）**：`earth_comic`、`earth_return`、`earth_tower`、`earth_receiver`、`earth_puzzle`、`earth_battle_guard`、`earth_boss_fann`、`earth_boss_shepherd`、`earth_s4`。

---

### 2.5 Stage 1C：第十四章 · 终章 · 第 13 颗「归巢」《候鸟》（新历 404 年夏）

- **星图解锁与 EP**：由 `ch13_earth_complete` 解锁星图第 14 节点 `guichao`（CH13 侧栏称「第 13 颗 · 静区坐标」，进入 CH14 S0 首次合法揭示真名 **「归巢」** 与 **「守巢者」**！）；入章继承 **`EP = 8`**（含 `entropy_expander` 为 **`9`**）；0 杂兵战斗，1 场高仪式感试炼 Boss **`boss_keeper`**。
- **探索区（2 个，复用 `PrologueAreaBase` helper）**：
  1. `home_coast`（归巢海岸 · 白色森林与旧城遗迹，7 个热点）：K-7 海岸着陆点、白色古树林（伊内斯捧起温热黑土）、无字几何石碑、林砚终局全合格大气/地质测绘点、老陈与托马巡视海岸平地、苗岚监测 417 右臂核心在静区首次完全平缓、通往守巢者塔的古石桥（进入前赠予终章支援卡 `all_hands` + `homecoming`）。
  2. `home_tower`（守巢者塔 · 迁徙门广场，6 个热点）：守巢者塔底座（**守巢者首次登场**，配新立绘 `keeper.png`）、**试炼 Boss `H14-BOSS-KEEPER` 守巢者**（打完/触发 P2 问答选「带所有人走」后停战，赠予仪式牌 `nest`）、主谜题 **迁徙信标三环解谜**（把门从「仅允许名单」切至「允许所有人」）、312 最后影像收束、迁徙巨门启动（417 稳门 12 小时后最后一步跨入 + 418 念完名字簿 + 依 `ch13_fann_fate` 呈现凡恩远望/空椅镜头）、**播放 6 格终章动态漫《候鸟归巢》→ 展开 `GrandFinaleOverlay`（真结局「候鸟」+ 完整 8 人船员尾声卡 + 致谢与二周目入口！）**。
- **数学唯一解谜题：迁徙信标三环（`home_migration_beacon` · `src/prologue/ui/home_beacon_puzzle_ui.gd`）**：
  - **机制**：3 座古文明同心信标环（`P` 人·全体通道 / `N` 名字·无删名册 / `G` 门·静区相位锁）各 **4 档（`1–4`）**，共 `64` 态；错误**不扣血**（静区无敌意，仅门未全开并给出工程反馈），实时绘制三环展开光阵与 3 项耦合仪表：
    - 通道载量 `H1 = P + N + G`（目标 `= 8`）
    - 名册完整度 `H2 = 2*P - N + G`（目标 `= 6`）
    - 静区相位锁 `H3 = 4 + P + N - 2*G`（目标 `= 9`）
  - **初始态**：`(P=1, N=4, G=4)`（立即确认失败；全 1 档 `(1,1,1)` 失败；Reset 恢复初始态）。
  - **数学穷举唯一真解**：**`(P=4, N=3, G=1)`** → `H1=8, H2=6, H3=9`。
  - **双绿诱饵伪解**：**`(2, 2, 4)`**（`H1=8, H2=6` 双绿但 `H3=0≠9`——门锁仍限死在「30 席名单模式」，提示须释放 G 门锁至最低 1 档、拉满全体通道 P！）与 **`(3, 4, 1)`**（`H1=8, H3=9` 双绿但 `H2=3≠6`），零字面剧透。
- **归巢终章 3 张新卡（严格 ×100 / 50 倍数，`homecoming` 严格 `exhaust: true`）**：

| id | 名称 | 费 | 类型 | 目标 | 消耗 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|:-:|---|---|---|
| `all_hands` | 全体上船 | 1 | defense | 无 | 否 | 护盾 `700`；抽 `2` 张；若处于 `homecoming` 或 `solar_wind` 天气额外回复 `1` EP | `["universal", "shield", "draw", "ep_economy"]` | CH14 S1 海岸抵达赠予 |
| `homecoming` | 归来 | 2 | special | 无 | **是** | 回复 `1000` 生命（整 50，`exhaust: true`）；清除 `100%` 过载；抽 `1` 张 | `["universal", "sustain", "overload_vent", "draw"]` | CH14 S1 海岸抵达赠予 |
| `nest` | 归巢 | 0 | special | 无 | **是** | 护盾 `500`；清除 `20%` 过载；本回合免费切态 `1` 次；抽 `1` 张 | `["universal", "shield", "overload_vent", "phase_shift", "draw"]` | CH14 守巢者试炼通过赠予 |

- **天气池（`homecoming_pool` / `homecoming_boss_pool`）**：
  - `homecoming`（新·归巢静区：七系全 ×125%、切态 0 熵、**`phase_bonus_mult: 2`**、每回合多抽 `1` 张；超频 `hyper_homecoming`：七系全 ×150%、切态 0 熵、`phase_bonus_mult: 3`、每回合多抽 `2` 张且获盾 ×125%）
  - `homecoming_boss_pool`: `homecoming: 9, aurora: 3`。
- **试炼 Boss：`boss_keeper`（守巢者，`size_tiles: 2`，`is_mechanical: true`）**：
  - HP `26000` / 盾 `4000` / **七系弱点每 2 回合轮换**（无抗性 `resist: ""`）/ `tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "weak_rotate"]`。
  - **P1「七系观测」**：温和试炼节奏——叠盾 `1500` + 观测光环（单次 `1200` 温和试探，绝不秒杀）+ 轮换展示七系弱点，邀请人类展示多元火种；
  - **P2（HP ≤ 50%）「门槛问答」**：试炼升级为双环脉冲（`1450`）+ 静区共鸣，击败后立刻弹出核心问答「你要带谁走？」→ 选「带所有人走」即由守巢者敞开迁徙门！
- **6 格终章动态漫《候鸟归巢》（`data/prologue/comics/homecoming_migrant.json`，10 条配音覆盖全部 8 拍终章高潮）**：
  1. K-7 穿过最后一跳，眼前展开没有天幕与相位井的蔚蓝海岸、白色森林与真正的晴空日光（2 句）；
  2. 旧城遗迹与无字石碑旁，螺旋青铜环绕的守巢者塔缓缓点亮灯芯（1 句）；
  3. 417 与 418 站在塔前与守巢者对视，三环迁徙信标逐一点亮展开金色巨门（2 句）；
  4. 巨门另一端连向废墟中的夜城，无数居民排成长队牵手走过门槛，走进阳光与海风（2 句）；
  5. 418 在门边念出 312 的真名「顾长明」与所有人的名字，417 稳住门户最后一步回头望见太阳后跨入归巢（2 句）；
  6. 晴朗海天之上成群候鸟掠过白树与海岸，终句浮现：「候鸟不是找到了一块陆地。它们是学会了把整片天空带在身上。」（1 句）。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`homecoming_comic`、`homecoming_coast`、`homecoming_tower`、`homecoming_puzzle`、`homecoming_boss_keeper`、`homecoming_ending`、`homecoming_starmap_all14`。

---

### 2.6 `star_worlds.json` 第 14 节点 3D 防重叠坐标与三大 Ontology 终态清单

- **`star_worlds.json` 全 14 节点终态（13 → **14** 节点，100% 512×512 真球体，零程序圆）**：
  - `kepler_452b`（已存在 `kepler_452b.png`，`pos3: [-0.32, 0.28, -0.90]`）→ 补齐 `landing_sites: [k452_plain, k452_well]`，CH12 可直接进入；
  - `earth`（已存在 `earth.png`，`pos3: [-0.22, -0.12, 0.97]`）→ CH12 完成后（`ch12_kepler452_complete = true`）侧栏动态展示「第十三章《逆潮》· 回航夜城」并解锁直接进入 CH13；
  - **`guichao`（新增第 14 节点 / 第 13 颗行星）**：
    - `id: "guichao"`、`unlocked_by: "ch13_earth_complete"`、`color: "#5ec7a8"`、`sprite: "res://assets/prologue/star/guichao.png"`
    - **数学验证最优 3D 球面坐标**：**`pos3: [-0.13, 0.99, 0.00]`**
      - 与全部既有 13 颗星球最小 3D 球面夹角 **`48.48°`**（远超 `35°` 门槛！）；
      - 默认视角（`yaw=0.35, pitch=-0.1, zoom=1.0`, `1280×720`）投影落点 **`(522.3, 157.3)`**，`radius = 45.2 px`，与最近邻球体边缘净空 **`+19.4 px`**，宛如一颗高悬于星域北极冠顶、居于金星与 TRAPPIST-1e 正上方的明珠，确保 `test_star_globe_front_label_pass_and_zero_overlap` 在 **14/14 节点全开**下 **0 球遮字、0 字叠字、0 越界**！
    - **防剧透动态命名**：在 `ch14_guichao_named` 旗标置真前，`PrologueStarMapOverlay` 侧栏与球体标牌显示 `"第 13 颗"` / `"逆熵静区 · 完整坐标"`；进入 CH14 抵达后自动解锁正名 **`"归巢"`**（`sub: "候鸟 · 第十三颗"`，`landing_sites: [home_coast, home_tower]`）。
- **三大 Ontology 终态同步**：
  1. `crew_lore_graph.json`：补全 `calendar_baseline`（`ch12/ch13/ch14`）、`world_survival_invariants`（`kepler_452b` / `earth_return` / `guichao`）、升级五级剧透闸门（新增 `ch14` 锁 `归巢/守巢者`）、将 `foreshadowing_ledger` 全部 10 条未结伏笔（`fs_312_tapes_1_to_4`、`fs_chen_daughter_weld`、`fs_name_book_and_memory_card`、`fs_ines_habitability_anchor`、`fs_dome_and_twelve_nodes`、`fs_417_agency_arc`、`fs_deleted_13th_planet`、`fs_well_first_mention`）全部标记为 **`status: "paid_off"`** 并填齐 CH12/CH13/CH14 真实 `payoff_refs`！同时登记 `well_master` 独占音色 ID（槽位 `13/20`）至 `entities` 或 `antagonist_entities` 校验区。
  2. `combat_synergy_tags.json`：词表扩至 **44 词**（`+ weak_rotate`）；`weather_synergies` 追加 4 条（`ancient_sun`, `receiver_veil`, `solar_wind`, `homecoming`）；`boss_counter_profiles` 追加 4 条（`boss_p12`, `boss_fann`, `boss_shepherd`, `boss_keeper`）；`chapter_deck_prep` 追加 `ch12` / `ch13` / `ch14`。
  3. `chapter_templates.json`：扩至 **15 章节**（`ch00`..`ch14`），`required_art_paths` 100% 指向真实落盘资产，合图收口后强制维持 `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`ArtRegistry.UNIT_ART_FALLBACKS = {}`。

---

## 三、Zero-Overlap 三路并行美术资产预留表（共 `48` 张，0 重叠）

> **文件所有权铁律（0 重叠）**：三路美术 Worker **仅写入**各自保留路径下的 PNG/JPG 与 `.import`（及各自 `docs/CH12_ART_MANIFEST.md` / `CH13_ART_MANIFEST.md` / `CH14_ART_MANIFEST.md`），**严禁触碰** `.gd` / `.json` / `.tscn` / `unit_layout.json` / `assets/audio/`。
> **已存在资产永久保护红线（严禁覆盖！）**：
> - `01-Godot工程/assets/prologue/star/kepler_452b.png`（512×512 RGBA + `.import`）**已于 CH11 完工，严禁覆盖！**
> - `01-Godot工程/assets/prologue/star/earth.png`（512×512 RGBA + `.import`）**已就绪，严禁覆盖！**
> - `01-Godot工程/assets/prologue/portraits/fann.png`（+ `.import`）**已就绪，严禁覆盖！**
> **统一画风与禁忌门禁**：手绘钢笔线稿 + 局部水彩做旧上色，90% 黑白灰 + ≤3 星球点缀色；**绝对禁止**任何画面文字/字母/数字/Logo/UI/边框/水印/月亮或天然卫星/热气球/3D 光滑塑料感；全部敌方与 Boss 严格 **朝左（Facing LEFT）**、纯 `#FFFFFF` 出图走 `cutout_clean.swift` 精抠 + 双深灰板查白洞；`guichao.png` 球体纯 `#000000` 出图走 2.5px 内缩 + 4× 超采样抗锯齿 `512×512` RGBA PNG。

### 3.1 轨道一 `ch12-art`：CH12 Kepler-452b《古表》— **`15` 张**

- **官方概念参考图**：`06-设定集/01-星球设定/world_12_kepler452.jpg`、`06-设定集/03-章节照片/CH12/ch12_01.jpg` / `ch12_02.jpg` / `ch12_03.jpg`。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/k452_plain/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视古表平原与初航营地：左古铜岩石 K-7 着陆坪、中十二把空铁椅围成一圈与半埋旧登陆舱、右远望如倒扣巨型日晷的相位井外道石闸；厚云古日金白漫射光，无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/k452_well/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视相位井外环与初航之锚：左石道闸口、上中四组青铜相位解析环柱（无字）、中深邃冷白几何波纹相位井口边缘（贴边栏杆防掉落）、右开阔日晷岩钢坪供 P-12 交战；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_k452_well_2d.png` | `1672×941` RGB PNG | 下半 ~55% 刻有日晷同心刻槽的古铜玄武岩甲板供 6×3 网格贴地叠加；上方巨大倒扣青铜相位井环与厚云间古老 G2V 金白太阳；无字/无卫星 |
| 4 | 左向精抠单位（机械） | `assets/art/units/k452_guard.png` | `~850–1050px` RGBA PNG | **朝左**：初航守卫——古铜旧涂装与厚重铆接高重步履甲、持日晷形引力护盾与相位脉冲矛的初代护卫机兵；白底精抠，无字 |
| 5 | 左向精抠单位（机械） | `assets/art/units/k452_reclaimer.png` | `~850–1050px` RGBA PNG | **朝左**：深空回收机——暗铁流线肩甲、双臂高能相位切割钳与背后冷白抽盾收集仓（无编号字）；白底精抠 |
| 6 | 左向精抠 Boss（机械） | `assets/art/units/boss_p12.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch12_03.jpg`，被相位井冷白几何晶脉改造寄生的初航之锚 P-12——巨型日晷锚臂、裂开的旧人类航天外壳内露出非人同心冷光环核；无字 |
| 7 | 重力卡面 (1/3) | `assets/art/cards/phase_anchor.jpg` | `1152×864` RGB JPG (q=92) | 相位锚：重型青铜锚桩深钉玄武岩甲板，四周展开稳固靛紫几何护盾力场抵御相位乱流，全出血无字 |
| 8 | 重力卡面 (2/3) | `assets/art/cards/ancient_sun.jpg` | `1152×864` RGB JPG (q=92) | 古日：厚云裂开，苍老硕大的金白类太阳恒星倾泻炙热重力压迫波纹砸落大地，全出血无字 |
| 9 | 重力卡面 (3/3) | `assets/art/cards/quiet_star.jpg` | `1152×864` RGB JPG (q=92) | 静星：深邃星海中一枚静谧暗银星核散发柔和蓝金微光，将狂躁过载火花安抚为平稳光环，全出血无字 |
| 10–15 | 6 格真相漫《古表真相》 | `assets/prologue/comic/k452_truth/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.3 6 格高密度真相分镜（初航十二人围坐铁椅见井→井主几何星瞳与凡恩交易→十一人没入井光凡恩回头→寂光穹顶罩地球夜城加冕→病榻老王换体与名单流向井口→空椅井边 417 右臂琥珀核心灼亮）；无字/无卫星 |

### 3.2 轨道二 `ch13-art`：CH13 地球《逆潮》— **`18` 张**（含 `portraits/well_master.png`；`earth.png` 与 `fann.png` 已存在免生成！）

- **官方概念参考图**：`06-设定集/02-人物设定/entity_outsider.jpg`、`char_fann.jpg`、`06-设定集/03-章节照片/CH13/ch13_01.jpg` / `ch13_02.jpg` / `ch13_03.jpg`。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/earth_return/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视夜城下层归航回廊：左破雾迫降的货运平台、中熟悉而沧桑的雨湿暗街管廊与被拆毁的旧门框、右通往中央塔的高压升降电梯巨门；冷青霓虹与警戒琥珀光，无人/无字 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/earth_tower/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视中央塔王座厅：参考 `ch13_03.jpg`，宏伟破败的巨型铆接铁架旧王座踞于右中偏上、高耸穹顶裂隙洒下冷白光柱、开阔对称石砖大厅供凡恩对峙与交战、右侧通天幕升降井；无人/无字 |
| 3 | 3/4 俯视探索图 | `assets/prologue/map/earth_receiver/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视天幕之上接收层甲板：参考 `ch13_02.jpg`，漆黑寂光穹顶弧形外钢格栅甲板、上中三座高耸相位节点塔（天幕/名单/光通，无字）、右侧巨大悬浮井口投影作战坪与云海远方隐约透出的微弱金边晨曦；无人/无字 |
| 4 | 2D 战斗底图 (1/2) | `assets/art/backgrounds/bg_earth_tower_2d.png` | `1672×941` RGB PNG | **王座厅战底图**：下半 ~55% 宏阔暗石与青铜嵌缝大厅地砖供 6×3 网格贴地；上方巨型铆接铁架旧王座、高耸裂穹光柱与垂落粗缆；无字 |
| 5 | 2D 战斗底图 (2/2) | `assets/art/backgrounds/bg_earth_receiver_2d.png` | `1672×941` RGB PNG | **天幕接收层战底图**：下半 ~55% 高空穹顶外壳钢格栅甲板；上方撕裂的漆黑寂光天幕、三座节点光柱与云海尽头正冲破黑夜的炽亮金橙真实朝阳；无卫星/无字 |
| 6 | 左向精抠单位（机械） | `assets/art/units/earth_guard.png` | `~850–1050px` RGBA PNG | **朝左**：夜城禁卫机兵——深灰黑涂装重型仪仗防暴装甲、电磁盾墙与高能镇压戟（无编号字）；白底精抠 |
| 7 | 左向精抠单位（机械） | `assets/art/units/earth_reclaimer.png` | `~850–1050px` RGBA PNG | **朝左**：中央塔回收机——精锐黑金边高塔守卫构装体、双联脉冲抽盾炮与悬浮拦截翼（无字）；白底精抠 |
| 8 | 左向精抠 Boss 1（有机） | `assets/art/units/boss_fann.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 构图）**：参考 `char_fann.jpg`，身披深灰双排扣大衣的银鬓凡恩立于前方，身侧与背后悬浮半透明冷白几何相位换体权柄力场环与旧躯虚影（构成威严双格气场，严禁写成狰狞怪物，无字）；白底精抠 |
| 9 | 左向精抠 Boss 2（非人投影） | `assets/art/units/boss_shepherd.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `entity_outsider.jpg`，天幕·牧者（井主跨星系投影）——多重同心古老青铜-冷钢星环、十二根晶体接收尖刺与中央冰冷深邃的星云虹膜，纯几何非人压迫感；白底精抠，无字 |
| 10 | 终局卡面 (1/2) | `assets/art/cards/inverse_entropy.jpg` | `1152×864` RGB JPG (q=92) | 逆熵脉冲：417 风格的右臂琥珀逆熵核心猛然爆发出贯穿画面的炽金几何冲击波，震碎冷白相位链条与护盾，全出血无字 |
| 11 | 终局卡面 (2/2) | `assets/art/cards/sunrise.jpg` | `1152×864` RGB JPG (q=92) | 日出：漆黑钢铁天幕轰然裂开，万丈金橙真实朝阳照亮雾散后的夜城高塔与晴空，驱散一切阴霾，全出血无字 |
| 12–17 | 6 格终局漫《逆潮日出》 | `assets/prologue/comic/earth_tide/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.4 6 格终局分镜（K-7 穿幕回夜城→下层旧门与中央塔→王座疲惫凡恩与换体冷影→王座厅 417 与凡恩对峙→天幕三节点反转碎裂牧者投影→穹顶破开真实朝阳照亮夜城）；无字/无卫星 |
| 18 | **新增对话立绘（井主）** | **`assets/prologue/portraits/well_master.png`** | **`896×896` RGBA PNG** | **井主 / 天幕·牧者右侧对话半身/核心立绘**：参考 `entity_outsider.jpg`，透明底、冷白与旧青铜同心星环裹挟星云虚空核心，与 `PrologueDialogueBox` 其余 896px 钢笔水彩立绘严格统一画风，无字 |

### 3.3 轨道三 `ch14-art`：CH14 终章 · 第 13 颗「归巢」《候鸟》— **`15` 张**（含 `portraits/keeper.png` & 最终第 14 星球体 `star/guichao.png`！）

- **官方概念参考图**：`06-设定集/01-星球设定/world_13_homecoming.jpg`、`06-设定集/02-人物设定/entity_keeper.jpg`、`06-设定集/03-章节照片/CH14/ch14_01.jpg` / `ch14_02.jpg` / `ch14_03.jpg`。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/home_coast/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视归巢海岸与白色森林：左暖金晴空下的平缓草岸 K-7 停泊坪、中碧蓝清澈浅海湾、银白古树林与无字几何风化石碑、右跨海古石桥通往守巢者塔；全作首次充满生机与自然晴光，无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/home_tower/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视守巢者塔与迁徙门广场：参考 `entity_keeper.jpg` 与 `ch14_02.jpg`，左古石桥入口、上中三环迁徙信标控制台、中宏阔圆环形青铜白石广场供守巢者试炼、右高大展开的金色相位迁徙巨门基座；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_home_tower_2d.png` | `1672×941` RGB PNG | 下半 ~55% 刻有同心白石与青铜花纹的守巢者广场甲板供 6×3 网格贴地；上方温暖晴朗蓝天白云、远景白色古树海岸线与庄严螺旋古塔基座；无字/无卫星 |
| 4 | 左向精抠 Boss（古文明构装） | `assets/art/units/boss_keeper.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `entity_keeper.jpg`，守巢者——优雅庄严的古文明白石青铜螺旋灯塔守门构装体，周身环绕双层倾斜星环（环面仅刻抽象几何符号无字母数字），顶冠亮起温和暖金灯芯；白底精抠 |
| 5 | **新增对话立绘（守巢者）** | **`assets/prologue/portraits/keeper.png`** | **`896×896` RGBA PNG** | **守巢者右侧对话立绘**：参考 `entity_keeper.jpg`，透明底、古白石与旧铜螺旋灯塔冠部和静谧暖金光核，钢笔水彩线稿画风与全员立绘 100% 统一，无字 |
| 6 | 终章卡面 (1/3) | `assets/art/cards/all_hands.jpg` | `1152×864` RGB JPG (q=92) | 全体上船：暖金色能量护盾化作宽阔双翼，庇护无数携手前行的同行者剪影穿过明亮通道，全出血无字 |
| 7 | 终章卡面 (2/3) | `assets/art/cards/homecoming.jpg` | `1152×864` RGB JPG (q=92) | 归来：柔和蔚蓝海风与暖金阳光洒过破损的旧核心，浮尘与焦痕在温润晨光中缓缓愈合平息，全出血无字 |
| 8 | 终章卡面 (3/3) | `assets/art/cards/nest.jpg` | `1152×864` RGB JPG (q=92) | 归巢：白色古树枝头停驻的候鸟群展翅腾空，飞向无垠金蓝晴空与静谧圆环巨门，全出血无字 |
| 9–14 | 6 格终章漫《候鸟归巢》 | `assets/prologue/comic/homecoming_migrant/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.5 6 格终章分镜（K-7 抵晴空蓝海白树→守巢者塔点亮→417/418 与守巢者对视巨门展开→夜城千万人排成长队穿门→417 稳门最后回头望太阳→候鸟群掠过归巢晴空）；无字/无卫星 |
| 15 | **第 13 颗星球真球体** | **`assets/prologue/star/guichao.png`** | **`512×512` RGBA PNG** | **最终星图第 14 节点「归巢」真球体**（参考 `world_13_homecoming.jpg`）：纯黑底出图后 2.5px 内缩 + 4× 超采样圆抗锯齿透明 RGBA——清澈蔚蓝深海、翠绿与银白森林大陆板块、柔和雪白云漩、边缘温润金白逆熵静区日光辉晕，**绝对无卫星、无星环、无文字！** |

> **Batch 4 美术资产总计**：`15 (ch12-art) + 18 (ch13-art) + 15 (ch14-art) = 48 张`全新 100% 真美术资产（零重叠、零占位、零覆写已有 `earth.png`/`kepler_452b.png`/`fann.png`）。

---

## 四、无缝 BGM、SFX 与 BreezeBlue 配音（含井主独占槽位 `13/20` 方案）

### 4.1 3 首无缝立体声 44.1 kHz BGM（`-18~-19 LUFS`，`loop=true`，seam delta `< 0.01`）

延续自研离线程序化合成管线（Python + `ffmpeg` `ebur128` 实测线性增益 + `libvorbis` q=5 + 4.0s 等功率环形交叉淡化，100% 原创自产无第三方采样），接入 `PrologueAudio.BGM_PATHS`（13 → **16 曲**）与区域路由，同步登记入 `03-SYSTEMS/MUSIC.md` §5：

| 目标文件（`01-Godot工程/assets/audio/bgm/`） | 路由区域 / 用途 | 时长 / 响度 / Seam | 声学设计与情绪 |
|---|---|---|---|
| `kepler452_ambient.ogg` | `k452_plain`、`k452_well` | `32.0s` / `-18.5 LUFS` / `< 0.006` | 古老 G2V 恒星 49.0 Hz 低弦沉稳长音 + 相位井 16s 周期低频呼吸共鸣 + 稀疏不和谐但庄严的青铜日晷泛音；无鼓、不压人声 |
| `earth_final_ambient.ogg` | `earth_return`、`earth_tower`、`earth_receiver` | `34.0s` / `-18.5 LUFS` / `< 0.006` | 夜城 55 Hz 工业电网底噪 + 隐约遥远的天幕高压共振回响 + 后 10s 渐入克制温暖弦乐和声（呼应太阳即将归来）；无鼓、不压人声 |
| `homecoming_theme.ogg` | `home_coast`、`home_tower` + **`GrandFinaleOverlay` 终章真结局与 8 人尾声！** | `48.0s` / `-18.5 LUFS` / `< 0.006` | 温暖清澈大调弦乐与柔和海风呼吸变奏、缓慢升腾的透明泛音群（无歌词、无鼓、柔和无缝循环），替代终局紧张的 `main_bgm` 托起真结局与 8 人船员尾声！ |

> *注：Boss 战（P-12 / 凡恩·王 / 天幕·牧者 / 守巢者）与动态漫继续沿用 `main_bgm.ogg`（或在 `homecoming_migrant` 动态漫内直接配 `homecoming_theme.ogg`）；`PrologueAudio._desired_mode()` 对 CH14 终章 `ending_migrant` 路由播放 `homecoming_theme`，保留序章 `ending` 仍播 `main_bgm` 以兼容 `test_prologue_vfx_bgm_brand.gd`！*

- **新增程序化 SFX（`PrologueAudio` & `SfxSynth`，严禁重命名任何既有 SFX）**：
  - **CH12**：`well_pulse`（相位井呼吸低频脉动）、`channel_tune`（四通道谐波旋钮调档）、`anchor_lock`（相位锚落锁重音）
  - **CH13**：`dome_crack`（寂光穹顶撕裂低频轰鸣）、`node_flip`（接收层三节点释放合闸）、`pulse_interrupt`（逆熵脉冲打断换体震荡）
  - **CH14**：`beacon_chime`（迁徙信标三环清澈和鸣）、`gate_open`（相位迁徙巨门展开长鸣）、`flock_rise`（候鸟掠空海风暖声）

### 4.2 井主（Well Master）BreezeBlue 个人音色槽位审定：**明确推荐新开 `1` 枚独占槽位（`12/20 → 13/20`，余 `7` 空位）**

- **明确决策**：**YES —— 为 `井主 / 天幕·牧者`（`well_master`）申请 `1` 枚全新独占个人音色槽位（账号占用由 `12/20` 升至 `13/20`，仍留有 `7` 个充裕空位）**，同时 **100% 零触碰全部 8 枚 Phase 0-B 重构音色 + 4 枚原版保留槽位**！
- **核心依据**：
  1. 井主是贯穿全作 15 章的终极非人对手，与凡恩（48 岁怕死的人类执政官 `voc_z62npu3sytxz`）在角色本质上截然对立——绝不能复用 `fann`，也不能降级混用人类旁白 `narr`（`voc_dbcqe5r7ua5a`）；
  2. CH14 **守巢者（Nest Keeper）** 仅 6–8 句温和古文明试炼台词，继续使用非独占公共预设 `voc_b86bfwct4cjn`（`speed=0.86, pitch=0.94` + 轻微古厅混响后处理），**不额外消耗个人槽位**；杂兵与回收机继续沿用 `recycler`（`voc_cc9mhfrqw4z2`），确保 `v1.0.0` 全作收官精准停在 **`13/20`**！
- **Stage 1B 创建 `well_master` 独占槽位的精确声学规格（零猜测）**：
  - **BreezeBlue 音色名**：`井主·天幕牧者`（内部 key：`well_master`；路由 speaker：`井主` / `天幕·牧者` / `井主（投影）`）
  - **视觉锚点**：`entity_outsider.jpg` / `assets/prologue/portraits/well_master.png`（非人同心青铜星环 + 冰冷星云虹膜，会计算的跨星系牧场主）
  - **量化声学目标**：
    - **基频 F0**：**`78–86 Hz`**（低于凡恩 `89.9 Hz` 与 312 `102.6 Hz`，且音高极度平稳，**四分位距 `IQR < 10 Hz`**，消除人类情绪起伏）；
    - **频谱质心**：**`950–1,150 Hz`**（冷冽、水晶金属般清晰吐字，与老陈 `89.9 Hz / 557 Hz` 低沉暗哑烟嗓形成质感两极）；
    - **语速与后处理**：`BREEZE_SPEED["well_master"] = 0.88`，`BREEZE_PITCH["well_master"] = 0.92`，ffmpeg 后处理叠微弱双声道相位延迟（`14 ms / -18 dB`）营造非人几何共振感同时保持 100% 中文清晰度；
    - **Design Prompt 蓝本**：`"极度冷静、非人感的深沉中低音，声线宛如跨越星系的古老几何共振体，吐字极其精确克制且毫无情绪起伏，无呼吸叹息，带有冰冷而宏大的遥远疏离感，不是嘶吼恶魔也不是老年烟嗓。"`
  - **安全铁律**：严禁将任何 `BREEZE_API_KEY` / `brz_*` 写入代码或文档，合成时仅经临时环境变量注入。

### 4.3 逐章精炼 BreezeBlue 配音条数清单（共 **`170` 条**，100% 原生 BreezeBlue，0 回退）

| 章节 | 关键对白 | 6 格动态漫语音 | Boss / 战斗语音 | 8 人尾声语音 | 章节小计 | 覆盖重点 |
|---|---:|---:|---:|---:|---:|---|
| **CH12 Kepler-452b《古表》** | 42 | 12 | 2 | — | **56** | 十二空椅抵港、林砚古日测绘、相位井四通道解谜、**《古表真相》6 格 12 句（首次井主/换体揭示）**、312 第 11 段、P-12 两阶段、S4 回航地球与 `phase_sink` (EP 7→8) |
| **CH13 地球《逆潮》** | 52 | 12 | 4 | — | **68** | 穿幕回航、312 旧门、**凡恩王座厅长辩论（20+ 句 `voc_z62npu3sytxz`）**、418 首呼「顾长明」、**凡恩·王 & 天幕·牧者（新槽 `13/20`）双 Boss 战**、三节点释放、312 最终留言、**《逆潮日出》6 格 12 句**、S4 凡恩命运抉择 |
| **CH14 终章 · 归巢《候鸟》** | 26 | 10 | 2 | **8** | **46** | 首次合法揭示「归巢」与「守巢者」、海岸无天幕首日、守巢者试炼问答、迁徙信标、312 遗愿收束、**《候鸟归巢》6 格 10 句**、**完整 8 人船员尾声（含林砚/E-04 各 1 句收官）** |
| **Batch 4 合计** | **120** | **34** | **8** | **8** | **170** | 统一登记 `data/prologue/voice_manifest.json`（前缀 `d_k12_` / `d_e13_` / `d_h14_`；总池 `801 → 971` 条），经 `generate_voice_breeze.py --workers 2` 生成 |

---

## 五、自动化门禁、23 个 QA 预设与 14 帧 `macmini` Metal GPU 终局实拍清单

### 5.1 全量自动化无头门禁（34 套 → **37 套**，0 失败 / 0 `SCRIPT ERROR`）

1. **既有回归测试同步**：
   - `test_data_loader.gd`（111 卡 / 26 天气 / 26 超频 / 12 地形 / 52 敌人 / 3 新遭遇池 + `sunrise`/`homecoming` `exhaust=true` & 整 50 校验）；
   - `test_seven_elements_foundation.gd`（111 卡 / 26 天气 / 26 超频 + 验证 **`4 + 4 = 8` 且叠加 `entropy_expander` 最高 `9` EP** + `phase_anchor_kit` 首次 AOE −20%）；
   - `test_prologue_data.gd`（36 区域 / 48 战斗 + 五级分章剧透边界：CH00–CH11 零松动、CH12 首放 `井主/永生换体/第13颗坐标` 锁 `隐藏之王/归巢/守巢者`、CH13 首放 `隐藏之王/凡恩永生` 锁 `归巢/守巢者`、CH14 首放 `归巢/守巢者`、全程死锁 8 旧稿禁词 + 5 卫星）；
   - `test_ui_layout.gd`（111 卡 `CardView` 零截断 + `EpReactorWidget` `"8/8"` & `"9/9"` 零溢出）；
   - `test_prologue_worldmap_and_portals.gd`（扩展 `test_star_globe_front_label_pass_and_zero_overlap` 至 **全部 14 颗解锁星球 `earth`..`guichao`**，验证 14 枚 512×512 真球体、0 球遮字、0 字叠字、0 越界！）；
   - `test_prologue_vfx_bgm_brand.gd`（登记 `kepler452_ambient` / `earth_final_ambient` / `homecoming_theme` + 9 新 SFX）。
2. **永久本体论与品质门禁升级（`test_ontology_integrity.gd`）**：
   - 保持 `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`ArtRegistry.UNIT_ART_FALLBACKS = {}`；
   - `test_01` 核验新增 `well_master` 独占 `voice_id` 与 `generate_voice_breeze.py`、`voice_manifest.json`、`well_master.png` 一致；
   - `test_03` 覆盖 CH00–CH14 全 15 章五级闸门正负向翻转断言；
   - `test_04` 核验伏笔账本全部 10 条 `status == "paid_off"` 且全部 `payoff_refs` 真实存在；
   - `test_07` 覆盖 CH00–CH14（15 章）全部真美术路径 + 14 颗星图真球体 PNG + `.import` + `ResourceLoader.exists`；
   - `test_09` OTF `cmap` 全库零豆腐块 + CJK 避头尾零孤立标点（含 14 星图右栏 & `GrandFinaleOverlay` 8 人尾声）；
   - `test_10` 全 **52** 敌人 `.ctex` + `unit_layout.json` + 100% 多敌异列异行 + `BattleStage` 实机渲染 `k12_guards`/`k12_boss_p12`/`e13_guards`/`e13_boss_fann`/`e13_boss_shepherd`/`h14_boss_keeper`；
   - `test_11` 反平庸解谜门禁扩至 **15 道谜题**：新增禁用剧透字面串（`"2-4-1-3"`, `"A=2"`, `"2-3-4"`, `"DOME=2"`, `"4-3-1"`, `"P=4"`）+ 实机实例化 `K452WellPuzzleUI`、`EarthReceiverPuzzleUI`、`HomeBeaconPuzzleUI`，逐一断言「立即确认失败 + 全 1 档失败 + 诱饵伪解失败 + Reset 有效 + 唯一真解成功」。
3. **新增 3 套终局章节无头测试**：
   - `01-Godot工程/tests/test_prologue_kepler452.gd`（EP=7、`ancient_sun` 3 回合灼烧、3 新重力卡、`k452_phase_well` 256 态解谜、`boss_p12` 两阶段、312 第 11 段 +《古表真相》、《古表的梦》短留守无锁死、`phase_sink` 发放后跨存档 EP=8、CH12 闸门翻转且锁 `隐藏之王/归巢/守巢者`）；
   - `01-Godot工程/tests/test_prologue_earth_final.gd`（EP=8 / 含 `entropy_expander`=9、`earth_return/tower/receiver` 三区、`inverse_entropy` 瞬断 + 通用破盾零软锁双轨打断 `boss_fann` 换体、`boss_shepherd` 七系弱点确定性轮换与 `solar_wind` 切换、三节点解谜、`sunrise` 净化回血、`ch13_fann_fate` 双选项存档、CH13 闸门放行凡恩真相且仍锁 `归巢/守巢者`、星图防剧透显示第 13 颗坐标）；
   - `01-Godot工程/tests/test_prologue_homecoming.gd`（EP=8、`homecoming` 天气全系 ×125%/0 切态/`phase_bonus_mult=2`、3 终章卡、`boss_keeper` 试炼与伪选项拒开/真选项放行、`home_migration_beacon` 64 态解谜、首次合法揭示 `归巢/守巢者`、**`ch13_fann_fate` 延续至 CH14 尾声**、`GrandFinaleOverlay` 完整 8 人船员尾声含林砚、全 14 节点星图正名 `归巢`、存档回标题与二周目复位）。
4. **编译、完整性与无头数值模拟（14 套件）**：
   - `godot --headless --path 01-Godot工程 --import`（0 errors, 0 warnings）；
   - `check_scripts_compile.gd`（0 broken）+ `check_godot_project.py`（0 errors, 0 warnings）；
   - `sim_runner.gd` 扩展至 **14 套件**（原有 11 套件 + **`--ch12`**, **`--ch13`**, **`--ch14`**）：验证基础 4 系卡组胜率 `≥ 55%`（零软锁，含无 `inverse_entropy` 通用破盾过凡恩测试！）、主题七系协同卡组胜率 **`75%–92%`**、终章试炼 `≥ 90%` 流畅通关。

### 5.2 完整 23 个 `CARD_ROGUE_PROLOGUE_STAGE` QA 预设清单（CH12×7 + CH13×9 + CH14×7）

> 全部预设自动预置前序教学已读，S4 / 结局预设均调用 `camera.reset_smoothing()` 零拖影；CH12 预设注入 EP=7 + 七元素全开，CH13/CH14 预设注入 `phase_sink`（EP=8）+ `phase_anchor_kit` + 七元素全开。

| 章节 | 预设名 | 跳转目标与验收焦点 |
|---|---|---|
| **CH12**<br>Kepler-452b《古表》<br>（7 个） | `kepler452_comic` | 6 格真相漫 `k452_truth`《古表真相》（12 句配音、首次井主/换体揭示、避头尾折行） |
| | `kepler452_plain` | S1 古表平原与十二空椅初航营地（着陆坪、空椅圈、旧登陆舱、古道闸口） |
| | `kepler452_well` | S2/S3 相位井外环与初航之锚（四通道环柱、贴边井口、P-12 交战坪） |
| | `kepler452_puzzle` | 相位井四通道 4 档耦合 UI（256 态唯一真解 `(2,4,1,3)` + 三绿伪解 `(1,4,2,4)` + Reset） |
| | `kepler452_battle_guard` | S1 强制战 `K12-01`（初航守卫×2 异列异行、`ancient_sun`、EP=7、七元素栏） |
| | `kepler452_boss_p12` | Boss 战 `K12-BOSS`（初航之锚 `boss_p12` 2-tile、`bg_k452_well_2d` 贴地、`phase_anchor`/`ancient_sun`/`quiet_star`） |
| | `kepler452_s4` | S4 结算台旁 `(1335, 645)` 即时弹窗（33% 宜居度、`phase_sink` EP 7→8、回航地球） |
| **CH13**<br>地球《逆潮》<br>（9 个） | `earth_comic` | 6 格终局漫 `earth_tide`《逆潮日出》（回航穿幕、穹顶破开真实朝阳、避头尾折行） |
| | `earth_return` | S1 夜城下层归航回廊（迫降坪、312 旧门、暗市广播塔、中央塔电梯） |
| | `earth_tower` | S2 中央塔王座厅（宏伟铆接铁王座、凡恩对峙位、高耸穹顶光束） |
| | `earth_receiver` | S3 天幕之上接收层甲板（三座节点塔、牧者投影坪、远方破云金边） |
| | `earth_puzzle` | 接收层三节点 4 档耦合 UI（64 态唯一真解 `(2,3,4)` + 双绿伪解 `(3,3,3)` + Reset） |
| | `earth_battle_guard` | S1 强制战 `E13-01`（夜城禁卫×2 异列异行、**EP=8**、`receiver_veil`、`bg_earth_tower_2d`） |
| | `earth_boss_fann` | **终局 Boss 1** `E13-BOSS-FANN`（`boss_fann` 2-tile、`inverse_entropy` 换体打断机制、EP=8） |
| | `earth_boss_shepherd` | **终局 Boss 2** `E13-BOSS-SHEPHERD`（`boss_shepherd` 2-tile、七系弱点轮换、`solar_wind`、`bg_earth_receiver_2d`、`sunrise`） |
| | `earth_s4` | S4 天幕破晓抉择台 `(1335, 645)`（凡恩命运抉择 `ch13_fann_fate`、解锁第 13 颗静区坐标） |
| **CH14**<br>归巢《候鸟》<br>（7 个） | `homecoming_comic` | 6 格终章漫 `homecoming_migrant`《候鸟归巢》（万人穿门、候鸟晴空、主题句） |
| | `homecoming_coast` | S1 归巢海岸与白色森林（晴空蓝海白树、无字石碑、林砚终局标尺、8 人聚齐） |
| | `homecoming_tower` | S2 守巢者塔与迁徙门广场（螺旋古塔底座、三环信标台、展开的相位迁徙巨门） |
| | `homecoming_puzzle` | 迁徙信标三环 4 档耦合 UI（64 态唯一真解 `(4,3,1)` + 双绿伪解 `(2,2,4)` + Reset） |
| | `homecoming_boss_keeper` | **试炼 Boss** `H14-BOSS-KEEPER`（`boss_keeper` 2-tile、`homecoming` 天气、`all_hands`/`homecoming`/`nest`、EP=8） |
| | `homecoming_ending` | **真结局与 8 人船员尾声界面** `GrandFinaleOverlay`（终句 + 8 船员尾声卡含林砚 + 凡恩延续镜头 + 致谢） |
| | `homecoming_starmap_all14` | **全 14 节点星图终态直达**（含 `guichao.png` 512×512 透明真球体与正名「归巢」，核验 0 球遮字 / 0 叠字） |

### 5.3 `macmini` 真机 Metal GPU 14 帧收官精选实拍验收清单

> **硬件铁律**：绝不在主力 MacBook 弹窗启动 GUI Godot；全部实拍经 SSH 在 `macmini` 以 `CARD_ROGUE_PROLOGUE_STAGE` 确定性直达执行并逐帧人工复核（0 豆腐块、0 孤立行首标点、0 白边重影、0 敌方重叠、0 程序圆回退、0 HUD 遮挡、0 越界碰撞）。

| 序号 | 截图文件名 | QA 预设 | 核心验收点 |
|---:|---|---|---|
| 1 | `shot_b4_01_ch12_truth_comic.jpg` | `kepler452_comic` | CH12《古表真相》6 格漫：首次合法井主/换体揭示，CJK 避头尾零孤立标点 |
| 2 | `shot_b4_02_ch12_plain_well.jpg` | `kepler452_well` | CH12 3/4 相位井外环：倒扣日晷井口贴边碰撞、角色脚底齐平、零卫星零字 |
| 3 | `shot_b4_03_ch12_puzzle.jpg` | `kepler452_puzzle` | CH12 相位井四通道 256 态解谜 UI：4 通道 4 仪表无裁切、Reset 可见、零字面剧透 |
| 4 | `shot_b4_04_ch12_boss_p12.jpg` | `kepler452_boss_p12` | `boss_p12` 2-tile 左向精抠、`bg_k452_well_2d` 网格贴地、`phase_anchor`/`ancient_sun`/`quiet_star` 卡面与 EP=7 |
| 5 | `shot_b4_05_ch13_tower_fann_dlg.jpg` | `earth_tower` | CH13 中央塔王座厅 + 凡恩对峙立绘（`fann.png`）与长对话避头尾折行、零溢出 |
| 6 | `shot_b4_06_ch13_boss_fann.jpg` | `earth_boss_fann` | **核心验收**：终局 Boss 1 `boss_fann` 2-tile 精抠、**EP=8（8/8）显示清晰**、`inverse_entropy` 牌面与 `bg_earth_tower_2d` 贴地 |
| 7 | `shot_b4_07_ch13_receiver_puzzle.jpg` | `earth_puzzle` | CH13 天幕接收层三节点 64 态解谜 UI：波形与三表清晰无裁切、零字面剧透 |
| 8 | `shot_b4_08_ch13_boss_shepherd.jpg` | `earth_boss_shepherd` | **核心验收**：终局 Boss 2 `boss_shepherd` 非人星环投影精抠、七系弱点轮换指示、`solar_wind` 破幕朝阳底图、`sunrise` 牌面 |
| 9 | `shot_b4_09_ch13_sunrise_comic.jpg` | `earth_comic` | CH13《逆潮日出》6 格漫（天幕破开太阳归来）+ 井主 `well_master.png` 对话立绘核验 |
| 10 | `shot_b4_10_ch14_coast.jpg` | `homecoming_coast` | CH14 3/4 归巢海岸与白色森林：晴空蓝海白树、8 名船员节点零遮挡、角色落于地面 |
| 11 | `shot_b4_11_ch14_puzzle.jpg` | `homecoming_puzzle` | CH14 迁徙信标三环 64 态解谜 UI：三环光阵与三表无裁切、Reset 可见、零字面剧透 |
| 12 | `shot_b4_12_ch14_boss_keeper.jpg` | `homecoming_boss_keeper` | `boss_keeper` 2-tile 古文明构装精抠、`keeper.png` 立绘、`homecoming` 静区星象盘与 `all_hands`/`homecoming`/`nest` 卡面 |
| 13 | `shot_b4_13_ch14_starmap_all14.jpg` | `homecoming_starmap_all14` | **核心验收**：星图全景 **全部 14 颗星球（`earth`..`kepler_452b` + 冠顶第 13 颗 `guichao.png` 512×512 透明真球体「归巢」）** 0 球遮字 / 0 字叠字 / 0 程序圆回退 |
| 14 | `shot_b4_14_ch14_true_ending_8crew.jpg` | `homecoming_ending` | **终局收官验收**：`GrandFinaleOverlay` 真结局「候鸟」终句 + **完整 8 人船员尾声卡（含林砚 / E-04）** + 凡恩命运延续镜与致谢界面，0 豆腐块 / 0 裁切 |
