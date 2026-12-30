# CH08 → CH09 跨 AI 接力交接文档（2026-12-27）

> 本文档为《逆熵：候鸟》**Batch 2（Phase 0-B 8 名核心配角肖像对齐音色重构 + CH06 TRAPPIST-1e《磁暴》+ CH07 LHS 1140 b《高重》+ CH08 TOI-700 d《长夜》+ 48 张真美术合图与 PIL 像素级坐标校准 + 零回退永久门禁硬化 + `v0.16.0` 双端导出）→ Batch 3（CH09 K2-18b《深蓝》→ CH10 Kepler-186f《寒岸》→ CH11 Kepler-442b《长庚》）**的跨 AI 接力基准。
> 接手 CH09 前请完整阅读本文；所有文件路径、音色 ID、资产数量、QA 预设名与测试数据均已按仓库实态与无头跑测核验。

---

## 1. Batch 2 进度快照（2026-12-27）

- **上游仓库（只读，严禁直推）**：`https://github.com/wangshenbo001-bot/nishang-houniao`
- **工作 Fork**：`https://github.com/Dm4ever1997/nishang-houniao`
- **当前分支**：`Dm4ever1997/batch2-ch06-ch08`
- **当前已完工主线（CH00–CH08 共 9 章）**：
  - 序章《断光》→ CH01 火星《赤沙》→ 7 元素底座 → CH02 金星《熔压》（解锁**气压**）→ CH03 比邻星 b《永昼》（解锁**辐射** + `phase_battery` EP 4→5 + 林砚入队）→ CH04 Tau Ceti e《碎环》→ CH05 蒂加登星 b《灼缘》→ **CH06 TRAPPIST-1e《磁暴》（`resonance_capacitor` EP 5→6）→ CH07 LHS 1140 b《高重》（417 右臂核心 L-1 总线本地解封 312 第 6 段 & 6 格动态漫《六次失败》）→ CH08 TOI-700 d《长夜》（首次合法揭示「第 13 颗被删」，星图解锁并实装 CH09 `k2_18b.png` 512×512 真球体）**。
- **质量与回归基线（Stage 3A 实测全绿）**：
  - 无头资源导入：`godot --headless --path 01-Godot工程 --import` → **0 errors, 0 warnings**（全部 48 张 CH06–CH08 真美术完成 `.ctex` 导入）；
  - 全量无头测试：**31/31 套测试脚本 / 20,203 断言，0 失败，0 `SCRIPT ERROR`**（含 `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`test_09` OTF `cmap` 零豆腐块 + CJK 避头尾折行含 `[M]` 星图右栏、`test_10` 全 35 敌人真实 `.ctex` 与 `unit_layout.json` 门禁、`test_11` 9 谜题反平庸零剧透门禁）；
  - 全项目编译门禁：`check_scripts_compile.gd`（**126/126 脚本，0 broken**）；
  - 资源路径与场景完整性：`check_godot_project.py`（**0 errors, 0 warnings**）；
  - 无头数值平衡模拟：`sim_runner.gd` 全套件（`--trials=100`、`--prologue --trials=20`、以及 `--ch03` / `--ch04` / `--ch05` / `--ch06` / `--ch07` / `--ch08` 双牌组 Boss 模拟）均 **0 errors**；
  - 资产与音频交付：
    - **48 张全新 CH06–CH08 真美术资产**（CH06 16 张 + CH07 16 张 + CH08 16 张，含 `lhs_1140_b.png` / `toi_700_d.png` / `k2_18b.png` 三枚 512×512 RGBA 真球体；0 程序回退、0 占位别名）；
    - **3 首无缝循环环境 BGM**（`trappist_ambient.ogg` / `lhs1140_ambient.ogg` / `toi700_ambient.ogg`）；
    - **130 条全新 BreezeBlue 真人感配音**（CH06 42 条 + CH07 46 条 + CH08 42 条，100% 原生 BreezeBlue，0 回退，**0 新增个人槽位**）+ **152 条**序章→CH05 肖像对齐音色重合成（Phase 0-B）；
    - **PIL 视觉叠图校准**：3 张战斗底图 `BattleStage.BG_GRID`（`bg_trappist_relay_2d` / `bg_lhs_mine_2d` / `bg_toi700_tower_2d`）、6 张 3/4 可行走探索图碰撞墙/出生点/传送门/NPC/热点、9 个新战斗单位/Boss 精准 `unit_layout.json` 脚底像素锚点与重机甲着色器档位（`anim_profile = 2`）、星图 10 球体防重叠 3D 坐标与 `[M]` 星图右栏 CJK 避头尾折行。

### Batch 2 里程碑交付一览

| 阶段 | 核心交付 |
|---|---|
| Stage 0 蓝图与审计 | 沉淀 `01-Godot工程/docs/CH06_CH08_BATCH2_BLUEPRINT.md`，闭环 6 处硬科幻/因果律/门禁漏洞（含 417 右臂核心 L-1 总线本地解封 312 第 6 段、CH08 剧透闸门精确拆分 `归巢` 至 CH13、`thin_air` 气压×60%/重力×100% 物理校准、新增独立 `high_gravity` 不覆写 `heavy_gravity`） |
| Phase 0-B 音色重构 | 依据真实立绘声学量化重构 8 名配角独占音色，保护 417/418/旁白原版零改动，重合成序章→CH05 全部 152 条 MP3（详见 `01-Godot工程/docs/VOICE_PERSONA_REDESIGN_REPORT.md`） |
| CH06 TRAPPIST-1e《磁暴》 | `trappist_plain` / `trappist_relay` 双区、磁层天线三线圈 4 档耦合解谜（唯一真解 `(3,4,2)` + 伪解陷阱 `(4,3,2)`）、3 电磁新卡（`charge_primer` / `ion_storm` / `surge_coil`）、`thin_air` + `magnet_storm` + `charged_field`、Boss `boss_e1`、`resonance_capacitor`（EP 5→6）、312 第 5 段、6 格动态漫、`trappist_ambient.ogg`、42 条配音、16 张真资产 |
| CH07 LHS 1140 b《高重》 | `lhs_canyon` / `lhs_mine` 双区、配重升降三组 4 档静平衡解谜（唯一真解 `(4,2,3)` + 静载伪解 `(3,3,4)`）、3 重力新卡（`ballast_drop` / `deep_well` / `heavy_press`）、`high_gravity`（敌推拉 -1 / 自身位移保底 1 格 +5% 过载）+ `high_g_reflex`、Boss `boss_l1`（P1 沉锚免疫推拉 / P2 解锚撒井）、312 第 6 段与 6 格动态漫《六次失败》（417 右臂本地解封）、`lhs1140_ambient.ogg`、46 条配音、16 张真资产 |
| CH08 TOI-700 d《长夜》 | `toi700_night` / `toi700_tower` 双区、风带叶片三段攻角 4 档解谜（唯一真解 `(2,4,3)` + 压速抖振伪解 `(3,3,4)`）、3 动能新卡（`aurora_dash` / `gale_combo` / `wind_shear`）、`eternal_frost` + `wind_band`、Boss `boss_n1`（P2 `multi_action=2` 极光连动）、首次合法揭示「第十三颗被删掉了」与 312 第 7 段、6 格动态漫、`toi700_ambient.ogg`、42 条配音、16 张真资产（含 `k2_18b.png` 星球真球体） |
| Stage 3A 合图校准与双端发布 | 合并 3 路真美术分支（48 图 + 48 `.import` + 3 清单）、PIL 校准 9 单位包围盒与 3 战斗底图 + 6 探索图、清空 `PENDING_STAGE3_ART` 与 `PENDING_STAGE3_ENEMIES`、移除所有临时回退/别名、修复 `[M]` 星图球体间距与右栏孤立 `。` 折行、通过 31/31 全测并完成 `v0.16.0` macOS/Windows 双端导出与 `.pck`/`.exe` 二进制核验 |

---

## 2. 三大游戏本体论底座与分章剧透红线（CH08→CH13 现状）

所有章节继续严格以 `01-Godot工程/data/ontology/` 为单一真相源，由 `OntologyRegistry`（`01-Godot工程/src/core/ontology_registry.gd`）与 `test_ontology_integrity.gd`（**11 项检查 / 3,782 断言**）自动强制门禁：

| 本体组件 | 路径 | Batch 2 完结态 |
|---|---|---|
| 人物与剧透本体 | `01-Godot工程/data/ontology/crew_lore_graph.json` | 10 位核心角色正史（含 Phase 0-B 定稿 `voice_id`、林砚 CH03 入队与硬科幻生存铁律）、CH00–CH08 世界观铁律、四级分章剧透闸门与伏笔回收账本（`fs_seventh_carrier_medical` 已回收，新增 `fs_deleted_13th_planet`） |
| 战斗协同本体 | `01-Godot工程/data/ontology/combat_synergy_tags.json` | 42 规范 `tags`、19 天气协同边、Boss 破局档案与 `ch02`..`ch08` 备战指引；100% 卡牌（89）/ 模块（25）/ 天气（19+19）/ 敌人（35）全覆盖 |
| 章节声明模板 | `01-Godot工程/data/ontology/chapter_templates.json` | 覆盖 `ch00`..`ch08` 共 9 章声明式清单，**0 待补美术、0 待补敌人**，CH09 直接复制 `ch08` 条目扩展 |

### 四级分章剧透闸门现状（Batch 3 严守！）

| Gate ID | 解锁章 | 当前状态（CH08 完结后） | 规则与 Batch 3 注意事项 |
|---|---:|---|---|
| `ch08` | **CH08** | **已于 CH08 合法解锁** | 允许提及「档案里原有 13 颗、第 13 颗被删掉」；CH09–CH11 可围绕“被删的第 13 颗”继续追查旧证据 |
| `ch11` | **CH11** | **严格锁死（至 CH10 末）** | **CH09 K2-18b 与 CH10 Kepler-186f 仍严禁出现 `相位井 / 那口井 / 井` 剧透概念**（仅 `allowlist_compounds` 工业复合词例外）；**CH11 Kepler-442b（312 第 10 段）是全作首次合法提及「井」的唯一入口**，且只提“多了一口井”，**不解释井主/外方** |
| `ch12` | **CH12** | **严格锁死（Batch 3 全程禁止）** | `井主`、`永生换体`、`相位迁移`、`换体`、`第13颗坐标`、`第十三颗坐标`、`守巢者` 在 CH09–CH11 **100% 禁止** |
| `ch13` | **CH13** | **严格锁死（Batch 3 全程禁止）** | `归巢`、`隐藏之王`、`凡恩永生`、`每任王都是凡恩`、`凡恩与井主交易`、`凡恩亲口承认` 在 CH09–CH12 **100% 禁止**；CH12 前主线同样严禁 `牧者 / 外方 / 保留地` |
| 永久禁词 | 永不解锁 | **全程锁死** | `先遣队 / 第一批 / 哈尔登 / 沃斯 / 名单受害者 / 外星人 / 外星文明 / 圈养` + 5 颗天然卫星（`木卫二 / 土卫六 / 木卫一 / 土卫二 / 海卫一`） |

---

## 3. BreezeBlue 活跃音色注册表（个人槽位 `12/20`，空余 `8` 槽位 · 0 密钥入仓）

> **槽位明细（`12/20`）**：**8 个 Phase 0-B 肖像对齐重构新音色** + **4 个原版保留槽位**（游戏内 `417` / `418` / `旁白` 原版 3 枚 + 账号既有历史槽位 `voc_k79pk9pgb7z8` 1 枚）。
> **Batch 3 槽位守则**：CH09–CH11 无需新增个人音色槽位（继续保持 `12/20`），保留全部 **`8` 个空位**给 CH12–CH14 的关键新存在（如井主 / 守巢者）。杂兵/回收机兵通讯严禁占用个人槽位。
> **安全铁律（ZERO API Keys）**：仓库与本文档绝不存放任何 `BREEZE_API_KEY`、`brz_*` 或 `.env`；合成时仅通过临时环境变量注入。

| 内部 key | 角色 / 路由 speaker | BreezeBlue 音色名 | `voice_id` | 类别（12/20 分组） | Speed | Pitch | 声学定位（F0） |
|---|---|---|---|---|---:|---:|---|
| `hero` | `417` | 男主·417 | `voc_548ttgz4v6pd` | **原版保留 (1/4)** | `0.94` | `0.97` | 疲惫寡言 17–20 岁少年（~121 Hz） |
| `guide` | `418` / `418（通讯器）` | 女主·418 | `voc_rw3gy8k6ea72` | **原版保留 (2/4)** | `0.97` | `0.98` | 冷静专注 17–20 岁少女导航员（~211 Hz） |
| `narr` | `旁白` / `系统` / `逆熵核心` / 各类旧终端与旧站 AI | 夜城旁白·男声 | `voc_dbcqe5r7ua5a` | **原版保留 (3/4)** | `0.95` | `0.97` | 沉稳疲惫叙事男声（~105 Hz） |
| *(账号历史槽位)* | *(非本工程使用，切勿删除)* | `feiyu-friend2-sweet` | `voc_k79pk9pgb7z8` | **原版保留 (4/4)** | — | — | 账号既有历史槽位，零触碰 |
| `chen` | `老陈` | 老陈·陈守义 | `voc_mvhtw9vnmsz8` | **肖像重构 (1/8)** | `0.93` | `1.00` | 62 岁白发修船工，低沉厚实烟嗓（~90 Hz / 质心 557 Hz） |
| `toma` | `托马` | 托马·机械师 | `voc_fknycf4tmgsc` | **肖像重构 (2/8)** | `0.96` | `1.00` | 35 岁刀疤前安保，硬朗干燥中低男声（~127 Hz） |
| `ines` | `伊内斯` | 伊内斯·厨娘 | `voc_gfnujayzu94r` | **肖像重构 (3/8)** | `0.96` | `1.00` | 55 岁白发厨娘，浑厚温暖女中低音（~182 Hz） |
| `miao` | `苗岚` | 苗岚·医生 | `voc_vbgpgayg9rmb` | **肖像重构 (4/8)** | `0.96` | `1.00` | 35 岁短发眼镜女医生，清冷克制标准女中音（~200 Hz） |
| `seven` | `7` | 七·黑客少年 | `voc_dmygncacknrm` | **肖像重构 (5/8)** | `1.02` | `1.00` | 19–22 岁街头男黑客，清朗敏锐带刺青年男声（~182 Hz / 质心 1073 Hz） |
| `v312` | `312` / `312（旧终端）` / `312（旧录音）` / `顾长明` | 三一二·顾长明 | `voc_37rfhedn863n` | **肖像重构 (6/8)** | `0.93` | `1.00` | 42 岁儒雅工程师父亲，温和疲惫私密中低男声（~103 Hz） |
| `fann` | `凡恩` / `凡恩（通讯器）` | 凡恩·隐藏之王 | `voc_z62npu3sytxz` | **肖像重构 (7/8)** | `0.94` | `1.00` | 48 岁银鬓执政官，深沉光滑冰冷贵族男低中音（~90 Hz / 质心 860 Hz） |
| `linyan` | `林砚` / `E-04` | 林砚·勘测员 | `voc_mbxnyzdjwqv9` | **肖像重构 (8/8)** | `0.96` | `1.00` | 28 岁地质勘测员，清澈干练青年学者男中音（~114 Hz） |

- **非独占中文公共预设（杂兵 / 回收机兵通讯，不占个人槽位）**：
  - `translator` / `recycler`：`voc_cc9mhfrqw4z2`（`speed=0.86/0.94`, `pitch=0.86/0.80`）
  - `xiangnong`（备用清冷女声）：`voc_b86bfwct4cjn`（`speed=0.90`, `pitch=0.98`）

---

## 4. CH06 / CH07 / CH08 完整 `CARD_ROGUE_PROLOGUE_STAGE` QA 预设清单（共 21 个）

> 用于 `macmini` Metal GPU 实拍 QA（`CARD_ROGUE_PROLOGUE_STAGE=<preset>`）。所有 CH06–CH08 预设均已预置 CH00–前序章教学已读，3 个 S4 预设均落于结算台旁可行走甲板、调用 `camera.reset_smoothing()` 并立即弹出 S4 抉择对白。

| 章节 | 预设名（7/章） | 跳转目标与验收焦点 |
|---|---|---|
| **CH06**<br>TRAPPIST-1e<br>《磁暴》 | `trappist_comic` | 6 格入章动态漫 `trappist_arrival`（真图 + 原生配音 + 避头尾折行） |
| | `trappist_plain` | S1 黑岩原野（八角绝缘停泊坪、紫电裂隙、钢格栅桥、防磁闸门） |
| | `trappist_relay` | S2/S3 磁层中继控制室（三组超导线圈、八角高压平台、船员节点） |
| | `trappist_puzzle` | 磁层天线三线圈 4 档耦合解谜 UI（唯一真解 `(3,4,2)`） |
| | `trappist_battle_guard` | S1 强制战 `E6-01`（磁暴守卫×2 错列错行 + `bg_trappist_relay_2d` 贴地网格） |
| | `trappist_boss_e1` | Boss 战 `E6-BOSS`（磁暴中继 `boss_e1` 1.28× 比例 + 重机甲着色器 + 磁暴脉冲格） |
| | `trappist_s4` | S4 航线结算台旁 `(1335, 650)` 即时弹窗（18% 宜居度、`resonance_capacitor` EP 5→6、解锁 `lhs_1140_b`） |
| **CH07**<br>LHS 1140 b<br>《高重》 | `lhs1140_comic` | 6 格核心解密动态漫 `lhs1140_six_failures`《六次失败》（418 金句 + 8 句配音） |
| | `lhs1140_canyon` | S1 高重峡谷（八角着陆坪、压弯钢桁架、下桥与矿站巨闸） |
| | `lhs1140_mine` | S2/S3 旧矿站配重层（配重井双栈桥、中央核心总线、钻探大厅） |
| | `lhs1140_puzzle` | 配重升降三组 4 档静平衡解谜 UI（唯一真解 `(4,2,3)` + Reset） |
| | `lhs1140_battle_hauler` | S1 强制战 `L7-01`（高重矿机×2 + `high_gravity` 位移规则 + `bg_lhs_mine_2d` 斜缘贴地校准） |
| | `lhs1140_boss_l1` | Boss 战 `L7-BOSS`（沉锚 `boss_l1` 1.28× 比例 + P1 沉锚锁地 / P2 解锚撒井） |
| | `lhs1140_s4` | S4 航线结算台旁 `(1335, 645)` 即时弹窗（6% 宜居度、解锁 `toi_700_d`） |
| **CH08**<br>TOI-700 d<br>《长夜》 | `toi700_comic` | 6 格入章动态漫 `toi700_arrival`（永夜冰海、极光风塔、13 槽位校验红灯） |
| | `toi700_night` | S1 永夜冰海（停泊坪、木桥+铁桥、风标中岛、右上风塔防风闸门） |
| | `toi700_tower` | S2/S3 风带发电站控制室（气闸双阶梯、冷存导航主柜、结霜钢甲板） |
| | `toi700_puzzle` | 风带叶片三段攻角 4 档解谜 UI（唯一真解 `(2,4,3)` + Reset） |
| | `toi700_battle_guard` | S1 强制战 `N8-01`（夜航守卫×2 + `wind_band` 顺风漂移 + `bg_toi700_tower_2d` 贴地网格） |
| | `toi700_boss_n1` | Boss 战 `N8-BOSS`（夜航守卫 `boss_n1` 1.28× 比例 + P2 `multi_action=2` 极光双动） |
| | `toi700_s4` | S4 航线结算台旁 `(1335, 645)` 即时弹窗（20% 宜居度、13 颗被删揭示、解锁 `k2_18b`） |

---

## 5. Batch 3 执行指南：CH09 → CH10 → CH11

### 5.1 必读起点顺序（路径相对 `03-全流程总策划与接力包/`）

1. [`START-HERE.md`](START-HERE.md) & [`HANDOVER-CH08-TO-CH09.md`](HANDOVER-CH08-TO-CH09.md)（本文）
2. [`../01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md`](../01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md)（三大本体 5 步标准接入法）
3. [`01-MASTER-ARC.md`](01-MASTER-ARC.md) & [`SKILL.md`](SKILL.md)
4. Batch 3 三章权威细案：
   - **CH09 K2-18b《深蓝》**：[`02-CHAPTERS/CH09-K2-18B.md`](02-CHAPTERS/CH09-K2-18B.md)
   - **CH10 Kepler-186f《寒岸》**：[`02-CHAPTERS/CH10-KEPLER-186F.md`](02-CHAPTERS/CH10-KEPLER-186F.md)
   - **CH11 Kepler-442b《长庚》**：[`02-CHAPTERS/CH11-KEPLER-442B.md`](02-CHAPTERS/CH11-KEPLER-442B.md)
5. 参考前批蓝图与真美术规范：`01-Godot工程/docs/CH06_CH08_BATCH2_BLUEPRINT.md`、`CH06_ART_MANIFEST.md`、`CH07_ART_MANIFEST.md`、`CH08_ART_MANIFEST.md`。

### 5.2 Batch 3 三章关键里程碑与机械/叙事边界

| 章节 / 星球 | 时间与宜居度 | 主元素 & 重大解锁 | 关键机制 / 谜题 / Boss | 叙事与剧透边界 |
|---|---|---|---|---|
| **CH09**<br>K2-18b<br>《深蓝》 | 新历 402 年春<br>宜居度 **12%** | **生化（`biochemical` 正式解锁！七元素齐全！）**<br>章末发 `bio_reactor`（**EP 6 → 7**） | 全海洋漂浮前哨（`k218b_sea` / `k218b_lab`）、`no_ground` 漂浮位移受限、生化 8 新卡（吸血/腐蚀/孢子云/再生/寄生/菌毯/生物护甲/爆裂孢子）、三培养槽配比解谜、Boss `boss_d1`（深海主机 D-1，有机混合体弱生化）、**必做 8 格动态漫**（旧队分裂 / 312“想救所有人”） | 312 第 8 段：「凡恩按名单做事。他觉得名单是公平的。可名单是他写的。」<br>**仍严禁「井 / 井主 / 换体 / 归巢 / 外方」**；星图同步实装 `kepler_186f.png` 真球体 |
| **CH10**<br>Kepler-186f<br>《寒岸》 | 新历 402 年冬<br>宜居度 **22%** | 主元素 **热能**<br>EP 维持 **7** | HZ 外缘冰原与黑海（`k186_coast` / `k186_station`）、寒潮热能减半与暖核抵消、3 新卡（`warm_core` / `frostburn` / `steam_burst`）、热泉四阀回路解谜、Boss `boss_furnace`（寒岸守炉者）、`kepler186_ambient.ogg` | 312 第 9 段：「第十三颗不是被毁掉的。它是被‘删掉’的。文件还在，只是没人再被允许想起它。」<br>**仍严禁「井 / 井主 / 换体 / 归巢」**；星图同步实装 `kepler_442b.png` 真球体 |
| **CH11**<br>Kepler-442b<br>《长庚》 | 新历 403 年春<br>宜居度 **26%** | 主元素 **重力**<br>EP 维持 **7** | 年老 K 型恒星高原与环形引力观测台（`k442_plateau` / `k442_observatory`）、引力潮汐逐回合推拉、3 新卡（`tidal_lash` / `long_gate` / `gravity_crush`）、三环引力透镜解谜、Boss `boss_k11`（长庚台 K-11）、`kepler442_ambient.ogg` | **全作首次合法提及「井」**（312 第 10 段：「第十二颗不是终点……是家和你们之间，多了一口井。」）——**仅提及“井”，仍严格锁死 `井主 / 永生换体 / 第13颗坐标 / 守巢者 / 归巢 / 外方 / 牧者`**；星图解锁并实装 `kepler_452b.png` 真球体 |

### 5.3 Batch 3 永久硬性铁律（不可退让）

1. **零占位、零回退、零豆腐块**：合图收口阶段必须确保 `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`ArtRegistry.UNIT_ART_FALLBACKS = {}`、全部新卡/新敌/探索图/动态漫/星图球体均有 `.import` + `.ctex` + `unit_layout.json` 锚点，并通过 `test_ontology_integrity.gd` 全 11 项门禁。
2. **PIL 像素级叠图视觉校验**：每张新战斗底图 `BattleStage.BG_GRID` 与每张新 3/4 可行走地图，**必须**生成临时 PIL 叠图预览并用视觉检查确认所有单位脚底落于甲板、所有出生点/NPC/热点/传送门位于可行走地面且无峡谷/井口悬空，提交前删除全部临时叠图。
3. **非平庸解谜门禁**：禁止在对白或 UI 中泄露字面答案序列（如 `A2/B1/C3`、`3-1-2-0`、`3-2-1`），必须以物理/工程线索 + 耦合约束推导 + 唯一解验证 + 诱饵伪解，并纳入 `test_11_puzzle_anti_triviality_gate`。
4. **多敌错列错行 & 整 50 数值**：所有 ≥2 敌遭遇必须占据不同列且不同行；全部伤害/HP/护盾严格为 ×100 整数且 50 的倍数。
5. **硬件与安全铁律**：严禁在本机启动 GUI Godot 或双击 `.app`（仅跑 `--headless` 导入/测试/编译/模拟/导出，实拍 QA 一律走 `macmini`）；严禁将任何 `.env`、`brz_*` 密钥或 `01-Godot工程/build/` 提交入仓；导出目录始终位于仓库外部（`/Users/lee/Documents/Sembo Games/builds/`）。

---

## 6. 常用无头验证命令

```bash
GODOT=/Users/lee/.local/bin/godot
PROJ="$PWD/01-Godot工程"

# 1) 无头资源导入（0 errors, 0 warnings）
"$GODOT" --headless --path "$PROJ" --import

# 2) 全量 31 套无头测试（Batch 2 终态基线：20,203 断言，0 失败，0 SCRIPT ERROR）
TMP_HOME="$(mktemp -d)"
for t in "$PROJ"/tests/test_*.gd; do
  HOME="$TMP_HOME" "$GODOT" --headless --path "$PROJ" --script "res://tests/$(basename "$t")" || exit 1
done
rm -rf "$TMP_HOME"

# 3) 全脚本编译门禁 & 工程静态完整性校验
"$GODOT" --headless --path "$PROJ" --script \
  "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd" --quit
/usr/bin/python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"

# 4) 全套无头平衡模拟（0 errors）
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=100
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --prologue --trials=20
for flag in --ch03 --ch04 --ch05 --ch06 --ch07 --ch08; do
  "$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- "$flag"
done
```
