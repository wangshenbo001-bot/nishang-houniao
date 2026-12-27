# 《逆熵：候鸟》Batch 1（CH03–CH05）蓝图与 E-04 / 林砚硬科幻自洽审查报告

> **版本**：v1.0 · **日期**：2026-12-27 · **分支**：`feature/ch03-ch05-batch1`（切自干净 CH02 基线 `76b3b590`）
> **范围**：CH02 战斗选格提示条 P2 微调 + **CH03 比邻星 b《永昼》** + **CH04 Tau Ceti e《碎环》** + **CH05 蒂加登星 b《灼缘》**
> **品质底线**：严格高于序章《断光》且对齐/超越 CH02 金星《熔压》；**0 程序占位美术回退**、全真 BreezeBlue 配音、无缝循环环境 BGM、全套无头测试与双档模拟、`macmini` Metal GPU 实拍验收、Windows + macOS 导出包、GitHub Release 与跨 AI 交接文档更新。

---

## 一、CH02 遗留 P2：战斗选格提示条边缘贴角（~20px）精确定位与修复方案

### 1.1 根因定位（像素级核验）

- **文件**：`01-Godot工程/src/ui/battle_screen.gd`
- **相关节点与函数**：
  - `_headline_pill` 构建位置：`_build_battle_layout()`（`L279–L297`）
  - 选格触发文本：`handle_card_click()`（`L1293`：`"为 [%s] 选择绿色目标格（右键 / Esc 取消）"`）
  - 两侧 HUD 面板：`_build_unit_info_bar()` 中的 `_ui_player_panel`（`L2315–L2325`）与 `_ui_enemy_panel`（`L2382–L2392`）
- **1280×720 实测几何碰撞**：
  - `_ui_player_panel`：`anchor_left=0.0, anchor_right=0.0, offset_left=10.0, offset_right=382.0, offset_top=48.0, offset_bottom=160.0` → 占据 `X ∈ [10, 382]`、`Y ∈ [48, 160]`。
  - `_ui_enemy_panel`：`anchor_left=1.0, anchor_right=1.0, offset_left=-376.0, offset_right=-10.0, offset_top=48.0, offset_bottom=160.0` → 占据 `X ∈ [904, 1270]`、`Y ∈ [48, 160]`。
  - 当前 `_headline_pill`：`anchor_left=0.28, anchor_right=0.72, offset_top=60.0, offset_bottom=84.0` → 占据 `X ∈ [358.4, 921.6]`、`Y ∈ [60, 84]`。
  - **精确重叠量**：
    - 左侧侵占 `_ui_player_panel` 内角：`382.0 - 358.4 = 23.6px`；
    - 右侧侵占 `_ui_enemy_panel` 内角：`921.6 - 904.0 = 17.6px`；
    - 与 `macmini` 二轮 GPU QA 观测到的 **“左右各碰 HUD 内角约 20px”** 完全吻合。

### 1.2 精确修复方案与回归断言

将 `01-Godot工程/src/ui/battle_screen.gd` `L282–L285` 的相对百分比锚点改为**居中固定安全宽度**（两侧净空槽宽在 1280px 下为 `904 - 382 = 522px`，与 `_show_tooltip()` `L681–L682` 的安全走廊完全一致）：

```gdscript
_headline_pill.anchor_left = 0.5
_headline_pill.anchor_right = 0.5
_headline_pill.offset_left = -244.0
_headline_pill.offset_right = 244.0
_headline_pill.offset_top = 60.0
_headline_pill.offset_bottom = 84.0
```

- **全分辨率验证**（匹配 `tests/test_ui_layout.gd` 全部 3 个分辨率）：
  - `1280×720` / `1280×960`：`_headline_pill` 位于 `X ∈ [396, 884]`（宽 `488px`），距左侧玩家卡净距 **`+14px`**，距右侧敌方卡净距 **`+20px`**；
  - `1536×720`：位于 `X ∈ [524, 1012]`，距两侧净距 **`+142px / +148px`**，且不会在超宽屏被拉成过长横条；
  - 最长文案（如 `"敌方依次行动中（按 Space / Enter 或点击空白舞台加速）"` / `"为 [xxx] 选择绿色目标格（右键 / Esc 取消）"`）在 `11pt` 下实宽 `≤ 360px`（含 24px 内边距），`488px` 留有 `> 120px` 余量，零截断。
- **回归测试补强**：在 `01-Godot工程/tests/test_ui_layout.gd` 的 targeting 测试段追加断言：`not bs._headline_pill.get_global_rect().intersects(bs._ui_player_panel.get_global_rect())` 与 `not bs._headline_pill.get_global_rect().intersects(bs._ui_enemy_panel.get_global_rect())`。

---

## 二、林砚 / E-04（比邻星 b）五重硬科幻与总纲自洽性审查报告

> **裁定结论：`APPROVE`（全部 5 道硬门槛干净通过，批准在 CH03 比邻星 b 正式加入林砚 / E-04）**

### 2.1 五重门槛逐项审查

| 门槛 | 审查标准 | 实证核查结论 | 判定 |
|---|---|---|---|
| **Gate 1：总纲正史对齐（0 旧稿禁词）** | 对齐 `01-MASTER-ARC.md` 与 `CH03-PROXIMA-B.md` 的建站史与探索队时间线；绝不使用 `先遣队 / 第一批 / 范恩名单受害者 / 哈尔登 / 沃斯 / 外星人 / 圈养 / 牧者 / 保留地 / 木卫二 / 海卫一 / 土卫六` | 正史明确：夜城在新历元年后**定期派出探索队**（没有一支回到地球，仅 312 逃回）。旧基地 B-1 为早期探索队搭建的系外临时基地。林砚（`E-04`）隶属**新历 392 年出发的上一批定期探索队**（时间晚于新历 381 年前已逃回的 312，与 CH02 工牌架上“新得多的工牌”严丝合缝）。他从未返回地球，反而以“被航线调度抛在半路的活人证物”强化了“没有一支探索队回来”的残酷真相；全程 0 旧稿禁词。 | **PASS** |
| **Gate 2：零金星混淆** | 确认 CH02 金星 `0%` 宜居度、**0 活人**；核查 CH02 现有 `E-04` 文案是否会被误读为有人活在金星 | 已核验 `data/prologue/dialogues.json` `L2654`（`d_v2_logs`）与 `data/prologue/star_worlds.json` `L92`：文案明确写着「跃迁失联，**比邻星 b** 医疗舱低功耗休眠信号待查」，金星本身 0 活人。**唯一需补全的物理细节**：为何 E-04 的实体工牌会挂在金星锚站 A-1？→ 规程解释：每支探索队离开太阳系前均在金星锚站留下**出港备查副牌**；后续过境探索队在太阳系中继收到比邻星 b B-1 自动发回的休眠信标回波后，手写批注于副牌背面却未被获准折返。**无需重录 CH02 语音**，在 CH03 由 417 递还副牌、林砚亲口点破「这是出港前留在金星锚站的备查副牌」，既闭环逻辑又加倍情绪张力。 | **PASS** |
| **Gate 3：比邻星 b 精确硬科幻生存机制与时间线** | 明确掩体位置、休眠机制、日历时长 vs 清醒时长、耗材数学与 48h 死亡倒计时，杜绝“荒星种田/神奇续命” | ① **掩体**：旧基地 B-1 晨昏线永夜侧基岩下 **18 米玄武岩 + 12 cm 硼化聚乙烯/铅复合屏蔽层**地下医疗隔离舱，可将 M5.5V 红矮星超级耀斑的 XUV 与高能质子通量衰减至 `< 0.05 mSv/年`。② **机制**：地球制造的医疗级**液氮玻璃化深度低温停滞舱（-196°C）**，由 1 台衰变中的 **Pu-238 RTG（放射性同位素温差电源）+ 应急电容组 + 闭环 LiOH 除碳罐**供电维持。③ **时间线**：新历 **392 年冬** 因强耀斑压制与同队母舰按日程强行跃迁而被迫入舱，至新历 **399 年秋** K-7 抵达共历 **7 个日历年**；期间仅因母线欠压触发过 3 次自动应急微复温自检，**累计主观清醒时间 `< 48 小时`**（消耗液氧 `< 1.8 kg`、纯水 `< 4 L`、静脉营养液 `< 3,500 kcal`，全部来自单支地球原装医用钢瓶与封存补给，**0 种植、0 当地取气、0 魔法食物**）；生理年龄维持入舱时的 **27–28 岁**（档案年龄 34 岁）。④ **48h 终末死限**：7 年极端冷热循环导致 RTG 热电偶劣化、冷却管微漏，主电容余量跌至 **`1.7%`**，在 K-7 抵达前数小时刚触发防冻死强制复温；密封舱内 LiOH 除碳罐剩余 `< 36h`、备用氧 `< 42h`，且他出现**重度废用性肌萎缩与低血容量休克前兆**——若 K-7 晚到两天，他必死于 CO₂ 中毒/失温/器官衰竭。 | **PASS** |
| **Gate 4：为何活在濒死休眠棺 ≠ 比邻星 b 宜居** | 正面粉碎「林砚都能活 7 年，比邻星 b 是不是能住人」的质疑，并对齐 `CH03-PROXIMA-B.md` S4 的 11% 宜居度口径 | 五点物理铁证：① **休眠 ≠ 生活**：7 年中 99.92% 的时间是被冻在地球造的铅衬铁棺材里，清醒不足两天；② **地表辐射致死**：红矮星超级耀斑剥蚀大气、地表无磁场与臭氧保护，岩层外暴露数小时即致死；③ **零开放生态**：无呼吸大气、无液态表层水循环、无农耕土壤，永昼烤裂、永夜冰封；④ **地球耗材归零即死**：单台地球造 RTG 耗竭后，这颗星球本身提供的长期维生能力是 **`0%`**；⑤ **精准解释 S4 宜居度 11%**：CH03 的「宜居度约 11%」指**晨昏带地下岩层掩体可作短期物理避难（相比金星 0% 连着陆面都没有）**，但**人类开放地表长期定居可行性严格为 0%**——夜城几十万人不可能靠钻进几口不断掉电的铁棺材繁衍生息。 | **PASS** |
| **Gate 5：剧透零泄露与独特船员分工** | 绝不泄露 CH08（13 颗被删）、CH11（井）、CH12（井主/换体/交易）、CH13（凡恩承认/坐标）；不与既有 7 人职能重叠 | ① **剧透安全**：林砚最远只到过比邻星 b，完全不知道第 13 颗、井、井主、换体或 312 真名；他仅掌握探索队被调度协议强行抛弃的亲身经历与 B-1 测绘/晨昏镜参数。② **唯一互补职能**：现有 7 人均为底层/船坞/安保/医疗/黑客背景，全船**唯独缺少受过正规星际测绘训练的「行星地质与辐射勘测员」**。林砚（冷静克制、带 7 年断代疏离感与地质学者较真劲）在 CH03 负伤康复提供辐射数据、CH04 解读碎屑盘动力学与弹道日志、CH05 分析地热裂隙与换热回路，角色定位不可替代；作为非战斗舰桥/医务室船员，不破坏战斗主角核心，仅占 **1 个** BreezeBlue 个人音色槽位（11→12/20）与 **1 张** 对话半身立绘。 | **PASS** |

### 2.2 实机关键对话节拍草稿（苗岚 + 老陈 + 林砚，CH03 `proxima_base` 救出直面宜居质疑）

> 位置：CH03 S2 晨昏镜供电恢复、打开地下医疗隔离舱救出林砚后（`d_p3_linyan_rescue` 核心节拍）：

- **苗岚**（盯着生命体征板，语气冷峻）：「核心体温 34.8 度，下肢重度废用性肌萎缩，除碳罐只剩不到三十六小时。他不是醒着等救援——是 RTG 掉电掉穿底线，舱体启动了防冻死强制复温。我们再晚两天，这里就是停尸柜。」
- **老陈**（用手背敲了敲 12 厘米厚的硼铅舱门，低声）：「十八米玄武岩压在顶上，外加地球运来的铅衬和同位素电池。要是有人问，他能在这儿熬七年，是不是说明比邻星 b 能住人——」
- **林砚**（靠在医用支架上，声音沙哑但吐字极稳）：「不是住，老哥。七个日历年，我加起来清醒不到四十八小时。靠的是一口地球造的低温铁棺材、三升液氧和一块快烧干的电池。走出这道铅门，红矮星一次耀斑就能把人烤穿。这颗星给活人的余地——是零。」
- **417**（递出从金星带回的 E-04 金属工牌）：「我们在金星锚站墙上找到的。背面写着你的休眠信号『待查』。」
- **林砚**（指腹摩挲着牌面，沉默半拍）：「那是出港前留在金星锚站的备查副牌……原来有人收到过回波，只是没人获准回头。谢谢你们把门撬开。」

> **CH02 衔接说明**：保留 CH02 `d_v2_logs` 已录完的语音不动（零返工）；上述 1 句台词自然闭环「工牌为何在金星」并彻底消除金星活人误解。同期将 `01-Godot工程/docs/CREW_BACKSTORIES_V1_0.md` §8 从「提案」转正为第 8 位 K-7 成员正式档案（不改 417/418/老陈/托马/伊内斯/苗岚/7 既有人设）。

---

## 三、CH03 / CH04 / CH05 三章完整工程规格表

### 3.1 核心数值与系统增量总览（严格 ×100 整数、50 的倍数）

| 维度 | CH02 基线 | Batch 1 增量（CH03 + CH04 + CH05） | Batch 1 终态 | 需同步更新断言的测试脚本 |
|---|---:|---|---:|---|
| 元素 `elements.json` | 7 | 无新增；CH03 激活 `radiation`（`ch3_radiation_unlocked`，键 `6`） | **7** | `test_data_loader.gd`（不变） |
| 卡牌 `cards.json` | 66 | +8 辐射（CH03）+3 动能（CH04）+3 热能（CH05） | **80** | `test_data_loader.gd`、`test_seven_elements_foundation.gd`、`test_ui_layout.gd` |
| 基础天气 / 超频 `weathers.json` | 9 / 9 | +3（CH03）+1（CH04）+1（CH05）及对应 5 个超频 | **14 / 14** | `test_data_loader.gd`、`test_seven_elements_foundation.gd` |
| 地形格 `tiles.json` | 7 / 2 障碍 | +3 地形格（`radiation_field` / `debris_field` / `thermal_fissure`），障碍维持 2 | **10 / 2** | `test_data_loader.gd`（`gd.tiles.size()`） |
| 模块 `modules.json` | 25 | 无新增；CH03 末发 `phase_battery`（EP 4→5），CH05 可选/解谜发 `solar_furnace`（均已预埋） | **25** | 不变 |
| 敌人 `enemies.json` | 17 | +3（CH03）+3（CH04）+3（CH05） | **26** | `test_data_loader.gd` |
| 遭遇 `encounters.json` | 10 标准 + 3 序章/火星/金星池 | 标准 `encounters` 保持 10；新增 `proxima_encounters`(3)、`tauceti_encounters`(3)、`teegarden_encounters`(3) | **10 标准 + 9 新章** | `test_data_loader.gd`（10 不变）、`test_prologue_data.gd`（10 不变） |
| 探索区域 `areas.json` | 11 | +2（CH03）+2（CH04）+2（CH05） | **17** | `test_prologue_data.gd`（`area_order.size()`） |
| 剧情战斗 `battles.json` | 13 | +3（CH03）+3（CH04）+3（CH05） | **22** | `test_prologue_data.gd`（`battle_order.size()`） |
| 星图 `star_worlds.json` | 4 星球 | 激活 `proxima_b` 入口，追加 `tau_ceti_e`、`teegarden_b`、`trappist_1e`（锁态钩子） | **7 星球** | `test_prologue_worldmap_and_portals.gd`（兼容性核验） |

> **核心引擎微扩（`src/core/battle_engine.gd` & `battle_state.gd`）**：
> `pollution`、`fission`、`lifesteal_pct`、`is_mechanical`、`ep_max_bonus`、`displaced_this_turn`、`phase2` 均**已在 CH02 7 元素底座落地**。Batch 1 仅需在 `BattleEngine` 追加 4 个低侵入、数据驱动的 `battle_opts` / 地形特性（绝不破坏旧 4 系行为）：
> 1. **CH03 昼夜半场规则（`battle_opts.day_night_zones: true`）**：6×3 战场按列分为左 3 列（`col 0..2`）与右 3 列（`col 3..5`）两半场，`day_side` 初始 `"right"`（永昼侧，受辐射/热能伤害 `+30%`），另一侧为永夜侧（玩家回合末回复 `200` HP，严格 50 倍数）；支持 Boss B-1 `flip_day_night: true` 动作每 2 回合翻转半场，并在 `BattleStage` 渲染红/蓝分界半场光晕。
> 2. **CH03 地形格 `radiation_field`**（`decay_field` 衰变场）：敌人回合末站立其上额外叠 `1` 层 `pollution`（走已有 `_apply_pollution`）；新增卡牌 `rad_shield` 复用/新增玩家减伤状态 `damage_reduce_hits`（下 2 次受击 `-30%`）或简化复用 `resist_pct`。
> 3. **CH04 碰撞增幅（`battle_opts.collision_bonus_pct: 150`）与 `debris_field` 地形格**：本星所有撞墙/撞人/撞障碍伤害 `×150%`；`debris_storm` 天气每 2 回合在随机 1–2 个空格生成 `debris_field`（持续 2 回合，单位被推拉撞入 `debris_field` 额外受 `250` 碰撞伤并清除碎屑）。`impact_plate` 给予护盾 + 状态 `push_retaliate`（被击退或受近战攻击时反推 1 格并造成 `300` 伤）。
> 4. **CH05 地热裂隙（`thermal_fissure` 地形格）与 `hot_edge` 天气**：单位回合末站立在 `thermal_fissure` 上受 `150` 无视盾热伤（玩家同时 `+500` 过载）；Boss T-1 二阶段 `purge_self_burn: true` 排热动作清除自身点燃并清空相邻火格。

---

### 3.2 第三章 · 比邻星 b《永昼》（新历 399 年秋）

- **星图跳转与承接**：CH02 金星 S4 启程触发 `ch2_venus_complete`，解锁星图 `proxima_b`（旁白简短交代经木星轨道导航站→太阳系外缘节点完成首次虫洞跃迁，严禁出现任何卫星名）。
- **新元素与 EP**：解锁第 6 元素 **辐射（`radiation`，键 `6`，颜色 `#B7E34A`）**；本章 EP 上限 4，章末通关发放永久模块 **`phase_battery`（相位电池，EP 上限 +1 → CH04 起 5）**。
- **探索区域（2 个）**：
  1. `proxima_term`（晨昏线旧基地外沿，1920×1080 3/4 俯视，9 个热点）：左永夜蓝黑冰霜（K-7 停泊、暗区通风井、可选战 `P3-O1` 暗区潜伏者、7 号截获回收队残频）、中旧基地 B-1 闸门与辐射监测桩、右永昼赤红荒原（废弃勘测营地、永昼采光镜、强制战 `P3-01` 永昼守卫×2、进入 `proxima_base` 闸口）。
  2. `proxima_base`（旧基地 B-1 内部与地下掩体，1920×1080 3/4 俯视，9 个热点）：主谜题 **晨昏镜控制台**、地下医疗隔离舱（救出 **林砚 / E-04** + 苗岚/老陈硬科幻宜居对话）、耐辐射屏蔽接口（解锁辐射 + 给 4 张核心牌）、312 第 2 段录音终端、强制 Boss `P3-BOSS` 旧基地 B-1 核心台、S4 导航与抉择台（宜居度 **11%（短期掩体/长期定居 0%）**，留下短结局卡 / 启程解锁 `tau_ceti_e`）。
- **主谜题：晨昏镜（`src/prologue/ui/proxima_mirror_puzzle_ui.gd`）**：
  - 复用 `VenusValvePuzzleUI` 模态框架：三面可旋转反光镜（左/中/右，每面 3 档角度：遮蔽 / 折射 / 直射）+ 实时光路折线与核心温度计预览；目标组合从旧医疗/测绘日志获得（如 `2-1-2`），将永昼光束导向冷却塔蒸发器同时遮蔽反应堆与医疗舱；错误触发过热警报（可无限重试，不卡死）。
- **辐射 8 张新卡（全为 50 倍数）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | 获取途径 |
|---|---|---:|---|---|---|---|
| `contaminate` | 污染 | 1 | attack | 敌人 | 伤害 `250`；施加 `pollution` 2 层 | 解锁辐射赠与 |
| `ray` | 射线 | 2 | attack | 敌人 | 伤害 `700`；`pierce_pct: 50` | 解锁辐射赠与 |
| `half_life` | 半衰期 | 1 | special | 敌人 | 施加 `pollution` 3 层；若目标已有污染则改为 +1 层并抽 1 | 解锁辐射赠与 |
| `rad_shield` | 辐射屏障 | 1 | defense | 无 | 护盾 `700`；2 回合内首次受击伤害 -30% | 解锁辐射赠与 |
| `irradiate` | 辐照 | 2 | attack | 全体 | 全体伤害 `400`；对带污染目标伤害 +60% | `P3-01` 奖励 |
| `isotope` | 同位素 | 2 | attack | 敌人 | 伤害 `500`；施加 `pollution` 2 层；若目标已有污染再抽 1 | `P3-01` 奖励 |
| `decay_field` | 衰变场 | 2 | special | 格子 | 目标及左右相邻铺 `radiation_field` 2 回合（回合末叠 1 层污染） | `P3-O1` 可选奖励 |
| `penetrating_beam` | 穿透束 | 3 | attack | 敌人 | 伤害 `1100`；`ignore_shield: true` | `P3-BOSS` 奖励 |

- **天气池（`proxima_pool`）**：`eternal_day`（辐射 ×200%、热能 ×150%、回合末过载 +500）、`eternal_night`（辐射 ×50%、重力 ×150%、切态 0 EP、多抽 1）、`flare`（辐射 ×250%、每出牌过载 +1000）、`aurora`（已有）；对应超频 `hyper_day` / `hyper_night` / `hyper_flare`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `proxima_day_guard`（永昼守卫，normal）：HP `3200` / 盾 `900` / 弱 `radiation` / 抗 `thermal`；热浪喷射 + 压过载。
  - `proxima_stalker`（暗区潜伏者，elite）：HP `3000` / 盾 `600` / 弱 `electromagnetic` / 抗 `kinetic`；潜行闪避 + 拉近切割。
  - `boss_b1`（旧基地 B-1，boss，`size_tiles: 2`）：HP `28000` / 盾 `4000` / 弱 `radiation` / 抗 `kinetic`。
    - **P1「永昼协议」**：强光辐射轰击（1400–1800）+ 给玩家加过载 +1500；每 2 回合翻转昼夜半场。
    - **P2（HP ≤ 50%）「永夜协议」**：立刻翻转昼夜区并获 `2500` 盾，吸能回血（1200）+ 施加 `weaken` 1 回合 + 铺 `emp_field`，逼玩家用永昼蓄污染 + `fission` 裂变引爆清场。
- **312 第 2 段台词（严格对齐 `CH03-PROXIMA-B.md §5`）**：
  > 「别信『找到新家』这句话。他们只是在找一块更安静的牧场。」
- **抵达 6 格动态漫（`data/prologue/comics/proxima_arrival.json`）**：
  1. K-7 冲出太阳系外缘虫洞，巨大暗红矮星占满视窗；
  2. 晨昏线劈开赤红永昼与蓝黑永夜冰原；
  3. 跨在晨昏线上的旧人类基地 B-1 剪影与微弱医疗信标；
  4. 永夜侧结霜走廊，417 与 418 循着 E-04 低功耗信号前行；
  5. 三面巨型晨昏反射镜在辐射尘中缓缓转向；
  6. B-1 核心舱红蓝光瀑对撞苏醒，右臂义体与星图共鸣。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`proxima_comic`、`proxima_term`、`proxima_base`、`proxima_puzzle`、`proxima_battle_guard`、`proxima_boss_b1`、`proxima_s4`。

---

### 3.3 第四章 · Tau Ceti e《碎环》（新历 400 年春）

- **星图与 EP**：由 `ch3_proxima_complete` 解锁 `tau_ceti_e`；**EP 上限 = 5**（稳定继承 CH03 的 `phase_battery`）；主元素 **动能（碰撞 ×150%）**，无新元素与新模块。
- **探索区域（2 个）**：
  1. `tauceti_ring`（碎屑带旧轨道弹射站，1920×1080 3/4 俯视，8 个热点）：K-7 受损停靠坞、受损船壳检修点（老陈）、偏转器甲板、主谜题 **碎环弹道控制台**、强制战 `C4-01` 碎屑清扫机×2、可选战 `C4-O1` 轨道回收机（托马识破夜城回收队独立频段）、弹射降落舱口（通往 `tauceti_surface`）。
  2. `tauceti_surface`（撞击平原与旧营地，1920×1080 3/4 俯视，8 个热点）：击穿穹顶残骸、林砚碎屑撞击层勘测点、两层旧着陆架（初航队痕迹 vs 后期探索队）、312 第 3 段录音终端、补给残骸点、强制 Boss `C4-BOSS` 清道夫 C-1、S4 抉择台（宜居度 **8%**，留下短结局卡 / 启程解锁 `teegarden_b`）。
- **主谜题：碎环弹道（`src/prologue/ui/tauceti_ballistic_puzzle_ui.gd`）**：
  - 三台偏转器各 3 档偏角 + 质量探针轨道预览线；目标：一发穿过 3 处碎屑堵塞点清出下降航道（解法由弹射日志提示，如 `2-1-3`；偏离则探针弹回，无限重试）。
- **动能 3 张新卡（全为 50 倍数）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | 获取途径 |
|---|---|---:|---|---|---|---|
| `debris_sling` | 碎屑弹弓 | 1 | attack | 敌人 | 伤害 `300`；击退 2 格；若触发碰撞额外造成 `250` 伤 | `C4-01` 奖励 / 营地补给 |
| `impact_plate` | 撞击板 | 1 | defense | 无 | 护盾 `600`；2 回合内受击反推攻击者 1 格并造成 `300` 伤 | `C4-O1` 可选奖励 |
| `mass_driver` | 质量投射 | 3 | attack | 敌人 | 伤害 `1200`；击退 2 格；目标本回合已位移或相邻障碍/碎屑格时伤害 +30% | `C4-BOSS` 奖励 |

- **天气池（`tauceti_pool`）**：`debris_storm`（新：动能 ×150%，每 2 回合随机 1–2 空格落 `debris_field`，撞入额外 `250` 伤；超频 `hyper_debris`：动能 ×250%、每回合落 2 格碎屑、碰撞溅射 50%）、`gale`、`calm`、`aurora`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `tauceti_sweeper`（碎屑清扫机，normal）：HP `3300` / 盾 `900` / 弱 `kinetic` / 抗 `gravity`；推撞 + 碎屑喷射。
  - `tauceti_reclaimer`（轨道回收机，elite）：HP `3600` / 盾 `1000` / 弱 `electromagnetic` / 抗 `kinetic`；牵引钩锁 + 切割连击。
  - `boss_c1`（清道夫 C-1，boss，`size_tiles: 2`）：HP `28000` / 盾 `3000` / 弱 `kinetic` / 抗 `thermal`。
    - **P1「轨道牵引」**：牵引光束把玩家拖入前排 + 重锤砸击（1600）+ 抛投 `debris_field`。
    - **P2（HP ≤ 50%）「碎环合围」**：吸收场上所有 `debris_field` 转化为护盾（每格 `+1000` 盾，保底 `+2000`），并在边列布设碎屑压窄战场，鼓励玩家以 `mass_driver` / `debris_sling` 连续弹珠撞击破局。
- **312 第 3 段台词（严格对齐 `CH04-TAU-CETI-E.md §5`）**：
  > 「名单不是地图，是交货单。每一站都要有人留下。」
- **抵达 6 格动态漫（`data/prologue/comics/tauceti_arrival.json`，升级自静态卡）**：
  1. 类太阳恒星逆光下，壮观的横天碎屑盘切开星海；
  2. 碎石擦过 K-7 外壳火花四溅，警报红光拉响；
  3. 断裂轨道环站上的三台巨型偏转炮管剪影；
  4. 撞击平原上被陨石洞穿的旧人类穹顶与半埋天线；
  5. 清道夫 C-1 从碎岩尘暴中伸出巨型回收机械爪；
  6. 航道短暂劈开，K-7 沿着质量探针光轨俯冲切入地表。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`tauceti_comic`、`tauceti_ring`、`tauceti_surface`、`tauceti_puzzle`、`tauceti_battle_sweeper`、`tauceti_boss_c1`、`tauceti_s4`。

---

### 3.4 第五章 · 蒂加登星 b《灼缘》（新历 400 年夏）

- **星图与 EP**：由 `ch4_tauceti_complete` 解锁 `teegarden_b`；**EP 上限 = 5**；主元素 **热能（地热裂隙 + 氧火连锁）**；可选奖励发放既有模块 **`solar_furnace`（日冕炉：点燃回合 +1）**。
- **探索区域（2 个）**：
  1. `teegarden_hot`（热边荒原与遮阳镜阵，1920×1080 3/4 俯视，8 个热点）：K-7 阴影停泊带、干裂玄武岩地热裂隙（林砚地质温度梯度读数）、遮阳镜阵、老陈热站检修点、伊内斯水壶与热浪对白、强制战 `T5-01` 热边巡游机×2、可选战 `T5-O1` 过热回收机（奖励 `solar_furnace`）、旧热力站入口。
  2. `teegarden_station`（旧热力站 T-1 与冷却塔，1920×1080 3/4 俯视，8 个热点）：主谜题 **热交换回路控制台**、控制室冷却管网（解锁新热能牌）、312 第 4 段录音终端、苗岚 417 热耐受异常复核（不破案）、强制 Boss `T5-BOSS` 灼缘热站 T-1、S4 抉择台（宜居度 **14%**，留下短结局卡 / 启程解锁 CH06 `trappist_1e` 钩子）。
- **主谜题：热交换回路（`src/prologue/ui/teegarden_heat_puzzle_ui.gd`）**：
  - 三联阀门（高热进流 / 冷却回流 / 旁通泄压，各 1–4 档）+ 三根温度梯度柱；调动任一阀会按联动系数影响核心与旁路温度，将三管同时稳定在绿色区间即通关（解法由旧操作手册提示，如 `4-2-1`；超温喷汽警告，无限重试）。
- **热能 3 张新卡（全为 50 倍数）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | 获取途径 |
|---|---|---:|---|---|---|---|
| `heat_sink` | 散热片 | 1 | defense | 无 | 清除 25% 过载（`-2500`）；护盾 `400` | `T5-01` 奖励 |
| `solar_mirror` | 聚光镜 | 2 | attack | 格子 | 目标格铺 `fire` 3 回合；对已在火格上的目标造成 `450` 热能伤（否则造成 `250`） | 热交换谜题控制室奖励 |
| `hot_edge` | 灼缘 | 2 | attack | 敌人 | 伤害 `900`；自身过载 `+500` | `T5-BOSS` 奖励 |

- **天气池（`teegarden_pool`）**：`hot_edge`（新：热能 ×150%、每回合末全场热伤 `150` 无视盾且玩家过载 `+500`；超频 `hyper_hot_edge`：热能 ×250%、火格持续 +1、每回合末热伤 `250`）、`heatwave`、`rich_oxygen`、`cold_snap`、`aurora`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `teegarden_patrol`（热边巡游机，normal）：HP `3400` / 盾 `800` / 弱 `thermal` / 抗 `electromagnetic`；铺 `thermal_fissure` + 炽热射线。
  - `teegarden_recycler`（过热回收机，elite）：HP `3800` / 盾 `900` / 弱 `pressure` / 抗 `thermal`；过热冲撞 + 灼烧喷涂。
  - `boss_t1`（灼缘热站 T-1，boss，`size_tiles: 2`）：HP `26000` / 盾 `2500` / 弱 `thermal` / 抗 `electromagnetic`。
    - **P1「蓄热升温」**：每回合叠加升温增伤 + 铺 `thermal_fissure` + 熔流喷发（1500–1900）。
    - **P2（HP ≤ 50%）「强制排热」**：每 2 回合排热一次（清除自身点燃并清空相邻火格、对玩家造成 `1200` 蒸汽波 + `1000` 过载），迫使玩家在排热空窗配合 `rich_oxygen` 爆燃或切换重力/辐射/气压收割。
- **312 第 4 段台词（严格对齐 `CH05-TEEGARDEN-B.md §5`）**：
  > 「初航队以为自己在找新家。探索队以为自己是被选中的人。其实都只是同一张单子上的下一行。」
- **抵达 6 格动态漫（`data/prologue/comics/teegarden_arrival.json`，升级自静态卡）**：
  1. 暗红矮星贴近白灼天幕，潮汐锁定的热边玄武岩裂开橙红岩缝；
  2. 扭曲热浪中孤立的巨大金属遮阳镜阵与冷却塔残骸；
  3. 冷却塔顶仍在明灭的暗红警示灯，指引 K-7 贴影降落；
  4. 站内被烤得发蓝的巨型换热管道与三联冷却阀门；
  5. 灼缘热站 T-1 胸腔透出熔岩橙光、踏裂钢板苏醒；
  6. 阴影边缘的短暂停歇，星图亮起下一站 TRAPPIST-1e 的冷蓝脉冲。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`teegarden_comic`、`teegarden_hot`、`teegarden_station`、`teegarden_puzzle`、`teegarden_battle_patrol`、`teegarden_boss_t1`、`teegarden_s4`。

---

### 3.5 全员 8 人前史与弧光推进表（严格遵守剧透红线）

> 禁词检查（全 3 章零出现）：`先遣队 / 第一批 / 哈尔登 / 沃斯 / 名单受害者 / 外星人 / 外星文明 / 圈养`；主线对白零出现 `牧者 / 外方 / 保留地`；且**绝不提前提及** CH08（第 13 颗被删）、CH11（井）、CH12（井主/换体/交易）、CH13（凡恩承认/坐标）。所有玩家可见文本严格使用 `{hero}` / `{guide}` 占位符。

| 角色 | CH03 比邻星 b《永昼》 | CH04 Tau Ceti e《碎环》 | CH05 蒂加登星 b《灼缘》 |
|---|---|---|---|
| **417（`{hero}`，18 岁）** | 把 E-04 副牌交还林砚；面对「被留在路上的活人」不再只想着带船上七人逃难 | 在碎屑撞击中扛住前排，对「名单是交货单」生出冷怒 | 意识到初航队与探索队都在同一张单子上，决心查清开单的人 |
| **418（`{guide}`，18 岁）** | 把林砚的名字补进 K-7《名字簿》「活着」那一栏 | 第一次凭频谱把「夜城回收队」与「探索队」通讯彻底区分开 | 「我们在别人已经放弃的地方，捡他们的灯」 |
| **老陈（61 岁）** | 敲击铅门点破休眠舱不是家；在 B-1 核对女儿不在该批名单 | 抢修被碎屑划伤的 K-7 船壳，拆检旧弹射站焊缝年代 | 「这热站是给人用的，人得住在阴影里——热站烧不出家」 |
| **托马（30+ 岁）** | 查验旧探索队制式防辐射甲，确认他们连返航燃料都没配够 | 面对轨道回收机直言夜城回收队的清场流程，主动接手外舱守备 | 在热站警戒过热回收机，帮林砚校准防热面罩 |
| **伊内斯（50+ 岁）** | 用温盐水和热米汤喂刚复温的林砚，骂「铁棺材不算活过」 | 固定厨舱锅具防撞击，把碎屑带比作「天上下铁钉」 | 在 14% 宜居度的热边给全船分凉茶与盐片，仍以「能种菜吗」判死刑 |
| **苗岚（30+ 岁）** | 抢救重度肌萎缩的林砚；发现辐射峰值下 417 核心无排异波动，继续记本子 | 监督林砚康复理疗，严禁他强行出舱 | 复核 417 在极端热浪中的核心稳态读数（仍克制保密，铺垫 CH07） |
| **7（20 岁）** | 截获夜城回收队加密指令（「回收编号…」，不现真名） | 破解弹射站旧日志区分初航队与探索队时间戳 | 翻出热力站底层指令记录，证明探索队从未收到返航授权 |
| **林砚（E-04，生理 27 岁）** | **正式入队**：地下低温舱获救，亲口拆穿休眠 ≠ 宜居，提供 B-1 辐射与晨昏镜参数 | **康复期顾问**：在观测舱解算天仓五 e 碎屑盘轨道与撞击动力学，辅助破译弹道日志 | **恢复外勤**：作为行星地质勘测员评估玄武岩地热裂隙，用数据证实 14% 宜居度仍是干涸陷阱 |

---

## 四、Worker 2 零重叠高工艺美术资产清单（共 54 张全新真资产）

> **文件所有权铁律（0 重叠）**：Worker 2 **仅写入** `01-Godot工程/assets/...` 下的新图片文件，**不触碰**任何 `.gd` / `.json` / `.tscn` / `unit_layout.json` / `assets/audio/` 文件；Worker 1 负责代码、数据、`unit_layout.json` 锚点登记与 `BG_GRID` 透视网格校准。
> **已复用的现成真资产（严禁重复生成）**：`01-Godot工程/assets/icons/elem_radiation.png`（已在 CH02 产齐 128×128 RGBA 毒绿辐射徽章）。
> **通用画风与禁忌门禁（对齐 `06-设定集/05-美术规范.md` 与 `VENUS_ART_ASSET_MANIFEST.md`）**：
> - 手绘钢笔线稿 + 局部做旧上色，硬科幻旧铆接钢/锈蚀金属/线缆，90% 黑白灰 + ≤3 个星球点缀色；
> - **绝对禁止**：画面内任何文字/字母/数字/刻度数字/Logo/UI/水印/边框、月亮/卫星圆盘、热气球、日系动漫厚涂或 3D 光滑渲染；
> - 所有敌方/Boss 战斗单位必须**严格朝左（Facing LEFT）**、纯 `#FFFFFF` 白底生成后经 `01-Godot工程/tools/cutout_clean.swift --units` 精抠去白边并人工复核封闭白洞。

### 4.1 CH03 比邻星 b《永昼》— **22 张**（参考图：`06-设定集/01-星球设定/world_03_proxima.jpg`、`06-设定集/03-章节照片/CH03/ch03_01..03.jpg`）

| 类别 | 数量 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 核心构图与参考要点 |
|---|---:|---|---|---|
| 3/4 俯视探索底图 | 2 | `assets/prologue/map/proxima_term/background.png`<br>`assets/prologue/map/proxima_base/background.png` | `1920×1080` RGB PNG | 40° 俯视无人物遮挡；`proxima_term` 左蓝黑冰霜永夜+右赤红烤裂永昼+中央晨昏线与 B-1 外闸；`proxima_base` 基地内廊+三面晨昏镜槽+地下医疗隔离舱+右侧半红半蓝核心台（参考 `ch03_01/02/03.jpg`） |
| 2D 战斗底图 | 1 | `assets/art/backgrounds/bg_proxima_base_2d.png` | `1672×941` RGB PNG | 下半 ~55% 开阔暗铁钢板供 6×3 网格叠加；背景左冷蓝永夜冰窗+右暗红矮星永昼观测窗对撞，无卫星（参考 `ch03_03.jpg`） |
| 左向精抠单位 | 3 | `assets/art/units/proxima_day_guard.png`<br>`assets/art/units/proxima_stalker.png`<br>`assets/art/units/boss_b1.png` | `~820–1100px` RGBA PNG（朝左） | `day_guard` 暗红耐热装甲双臂热浪炮机兵；`stalker` 蓝黑潜行四足切割侦察机；`boss_b1` 宽体 2-tile 占格、半红半蓝开放金属花瓣状核心塔（无文字数字） |
| 辐射卡面 | 8 | `assets/art/cards/contaminate.jpg`<br>`assets/art/cards/ray.jpg`<br>`assets/art/cards/irradiate.jpg`<br>`assets/art/cards/half_life.jpg`<br>`assets/art/cards/penetrating_beam.jpg`<br>`assets/art/cards/decay_field.jpg`<br>`assets/art/cards/rad_shield.jpg`<br>`assets/art/cards/isotope.jpg` | `1152×864`（4:3）RGB JPG（q=92，全出血无边框） | 统一毒绿 `#B7E34A` + 暗铁/铅灰辐射工业质感：毒雾容器、高能穿甲光束、全域辐照波、衰变沙漏脉冲、穿透铅板激射、地面辐射格阵、铅衬屏蔽力场、双核同位素棒 |
| 抵达 6 格动态漫 | 6 | `assets/prologue/comic/proxima_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG | 对应 §3.2 6 格分镜（K-7 穿虫洞见红矮星→晨昏线→B-1 剪影→永夜走廊→晨昏镜→B-1 红蓝核心苏醒）；无字幕无框无卫星 |
| 星图星球球体 | 1 | `assets/prologue/star/proxima_b.png` | `512×512` RGBA PNG | 透明底球体：半面赤红烤裂永昼 + 半面蓝黑冰封永夜 + 亮绿极光晨昏带（对齐 `venus.png`/`mars.png` 球体光影） |
| 新船员半身立绘 | 1 | `assets/prologue/portraits/linyan.png` | `~800×896` RGBA PNG | **林砚（E-04）**：27 岁清瘦华裔地质勘测员，短黑发微乱、眼下倦意与复温苍白、洗旧深灰/靛蓝隔热勘测夹克、颈挂无文字空白金属工牌挂绳、肩背辐射剂量计模块（风格严格对齐 `portraits/miao.png` 与 `portraits/seven.png`，手绘钢笔排线+低饱和上色，透明底） |

### 4.2 CH04 Tau Ceti e《碎环》— **16 张**（参考图：`06-设定集/01-星球设定/world_04_tauceti.jpg`、`06-设定集/03-章节照片/CH04/ch04_01..03.jpg`）

| 类别 | 数量 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 核心构图与参考要点 |
|---|---:|---|---|---|
| 3/4 俯视探索底图 | 2 | `assets/prologue/map/tauceti_ring/background.png`<br>`assets/prologue/map/tauceti_surface/background.png` | `1920×1080` RGB PNG | `tauceti_ring` 断裂轨道弹射站甲板、三台偏转器基座、外侧漂浮岩屑流与警示黄灯；`tauceti_surface` 灰色撞击坑平原、洞穿的旧圆顶、两层旧着陆架与开阔 C-1 交战坪（参考 `ch04_01/02/03.jpg`） |
| 2D 战斗底图 | 1 | `assets/art/backgrounds/bg_tauceti_ring_2d.png` | `1672×941` RGB PNG | 下半 ~55% 铆接轨道钢板/碎石平地；上方类太阳恒星逆光与横贯天幕的碎屑盘（绝非月亮/卫星） |
| 左向精抠单位 | 3 | `assets/art/units/tauceti_sweeper.png`<br>`assets/art/units/tauceti_reclaimer.png`<br>`assets/art/units/boss_c1.png` | `~820–1100px` RGBA PNG（朝左） | `sweeper` 重型铲斗推撞清扫机；`reclaimer` 带牵引钩爪的轨道回收机兵；`boss_c1` 宽体 2-tile 占格、多机械爪+切割光束的工业清道夫回收母船 |
| 动能新卡面 | 3 | `assets/art/cards/debris_sling.jpg`<br>`assets/art/cards/impact_plate.jpg`<br>`assets/art/cards/mass_driver.jpg` | `1152×864`（4:3）RGB JPG（q=92） | 统一动能冷蓝 `#58A6FF` + 工业警示黄：电磁弹弓甩出陨石碎块、铆接反冲撞击钢盾弹开碎石、巨型轨道质量投射炮齐射 |
| 抵达 6 格动态漫 | 6 | `assets/prologue/comic/tauceti_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG | 对应 §3.3 6 格分镜（碎屑盘→K-7 受撞→三台偏转炮→洞穿穹顶→C-1 机械爪→切入地表）；无文字无月亮 |
| 星图星球球体 | 1 | `assets/prologue/star/tau_ceti_e.png` | `512×512` RGBA PNG | 透明底球体：灰褐岩质超级地球 + 斜倾半透明尘岩碎屑光环（无卫星） |

### 4.3 CH05 蒂加登星 b《灼缘》— **16 张**（参考图：`06-设定集/01-星球设定/world_05_teegarden.jpg`、`06-设定集/03-章节照片/CH05/ch05_01..03.jpg`）

| 类别 | 数量 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 核心构图与参考要点 |
|---|---:|---|---|---|
| 3/4 俯视探索底图 | 2 | `assets/prologue/map/teegarden_hot/background.png`<br>`assets/prologue/map/teegarden_station/background.png` | `1920×1080` RGB PNG | `teegarden_hot` 干裂黑玄武岩热边、橙红地热裂纹、巨型金属遮阳镜阵与冷却塔入口；`teegarden_station` 烤蓝钢质换热走廊、三联冷却阀组、热站核心交战区（参考 `ch05_01/02/03.jpg`） |
| 2D 战斗底图 | 1 | `assets/art/backgrounds/bg_teegarden_station_2d.png` | `1672×941` RGB PNG | 下半 ~55% 干裂玄武岩与耐热钢格栅；背景巨型换热塔与低悬暗红矮星白灼热雾（无卫星） |
| 左向精抠单位 | 3 | `assets/art/units/teegarden_patrol.png`<br>`assets/art/units/teegarden_recycler.png`<br>`assets/art/units/boss_t1.png` | `~820–1100px` RGBA PNG（朝左） | `patrol` 耐热履带热边巡游机；`recycler` 外壳灼红发蓝的过热回收机；`boss_t1` 宽体 2-tile 占格、胸腔透出熔岩橙光的巨型老旧熔炉守卫 |
| 热能新卡面 | 3 | `assets/art/cards/heat_sink.jpg`<br>`assets/art/cards/solar_mirror.jpg`<br>`assets/art/cards/hot_edge.jpg` | `1152×864`（4:3）RGB JPG（q=92） | 统一热能熔橙 `#FF6B4A` + 烤蓝金属质感：百叶散热鳍片泄出白汽凝成护盾、巨型金属聚光镜折射烈焰柱点燃地面、炽热玄武岩热边轰击伴随过载火花 |
| 抵达 6 格动态漫 | 6 | `assets/prologue/comic/teegarden_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG | 对应 §3.4 6 格分镜（热边裂纹→遮阳镜与冷却塔→红灯降落→站内三联换热器→T-1 熔炉苏醒→星图指向下一站）；无文字无月亮 |
| 星图星球球体 | 1 | `assets/prologue/star/teegarden_b.png` | `512×512` RGBA PNG | 透明底球体：暗黑干裂玄武岩星球 + 橙红地热裂纹脉络与热边白灼光晕（无卫星） |

> **Worker 2 资产汇总**：`22 (CH03) + 16 (CH04) + 16 (CH05) = 54 张`全新高工艺真资产（0 占位），完成后在 `01-Godot工程/docs/BATCH1_ART_ASSET_MANIFEST.md` 登记全部像素/透明通道/禁忌复核记录。

---

## 五、音频（BGM / SFX）与 BreezeBlue 配音方案

### 5.1 3 首无缝环境 BGM（44.1 kHz 立体声 OGG，`-18~-19 LUFS`，`loop=true`）

沿用 CH02 `venus_ambient.ogg`（自研 Python `numpy` + `ffmpeg` `libvorbis` 两遍 `loudnorm` + 4.0s 等功率环形交叉淡化，100% 原创可商用，无第三方采样）管线产出并在 `01-Godot工程/src/prologue/audio/prologue_audio.gd` 按区域 ID 路由：

| 目标文件（`01-Godot工程/assets/audio/bgm/`） | 路由区域 | 时长 / 响度 | 声学与情绪设计 |
|---|---|---|---|
| `proxima_ambient.ogg` | `proxima_term`、`proxima_base` | `28.0s` / `-18.5 LUFS` | 红矮星 58 BPM 深沉低频脉动 + 永昼干燥高频热嘶与永夜冰冷空灵混响交替；无鼓、不压人声 |
| `tauceti_ambient.ogg` | `tauceti_ring`、`tauceti_surface` | `26.0s` / `-18.5 LUFS` | G 型类太阳稳定长音铺底 + 金属船壳细密微碎屑颗粒轻擦 + 轻微不稳定泛音漂移 |
| `teegarden_ambient.ogg` | `teegarden_hot`、`teegarden_station` | `26.0s` / `-18.5 LUFS` | 干燥热风带通噪 + 地热低频岩层闷鸣 + 稀疏金属受热膨胀轻响 |

- **新增程序化 SFX（`SfxSynth` & `PrologueAudio`，严禁重命名旧 SFX）**：
  - CH03：`shift_radiation`、`hit_radiation`、`geiger_tick`、`fission_burst`、`mirror_rotate`
  - CH04：`debris_impact`、`rail_catapult`、`deflector_lock`
  - CH05：`thermal_hiss`、`coolant_valve`、`fissure_flare`

### 5.2 BreezeBlue 配音预算与个人音色槽位规划（0 密钥入仓）

- **个人音色槽位使用**：当前账号已用 **`11/20`**（剩余 **`9` 个空闲槽位**）。
  - **Batch 1 仅新开 `1` 个个人音色槽位**：
    - 槽位 `#12`：**`linyan`（林砚 · E-04 勘测员）** — 27 岁冷静克制、略带长期复温沙哑与学者条理感的青年男声（`speed=0.94`, `pitch=0.98`），独占。
  - **严格复用原则（零浪费槽位）**：
    - 旧基地 B-1 / 清道夫 C-1 / 灼缘热站 T-1 均复用既有 `narr`（`voc_dbcqe5r7ua5a`）配合冷感机械指令 `instructions`；
    - 轨道回收机 / 过热回收机 / 截获回收队通讯均复用非独占预设 `recycler`（`voc_cc9mhfrqw4z2`，`pitch=0.80`）；
    - Batch 1 结束后账号占用 **`12/20`**，仍余 **`8` 个个人槽位**留给 CH06–CH14（井主/守巢者等关键存在）。
- **逐章精炼配音条数（对齐 CH02 48 条标杆，零废话注水）**：

| 章节 | 关键对白 | 6 格动态漫旁白 | Boss 阶段/战斗语音 | 章节小计 | 覆盖重点 |
|---|---:|---:|---:|---:|---|
| **CH03 比邻星 b** | 38 | 8 | 2 | **48** | 虫洞抵达、晨昏线、林砚获救与硬科幻宜居辩论、辐射解锁、312 第 2 段、B-1 两阶段、S4 |
| **CH04 Tau Ceti e** | 34 | 6 | 2 | **42** | 碎屑带撞击、碎环弹道、托马识破回收队、林砚轨道分析、312 第 3 段、C-1 两阶段、S4 |
| **CH05 蒂加登星 b** | 34 | 6 | 2 | **42** | 热边降落、热交换回路、林砚地热勘测、老陈/418 核心对白、312 第 4 段、T-1 两阶段、S4 |
| **Batch 1 合计** | **106** | **20** | **6** | **132** | 统一走 `tools/voice/generate_voice_breeze.py` 写入 `voice_manifest.json`（`--workers 2`） |

- **密钥安全铁律**：**绝不向仓库或任何文档写入任何 API Key**；合成前仅通过本机环境变量 `BREEZE_API_KEY` 或临时 `.env` 注入，合成完毕立即删除临时 `.env`。

---

## 六、无头测试、战斗模拟与 `macmini` 真机 Metal GPU 验收计划

### 6.1 无头回归测试（23 套 → 26 套，全量 0 失败）

1. **既有测试同步更新**：
   - `test_data_loader.gd`（80 卡 / 14 天气 / 14 超频 / 10 地形 / 26 敌人）；
   - `test_seven_elements_foundation.gd`（80 卡 / 14 天气 / 14 超频）；
   - `test_prologue_data.gd`（17 区域 / 22 战斗 + 全量禁词与剧透边界扫描）；
   - `test_ui_layout.gd`（80 卡加载 + 新增 `_headline_pill` 与 `UnitInfoPlayer` / `UnitInfoEnemies` 零相交回归断言）。
2. **新增 3 套章节全覆盖测试脚本**：
   - `01-Godot工程/tests/test_prologue_proxima.gd`：验证 CH03 抵达/星图解锁、晨昏镜谜题、辐射 8 卡与 `pollution`/`fission`/昼夜半场翻转、林砚获救与硬科幻台词、312 第 2 段、Boss B-1 两阶段、`phase_battery` EP 4→5 发放、S4 存档读写、0 禁词。
   - `01-Godot工程/tests/test_prologue_tauceti.gd`：验证 EP=5 继承、碎环弹道谜题、碰撞 ×150% 与 `debris_field`、`debris_sling`/`impact_plate`/`mass_driver`、Boss C-1 两阶段、312 第 3 段、S4 解锁 `teegarden_b`、存档读写。
   - `01-Godot工程/tests/test_prologue_teegarden.gd`：验证 EP=5 继承、热交换回路谜题、`thermal_fissure` 与 `hot_edge` 天气、`heat_sink`/`solar_mirror`/`hot_edge` 卡、`solar_furnace` 模块奖励、Boss T-1 升温/排热两阶段、312 第 4 段、S4 解锁 CH06 钩子。
3. **静态编译与资源门禁**：`check_scripts_compile.gd`（0 errors）+ `check_godot_project.py`（0 errors, 0 warnings）+ `godot --headless --import`（全 54 新图 + 3 BGM + 132 语音 0 导入错误）。

### 6.2 双档战斗数值模拟（`src/sim/sim_runner.gd`）

- 标准档（100 局）+ 高难档（`--hp-mult=135 --dmg-mult=125`，100 局）+ 章节 Boss 专项校验（覆盖 `p3_boss_b1`、`c4_boss_c1`、`t5_boss_t1`）：
  - 目标胜率区间：新手 4 系牌组可通关（`≥ 55%`），带本章新卡/辐射裂变/动能撞击/热能爆燃组胜率 **`75%–90%`**，杜绝“必须抽到某 1 张特定卡才能过”的死锁或一击秒杀。

### 6.3 `macmini` 真机 Metal GPU 精选实拍验收清单（共 13 帧核心截屏）

> 铁律：严禁在主力 MacBook 弹窗运行 GUI Godot；全部实机窗口渲染、点地寻路与截图在 `macmini` 上通过 `CARD_ROGUE_PROLOGUE_STAGE` 确定性直达执行。

1. `shot_01_ch02_p2_targeting.jpg` — CH02 战斗出牌选格态（验证 `_headline_pill` 距左右 HUD 面板 `≥ 14px`，0 贴角）
2. `shot_02_ch03_comic.jpg` — CH03 比邻星 b 6 格动态漫
3. `shot_03_ch03_term_explore.jpg` — `proxima_term` 晨昏线探索与卷屏点地寻路
4. `shot_04_ch03_linyan_rescue.jpg` — `proxima_base` 救出林砚（验证新半身立绘与硬科幻宜居对话）
5. `shot_05_ch03_mirror_puzzle.jpg` — 晨昏镜三面反光镜谜题通关光路态
6. `shot_06_ch03_boss_b1.jpg` — 旧基地 B-1 两阶段实战（验证昼夜半场、辐射键 `6`、污染/裂变、`BG_GRID` 透视）
7. `shot_07_ch04_comic.jpg` — CH04 Tau Ceti e 6 格动态漫
8. `shot_08_ch04_ballistic_puzzle.jpg` — 碎环弹道三偏转器谜题与轨道预览
9. `shot_09_ch04_boss_c1.jpg` — 清道夫 C-1 实战（验证 EP=5、`debris_field` 与碰撞增伤）
10. `shot_10_ch05_comic.jpg` — CH05 蒂加登星 b 6 格动态漫
11. `shot_11_ch05_heat_puzzle.jpg` — 热交换回路三联阀谜题通关态
12. `shot_12_ch05_boss_t1.jpg` — 灼缘热站 T-1 实战（验证 `thermal_fissure` 与热能新卡）
13. `shot_13_starmap_batch1.jpg` — 星域总图全亮态（地球/火星/金星/比邻星 b/Tau Ceti e/蒂加登星 b 真实球体贴图 + CH06 钩子）

---

## 七、分阶段并行执行建议（零文件重叠、控制上下文成本）

为兼顾**开发吞吐**与**单次上下文清爽度**，建议按「**双线完全并行 + Worker 1 三章顺序提交**」推进：

```mermaid
flowchart LR
  S0["Stage 0 蓝图与 E-04 审查<br/>(当前已完成)"] --> W1A["Worker 1 · Commit 1<br/>CH02 P2 + 引擎规则 + CH03 全量<br/>(代码/数据/BGM/配音/测试)"]
  S0 --> W2A["Worker 2 · Art Batch A<br/>CH03 22 张真资产<br/>(纯 assets/ 写入)"]
  W1A --> W1B["Worker 1 · Commit 2<br/>CH04 全量<br/>(代码/数据/BGM/配音/测试)"]
  W2A --> W2B["Worker 2 · Art Batch B<br/>CH04 16 张 + CH05 16 张"]
  W1B --> W1C["Worker 1 · Commit 3<br/>CH05 全量 + 星图总链<br/>(代码/数据/BGM/配音/测试)"]
  W1C --> M["Stage 2 合流校准<br/>unit_layout + BG_GRID + --import<br/>全量 26 套测试 + 双档模拟"]
  W2B --> M
  M --> QA["Stage 3 macmini Metal GPU QA<br/>13 帧实拍 + P0/P1/P2 清零"]
  QA --> REL["Stage 4 交付收口<br/>Win+macOS 打包 / Release /<br/>跨 AI 交接文档 / 上游 PR"]
```

- **为何 Worker 1 推荐按 CH03 → CH04 → CH05 三次独立提交（而非一口气一把梭）**：
  1. 每次提交只需聚焦单章（2 区域 + 1 谜题 + 3 敌人 + 1 套测试 + 1 曲 BGM + ~45 条语音），上下文短、代码审校精准、单章跑通即锁定回归基线；
  2. CH03 落地即验证新元素 `radiation`、昼夜半场、林砚入队与 `phase_battery`（EP 4→5），后续 CH04/CH05 直接沿用 CH03 验证完备的模板，返工率为 0；
  3. Worker 2 在独立工作树/目录专攻 `01-Godot工程/assets/...` 54 张图（先出 CH03 22 张，再出 CH04/CH05 32 张），与 Worker 1 **零文件路径重叠**，最终在 Stage 2 一次合流完成 `unit_layout.json` 与 `BG_GRID` 透视网格精准校准。
