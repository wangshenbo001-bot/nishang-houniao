# 《逆熵：候鸟》`v1.0.0` 全作完结交付与总控交接文档（2026-12-28）

> 本文档为《逆熵：候鸟》**全作完结版 `v1.0.0`（CH00 序章《断光》→ CH14 终章《候鸟》完整 15 章）**的权威交付基准。
> 涵盖全 15 章主线、7 元素完整体系（`4+3`）、EP `4→8`（含 `entropy_expander` 最高 `9`）成长曲线、五级分章剧透闸门、三大游戏本体论底座、多结局与 8 人船员完整尾声（含林砚 / E-04）、BreezeBlue 活跃 `13/20` 个人音色注册表、全作 119 个 `CARD_ROGUE_PROLOGUE_STAGE` QA 预设（含 Batch 4 全部 23 个预设）及全量无头验收命令。所有数值、文件路径、音色 ID、断言计数均已按仓库实态与无头跑测逐项核验。

---

## 1. `v1.0.0` 全作完结质量快照（2026-12-28）

- **上游仓库（只读，严禁直推）**：`https://github.com/wangshenbo001-bot/nishang-houniao`
- **工作 Fork**：`https://github.com/Dm4ever1997/nishang-houniao`
- **主线覆盖**：**CH00–CH14 共 15 章全作完结**，36 个可行走 3/4 区域、48 场战斗遭遇、411 段主支线对白、16 部全配音动态漫、15 首循环 BGM（`.ogg`）、111 张卡牌、52 名敌人与 Boss、25 件模块、26+26 组天气与超频、971 条清单配音（其中 930 条原生 BreezeBlue，Batch 2–4 新增对白与动态漫 100% 原生 BreezeBlue 零回退）。
- **全量无头门禁（100% 全绿）**：
  - 无头资源导入：`godot --headless --path 01-Godot工程 --import` → **0 errors, 0 warnings**；
  - 全量无头测试：**37/37 套测试脚本 / 33,908 断言，0 失败，0 `SCRIPT ERROR`**；
  - 全项目脚本编译：`check_scripts_compile.gd` → **152/152 脚本，0 broken**；
  - 静态资源与场景完整性：`check_godot_project.py` → **0 errors, 0 warnings**（1,845 文件全检）；
  - 无头平衡模拟：`sim_runner.gd` 全套（`--trials=100`、`--prologue --trials=20`、`--ch12`、`--ch13`、`--ch14`）→ **0 errors**；
  - 零回退与零占位永久门禁：`PENDING_STAGE3_ART = []`、`PENDING_STAGE3_ENEMIES = []`、`ArtRegistry.UNIT_ART_FALLBACKS = {}`、全 16 部动态漫零 `bg_fallback`、全 14 颗星图星球（`earth` .. `guichao`）512×512 RGBA 真球体 0 球遮字 / 0 字叠字、全 52 敌人真实 `.ctex` + `unit_layout.json` 脚底锚点、全 111 卡牌 0 裁切 / 0 孤立句号 / 0 折断 `%`、全 CH00–CH14 战斗开场提示 `<=880px` 0 溢出、全 15 个互动谜题反平庸零剧透。

---

## 2. 全作 15 章总览（CH00–CH14）、七元素（`4+3`）与 EP 成长（`4→8` / 最高 `9`）

### 2.1 七元素体系（`4+3` 全解封）

| 栏位 | 元素 ID | 中文名 | 解锁节点 | 核心战斗定位 |
|---:|---|---|---|---|
| 1 | `kinetic` | 动能 | 序章初始（基础 4 系） | 位移推拉、撞墙碰撞、高机动控场 |
| 2 | `thermal` | 热能 | 序章初始（基础 4 系） | 点燃持续灼烧、热浪引爆、暖核抗寒 |
| 3 | `gravity` | 重力 | 序章初始（基础 4 系） | 重力井控格、坍缩叠伤、潮汐锚定 |
| 4 | `electromagnetic` | 电磁 | CH01 火星（基础 4 系） | 电荷叠层、过载放电、干扰场压制 |
| 5 | `pressure` | 气压 | **CH02 金星《熔压》** | 承压叠甲、泄压爆发、抵御 92 bar 高压 |
| 6 | `radiation` | 辐射 | **CH03 比邻星 b《永昼》** | 污染无视护盾、裂变引爆（机械敌减半） |
| 7 | `biochemical` | 生化 | **CH09 K2-18b《深蓝》** | 菌毯 `blight_mat`、寄生续航、豁免 `no_ground` 浮台限制 |

### 2.2 EP 永久上限成长（`4 → 8`，含 `entropy_expander` 最高 `9`）

| 阶段 | 永久 EP 模块 | 触发章 / 条件 | EP 上限 |
|---|---|---|---:|
| 初始 | — | CH00 序章 – CH02 金星 | **4** |
| 第 1 次升级 | `phase_battery`（相位蓄电池） | CH03 比邻星 b 终章结算 | **5** |
| 第 2 次升级 | `resonance_capacitor`（共振电容） | CH06 TRAPPIST-1e 终章结算 | **6** |
| 第 3 次升级 | `bio_reactor`（生化反应芯） | CH09 K2-18b 终章结算 | **7** |
| 第 4 次升级 | `phase_sink`（相位汇流器） | CH12 Kepler-452b 终章回航结算 | **8** |
| 极限构筑上限 | + `entropy_expander`（逆熵扩容模组） | CH12–CH14 同时装配全部 4 件永久 EP 模块 + 扩容模组 | **9** |

### 2.3 CH00–CH14 全 15 章里程碑一览

| 章节 | 星球 / 地点 | 历年 | 宜居度 / 定位 | 区域 | 核心谜题 | 章节 Boss | 关键剧情与系统交付 |
|---|---|---|---|---|---|---|---|
| **CH00** | 地球·夜城《断光》 | 新历 400 年 | 启程序章 | `p1_pipe`..`p6_launch`（6 区） | 接线盒 / 港口终端 | `B04` 凡恩清道机群（生存 8T） | 417/418/312 线索板、K-7 突围升空、开场+启程 2 部动态漫 |
| **CH01** | 火星《赤沙》 | 新历 400 年 | 0%（电磁启蒙） | `m1_utopia` / `m2_valles` / `m3_polar` | 齿轮/进气/冻冰/断桥 4 选谜 | `boss_mars_seeder` 火星播种机 | 解锁电磁/技能树/工作台/星图、18 格《火星前奏》 |
| **CH02** | 金星《熔压》 | 新历 400 年 | 0%（气压解封） | `venus_cloud` / `venus_anchor` | 三阀泄压 `(3,1,2)` | `boss_a1` 锚站主机 A-1 | 解封第 5 元素**气压**、零活人铁律、E-04 线索埋设 |
| **CH03** | 比邻星 b《永昼》 | 新历 401 年 | 0%（辐射解封） | `proxima_term` / `proxima_base` | 反射镜阵 `(3,2,1)` | `boss_b1` 永昼哨塔 B-1 | 解封第 6 元素**辐射**、`phase_battery` **EP 4→5**、**林砚（E-04）低温舱获救入队** |
| **CH04** | Tau Ceti e《碎环》 | 新历 401 年 | 4% | `tauceti_ring` / `tauceti_surface` | 弹道偏导 `(3,2,4)` | `boss_c1` 碎环清障机 C-1 | 碎屑场与碰撞流强化、船员弧光推进 |
| **CH05** | 蒂加登星 b《灼缘》 | 新历 401 年 | 7% | `teegarden_hot` / `teegarden_station` | 热交换回路 `(4,3,2)` | `boss_t1` 灼缘热站 T-1 | 潮汐热浪与热能连段深化 |
| **CH06** | TRAPPIST-1e《磁暴》 | 新历 402 年 | 8% | `trappist_plain` / `trappist_relay` | 磁层天线 `(3,4,2)` | `boss_e1` 磁层中继 E-1 | `resonance_capacitor` **EP 5→6**、强电磁蓄力体系 |
| **CH07** | LHS 1140 b《高重》 | 新历 402 年 | 9% | `lhs_canyon` / `lhs_mine` | 配重升降 `(4,2,3)` | `boss_l1` 深矿主机 L-1 | 417 右臂解封 312 第 6 段 & 6 格动态漫《六次失败》 |
| **CH08** | TOI-700 d《长夜》 | 新历 402 年 | 11% | `toi700_night` / `toi700_tower` | 风带桨叶 `(2,4,3)` | `boss_n1` 风带主塔 N-1 | **首次合法揭示「星表原有 13 颗，第 13 颗被删」** |
| **CH09** | K2-18b《深蓝》 | 新历 403 年 | 12% | `k218b_sea` / `k218b_lab` | 三培养槽 `(4,1,3)` | `boss_d1` 深海主机 D-1 | **正式解封第 7 元素生化**、`bio_reactor` **EP 6→7**、6 格《深蓝裂隙》 |
| **CH10** | Kepler-186f《寒岸》 | 新历 403 年 | 22% | `k186_coast` / `k186_station` | 热泉四阀 `(3,1,4,2)` | `boss_furnace` 寒岸守炉者 | 寒岸暖核机制、6 格《寒岸孤火》 |
| **CH11** | Kepler-442b《长庚》 | 新历 403 年 | 26% | `k442_plateau` / `k442_observatory` | 引力透镜三环 `(3,1,4)` | `boss_k11` 长庚台 K-11 | **312 第 10 段全作首次合法揭示「多了一口井」**、6 格《长庚古台》 |
| **CH12** | Kepler-452b《古表》 | 新历 403 年冬 | 33%（不可留） | `k452_plain` / `k452_well` | 相位井四通道 `(2,4,1,3)` | `boss_p12` 初航之锚 P-12 | **首次合法揭示井主/换体/相位迁移/第 13 颗残缺坐标**、312 第 11 段原话、6 格《古表真相》、《古表的梦》短结局 + `phase_sink` **EP 7→8** 回航地球 |
| **CH13** | 地球重返《逆潮》 | 新历 404 年春 | 夜城决战 | `earth_return` / `earth_tower` / `earth_receiver` | 接收层三节点 `(2,3,4)` | `boss_fann` 凡恩·王（双轨零软锁打断）→ `boss_shepherd` 天幕·牧者（7 系轮换弱点） | **首次合法揭示隐藏之王/凡恩永生与顾长明真名**、王座厅 20 句大辩论、312 最终遗言、破开天幕迎来太阳、6 格《逆潮》、凡恩命运抉择（`witness_sun` / `let_fall`）、解锁星图第 14 节点「第 13 颗」 |
| **CH14** | 第 13 颗「归巢」《候鸟》 | 新历 404 年夏 | **100%（逆熵静区）** | `home_coast` / `home_tower` | 迁徙信标三环 `(4,3,1)` | `boss_keeper` 守巢者（七系观测试炼 + 门槛问答） | **首次合法正名「归巢」与「守巢者」**、归巢静区天气（全系 ×125%、0 切态、相变 ×2）、6 格《候鸟归巢》、`GrandFinaleOverlay` 真结局与 **8 人船员完整尾声** + 制作致谢 + 返回标题 |

---

## 3. 五级分章剧透闸门与三大游戏本体论底座

全作单一真相源位于 `01-Godot工程/data/ontology/`，由 `OntologyRegistry` 与 `test_ontology_integrity.gd`（**11 项检查 / 9,131 断言**）强制守门：

| 本体文件 | 终态覆盖 |
|---|---|
| `01-Godot工程/data/ontology/crew_lore_graph.json` | 10 位核心角色正史 + 敌对实体 `well_master`（`voc_hbnv799kc7bz`）+ 林砚硬科幻生存铁律 + **五级分章剧透闸门** + 全部伏笔账本均标为 `paid_off` |
| `01-Godot工程/data/ontology/combat_synergy_tags.json` | 44 规范 `tags`、26 天气协同边、全 14 章 Boss 破局档案与 `ch02`..`ch14` 备战指引；100% 卡牌（111）/ 模块（25）/ 天气（26+26）/ 敌人（52）全覆盖 |
| `01-Godot工程/data/ontology/chapter_templates.json` | 覆盖 `ch00`..`ch14` 全 15 章声明式清单，**0 待补美术、0 待补敌人** |

### 五级分章剧透闸门（永久生效）

| 级别 | Gate ID | 合法解锁章 | 管控内容 |
|---:|---|---:|---|
| 1 | `ch08` | **CH08** | 「原有十三颗 / 第十三颗被删」 |
| 2 | `ch11` | **CH11** | 「井」（非矿井/通风井/重力井/地热钻井等白名单复合词） |
| 3 | `ch12` | **CH12** | 「井主 / 永生换体 / 相位迁移 / 第 13 颗坐标 / 外方 / 牧者 / 保留地」 |
| 4 | `ch13` | **CH13** | 「隐藏之王 / 凡恩永生 / 每任王都是凡恩 / 凡恩与井主交易 / 凡恩亲口承认」 |
| 5 | `ch14` | **CH14** | 「归巢 / 守巢者」（星图在 `ch14_guichao_named` 前仅显示反剧透名「第 13 颗」） |
| — | 永久禁词 | 永不解锁 | `先遣队 / 第一批 / 哈尔登 / 沃斯 / 名单受害者 / 外星人 / 外星文明 / 圈养` 及 5 颗天然卫星 |

---

## 4. 多结局、凡恩延续分支与 8 人船员完整尾声

- **途中短结局（非锁死）**：各候选星 S4 抉择台（含 CH12 33% 短结局「古表的梦」）均可观看短结局卡后返回抉择继续主线，零软锁。
- **CH13 凡恩命运延续（`ch13_fann_fate`）**：
  - `witness_sun`（留他活看日出）：CH14 终局与 `GrandFinaleOverlay` 延续显示凡恩独自站在迁徙巨门外侧遥望人们穿过巨门；
  - `let_fall`（任其坠落）：CH14 终局与 `GrandFinaleOverlay` 延续显示纪念石旁的一张空椅子与旧外套。
- **全名册完美标记（`all_names_complete`）**：集齐序章全部 12 条线索并完成可选战（`O01` / `O02` / `K12-O1` / `E13-O1`）后点亮金字完整名册。
- **真结局《候鸟》8 人船员完整尾声（`GrandFinaleOverlay`，全员 8 条原生 BreezeBlue 配音）**：
  1. **417** — 卸下编号与重负，站在真实阳光与海岸微风中；
  2. **418** — 在迁徙门旁把《名字簿》从顾长明念到最后一人；
  3. **老陈（陈守义）** — 在归巢海岸开建第一座新船坞与净水塔；
  4. **托马** — 放下安保警棍，带人筑起新聚落防风堤；
  5. **伊内斯** — 用白树林下的温热黑土种下第一批真正晒到太阳的麦穗；
  6. **苗岚** — 确认 417 右臂核心波形在逆熵静区彻底归于平稳，筹建海岸诊所；
  7. **7** — 将历代被划掉的编号全部接入守巢者塔公共碑林，永不再被抹除；
  8. **林砚（E-04）** — 结束七个日历年的低温舱孤守，在归巢白树林边签下全作第一份 **100% 宜居** 勘测总档。

---

## 5. BreezeBlue 活跃个人音色注册表（`13/20` 槽位 · ZERO API Keys）

> **槽位明细（`13/20`，空余 `7` 槽位）**：**8 个肖像对齐重构船员/反派音色** + **1 个 CH13 井主独占音色（`voc_hbnv799kc7bz`）** + **4 个原版保留槽位**（`417` / `418` / `旁白` 原版 3 枚 + 账号既有历史槽位 `voc_k79pk9pgb7z8` 1 枚）。
> **安全铁律**：仓库、代码与本文档严禁存放任何 API Key、`brz_*` 或 `.env`；合成脚本 `01-Godot工程/tools/voice/generate_voice_breeze.py` 仅从运行时环境变量 `BREEZE_API_KEY` 读取密钥。

| 内部 key | 角色 / 路由 speaker | BreezeBlue 音色名 | `voice_id` | 分组（13/20） | Speed | Pitch | 声学定位 |
|---|---|---|---|---|---:|---:|---|
| `hero` | `417` | 男主·417 | `voc_548ttgz4v6pd` | 原版保留 (1/4) | `0.94` | `0.97` | 疲惫寡言 17–20 岁少年（~121 Hz） |
| `guide` | `418` / `418（通讯器）` | 女主·418 | `voc_rw3gy8k6ea72` | 原版保留 (2/4) | `0.97` | `0.98` | 冷静专注 17–20 岁少女导航员（~211 Hz） |
| `narr` | `旁白` / `系统` / `逆熵核心` / `守巢者` / 终端 AI | 夜城旁白·男声 | `voc_dbcqe5r7ua5a` | 原版保留 (3/4) | `0.95` | `0.97` | 沉稳疲惫叙事男声（~105 Hz） |
| *(账号历史槽位)* | *(非本工程使用，切勿删除)* | `feiyu-friend2-sweet` | `voc_k79pk9pgb7z8` | 原版保留 (4/4) | — | — | 账号既有历史槽位，零触碰 |
| `chen` | `老陈` | 老陈·陈守义 | `voc_mvhtw9vnmsz8` | 肖像重构 (1/8) | `0.93` | `1.00` | 62 岁白发修船工，低沉厚实烟嗓 |
| `toma` | `托马` | 托马·机械师 | `voc_fknycf4tmgsc` | 肖像重构 (2/8) | `0.96` | `1.00` | 35 岁刀疤前安保，硬朗干燥中低男声 |
| `ines` | `伊内斯` | 伊内斯·厨娘 | `voc_gfnujayzu94r` | 肖像重构 (3/8) | `0.96` | `1.00` | 55 岁白发厨娘，浑厚温暖女中低音 |
| `miao` | `苗岚` | 苗岚·医生 | `voc_vbgpgayg9rmb` | 肖像重构 (4/8) | `0.96` | `1.00` | 35 岁短发眼镜女医生，清冷稳重女中音 |
| `seven` | `7` | 七·黑客少年 | `voc_dmygncacknrm` | 肖像重构 (5/8) | `1.02` | `1.00` | 19 岁街头男黑客，清朗敏锐青年男声 |
| `v312` | `312` / `312（旧录音）` / `顾长明` | 三一二·顾长明 | `voc_37rfhedn863n` | 肖像重构 (6/8) | `0.93` | `1.00` | 42 岁儒雅工程师父亲，温和疲惫中低男声 |
| `fann` | `凡恩` / `凡恩（通讯器）` | 凡恩·隐藏之王 | `voc_z62npu3sytxz` | 肖像重构 (7/8) | `0.94` | `1.00` | 48 岁银鬓执政官，深沉光滑贵族男低中音 |
| `linyan` | `林砚` / `E-04` | 林砚·勘测员 | `voc_mbxnyzdjwqv9` | 肖像重构 (8/8) | `0.96` | `1.00` | 28 岁地质勘测员，清澈干练青年男中音 |
| `well_master` | `井主` / `天幕·牧者` | 井主·天幕牧者 | `voc_hbnv799kc7bz` | **CH13 独占 (13/20)** | `0.88` | `0.91` | 非人低频共鸣跨星系主宰投影 |

- **非独占中文公共预设（杂兵 / 回收机兵通讯，不占个人槽位）**：`translator` / `recycler`（`voc_cc9mhfrqw4z2`）、`xiangnong`（`voc_b86bfwct4cjn`）。

---

## 6. 全作 `CARD_ROGUE_PROLOGUE_STAGE` QA 预设全表（CH00–CH14 共 119 个）

### 6.1 Batch 4 收官三章全部 23 个预设（CH12 × 7 + CH13 × 9 + CH14 × 7）

| 章节 | 预设名 | 跳转目标与验收焦点 |
|---|---|---|
| **CH12** (7)<br>Kepler-452b《古表》 | `kepler452_comic` | 6 格真相动态漫 `k452_truth`《古表真相》（12 句原声）→ 自动过渡 `k452_well` |
| | `kepler452_plain` | S1 古表平原（十二空铁椅 / 坠毁旧登陆舱 / 测绘桅 / 古道石闸贴边碰撞） |
| | `kepler452_well` | S2/S3 相位井外环（四座青铜谐波轮廊道 + 巨型相位井护栏贴边防跌落） |
| | `kepler452_puzzle` | 相位井四通道 4 档耦合解谜 UI（256 态唯一真解 `(2,4,1,3)` + 原子 `第1次` + Reset） |
| | `kepler452_battle_guard` | S1 强制战 `K12-01`（初航守卫×2 + `ancient_sun` + `bg_k452_well_2d` 贴地网格） |
| | `kepler452_boss_p12` | Boss 战 `K12-BOSS`（初航之锚 `boss_p12` 1.28× 比例 + 重机甲着色器 + 两阶段锚定/解锚） |
| | `kepler452_s4` | S4 航线抉择台旁 `(1615, 485)` 东侧日晷台面 + `camera.reset_smoothing()` 即时弹窗（33% / `phase_sink` EP 7→8） |
| **CH13** (9)<br>地球重返《逆潮》 | `earth_comic` | 6 格高潮动态漫 `earth_tide`《逆潮》（12 句原声）→ 自动过渡 `earth_receiver` |
| | `earth_return` | S1 夜城下层回廊（312 残破旧门 / 暗市广播台贴边绕行 / 防爆大门门槛） |
| | `earth_tower` | S2 中央塔王座厅（铆接铁架旧王座 + 倒塌钢梁贴边 + 凡恩 20 句大辩论） |
| | `earth_receiver` | S3 天幕之上接收层甲板（气闸梯道 + 三座接收节点塔 + 圆形钢格栅平台云海贴边） |
| | `earth_puzzle` | 接收层三节点 4 档耦合解谜 UI（64 态唯一真解 `(2,3,4)` + 原子 `第1次` + Reset） |
| | `earth_battle_guard` | S1 强制战 `E13-01`（夜城禁卫×2 + `receiver_veil` + `bg_earth_tower_2d` + EP=8） |
| | `earth_boss_fann` | Boss 1 `E13-BOSS-FANN`（凡恩·王 1.26× 比例 + 双轨零软锁换体打断 + `bg_earth_tower_2d`） |
| | `earth_boss_shepherd` | Boss 2 `E13-BOSS-SHEPHERD`（天幕·牧者 1.30× 悬浮着色器 + 7 系轮换弱点 + `bg_earth_receiver_2d`） |
| | `earth_s4` | S4 天幕破晓抉择台旁 `(1335, 645)` 圆形格栅台面 + 即时弹窗（凡恩命运抉择 + 解锁星图第 14 节点） |
| **CH14** (7)<br>归巢《候鸟》 | `homecoming_comic` | 6 格终章动态漫 `homecoming_migrant`《候鸟归巢》（全员迁徙）→ 自动过渡 `home_tower` |
| | `homecoming_coast` | S1 归巢海岸·白色森林（干岸石阶与石拱桥贴边防踩水 + 无字几何石碑 + 零杂兵巡视） |
| | `homecoming_tower` | S2/S3 守巢者塔·迁徙门广场（白石圆环广场 + 三环青铜信标底座 + 东北青铜迁徙巨门） |
| | `homecoming_puzzle` | 迁徙信标三环 4 档耦合解谜 UI（64 态唯一真解 `(4,3,1)` + 原子 `第1次` + Reset） |
| | `homecoming_boss_keeper` | 试炼 Boss `H14-BOSS-KEEPER`（守巢者 1.28× 悬浮着色器 + `homecoming` 静区天气 + `bg_home_tower_2d`） |
| | `homecoming_ending` | 直接展开 `GrandFinaleOverlay` 真结局、8 人船员尾声（含林砚 / E-04）、金字名册与制作致谢 |
| | `homecoming_starmap_all14` | 打开 3D 星图总览全 14 颗已解锁真实球体（`earth` .. `guichao`，含 `guichao.png` 位于 `[-0.13, 0.99, 0.00]`） |

### 6.2 CH00–CH11 与通用系统预设索引（其余 96 个）

- **全局与系统（5）**：`title`、`settings_title`、`settings_explore`、`settings_battle`、`ending`
- **CH00 序章《断光》（14）**：`p1`、`p1_minimap`、`world_map`、`p2`、`p3`、`p3_clue_board`、`p4_market`、`p4_wiring`、`p4_shop`、`p5_dock`、`p5_terminal`、`p6`、`p6_boss`、`battle_vfx_showcase`
- **CH01 火星《赤沙》（7）**：`mars_s1`、`mars_s2`、`mars_s3`、`mars_skills`、`mars_crafting`、`mars_s4`、`mars_s5`
- **CH02 金星《熔压》（7）**：`venus_comic`、`venus_cloud`、`venus_anchor`、`venus_puzzle`、`venus_battle_valve`、`venus_boss_a1`、`venus_s4`
- **CH03 比邻星 b《永昼》（7）**：`proxima_comic`、`proxima_term`、`proxima_base`、`proxima_puzzle`、`proxima_battle_guard`、`proxima_boss_b1`、`proxima_s4`
- **CH04 Tau Ceti e《碎环》（7）**：`tauceti_comic`、`tauceti_ring`、`tauceti_surface`、`tauceti_puzzle`、`tauceti_battle_sweeper`、`tauceti_boss_c1`、`tauceti_s4`
- **CH05 蒂加登星 b《灼缘》（7）**：`teegarden_comic`、`teegarden_hot`、`teegarden_station`、`teegarden_puzzle`、`teegarden_battle_patrol`、`teegarden_boss_t1`、`teegarden_s4`
- **CH06 TRAPPIST-1e《磁暴》（7）**：`trappist_comic`、`trappist_plain`、`trappist_relay`、`trappist_puzzle`、`trappist_battle_guard`、`trappist_boss_e1`、`trappist_s4`
- **CH07 LHS 1140 b《高重》（7）**：`lhs1140_comic`、`lhs1140_canyon`、`lhs1140_mine`、`lhs1140_puzzle`、`lhs1140_battle_hauler`、`lhs1140_boss_l1`、`lhs1140_s4`
- **CH08 TOI-700 d《长夜》（7）**：`toi700_comic`、`toi700_night`、`toi700_tower`、`toi700_puzzle`、`toi700_battle_guard`、`toi700_boss_n1`、`toi700_s4`
- **CH09 K2-18b《深蓝》（7）**：`k218b_comic`、`k218b_sea`、`k218b_lab`、`k218b_puzzle`、`k218b_battle_diver`、`k218b_boss_d1`、`k218b_s4`
- **CH10 Kepler-186f《寒岸》（7）**：`kepler186_comic`、`kepler186_coast`、`kepler186_station`、`kepler186_puzzle`、`kepler186_battle_guard`、`kepler186_boss_furnace`、`kepler186_s4`
- **CH11 Kepler-442b《长庚》（7）**：`kepler442_comic`、`kepler442_plateau`、`kepler442_observatory`、`kepler442_puzzle`、`kepler442_battle_guard`、`kepler442_boss_k11`、`kepler442_s4`

---

## 7. 无头验收、编译、静态审计与双端导出命令参考

```bash
GODOT=/Users/lee/.local/bin/godot
PROJ="$PWD/01-Godot工程"

# 1) 无头资源导入（0 errors, 0 warnings）
"$GODOT" --headless --path "$PROJ" --import

# 2) 全量 37 套无头测试（v1.0.0 终态基线：33,908 断言，0 失败，0 SCRIPT ERROR）
TMP_HOME="$(mktemp -d)"
for t in "$PROJ"/tests/test_*.gd; do
  HOME="$TMP_HOME" "$GODOT" --headless --path "$PROJ" --script "res://tests/$(basename "$t")" || exit 1
done
rm -rf "$TMP_HOME"

# 3) 全脚本编译门禁（152/152, 0 broken）& 工程静态完整性审计（0 errors, 0 warnings）
"$GODOT" --headless --path "$PROJ" --script \
  "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd" --quit
/usr/bin/python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"

# 4) 无头数值平衡模拟（0 errors）
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=100
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --prologue --trials=20
for flag in --ch03 --ch04 --ch05 --ch06 --ch07 --ch08 --ch09 --ch10 --ch11 --ch12 --ch13 --ch14; do
  "$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- "$flag"
done

# 5) 双平台仓库外导出（严禁在本机启动 GUI Godot 或 .app！）
OUT="/Users/lee/Documents/Sembo Games/builds/nishang-v100"
mkdir -p "$OUT"
"$GODOT" --headless --path "$PROJ" --export-release "macOS" "$OUT/NiShang-HouNiao.app"
codesign --verify --deep --strict "$OUT/NiShang-HouNiao.app"
ditto -c -k --sequesterRsrc --keepParent "$OUT/NiShang-HouNiao.app" "$OUT/NiShang-HouNiao-v1.0.0-Complete-macOS-arm64.zip"
"$GODOT" --headless --path "$PROJ" --export-release "Windows Desktop" "$OUT/NiShang-HouNiao.exe"
```
