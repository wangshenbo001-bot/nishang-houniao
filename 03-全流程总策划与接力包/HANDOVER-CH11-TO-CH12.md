# CH11 → CH12 跨 AI 接力交接文档（2026-12-28）

> 本文档为《逆熵：候鸟》**Batch 3（CH09 K2-18b《深蓝》[正式解封第七元素生化 + `bio_reactor` EP 6→7] + CH10 Kepler-186f《寒岸》+ CH11 Kepler-442b《长庚》[全作首次合法揭示「井」] + 53 张真美术合图与 PIL 像素级贴边校准 + 零回退永久门禁硬化 + `v0.17.0` 双端导出）→ Batch 4（CH12 Kepler-452b《古表》→ CH13 地球《逆潮》[凡恩与井主] → CH14 终章《归巢》）**的跨 AI 接力基准。
> 接手 CH12 前请完整阅读本文；所有文件路径、音色 ID、资产数量、QA 预设名与测试数据均已按仓库实态与无头跑测核验。

---

## 1. Batch 3 进度快照（2026-12-28）

- **上游仓库（只读，严禁直推）**：`https://github.com/wangshenbo001-bot/nishang-houniao`
- **工作 Fork**：`https://github.com/Dm4ever1997/nishang-houniao`
- **当前分支**：`Dm4ever1997/batch3-ch09-ch11`
- **当前已完工主线（CH00–CH11 共 12 章，七元素全解封！）**：
  - 序章《断光》→ CH01 火星《赤沙》→ 7 元素底座 → CH02 金星《熔压》（解锁**气压**）→ CH03 比邻星 b《永昼》（解锁**辐射** + `phase_battery` EP 4→5 + 林砚入队）→ CH04 Tau Ceti e《碎环》→ CH05 蒂加登星 b《灼缘》→ CH06 TRAPPIST-1e《磁暴》（`resonance_capacitor` EP 5→6）→ CH07 LHS 1140 b《高重》（417 右臂本地解封 312 第 6 段 &《六次失败》）→ CH08 TOI-700 d《长夜》（首次合法揭示「第 13 颗被删」）→ **CH09 K2-18b《深蓝》（正式解封第七元素**生化 `biochemical`** + 8 张生化新卡 + `elem_biochemical.png` 落于 `4+3` 切换栏 7 号位 + `bio_reactor` EP 6→7 + 6 格动态漫《深蓝裂隙》）→ CH10 Kepler-186f《寒岸》（寒岸极寒 `cold_shore` + 暖核机制 + 3 热能新卡 + 热泉四阀 256 态唯一解谜 + 6 格动态漫《寒岸孤火》）→ CH11 Kepler-442b《长庚》（长庚潮汐 `long_dusk` + 3 重力新卡 + 三环引力透镜解谜 + 6 格动态漫《长庚古台》+ 312 第 10 段**全作首次合法揭示「井」** + 星图解锁并实装 CH12 `kepler_452b.png` 512×512 真球体）**。
- **质量与回归基线（Stage 3A 实测全绿）**：
  - 无头资源导入：`godot --headless --path 01-Godot工程 --import` → **0 errors, 0 warnings**（全部 53 张 CH09–CH11 真美术完成 `.ctex` 导入）；
  - 全量无头测试：**34/34 套测试脚本 / 27,388 断言，0 失败，0 `SCRIPT ERROR`**（含 `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`ArtRegistry.UNIT_ART_FALLBACKS = {}`、`test_ui_layout.gd` 0 裁切、`test_prologue_worldmap_and_portals.gd` 全 **13 颗解锁星球 `earth`..`kepler_452b`** 默认视角 0 球遮字 / 0 字叠字、`test_09` OTF `cmap` 零豆腐块 + CJK 避头尾折行、`test_10` 全 44 敌人真实 `.ctex` 与 `unit_layout.json` 门禁、`test_11` 全 12 谜题反平庸零剧透门禁）；
  - 全项目编译门禁：`check_scripts_compile.gd`（**138/138 脚本，0 broken**）；
  - 资源路径与场景完整性：`check_godot_project.py`（**0 errors, 0 warnings**，1,589 文件全检）；
  - 无头数值平衡模拟：`sim_runner.gd` 全套件（`--trials=100`、`--prologue --trials=20`、`--ch09`、`--ch10`、`--ch11` 双牌组 Boss 模拟）均 **0 errors**；
  - 资产与音频交付：
    - **53 张全新 CH09–CH11 真美术资产**（CH09 21 张 + CH10 16 张 + CH11 16 张，含 `kepler_186f.png` / `kepler_442b.png` / `kepler_452b.png` 三枚 512×512 RGBA 真球体；0 程序回退、0 占位别名）；
    - **3 首无缝循环环境 BGM**（`k218b_ambient.ogg` / `kepler186_ambient.ogg` / `kepler442_ambient.ogg`）+ 9 个章节专属合成音效；
    - **130 条全新 BreezeBlue 真人感配音**（CH09 48 条 + CH10 40 条 + CH11 42 条，100% 原生 BreezeBlue，0 回退，**0 新增个人槽位**）；
    - **PIL 像素级贴边视觉叠图校准**：3 张战斗底图 `BattleStage.BG_GRID`（`bg_k218b_lab_2d` / `bg_k186_station_2d` / `bg_k442_observatory_2d`）、6 张 3/4 可行走探索图碰撞墙/贴边水崖裂谷/中央投影台障碍（含 `r=15px` 碰撞轮廓与全廊宽 `>= 75px` 验证）/出生点/传送门/NPC/热点、9 个新战斗单位/Boss 精准 `unit_layout.json` 脚底像素锚点与着色器档位（7 机械单位 `anim_profile = 2` 重机甲；`is_mechanical=false` 的 `k218b_biomass` / `boss_d1` 独立 `anim_profile = 5` 有机脉动，3 名 Boss 商业缩放 `1.28`）。

### Batch 3 里程碑交付一览

| 阶段 | 核心交付 |
|---|---|
| Stage 0 蓝图与审计 | 沉淀 `01-Godot工程/docs/CH09_CH11_BATCH3_BLUEPRINT.md`，锁定 53 张美术路径、生化机械 `-25%` 钩子、`no_ground` 浮台规则（生化豁免）、`cold_shore` 不覆写 `cold_snap`、`long_dusk` 不覆写 `heavy_gravity` 与 CH11「井」剧透闸门翻转边界 |
| CH09 K2-18b《深蓝》 | `k218b_sea` / `k218b_lab` 双区、三培养槽 4 档耦合解谜（64 态唯一真解 `(4,1,3)` + 渗透压伪解 `(3,4,2)`）、**第七元素 `biochemical` 正式解封** + 8 生化新卡（`bite` / `corrode` / `blight` / `spore_burst` / `spore_cloud` / `regrow` / `parasite` / `bio_armor`）+ `blight_mat` 菌毯 + `deep_sea` + `no_ground`、有机敌 `k218b_biomass` & Boss `boss_d1`（P1 自愈铺毯 / P2 吸盾 50%）、`bio_loop` 与 `bio_reactor`（**EP 6→7**）、312 第 8 段 + 6 格动态漫《深蓝裂隙》、`k218b_ambient.ogg`、48 条配音、21 张真资产（含 `kepler_186f.png`） |
| CH10 Kepler-186f《寒岸》 | `k186_coast` / `k186_station` 双区、热泉四阀 4 档耦合解谜（256 态唯一真解 `(3,1,4,2)` + 三绿溢出伪解 `(4,1,3,1)`）、3 热能新卡（`warm_core` / `steam_burst` / `frostburn`）+ `cold_shore` / `hyper_cold_shore`、全机械敌 + Boss `boss_furnace`（P1 铺火叠盾 / P2 切 `heatwave` 引爆残火）、312 第 9 段 + 6 格动态漫《寒岸孤火》、`kepler186_ambient.ogg`、40 条配音、16 张真资产（含 `kepler_442b.png`） |
| CH11 Kepler-442b《长庚》 | `k442_plateau` / `k442_observatory` 双区、引力透镜三环 4 档解谜（64 态唯一真解 `(3,1,4)` + 双绿切变诱饵 `(2,2,3)` & `(1,3,2)`）、3 重力新卡（`tidal_lash` / `gravity_crush` / `long_gate`）+ `long_dusk` / `hyper_long_dusk`、全机械敌 + Boss `boss_k11`（P1 观测锁定 / P2 双井潮汐拉拽）、**312 第 10 段首次合法揭示「多了一口井」** + 6 格动态漫《长庚古台》、`kepler442_ambient.ogg`、42 条配音、16 张真资产（含 `kepler_452b.png`） |
| Stage 3A 合图校准与双端发布 | 合并 3 路真美术分支（53 图 + 53 `.import` + 3 清单）、PIL 贴边校准 9 单位包围盒与 3 战斗底图 + 6 探索图（含 `r=15px` 轮廓与全通廊宽度检验）、清空 `PENDING_STAGE3_ART` 与 `PENDING_STAGE3_ENEMIES`、移除所有临时回退/别名、扩展 13 球体星图零遮挡门禁、通过 34/34 全测并完成 `v0.17.0` macOS/Windows 双端导出与 `.pck`/`.exe` 二进制核验 |

---

## 2. 三大游戏本体论底座与分章剧透红线（CH11→CH14 现状）

所有章节继续严格以 `01-Godot工程/data/ontology/` 为单一真相源，由 `OntologyRegistry`（`01-Godot工程/src/core/ontology_registry.gd`）与 `test_ontology_integrity.gd`（**11 项检查 / 6,297 断言**）自动强制门禁：

| 本体组件 | 路径 | Batch 3 完结态 |
|---|---|---|
| 人物与剧透本体 | `01-Godot工程/data/ontology/crew_lore_graph.json` | 10 位核心角色正史（含 Phase 0-B 定稿 `voice_id`、林砚硬科幻生存铁律）、CH00–CH11 世界观铁律、四级分章剧透闸门（CH11 首次合法解锁「井」，CH12/CH13 仍严格锁死）与伏笔账本 |
| 战斗协同本体 | `01-Godot工程/data/ontology/combat_synergy_tags.json` | 43 规范 `tags`、22 天气协同边、Boss 破局档案与 `ch02`..`ch11` 备战指引；100% 卡牌（103）/ 模块（25）/ 天气（22+22）/ 敌人（44）全覆盖 |
| 章节声明模板 | `01-Godot工程/data/ontology/chapter_templates.json` | 覆盖 `ch00`..`ch11` 共 12 章声明式清单，**0 待补美术、0 待补敌人**，CH12 直接复制 `ch11` 条目扩展 |

### 四级分章剧透闸门现状（Batch 4 逐章解锁规则！）

| Gate ID | 解锁章 | 当前状态（CH11 完结后） | Batch 4 解锁与边界注意 |
|---|---:|---|---|
| `ch08` | **CH08** | **已合法解锁** | 允许提及「档案原有 13 颗、第 13 颗被删掉」 |
| `ch11` | **CH11** | **已于 CH11 合法解锁** | CH11（312 第 10 段）已首次合法提及「家和你们之间，多了一口井」；CH00–CH10 仍严格拦截「井」 |
| `ch12` | **CH12** | **当前严格锁死 → CH12 合法解锁** | `井主`、`永生换体`、`相位迁移`、`换体`、`第13颗坐标`、`第十三颗坐标`、`守巢者` 以及 `牧者 / 外方 / 保留地` 将在 **CH12 Kepler-452b《古表》**（12 格真相动态漫）起合法解封；**但 CH12 内仍严禁泄露第 13 颗完整坐标与「归巢」之名！** |
| `ch13` | **CH13** | **当前严格锁死 → CH13 合法解锁** | `归巢`、`隐藏之王`、`凡恩永生`、`每任王都是凡恩`、`凡恩与井主交易`、`凡恩亲口承认` 严格锁至 **CH13 地球《逆潮》**（凡恩王座厅长对话 & 击败天幕·牧者后首次合法解封第 13 颗「归巢」完整坐标！） |
| 永久禁词 | 永不解锁 | **全程锁死** | `先遣队 / 第一批 / 哈尔登 / 沃斯 / 名单受害者 / 外星人 / 外星文明 / 圈养` + 5 颗天然卫星（`木卫二 / 土卫六 / 木卫一 / 土卫二 / 海卫一`）；**注意**：CH12 细案提到“外方”，请继续使用 `外方 / 井主 / 牧者`，避免违禁词 `外星人 / 外星文明 / 圈养` 触发永久禁词门禁 |

---

## 3. BreezeBlue 活跃音色注册表（个人槽位 `12/20`，空余 `8` 槽位 · 0 密钥入仓）

> **槽位明细（`12/20`）**：**8 个 Phase 0-B 肖像对齐重构新音色** + **4 个原版保留槽位**（游戏内 `417` / `418` / `旁白` 原版 3 枚 + 账号既有历史槽位 `voc_k79pk9pgb7z8` 1 枚）。
> **Batch 4 槽位守则**：当前仍留有整整 **`8` 个空位**，足以在 CH12–CH14 为「井主 / 天幕·牧者」与「守巢者」各申请 1 枚非人/古老独占音色（预计收官 `14/20`，仍余 6 位）；杂兵/回收机兵通讯严禁占用个人槽位。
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

## 4. CH09 / CH10 / CH11 完整 `CARD_ROGUE_PROLOGUE_STAGE` QA 预设清单（共 21 个）

> 用于 `macmini` Metal GPU 实拍 QA（`CARD_ROGUE_PROLOGUE_STAGE=<preset>`）。全部 21 个 CH09–CH11 预设均已预置前序章教学已读，3 个 S4 预设均落于结算台旁可行走甲板 `(1335, 645)`、调用 `camera.reset_smoothing()` 并立即弹出 S4 抉择对白。

| 章节 | 预设名（7/章） | 跳转目标与验收焦点 |
|---|---|---|
| **CH09**<br>K2-18b<br>《深蓝》 | `k218b_comic` | 6 格动态漫 `k218b_split`《深蓝裂隙》（8 条原生配音 + 旧队分裂 + 312 全息） |
| | `k218b_sea` | S1 漂浮前哨外环（纯全海洋零陆地、木栈桥+钢桥贴边碰撞、大气采样桅、船员节点） |
| | `k218b_lab` | S2/S3 水下耐压培养舱（三玻璃培养槽、弧形海底窗、中央终端与 Boss 甲板） |
| | `k218b_puzzle` | 三培养槽 4 档耦合解谜 UI（唯一真解 `(4,1,3)` → 正式解封第七元素生化！） |
| | `k218b_battle_diver` | S1 强制战 `D9-01`（深海潜航机×2 错列错行 + `deep_sea` + `no_ground` + `bg_k218b_lab_2d` 贴地网格） |
| | `k218b_boss_d1` | Boss 战 `D9-BOSS`（深海主机 `boss_d1` 1.28× 比例 + `anim_profile=5` 有机脉动 + 7 元素栏键 `7` `elem_biochemical.png`） |
| | `k218b_s4` | S4 航线结算台旁 `(1335, 645)` 即时弹窗（12% 宜居度、`bio_reactor` EP 6→7、解锁 `kepler_186f`） |
| **CH10**<br>Kepler-186f<br>《寒岸》 | `kepler186_comic` | 6 格入章动态漫 `kepler186_arrival`《寒岸孤火》（6 条原生配音 + 冰崖黑海孤火） |
| | `kepler186_coast` | S1 寒岸冰原栈道（冻岩铁板停泊坪、单跨钢栈桥+观测凸台、旧热力站露台与保温巨闸） |
| | `kepler186_station` | S2/S3 旧热力站回路室（四组铸铁蒸汽阀、红热锅炉、冷备份铁柜与船员节点） |
| | `kepler186_puzzle` | 热泉四阀 4 档耦合解谜 UI（256 态唯一真解 `(3,1,4,2)` + Reset） |
| | `kepler186_battle_guard` | S1 强制战 `K10-01`（寒岸守卫×2 + `cold_shore` 热减半/暖核机制 + `bg_k186_station_2d` 贴地网格） |
| | `kepler186_boss_furnace` | Boss 战 `K10-BOSS`（寒岸守炉者 `boss_furnace` 1.28× 比例 + 重机甲着色器 + P2 切 `heatwave` 引爆残火） |
| | `kepler186_s4` | S4 航线结算台旁 `(1335, 645)` 即时弹窗（22% 宜居度、EP=7 继承、解锁 `kepler_442b`） |
| **CH11**<br>Kepler-442b<br>《长庚》 | `kepler442_comic` | 6 格入章动态漫 `kepler442_arrival`《长庚古台》（6 条原生配音 + 12 人初航剪影 + 古铜第 12 星） |
| | `kepler442_plateau` | S1 长庚高原外垣（南北双悬索桥环路、贴边固体潮裂谷障碍、测绘桅台地、观测台穹顶主闸） |
| | `kepler442_observatory` | S2/S3 环形引力观测台（三座同心青铜透镜环、八角全息圆台贴边绕行、312 第 10 段首次合法提及「井」） |
| | `kepler442_puzzle` | 引力透镜三环 4 档解谜 UI（64 态唯一真解 `(3,1,4)` + 双绿诱饵 + Reset） |
| | `kepler442_battle_guard` | S1 强制战 `K11-01`（长庚守卫×2 + `long_dusk` 奇偶回合潮汐推拉 + `bg_k442_observatory_2d` 贴地网格） |
| | `kepler442_boss_k11` | Boss 战 `K11-BOSS`（长庚台 `boss_k11` 1.28× 比例 + 重机甲着色器 + P2 双重力井拉拽） |
| | `kepler442_s4` | S4 航线结算台旁 `(1335, 645)` 即时弹窗（26% 宜居度、EP=7 继承、解锁 `kepler_452b`） |

---

## 5. Batch 4 执行指南：CH12 → CH13 → CH14（收官三部曲！）

### 5.1 必读起点顺序（路径相对 `03-全流程总策划与接力包/`）

1. [`START-HERE.md`](START-HERE.md) & [`HANDOVER-CH11-TO-CH12.md`](HANDOVER-CH11-TO-CH12.md)（本文）
2. [`../01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md`](../01-Godot工程/docs/ONTOLOGY_AUTHORING_GUIDE.md)（三大本体 5 步标准接入法）
3. [`01-MASTER-ARC.md`](01-MASTER-ARC.md) & [`SKILL.md`](SKILL.md)
4. Batch 4 收官三章权威细案：
   - **CH12 Kepler-452b《古表》**（真相章 / 12 格动态漫 / EP 7→8）：[`02-CHAPTERS/CH12-KEPLER-452B.md`](02-CHAPTERS/CH12-KEPLER-452B.md)
   - **CH13 地球《逆潮》**（终局章 / 凡恩·王 & 天幕·牧者双 Boss / 10 格动态漫）：[`02-CHAPTERS/CH13-EARTH-FINAL.md`](02-CHAPTERS/CH13-EARTH-FINAL.md)
   - **CH14 归巢《候鸟》**（真结局章 / 守巢者试炼 / 万人迁徙 8 格动态漫 / 真结局字幕）：[`02-CHAPTERS/CH14-HOMECOMING.md`](02-CHAPTERS/CH14-HOMECOMING.md)
5. 参考前批蓝图与真美术规范：`01-Godot工程/docs/CH09_CH11_BATCH3_BLUEPRINT.md`、`CH09_ART_MANIFEST.md`、`CH10_ART_MANIFEST.md`、`CH11_ART_MANIFEST.md`。

### 5.2 Batch 4 三章关键里程碑与机械/叙事边界

| 章节 / 星球 | 时间与宜居度 | 主元素 & 重大解锁 | 关键机制 / 谜题 / Boss | 叙事与剧透边界 |
|---|---|---|---|---|
| **CH12**<br>Kepler-452b<br>《古表》 | 新历 403 年冬<br>宜居度 **33%**（被井污染，不能留下） | 主元素 **重力**（七元素全开）<br>章末发 `phase_sink`（**EP 7 → 8**） | `k452_plain` / `k452_well`、古日 `ancient_sun` + 3 新卡（`phase_anchor` / `ancient_sun` / `quiet_star`）、**相位井七元素解析谜题**、Boss `boss_p12` 初航之锚 P-12、**必做 12 格真相动态漫**、BGM `kepler452_ambient` + `van_theme` | **正式解封 `ch12` 剧透闸门**（井主 / 凡恩交易 / 永生换体 / 相位迁移 / 312 账本第 11 段）；**仍严禁提前给出第 13 颗完整坐标与「归巢」之名**；章末回航地球（不直接去第 13 颗！） |
| **CH13**<br>地球<br>《逆潮》 | 新历 404 年春<br>夜城终局 | **七元素全开**<br>EP 维持 **8** | `earth_return` / `earth_tower` / `earth_receiver` 三区、`night_city` + `solar_wind` + 2 新卡（`inverse_entropy` / `sunrise`）、**接收层三节点谜题**、**双 Boss：`凡恩·王`（强制逆熵脉冲打断换体）→ `天幕·牧者`（井主投影，七系轮换弱点）**、**必做 10 格动态漫**、BGM `earth_final_ambient` + `van_theme` | **正式解封 `ch13` 剧透闸门**（凡恩亲口承认 312 之死、418 点破顾长明真名、击败牧者后天幕破开太阳归来、首次合法揭示第 13 颗「归巢」完整坐标！） |
| **CH14**<br>第 13 颗「归巢」<br>《候鸟》 | 新历 404 年夏<br>完美宜居（逆熵静区） | **七元素全开**<br>EP 维持 **8** | `home_coast` / `home_tower`、归巢静区天气 `homecoming`（全系 ×125%、切态 0、相变红利 ×1.5）+ 3 终章卡（`all_hands` / `homecoming` / `nest`）、**迁徙信标谜题**、试炼 Boss `守巢者`（选「所有人/名字/把门打开」）、**必做 8 格终章动态漫**、`homecoming_theme` + `ending_migrant` 真结局字幕 | **真结局「候鸟」**：带所有人走（绝不做“只有 30 人走”的坏结局、绝不杀死 417）；终句「候鸟不是找到了一块陆地。它们是学会了把整片天空带在身上。」 |

### 5.3 Batch 4 永久硬性铁律（不可退让）

1. **零占位、零回退、零豆腐块**：合图收口阶段必须确保 `PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`ArtRegistry.UNIT_ART_FALLBACKS = {}`、全部新卡/新敌/探索图/动态漫/星图球体均有 `.import` + `.ctex` + `unit_layout.json` 锚点，并通过 `test_ontology_integrity.gd` 全 11 项门禁。
2. **PIL 像素级贴边叠图视觉校验**：每张新战斗底图 `BattleStage.BG_GRID` 与每张新 3/4 可行走地图，**必须**生成临时 PIL 叠图预览（含 `r=15px` 碰撞轮廓与通廊宽度校验）并用 `read_file` 视觉确认所有单位脚底落于甲板、所有出生点/NPC/热点/传送门位于可行走地面且零悬空，提交前删除全部临时叠图。
3. **非平庸解谜门禁**：严禁在对白或 UI 中泄露字面答案序列，必须以物理/工程线索 + 耦合约束推导 + 唯一解验证 + 诱饵伪解，并纳入 `test_11_puzzle_anti_triviality_gate`。
4. **多敌错列错行 & 整 50 数值**：所有 ≥2 敌遭遇必须占据不同列且不同行；全部伤害/HP/护盾严格为 ×100 整数且 50 的倍数。
5. **硬件与安全铁律**：严禁在本机启动 GUI Godot 或双击 `.app`（仅跑 `--headless` 导入/测试/编译/模拟/导出，实拍 QA 一律走 `macmini`）；严禁将任何 `.env`、`brz_*` 密钥或 `01-Godot工程/build/` 提交入仓；导出目录始终位于仓库外部（`/Users/lee/Documents/Sembo Games/builds/`）。

---

## 6. 常用无头验证命令

```bash
GODOT=/Users/lee/.local/bin/godot
PROJ="$PWD/01-Godot工程"

# 1) 无头资源导入（0 errors, 0 warnings）
"$GODOT" --headless --path "$PROJ" --import

# 2) 全量 34 套无头测试（Batch 3 终态基线：27,388 断言，0 失败，0 SCRIPT ERROR）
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
for flag in --ch03 --ch04 --ch05 --ch06 --ch07 --ch08 --ch09 --ch10 --ch11; do
  "$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- "$flag"
done
```
