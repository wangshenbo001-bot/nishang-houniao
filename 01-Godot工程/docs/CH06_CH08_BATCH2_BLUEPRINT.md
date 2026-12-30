# 《逆熵：候鸟》Batch 2（CH06–CH08）工程蓝图与硬科幻 / 叙事逻辑审查报告

> **版本**：v1.0 · **日期**：2026-12-27 · **分支**：`Dm4ever1997/batch2-ch06-ch08`（切自 `feature/ch03-ch05-batch1` `4a71f531`）
> **阶段范围**：**Stage 0 蓝图与逻辑审计（严禁改动 `.gd` / `.json` / 美术 / 音频）**；覆盖 **CH06 TRAPPIST-1e《磁暴》**、**CH07 LHS 1140 b《高重》**、**CH08 TOI-700 d《长夜》**。
> **品质底线**：硬科幻与游戏逻辑 100% 自洽（因果律、天体物理、8 船员连贯、CH08 剧透闸门精确放宽）、解谜 100% 非平庸（零字面剧透 + 多约束推导）、多敌 100% 错列不同行、**48 张全新 0 重叠真美术资产**（含 CH09 `k2_18b.png` 星球真球体）、**3 首无缝环境 BGM**、**130 条 BreezeBlue 真配音（0 新增个人槽位）**、30 套无头门禁 + 8 套件模拟 + `macmini` Metal GPU 实拍验收。

---

## 一、硬科幻、天体物理与叙事逻辑深度审查报告

> **总审查结论**：共查出并闭环 **6 处原策划/旧工程隐含逻辑漏洞或门禁冲突**（含 1 处重大时间线因果悖论、2 处本体论剧透闸门漏洞、2 处行星物理与旧稿机制冲突、1 处动态漫与门禁对齐项），全部给出零妥协硬科幻修正方案。

### 1.1 三颗真实系外行星：天体物理、宜居度与长期定居失败原因审定

> 全程严守 `01-MASTER-ARC.md` 与 `crew_lore_graph.json` 铁律：**0 颗天然卫星**（严禁出现 `木卫二/土卫六/木卫一/土卫二/海卫一`），**0 旧稿禁词**（严禁出现 `先遣队/第一批/哈尔登/沃斯/名单受害者/外星人/外星文明/圈养`），CH12 前主线严禁出现 `牧者/外方/保留地`。

| 章节 / 行星 | 真实观测参数（NASA / 论文近似） | 表面重力 / 物理环境推导 | S4 宜居度与「为何无法永久定居」的硬科幻闭环 | 审定修正的逻辑漏洞 |
|---|---|---|---|---|
| **CH06**<br>**TRAPPIST-1e**<br>《磁暴》<br>（新历 400 年冬） | M8V 超冷红矮星（~40 ly）；半径 `0.920 R⊕`、质量 `0.692 M⊕`；周期 `6.10 d`；轨道 `0.0293 AU`；平衡温度 `~251 K`；七星共振链中岩质 HZ 候选 | $g = 0.692 / 0.92^2 \approx \mathbf{0.82\ g}$（最接近地球的温和重力）；但距 M8V 仅 `0.0293 AU`（日地距离的 1/34），长达十亿年的前主序 XUV 暴晒与持续超级耀斑/日冕物质抛射（CME）剥蚀了高层大气，仅余 **~0.08–0.15 bar 稀薄不可呼吸残余大气**；强星风冲击裸露岩层与导体阵列诱发剧烈 **地磁感应电流（GIC）与常态磁暴** | **S4 = `18%`**（地表重力友好 + 温度基线温和，短期架设法拉第屏蔽气密穹顶可行）；但**开放地表宜居度 = `0%`**：气压远低于人类生理呼吸与液态水稳定下限、无臭氧/强偶极磁场挡耀斑、高频磁暴烧毁无屏蔽电网——几十万人无法在随时断电漏气的铁罐里繁衍 | ① **修正《CH06 细案》旧稿两处过期表述**：其一，细案称「本游戏未解锁气压」，实际 CH02 金星已解锁气压，故 `ion_storm` 直接定为纯电磁+电荷连锁，不改借气压；其二，原 `thin_air` 把「重力伤害 ×50–60%」归因于稀薄大气**违背物理**（重力场与大气密度无关！），改为 **气压 ×60%**（稀薄介质削弱气动冲击波，完全对齐 `ELEMENTS_AND_CARDS.md` §1「气压弱稀薄大气」）+ **动能 ×75%**（低气动阻尼）+ **重力 ×100%** + **电磁 ×180%**。<br>② **天空天体口径**：夜空可见的 2–3 颗暗淡小天体是 **TRAPPIST-1 共振链相邻行星（如 d/f）**，**绝非卫星/月亮**，文案与美术提示词均显式注明。 |
| **CH07**<br>**LHS 1140 b**<br>《高重》<br>（新历 401 年春） | M4.5V 红矮星（~49 ly）；半径 `1.73 R⊕`、质量 `5.60 M⊕`；密度 `~5.9 g/cm³`；周期 `24.74 d`；轨道 `0.0946 AU`；平衡温度 `~226 K`；致密岩石超级地球 | $g = 5.60 / 1.73^2 \approx \mathbf{1.87\ g}$；逃逸速度 $v_{\text{esc}} = \sqrt{5.60/1.73} \times 11.19 \approx \mathbf{20.1\ \text{km/s}}$（地球为 11.19 km/s）。强重力锁住了厚重致密的 **3–5 bar 氮/二氧化碳大气**——高重压弯裸露钢梁、同时稠密空气的斯托克斯阻力使细火山尘埃在空气中**沉降缓慢**（完美统一概念图 `ch07_01` 的「尘埃缓慢下坠」与 1.87g 压迫感！） | **S4 = `6%`**（存在固态玄武岩壳与稠密大气）；但**长期定居生理与工程双死局**：`1.87 g` 下人体自重接近翻倍，心血管超负荷、骨骼压迫、老幼（如 63 岁老陈）与胚胎发育无法长期耐受；且 `20.1 km/s` 逃逸速度令常规化学/热核登离耗能指数级飙升（这正是旧矿站必须靠重型机械配重缆绳而非穿梭机上下矿井的硬科幻原因） | ① **严禁覆写既有 `heavy_gravity` 天气**：现有 `weathers.json` 的 `heavy_gravity`（超重带，位移翻倍）被老测试与肉鸽区复用；CH07 新增独立天气 **`high_gravity`（高重压境）**，承载 `gravity ×200%` 与 `displacement_penalty: 1`。<br>② **重大时间线因果悖论修复（见 §1.2）**：解决「312 在 381 年地球生子、384 年去世，为何 CH07 第 6 段录音会出现在 49 光年外的 LHS 1140 b」的硬科幻因果漏洞！<br>③ **剧透门禁误伤预防（见 §1.4）**：`深井`/`矿井` 含单字 `井`，须在 `crew_lore_graph.json` 的 `ch11.allowlist_compounds` 登记工程复合词白名单。 |
| **CH08**<br>**TOI-700 d**<br>《长夜》<br>（新历 401 年冬） | M2V 安静红矮星（~101 ly）；半径 `1.144 R⊕`；周期 `37.42 d`；平衡温度 `~269 K`；TESS 首颗确认的地球尺寸 HZ 岩石行星，高概率潮汐锁定 | 近地重力（模型 `~1.1–1.2 g`），M2V 耀斑较比邻星/TRAPPIST-1 温和得多；潮汐锁定导致永昼面向永夜面持续输送强烈**星下点-背日点环球风带**（下降风与急流回流），永夜侧水体冻结为广阔**冰封海洋与泛蓝挤压冰脊**，暗红矮星仅在地平线露出极细红线，微弱磁层与星风交汇产生高空极光帘幕 | **S4 = `20%`**（前 8 站最高！重力温和、大气压与水冰储备可观、风能稳定、辐射低于前几颗 M 星）；但**依然无法作为全人类的永久家园**：永夜冰海 **0 光合作用**、无裸露农耕土层、持续高切变寒风撕裂地表大型建筑，而永昼面则被厚重对流云团与气旋锁死——适合建无人风电中继站，却养不活几十万夜城居民（伊内斯一票否决：「连一寸晒得着太阳的土都没有」） | ① **首次合法触发「第 13 颗被删」剧透闸门（见 §1.4）**：所有 12 颗真实候选（0%–20%）逐一暴露致命硬伤，统计上反证「这份 12 星名单本就是筛掉答案后剩下的残表」，自然引出第 13 号槽位被手动抹除的冷存证据。<br>② **堵住 `crew_lore_graph.json` 现有 `归巢` 提前泄密漏洞（见 §1.4）**。<br>③ **前瞻实装 CH09 `k2_18b.png` 真球体**：确保 CH08 S4 解锁 K2-18b 后星图零程序圆回退。 |

---

### 1.2 重大叙事因果律修复：CH07「312 第 6 段录音」如何在 49 光年外合理解密？

- **审出的原稿因果漏洞**：
  - 按 `01-MASTER-ARC.md` §3.5 正史，312（顾长明）在**新历 381 年之前**随探索队外出并拼死逃回地球，随后蛰伏夜城底层、结婚生子（417 生于**新历 381 年**），并于**新历 384 年**「第九层管线爆炸」身亡。
  - 然而 `CH07-LHS-1140-B.md` §5 规定 312 第 6 段录音原话为：「我试过六次。每一次，核心都在第二个月烧穿载体。第七次，我没有再找孩子——我把核心放进我儿子身上。」
  - **硬科幻质询**：312 既然 381 年后从未再离开地球，这段录于 381–384 年地球地下的话，**绝不可能由 312 亲自飞回 49 光年外的 LHS 1140 b 存进矿站服务器**！
- **100% 硬科幻自洽修正方案（双层实证 + 右臂核心站址密钥解密）**：
  1. **矿站本地物理档案（312 赴外探索期间的真实留存）**：LHS 1140 b 旧矿站 `lhs_mine` 核心舱保存着 312 早年随探索队经过此站时留下的**原始硬件排异日志 + L-1 晶振站址握手密钥**（记录了早期逆熵核心在高重环境下与 6 套人工生物介质耦合失败的烧毁波形，不含 417 出生后信息）。
  2. **右臂核心本地加密分片（312 在 381–384 年地球临终前写入 417 体内核心）**：312 死前把多段给儿子的私密语音加密封存在 **417 右臂逆熵核心的只读扇区** 内，并用他沿途记下的关键站点物理晶振频率作为**硬件解密密钥**——只有当 417 真正走过航线、在 `lhs_mine` 核心台将右臂接入 L-1 总线完成物理握手时，**417 自己右臂里的加密扇区**才会自动解封，放出第 6 段录音与 6 格动态漫《六次失败》！
  3. **CH08 第 7 段录音因果核验**：第 7 段（「档案里原来有十三颗。第十三颗被删掉了，不是因为它不好。是因为它太好。」）反映的是 312 在外出探索期间就已发现的星表删改事实，既可由 TOI-700 d 风塔本地冷存导航台的 13 槽位原始校验表实证，又可经本地残存语音/核心密钥双印证，**无任何因果矛盾**。
- **叙事收益**：保留 `CH07-LHS-1140-B.md` 权威台词一字不改，彻底消灭超光速穿帮，并把 417 右臂的「逆熵核心」从纯战斗装置升维为「父亲用沿途站址上锁的记忆保险箱」。

---

### 1.3 K-7 全员 8 人连贯性与个人弧光审查（新历 400 年冬 → 401 年冬）

> 校验基准：`crew_lore_graph.json` 与 `CREW_BACKSTORIES_V1_0.md`。时间从 CH05（400 年夏）推进至 CH06（400 年冬）→ CH07（401 年春）→ CH08（401 年冬）；417/418 成长至 **19–20 岁**（同龄不变），7 为 **21–22 岁**，老陈 **62–63 岁**，林砚（E-04，生理 **29–30 岁**）已于 CH05 彻底康复并作为常驻行星地质勘测员全程随队出舱。

| 角色 | 既有前史锚点（零偏离） | CH06 TRAPPIST-1e《磁暴》 | CH07 LHS 1140 b《高重》 | CH08 TOI-700 d《长夜》 |
|---|---|---|---|---|
| **417（`{hero}`）** | 312 之子、第七号载体；CH05 决心查清开单的人 | 在稀薄大气与磁暴下掌握 `entropy_capacitor` 存熵节奏；听 312 第 5 段后意识到「名单是给收走你的人看的」 | **个人核心爆点**：通过 L-1 总线解封右臂核心第 6 段与《六次失败》；听完沉默良久只说「他没问过我」，从「背负父亲安排」转向「自己定义为何而活」 | 面对被删的第 13 颗档案，一针见血点破：「因为有人不想让所有人都去。」确立寻找第 13 颗的终极目标 |
| **418（`{guide}`）** | 《名字簿》记录者、非 312 子女、与 417 同龄 | 解释「空气薄得像纸，声音传不远，电传得很快」；记录磁暴脉冲频谱与 K 系列旧船残骸编号 | 在《六次失败》尾声稳住 417，说出全章核心金句：「他不是第七个被选中的人。他是第七次，有人想要相信未来。」 | 在风塔冷存导航台首发现 13 槽位异常并解码 312 第 7 段，发问「太好，为什么不能去？」，在《名字簿》空白页单独标出「？—第 13 站」 |
| **老陈（陈守义）** | 女儿十年前登名单失联；第三车间防松焊 | 抱怨稀薄空气吸不动焊枪助燃氧，但凭机械直觉抢修磁暴击穿的 K-7 绝缘套管 | 1.87g 下感叹「这地方把人的骨头往下拽」；听完 312 把核心放进亲儿子体内，沉默良久只憋出一句「你爸真够狠」（同为父亲的复杂共鸣！） | 在风塔检查抗风涡轮轴承，确认 20% 宜居度能发电却装不下拖家带口的普通人 |
| **托马** | 前夜城治安押运；识破回收队编号 | 拆检旧天线塔残骸与回收队抗干扰外壳，确认回收队装备了针对磁暴的屏蔽电容 | 在高重矿道主动替体力受压的老陈和刚过康复期的林砚背负重型器材，击退旧矿站守卫拿回 `high_g_reflex` | 在永夜冰原迎风警戒风带回收机，把拆下的连击校准模组交给 417 |
| **伊内斯** | 底层食堂厨娘；用「热锅与种菜」检验宜居度 | 在静电乱窜的船舱里给金属汤锅加接地胶垫，嘲笑「空气薄得连水都没烧开就冒汽」（低气压沸点降低——硬科幻细节！） | 在 1.87g 下坚持端出高蛋白热肉汤给大家补体能，得知 417 婴儿时期被装入核心后罕见红了眼眶，把多出的一勺肉全舀进 417 碗里 | 在 20% 宜居度（前 8 站最高分）前给出终极现实裁决：「没太阳、全是盐冰，种不出一垄青菜，再高分也是冰窖」 |
| **苗岚** | 原中层神经相容科医生；此前一直隐忍记录 417 异常 | 监测磁暴电磁脉冲对 417 右臂核心的感应电流，发现核心竟然在主动「吞吐」外界静电荷 | **伏笔大回收（`fs_seventh_carrier_medical`）**：核对矿站 6 份排异烧毁波形后，第一次公开点破「你不是幸运——只有从婴儿起与神经共发育才能压住 99.7% 排异」，并正式向全队坦白此前在金星/比邻星/蒂加登记下的零波动读数 | 监控全员长期深空航行与极夜节律失调，为下一站 K2-18b 全海洋高压环境准备减压药剂 |
| **7** | 19→22 岁黑客；拒称「七号」；收集被划掉的名字 | 从磁暴高频噪声里扒出夜城回收队加密校验包，首次拼出「接收确认」字段（不涉 `外方`/`井主`） | 破解旧矿站加密区发现六次原型烧毁档与 L-1 晶振密钥，协助接通 417 右臂解封通道 | **CH08 关键技术手**：在冰海风塔率先发现底层星表不是 12 槽位而是 **13 槽位（`0x0D` 被人为填零抹除）**，导出 312 的手写校验签名 |
| **林砚（E-04）** | CH03 获救地质勘测员；CH05 恢复外勤 | 实测 TRAPPIST-1e 0.82g 岩石剖面与 0.1 bar 稀薄大气数据，提供磁层天线 Z 线圈相位地磁补偿依据，坐实 18% 宜居度不可长期定居 | 实测 LHS 1140 b 5.9 g/cm³ 致密玄武岩与 1.87g/稠密大气压数据，解释「为何尘埃慢落、钢梁却压弯」，协助推算配重静平衡约束 | 实测 TOI-700 d 潮汐锁定环流切变梯度与冰海盐度，并从地质统计学点破核心真相：**前 8 颗全带致命短板绝非巧合，有人把真正能住的那颗从名单里删了** |

---

### 1.4 CH08「13 颗被删」剧透闸门精确放宽与锁死边界方案

> **核心原则**：CH06、CH07 仍严格禁止一切第 13 颗信息；**CH08 是全作首个合法揭示「档案里原有 13 颗、第 13 颗被删」的章节**；但 **CH09–CH13 全部后置红线必须一寸不退地保持锁死**！

#### A. 审出的现有本体论门禁漏洞（必须在 Batch 2 Stage 1 同步修复）

1. **漏洞 1：`归巢` 当前错放在 `ch08` 闸门下！**
   - 现状（`01-Godot工程/data/ontology/crew_lore_graph.json` L314）：`ch08` 的 `forbidden_before_terms` 包含 `"归巢"`。一旦 `chapter_num == 8`，`OntologyRegistry.validate_text_spoiler_gate()` 跳过 `ch08` 闸门，导致 `"归巢"` 在 CH08–CH12 失去拦截！
   - **精确修复**：将 `"归巢"` 从 `ch08` 移入 **`ch13`**（`unlock_chapter: 13`，对齐 `03-SYSTEMS/IMPLEMENTATION_ROADMAP.md` §6「第 13 章才出现第 13 颗坐标/名字『归巢』」）。
2. **漏洞 2：`ch11` 闸门含单字 `"井"`，会误伤 CH07 矿井工程词！**
   - 现状（`crew_lore_graph.json` L333）：`ch11.allowlist_compounds` 仅含 `["钻井", "通风井", "井水", "重力井", "奇点井", "管井", "沉井"]`，未含 CH07 真实工业名词 `"矿井"` / `"竖井"` / `"配重井"` / `"深井"`。
   - **精确修复**：在 `ch11.allowlist_compounds` 追加 `["矿井", "竖井", "配重井", "深井"]`（仍严格锁死 `"相位井"` / `"那口井"` / `"深渊之井"` / `"井的另一头"` / `"收割之井"` 及裸字 `"井"`）。

#### B. 修订后 `crew_lore_graph.json` 四级剧透闸门矩阵

| Gate ID | 解锁章 | 允许揭示内容 | `forbidden_before_terms`（解锁前全禁） | `allowlist_compounds` |
|---|---:|---|---|---|
| `ch08` | **8** | **仅限「原有 13 颗、第 13 颗被删」存在性残片** | `["第13颗", "第十三颗", "十三颗", "被删的星球", "被抹掉的星球"]` | `[]` |
| `ch11` | **11** | 首次提及神秘概念「井」（不解释井主/外方） | `["相位井", "那口井", "深渊之井", "井的另一头", "收割之井", "井"]` | `["钻井", "通风井", "井水", "重力井", "奇点井", "管井", "沉井", "矿井", "竖井", "配重井", "深井"]` |
| `ch12` | **12** | 完整揭示井主、永生换体、初航队交易、守巢者 | `["井主", "永生换体", "相位迁移", "换体", "第13颗坐标", "第十三颗坐标", "守巢者"]` | `[]` |
| `ch13` | **13** | 凡恩当面承认永生王身份、拿到第 13 颗名「归巢」与坐标 | `["隐藏之王", "凡恩永生", "每任王都是凡恩", "凡恩与井主交易", "凡恩亲口承认", "归巢"]` | `[]` |

#### C. 三个核心文件同步修改精确清单（Stage 1 执行）

1. **`01-Godot工程/data/ontology/crew_lore_graph.json`**：
   - `calendar_baseline` 追加 `ch06_trappist_1e`（新历 400 年冬）、`ch07_lhs_1140_b`（新历 401 年春）、`ch08_toi_700_d`（新历 401 年冬）；
   - `world_survival_invariants` 追加 `trappist_1e`（`gravity_g: 0.82`, `open_surface_habitability_pct: 0`, `s4_score_pct: 18`）、`lhs_1140_b`（`gravity_g: 1.87`, `escape_vel_kms: 20.1`, `s4_score_pct: 6`, `v312_seg6_storage: "417_core_encrypted_shard_unlocked_by_l1_bus"`）、`toi_700_d`（`s4_score_pct: 20`, `photosynthesis_nightside: false`）；
   - 按上表修订 `epistemic_spoiler_gates.gates`；
   - `foreshadowing_ledger` 同步：将 `fs_seventh_carrier_medical` 状态升级为 `"paid_off"`（`payoff_refs` 填 `d_l7_312_seg6`, `d_l7_miao_truth`）、扩展 `fs_312_tapes_1_to_4` 为 1–7 段（追加 `d_tp6_312_seg5`, `d_l7_312_seg6`, `d_n8_312_seg7`）、新增条目 **`fs_deleted_13th_planet`**（`planted_chapter: 8`, `payoff_chapter: 13`, `status: "in_progress"`, `planted_refs: ["d_n8_slot13_log", "d_n8_312_seg7"]`）。
2. **`01-Godot工程/tests/test_ontology_integrity.gd`**：
   - `_chapter_num_for_dialogue_id(did)` 新增 3 章无歧义前缀映射：`d_tp6_` → `6`、`d_l7_` → `7`、`d_n8_` → `8`（避开 CH00 已有 `d_e1_`）；
   - `test_02_linyan_zero_lines_before_ch03` 覆盖 CH00–CH08（确认林砚 CH00–CH02 仍为 0 句，CH03–CH08 均有实测对白）；
   - `test_03_epistemic_spoiler_gates_and_banned_terms`：
     - `comic_map` 追加 `"trappist_arrival": 6`, `"lhs1140_six_failures": 7`, `"toi700_arrival": 8`；
     - 显式追加正负向用例：验证 CH06/CH07 拦截 `"第十三颗"`；验证 CH08 放行 `"档案里原来有十三颗。第十三颗被删掉了"`；验证 CH08 **仍拦截** `"归巢"`、`"那口井"`、`"井主"`、`"永生换体"`、`"第13颗坐标"`、`"隐藏之王"`、`"牧者/外方/保留地"`；验证 CH07 放行 `"深井/矿井/配重井"` 而仍拦截 `"相位井/那口井"`。
3. **`01-Godot工程/tests/test_prologue_data.gd`**：
   - `area_order.size()` 更新 `17 → 23`，`battle_order.size()` 更新 `22 → 31`；
   - 保持 `forbidden`（8 个旧稿禁词）与 `restricted_mainline`（`牧者/外方/保留地`）原样不放宽；
   - 在 `test_mainline_dialogue_spoiler_boundary()` 末尾追加 CH06–CH08 分章校验：CH06/CH07 对白不含 `"十三颗"/"第13颗"`；CH08 至少有 1 处命中 `"十三颗"` 且 0 处命中 `"归巢"/"第13颗坐标"/"井主"/"换体"/"相位井"`。

---

## 二、CH06 / CH07 / CH08 完整工程规格表

### 2.1 核心系统与数据规模增量总表（严格 ×100 整数、50 的倍数）

| 维度 | Batch 1 终态（CH05） | Batch 2 增量（CH06 + CH07 + CH08） | Batch 2 终态 | 需同步更新断言的既有测试 |
|---|---:|---|---:|---|
| 元素 `elements.json` | 7 | 无新增（CH06 电磁、CH07 重力、CH08 动能均已解锁） | **7** | 不变 |
| 卡牌 `cards.json` | 80 | +3 电磁（CH06）+3 重力（CH07）+3 动能（CH08） | **89** | `test_data_loader.gd`、`test_seven_elements_foundation.gd`、`test_ui_layout.gd` |
| 基础天气 / 超频 `weathers.json` | 14 / 14 | +2（CH06）+1（CH07）+2（CH08）及对应 5 个超频 | **19 / 19** | `test_data_loader.gd`、`test_seven_elements_foundation.gd` |
| 地形格 `tiles.json` | 10 / 2 障碍 | +1 地形格（`charged_field` 磁暴脉冲格），障碍维持 2 | **11 / 2** | `test_data_loader.gd` |
| 模块 `modules.json` | 25 | **0 新增**（`resonance_capacitor` EP+1 与 `high_g_reflex` 均已预埋并过测！） | **25** | 不变 |
| 敌人 `enemies.json` | 26 | +3（CH06）+3（CH07）+3（CH08），全部 `is_mechanical: true` | **35** | `test_data_loader.gd`、`test_ontology_integrity.gd` |
| 遭遇 `encounters.json` | 10 标准 + 18 章节 | 标准 `encounters` 保持 10；新增 `trappist_encounters`(3)、`lhs1140_encounters`(3)、`toi700_encounters`(3) | **10 标准 + 27 章节** | `data_loader.gd` & `game_data.gd` 注册 3 个新池 |
| 探索区域 `areas.json` | 17 | +2（CH06）+2（CH07）+2（CH08） | **23** | `test_prologue_data.gd` |
| 剧情战斗 `battles.json` | 22 | +3（CH06）+3（CH07）+3（CH08） | **31** | `test_prologue_data.gd` |
| 星图 `star_worlds.json` | 7（至 `trappist_1e`） | 激活 `trappist_1e` 降落点，追加 `lhs_1140_b`、`toi_700_d`、`k2_18b`（全配真球体 PNG） | **10 星球** | `test_ontology_integrity.gd` (`test_07`) |
| 章节模板 `chapter_templates.json` | 6（CH00–CH05） | 追加 `ch06`、`ch07`、`ch08` | **9 章节** | `test_ontology_integrity.gd` (`test_07`) |
| EP 上限进度 | 5（CH03 `phase_battery`） | **CH06 章末发 `resonance_capacitor`（EP 5 → 6）**；CH07/CH08 维持 **EP = 6** | **6** | `test_prologue_trappist/lhs1140/toi700.gd` |

#### 核心战斗引擎低侵入微扩（`src/core/battle_engine.gd` & `battle_state.gd`，零破坏 CH00–CH05）

1. **CH06 `charged_field` 地形格 + `magnet_storm` 周期刷格 + `em_surge` 蓄力状态 + 敌方 `self_charge` / `emp_discharge`**：
   - `charged_field`：玩家回合初站立其上 `ep_penalty: 1`（保底 1 EP），回合末受 `150` 电磁伤 + `+500` 过载；敌人回合末站立其上自动叠 `1` 层 `charge` 且站在其上受电磁伤害 `+20%`。
   - `magnet_storm` 配置 `charged_spawn_period: 2, charged_spawn_min: 1, charged_spawn_max: 2, charged_tile_turns: 2`（复用 `debris_spawn_period` 框架）。
   - `em_surge` 状态（由 `surge_coil` 施加）：本回合下 1 张电磁牌伤害 `+50%` 且 `chain +2`（对带电或邻近敌弹射额外 `250` 电磁伤，严守 50 倍数）。
   - `boss_e1` 动作支持 `self_charge`（为自身叠加电荷层，玩家可用电磁/连锁牌反制引爆）与 P2 `emp_discharge`（消耗自身电荷释放全场电磁脉冲并令玩家下回合 `ep_drain: 1`，保底 1 EP，教玩家配合 `entropy_capacitor` 存熵反手）。
2. **CH07 `high_gravity` 天气与 `displacement_penalty: 1` + Boss `anchored` 锁地**：
   - `displacement_penalty: 1`（支持 `weather` 或 `battle_opts`）：敌方被推/拉格数 `-1`（最低 `0`）；玩家自身位移牌保底可移 `1` 格（防止 1 格走位牌彻底失效卡死），但每次移动额外 `+500` 过载。
   - `high_g_reflex`（`high_gravity_first_hit_reduce_pct: 30`）**已由引擎 `_apply_defensive_modules()` 实装并通过测试**，`high_gravity` 天气重力倍率 `200%` 直接触发，零额外代码！
   - `boss_l1` P1 支持 `self_anchor_turns: 2`（赋予自身 `anchored` 免疫位移），P2 取消锁地转入抬升震地 AOE + 铺 `gravity_well`。
3. **CH08 `wind_band` 回合末风推 + `free_shift_this_turn` + `self_moves_this_turn` 连击计数**：
   - `wind_band` 配置 `wind_push_per_turn: 1`：每回合末将 1 名随机未锚定敌人顺风推 1 格（撞墙/撞人自动触发标准 `400` 碰撞伤；若玩家未带盾且未锚定则顺风漂移 1 格并播风带提示）。
   - `BattleState` 增加每回合清零计数 `self_moves_this_turn` 与标志 `free_shift_this_turn`（供 `aurora_dash` 给予 0 费切态、`gale_combo` 按本回合位移次数 `+1` 段，上限 `+3` 段）。
   - `boss_n1` P2 支持 `multi_action: 2`（单回合连续执行 2 次动作，如风切位移 + 极光俯冲，合计伤害控在 `1600–2200` 区间，严禁秒杀 6500 HP 玩家）。

---

### 2.2 全 3 章多敌错列站位表（100% 不同列 AND 不同行，零贴图重叠）

> 6×3 网格坐标 `tile = row * 6 + col`（`col ∈ [0..5]`, `row ∈ [0..2]`），玩家固定起始 `tile = 7 (col 1, row 1)`。

| 遭遇 ID | 章节 | 档位 | 敌方单位配置与坐标 | `col` 集合 | `row` 集合 | 错列验收 |
|---|---|---|---|---|---|---|
| `e6_mag_guards` | CH06 | normal（强制） | `trappist_mag_guard` @ `tile 4 (c4,r0)` + `trappist_mag_guard` @ `tile 15 (c3,r2)` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `e6_reclaimer` | CH06 | elite（可选） | `trappist_reclaimer` @ `tile 10 (c4,r1)` | `{4}` | `{1}` | PASS（单敌） |
| `e6_boss_e1` | CH06 | boss（强制） | `boss_e1`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `{4..5}` | `{1}` | PASS（2-tile 单 Boss） |
| `l7_ore_haulers` | CH07 | normal（强制） | `lhs_ore_hauler` @ `tile 4 (c4,r0)` + `lhs_ore_hauler` @ `tile 15 (c3,r2)` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `l7_mine_guard` | CH07 | elite（可选） | `lhs_mine_guard` @ `tile 10 (c4,r1)` | `{4}` | `{1}` | PASS（单敌） |
| `l7_boss_l1` | CH07 | boss（强制） | `boss_l1`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `{4..5}` | `{1}` | PASS（2-tile 单 Boss） |
| `n8_night_guards` | CH08 | normal（强制） | `toi700_night_guard` @ `tile 4 (c4,r0)` + `toi700_night_guard` @ `tile 15 (c3,r2)` | `{4, 3}` | `{0, 2}` | **PASS（异列异行）** |
| `n8_reclaimer` | CH08 | elite（可选） | `toi700_reclaimer` @ `tile 10 (c4,r1)` | `{4}` | `{1}` | PASS（单敌） |
| `n8_boss_n1` | CH08 | boss（强制） | `boss_n1`（`size_tiles: 2`）@ `tile 10 (c4..5,r1)` | `{4..5}` | `{1}` | PASS（2-tile 单 Boss） |

---

### 2.3 第六章 · TRAPPIST-1e《磁暴》（新历 400 年冬）

- **星图解锁与 EP**：由 `ch5_teegarden_complete` 解锁 `trappist_1e`（真球体 `trappist_1e.png` 已就绪）；入章 **EP = 5**，章末通关发放永久模块 **`resonance_capacitor`（共振电容，EP 5 → 6）**，并在站内赠送既有卡 **`entropy_capacitor`（余熵电容）** 教学存熵。
- **探索区（2 个，全部继承 `PrologueAreaBase` 并使用 `register_s4_spawn` / `register_marker_hotspot` / `register_npc_hotspot` / `sync_hotspot_state` / `sync_modal_visibility`）**：
  1. `trappist_plain`（黑岩原野 · 磁暴天线塔群，8 个热点）：K-7 绝缘停泊坪、稀薄大气地磁桩（林砚实测 0.82g / 0.1 bar + Z 线圈相位提示）、斜插岩原的旧 K 系列探索船残骸（418 登记编号）、老陈绝缘套管检修点、强制战 `E6-01` 磁暴守卫×2、可选战 `E6-O1` 磁暴回收机（奖励 `ion_storm` + 7 截获回收加密包）、进入 `trappist_relay` 地下防磁闸门。
  2. `trappist_relay`（磁层天线控制室 · 中继塔，8 个热点）：主谜题 **磁层天线控制台**（解开后释放 `entropy_capacitor` 存熵教学与 312 通道）、线圈维护日志（极向 X 与环向 Y 互补与接地流约束，零字面序列）、312 第 5 段录音终端、苗岚 417 核心电磁吞吐读数、强制 Boss `E6-BOSS` 磁暴中继 E-1、S4 抉择台（`s4_spawn = (1335, 650)`，宜居度 **18%**，留下短结局卡 / 启程解锁 `lhs_1140_b` 并发放 `resonance_capacitor`）。
- **加难解谜：磁层天线（`trappist_antenna` · `src/prologue/ui/trappist_antenna_puzzle_ui.gd`）**：
  - **机制**：3 组超导线圈（`X` 极向 / `Y` 环向 / `Z` 屏蔽）各 **4 档相位**（`1档 0°` / `2档 90°` / `3档 180°` / `4档 270°`），实时绘制合成相位波形与 3 项耦合仪表：
    - 主瓣相干度 `C = 100 - 15*|X + Y - 7| - 10*|Z - 2|`（目标 `= 100%`）
    - 接地感应流 `G = 2*X - Y + Z`（安全稳态 `= 4 kA`）
    - 磁暴抑制比 `S = 40 + 15*(Y - X) + 20*Z`（目标 `≥ 90%`）
  - **初始态**：`(X=1, Y=1, Z=4)`（立即合闸失败；全 1 档 `(1,1,1)` 失败）。
  - **唯一真解**：**`(X=3, Y=4, Z=2)`** → `C=100%`, `G=4 kA`, `S=95%`。
  - **典型伪解陷阱**：`(X=4, Y=3, Z=2)` 会令主瓣 `C=100%` 亮绿，但 `G=7 kA` 超限烧断保险丝并提示「环向 Y 须高于极向 X 以回拉接地电流」，杜绝盲点，零字面答案剧透，可无限重试。
- **电磁 3 张新卡（全 50 倍数，同步打规范 `tags`）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|---|---|---|
| `charge_primer` | 起电 | 0 | special | 全体 | 全体敌人施加 `charge` 1 层（4 回合）；抽 1 张 | `["electromagnetic", "charge", "draw", "aoe"]` | `E6-01` 奖励 |
| `ion_storm` | 离子风暴 | 2 | attack | 全体 | 全体电磁伤害 `450`；对带 `charge` 目标伤害 `+50%` 并额外向随机敌人连锁 `1` 次造成 `250` 伤 | `["electromagnetic", "charge", "aoe"]` | `E6-O1` 可选奖励 |
| `surge_coil` | 超导线圈 | 2 | special | 无 | 获 `400` 护盾；本回合下 1 张电磁牌伤害 `+50%` 且额外连锁 `+2` 次（每次 `250` 伤） | `["electromagnetic", "charge", "shield"]` | `E6-BOSS` 奖励 |

- **天气池（`trappist_pool` / `trappist_boss_pool`）**：
  - `thin_air`（新·稀薄大气：电磁 ×180%、气压 ×60%、动能 ×75%、重力 ×100%、切态 `0 EP`；超频 `hyper_thin_air`：电磁 ×260%、切态 0 EP 且相变红利 ×2）
  - `magnet_storm`（新·磁暴：电磁 ×200%、气压 ×80%、每 2 回合随机 1–2 空格生成 `charged_field` 2 回合；超频 `hyper_magnet_storm`：电磁 ×300%、每回合生成 2 格 `charged_field`、所有电磁牌伤害 +25%）
  - 复用 `aurora`、`cold_snap`；`trappist_boss_pool` 由 `magnet_storm: 6, thin_air: 4, aurora: 2` 组成。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `trappist_mag_guard`（磁暴守卫，normal）：HP `3400` / 盾 `900` / 弱 `electromagnetic` / 抗 `kinetic`；高压电弧 + 铺 `charged_field`。
  - `trappist_reclaimer`（磁暴回收机，elite）：HP `3900` / 盾 `1100` / 弱 `radiation` / 抗 `electromagnetic`；电磁盾加固 + 过载压制。
  - `boss_e1`（磁暴中继 E-1，boss，`size_tiles: 2`）：HP `26000` / 盾 `2500` / 弱 `electromagnetic` / 抗 `thermal`；`tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "charge", "overload_pressure"]`。
    - **P1「线圈蓄电」**：为自身叠 `2` 层 `charge` + 铺 `charged_field` + 单体电弧（`1400–1700`）；鼓励玩家用 `ion_storm` / `arc_lance` 借其自带电荷反打！
    - **P2（HP ≤ 50%）「全域放电」**：消耗自身电荷释放全场磁暴（`1500` 伤 + 下回合玩家 `ep_drain: 1` + `+1000` 过载），引导玩家用 `entropy_capacitor` 存熵配合 `surge_coil` 打高爆发反手。
- **312 第 5 段原话（`d_tp6_312_seg5`）**：
  > 「不要相信名单。名单不是写给你的，是写给收走你的人看的。」
- **6 格动态漫（`data/prologue/comics/trappist_arrival.json`）**：
  1. 暗红矮星 TRAPPIST-1 与 2–3 颗同系暗淡共振行星（非卫星）挂在深空，蓝紫极光掠过黑岩；
  2. 稀薄大气下孤立的高耸旧磁层天线塔群，电弧在锈铁桁架间跳动；
  3. 半埋黑岩原野的旧 K 系列探索船残骸与失压警报灯；
  4. 磁层控制室内三组巨型铜铁线圈与焦黑地板；
  5. 磁暴中继 E-1 塔身张开避雷翼、高压蓝白雷瀑轰鸣苏醒；
  6. 磁暴暂歇，星图锁定下一站 49 光年外暗红致密星 LHS 1140 b。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`trappist_comic`、`trappist_plain`、`trappist_relay`、`trappist_puzzle`、`trappist_battle_guard`、`trappist_boss_e1`、`trappist_s4`。

---

### 2.4 第七章 · LHS 1140 b《高重》（新历 401 年春）

- **星图解锁与 EP**：由 `ch6_trappist_complete` 解锁 `lhs_1140_b`；**EP = 6**（稳定继承 CH06 `resonance_capacitor`）；可选战 `L7-O1` 奖励既有模块 **`high_g_reflex`（高重反射：重力倍率 ≥200% 星象下每回合首次受击 -30%）**。
- **探索区（2 个，复用 `PrologueAreaBase` helper）**：
  1. `lhs_canyon`（高重玄武岩峡谷 · 矿站外壁，8 个热点）：K-7 沉重着陆坪、被 1.87g 压弯的旧钢桁架（老陈感叹）、林砚 5.9 g/cm³ 致密岩层与稠密大气慢尘测绘点、托马负重护卫点、强制战 `L7-01` 高重矿机×2、可选战 `L7-O1` 旧矿站守卫（奖励 `high_g_reflex`）、矿站配重井闸口。
  2. `lhs_mine`（旧矿站配重升降井与核心层，8 个热点）：主谜题 **配重升降控制台**、矿工配重手册（无字面序列，给主副锚大小关系约束）、旧排异烧毁原型档（苗岚公开 417 排异零波动伏笔）、**L-1 晶振握手总线（解锁 417 右臂核心封存的 312 第 6 段 + 触发 6 格动态漫《六次失败》）**、强制 Boss `L7-BOSS` 沉锚 L-1、S4 抉择台（`s4_spawn = (1335, 645)`，宜居度 **6%**，留下短结局卡 / 启程解锁 `toi_700_d`）。
- **加难解谜：配重升降（`lhs_counterweight` · `src/prologue/ui/lhs_counterweight_puzzle_ui.gd`）**：
  - **机制**：3 组高重配重滑轮（`A` 主井配重 / `B` 副井阻尼 / `C` 井底拉锚）各 **4 档配重块数**（`1–4` 块），实时显示 3 项唯一线性耦合指标（系数矩阵行列式 `det = -24 ≠ 0`）：
    - 主缆静平衡 `T1 = 3*A + 2*B + C`（绿区目标 `= 19`）
    - 偏矩校零 `T2 = A - 2*B + C`（绿区目标 `= 3`）
    - 刹车阻尼 `B3 = 2*B + 2*C - A`（绿区目标 `= 6`）
  - **初始态**：`(A=1, B=4, C=1)`（立即确认失败；全 1 档 `(1,1,1)` 失败）。
  - **唯一真解**：**`(A=4, B=2, C=3)`** → `T1=19`, `T2=3`, `B3=6`。
  - **典型伪解陷阱**：`(A=3, B=3, C=4)` 得 `T1=19` 但 `T2=1≠3`、`B3=11≠6`，触发钢缆超载晃动警告并反馈三表偏高/偏低箭头，无限重试不卡死。
- **重力 3 张新卡（全 50 倍数，同步打规范 `tags`）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|---|---|---|
| `ballast_drop` | 配重坠落 | 2 | attack | 敌人 | 重力伤害 `1100`（目标在重力井/奇点井内 `+40%`）；代价：自身过载 `+1500` | `["gravity", "overload_build", "shield_break"]` | `L7-01` 奖励 |
| `deep_well` | 深重力井 | 2 | special | 格子 | 目标格铺 `gravity_well` `3` 回合（若已有重力井直接升阶为 `4` 回合 `singularity_well`）并造成 `300` 重力伤 | `["gravity", "tile_gravity", "displacement"]` | 矿站核心总线奖励 |
| `heavy_press` | 重压 | 2 | attack | 敌人 | 重力伤害 `650`；拉近 `1` 格；施加 `weaken` `2` 回合（若自身处于临界过载 `≥60%`，无视护盾） | `["gravity", "displacement", "weaken", "shield_break"]` | `L7-BOSS` 奖励 |

- **天气池（`lhs1140_pool` / `lhs1140_boss_pool`）**：
  - `high_gravity`（新·高重压境：重力 ×200%、`displacement_penalty: 1`；自动激活 `high_g_reflex`！超频 `hyper_high_gravity`：重力 ×300%、`displacement_penalty: 1`、重力井压伤 +250、每次出牌过载 +10%）
  - 复用 `calm`、`aurora`、`cold_snap`；`lhs1140_boss_pool` 为 `high_gravity: 7, cold_snap: 3, aurora: 2`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `lhs_ore_hauler`（高重矿机，normal）：HP `3500` / 盾 `1000` / 弱 `gravity` / 抗 `kinetic`；重锤压击 + 铺 `gravity_well`。
  - `lhs_mine_guard`（旧矿站守卫，elite）：HP `4000` / 盾 `1200` / 弱 `electromagnetic` / 抗 `kinetic`；配重盾冲 + 震地减攻。
  - `boss_l1`（沉锚 L-1，boss，`size_tiles: 2`）：HP `27000` / 盾 `3000` / 弱 `gravity` / 抗 `kinetic`；`tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "tile_gravity", "disruptor"]`。
    - **P1「沉锚锁地」**：自我锚定（免疫推拉）+ 钻地重力波（`1500`）+ 叠盾（`1500`），引导玩家用 `deep_well` / `singularity_crush` / `ballast_drop` 强行砸穿护盾。
    - **P2（HP ≤ 50%）「抬升震地」**：解除锁地腾空砸落，发动全场震地（`1800` 伤 + 随机 2 格铺 `gravity_well`），玩家可用 `heavy_press` 虚弱减伤与 `high_g_reflex` 扛过首击并趁其不锚定拖入奇点井反杀。
- **312 第 6 段原话（`d_l7_312_seg6`，由 417 右臂核心经 L-1 晶振密钥本地解密）**：
  > 「我试过六次。每一次，核心都在第二个月烧穿载体。第七次，我没有再找孩子——我把核心放进我儿子身上。」
- **6 格动态漫《六次失败》（`data/prologue/comics/lhs1140_six_failures.json`，S2 核心握手触发 + 登记为 `ch07` `comic_id`）**：
  1. 夜城第九层地下隐秘工作台，312 俯身检视六排发黑烧毁的实验接口板（冷灰+微弱琥珀光，不血腥、无文字）；
  2. 六条相继归零的心电与相位波动波形光带在暗屏上依次熄灭；
  3. 312 独自坐在管线阴影里，摘下眼镜按住额头，桌上摆着尚在微鸣的第七枚逆熵核心；
  4. 暖暗医疗保温摇篮里熟睡的婴儿 417，312 颤抖着将微型核心轻放在婴儿右臂旁；
  5. 稳定重合的双频光脉在婴儿手腕亮起（首次零排异平衡），312 轻声立誓「先保命，后反抗」；
  6. 画面切回 LHS 1140 b 冰冷矿站核心，417 凝视发光右臂、418 站在身侧轻按其肩（「他不是第七个被选中的人。他是第七次，有人想要相信未来。」）。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`lhs1140_comic`、`lhs1140_canyon`、`lhs1140_mine`、`lhs1140_puzzle`、`lhs1140_battle_hauler`、`lhs1140_boss_l1`、`lhs1140_s4`。

---

### 2.5 第八章 · TOI-700 d《长夜》（新历 401 年冬）

- **星图解锁与 EP**：由 `ch7_lhs1140_complete` 解锁 `toi_700_d`；**EP = 6**；主元素 **动能（极夜风带 + 极光位移连击）**。
- **探索区（2 个，复用 `PrologueAreaBase` helper）**：
  1. `toi700_night`（永夜冰海 · 风塔群，8 个热点）：K-7 冰脊停泊坪、极夜气象风标（林砚环流切变梯度与 W1/W2/W3 叶片约束提示）、冻裂冰海观测崖（伊内斯「盐冰种不出青菜」）、7 号破译风塔信标初现 `13` 槽位校验异常（`d_n8_slot13_log`，绝不提坐标/归巢）、强制战 `N8-01` 夜航守卫×2、可选战 `N8-O1` 风带回收机（奖励 `gale_combo`）、风带发电站防风闸门。
  2. `toi700_tower`（风带发电站 · 旧控制室，8 个热点）：主谜题 **风带叶片调角台**、冷存导航主柜（解谜后供电重启，调出 12 站列表 + 被抹零的第 13 槽位签名 `312`）、**312 第 7 段录音终端（`d_n8_312_seg7`，全作首次合法揭示「第十三颗被删掉了」）**、林砚统计反证 12 颗全带致命缺陷、强制 Boss `N8-BOSS` 夜航守卫 N-1、S4 抉择台（`s4_spawn = (1335, 645)`，宜居度 **20%**，留下短结局卡 / 启程解锁 **`k2_18b`**，星图真球体 `k2_18b.png` 即刻亮起！）。
- **加难解谜：风带叶片（`toi700_wind_blades` · `src/prologue/ui/toi700_blade_puzzle_ui.gd`）**：
  - **机制**：3 级串联涡轮叶片（`W1` 迎风导流翼 / `W2` 涡轮增压翼 / `W3` 尾流稳压翼）各 **4 档攻角**（`1档 15°` / `2档 30°` / `3档 45°` / `4档 60°`），实时绘制寒风粒子流线与 3 项唯一线性耦合仪表（行列式 `det = 12 ≠ 0`）：
    - 入流风压 `P = 2*W1 + W2 - W3`（目标 `= 5`）
    - 涡轮转速 `R = W1 + 2*W2 + W3`（目标 `= 13`）
    - 冰载抖振 `V = W1 - W2 + 2*W3`（目标 `= 4`）
  - **初始态**：`(W1=4, W2=1, W3=1)`（立即合闸失败；全 1 档 `(1,1,1)` 失败）。
  - **唯一真解**：**`(W1=2, W2=4, W3=3)`** → `P=5`, `R=13`, `V=4`。
  - **典型伪解陷阱**：`(W1=3, W2=3, W3=4)` 得 `R=13` 但 `P=5`、`V=8≠4`（抖振超限结冰告警，提示「迎风翼与尾流翼抖振失配，须压低迎风攻角并拉满增压翼」），无限重试不卡死。
- **动能 3 张新卡（全 50 倍数，同步打规范 `tags`）**：

| id | 名称 | 费 | 类型 | 目标 | 精确效果（×100） | `tags` | 获取途径 |
|---|---|---:|---|---|---|---|---|
| `aurora_dash` | 极光冲刺 | 1 | special | 空格 | 自身位移至 `2` 格内空格；抽 `1` 张；本回合下次切换主元素 `0 EP` | `["kinetic", "displacement", "draw", "phase_shift"]` | `N8-01` 奖励 |
| `gale_combo` | 风带连击 | 1 | attack | 敌人 | 动能伤害 `250 × 2`；本回合自身每位移过 `1` 次额外 `+1` 段（最多 `+3` 段） | `["kinetic", "displacement", "collision"]` | `N8-O1` 可选奖励 |
| `wind_shear` | 风切 | 2 | attack | 敌人 | 动能伤害 `550`；推远 `2` 格；施加 `vulnerable`（易伤 `+20%`）`2` 回合 | `["kinetic", "displacement", "collision", "vulnerable"]` | `N8-BOSS` 奖励 |

- **天气池（`toi700_pool` / `toi700_boss_pool`）**：
  - `eternal_frost`（新·长夜冰原：热能 ×50%、切态 `0 EP`、每回合多抽 `1` 张；超频 `hyper_eternal_frost`：全系 ×125%、热能 ×75%、切态 0 EP 且相变红利 ×2、多抽 2 张）
  - `wind_band`（新·极夜风带：动能 ×180%、碰撞溅射 `30%`、每回合末顺风推 1 名随机未锚定敌人 `1` 格；超频 `hyper_wind_band`：动能 ×280%、碰撞溅射 `75%`、每回合末全体未锚定敌人顺风推 `1` 格）
  - 复用 `gale`、`aurora`、`cold_snap`；`toi700_boss_pool` 为 `wind_band: 5, aurora: 4, eternal_frost: 3`。
- **敌人与两阶段 Boss（全 `is_mechanical: true`）**：
  - `toi700_night_guard`（夜航守卫，normal）：HP `3500` / 盾 `900` / 弱 `kinetic` / 抗 `gravity`；翼面风推 + 寒霜斩。
  - `toi700_reclaimer`（风带回收机，elite）：HP `4000` / 盾 `1100` / 弱 `thermal` / 抗 `gravity`；抗风滑步 + 牵引切割。
  - `boss_n1`（夜航守卫 N-1，boss，`size_tiles: 2`）：HP `27000` / 盾 `3000` / 弱 `kinetic` / 抗 `gravity`；`tags: ["mechanical", "heavy_shield", "multi_tile", "phase_boss", "disruptor"]`。
    - **P1「帆翼切风」**：展开巨翼吹风位移玩家 + 破冰俯冲（`1400–1700`）+ 叠盾（`1500`）。
    - **P2（HP ≤ 50%）「极光加速」**：切换至极光高频姿态，每回合连续执行 `2` 次动作（风切推拉 `700` + 追击斩 `1100`），鼓励玩家用 `aurora_dash` 0 费切态叠加 `gale_combo` 与 `wind_shear` 撞墙以快制快。
- **312 第 7 段原话（`d_n8_312_seg7`，CH08 合法首次提及「第十三颗被删」）**：
  > 「档案里原来有十三颗。第十三颗被删掉了，不是因为它不好。是因为它太好。」
- **6 格动态漫（`data/prologue/comics/toi700_arrival.json`）**：
  1. 永夜冰海与泛蓝挤压冰脊，天顶冷绿极光瀑布垂落，地平线仅现一线暗红矮星；
  2. 冰原上迎风旋转的旧风带发电塔群，K-7 顺着旧风塔信标贴冰降落；
  3. 结霜的发电站控制室内三组巨型涡轮调角连杆与冷光极光窗；
  4. 冷存导航台上 12 个星标亮起、第 13 号槽位被粗暴抹零闪烁孤红（无文字数字，纯几何星点与空槽！）；
  5. 帆状翼面的夜航守卫 N-1 在极光暴雪中张翼斩冰现身；
  6. 冰原尽头 K-7 再度升空，全息星图越过长夜指向深蓝无陆的下一站 K2-18b。
- **`CARD_ROGUE_PROLOGUE_STAGE` QA 预设（7 个）**：`toi700_comic`、`toi700_night`、`toi700_tower`、`toi700_puzzle`、`toi700_battle_guard`、`toi700_boss_n1`、`toi700_s4`。

---

### 2.6 `star_worlds.json` 与三大 Ontology 同步清单

- **`star_worlds.json` 解锁链（7 → 10 星球，100% 真球体无回退）**：
  - `trappist_1e`（已有球体 `trappist_1e.png`，由 `ch5_teegarden_complete` 解锁）→ 补齐 `landing_sites: [trappist_plain, trappist_relay]`
  - `lhs_1140_b`（`unlocked_by: "ch6_trappist_complete"`, `sprite: "res://assets/prologue/star/lhs_1140_b.png"`, `landing_sites: [lhs_canyon, lhs_mine]`）
  - `toi_700_d`（`unlocked_by: "ch7_lhs1140_complete"`, `sprite: "res://assets/prologue/star/toi_700_d.png"`, `landing_sites: [toi700_night, toi700_tower]`）
  - `k2_18b`（`unlocked_by: "ch8_toi700_complete"`, `sprite: "res://assets/prologue/star/k2_18b.png"`, `landing_sites: []`，CH09 预告球体！）
- **`combat_synergy_tags.json` 增量**：
  - `tag_vocabulary`：现有 42 个规范词已完整覆盖电磁/重力/动能/位移/电荷/眩晕/护盾/虚弱/易伤，无需膨胀词表（或按需补 1 个 `wind_push` 不必——直接复用 `displacement` + `collision` 保持 42 词精简！）；
  - `weather_synergies` 追加 5 条：`thin_air`、`magnet_storm`、`high_gravity`、`eternal_frost`、`wind_band`；
  - `boss_counter_profiles` 追加 3 条：`boss_e1`（主克制 `electromagnetic`/`charge`/`ep_economy`，避 `thermal`）、`boss_l1`（主克制 `gravity`/`tile_gravity`/`shield_break`，避 `kinetic`）、`boss_n1`（主克制 `kinetic`/`displacement`/`collision`，避 `gravity`）；
  - `chapter_deck_prep` 追加 3 条：`ch06`（`trappist_pool`）、`ch07`（`lhs1140_pool`）、`ch08`（`toi700_pool`）。
- **`chapter_templates.json` 增量**：追加 `ch06`、`ch07`、`ch08`，全部列出完整 `required_art_paths`（每章 16 张 + 对应本星球与下星球球体校验）。

---

## 三、Zero-Overlap 高工艺美术资产清单（共 48 张，每章 16 张）

> **文件所有权铁律（0 重叠）**：美术 Worker **仅写入** `01-Godot工程/assets/...` 下新图像与 `.import`，**绝不触碰** `.gd` / `.json` / `.tscn` / `unit_layout.json` / `assets/audio/`；程序 Worker 负责代码、JSON、`unit_layout.json` 锚点及 `BG_GRID` 透视校准。
> **通用画风与禁忌门禁（严格对齐 `03-全流程总策划与接力包/06-设定集/05-美术规范.md` 与 `CH05_ART_MANIFEST.md`）**：
> - 手绘钢笔线稿 + 局部做旧上色，旧铆接钢/锈蚀金属/线缆，90% 黑白灰 + ≤3 个星球点缀色；
> - **绝对禁止**：任何画面文字、字母、数字、刻度数字、Logo、UI、边框、水印、月亮/卫星、热气球、日系厚涂/3D 光滑渲染；
> - **左向精抠管线**：全部敌方/Boss 单位严格**朝左（Facing LEFT）**、纯 `#FFFFFF` 白底出图 → 走 `01-Godot工程/tools/cutout_clean.swift` 精抠去白边 + 人工双色深灰板复核封闭白洞；
> - **透明星球球体管线**：居中球体纯 `#000000` 出图 → 2.5px 边内缩 + 4× 超采样圆抗锯齿 Alpha 蒙版 → `512×512` RGBA PNG，确保星图 0 扁平程序圆回退。
> - **注意**：`assets/prologue/star/trappist_1e.png` 已在 Batch 1 Stage 4A 落地并过检，**严禁重复覆盖**；CH06 负责产出 `lhs_1140_b.png`、CH07 产出 `toi_700_d.png`、CH08 产出 **`k2_18b.png`**！

### 3.1 CH06 TRAPPIST-1e《磁暴》— **16 张**

- **官方概念参考图**：`03-全流程总策划与接力包/06-设定集/01-星球设定/world_06_trappist.jpg`、`03-全流程总策划与接力包/06-设定集/03-章节照片/CH06/ch06_01.jpg` / `ch06_02.jpg` / `ch06_03.jpg`（含 CH07 球体参考 `world_07_lhs1140.jpg`）。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/trappist_plain/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视黑岩磁暴原野：左 K-7 绝缘停泊坪、中斜插旧 K 系列船残骸与电弧地缝、右高耸旧磁层天线塔群与地下防磁闸门；无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/trappist_relay/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视磁层天线控制室：左防磁闸廊、上中三组巨型铜铁线圈与地面灼痕、中空白屏幕相位台、右开阔八角高压铁栅 E-1 交战坪；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_trappist_relay_2d.png` | `1672×941` RGB PNG | 下半 ~55% 开阔黑岩与铆接铁栅供 6×3 网格叠加；上方蓝紫磁暴弧、旧天线塔群、暗红矮星与 2 颗极小暗淡共振行星（绝非月亮） |
| 4 | 左向精抠单位 | `assets/art/units/trappist_mag_guard.png` | `~850–1050px` RGBA PNG | **朝左**：磁暴守卫——带避雷针背架、蓝紫电弧发射臂与接地绝缘足的重装机兵；白底精抠去白洞 |
| 5 | 左向精抠单位 | `assets/art/units/trappist_reclaimer.png` | `~850–1050px` RGBA PNG | **朝左**：磁暴回收机——加装法拉第铜网护甲与电容抓爪的夜城回收机兵；白底精抠 |
| 6 | 左向精抠 Boss | `assets/art/units/boss_e1.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch06_03.jpg`，高塔状重型磁暴中继机 E-1，三层铜线圈翼面喷吐蓝白闪电，底部粗电缆锚定；无文字编号 |
| 7 | 电磁卡面 | `assets/art/cards/charge_primer.jpg` | `1152×864` RGB JPG (q=92) | 起电：低饱和冷电蓝 `#64C8FF`，高频引雷探针激出环形静电荷脉冲波纹，全出血无框无字 |
| 8 | 电磁卡面 | `assets/art/cards/ion_storm.jpg` | `1152×864` RGB JPG (q=92) | 离子风暴：黑岩上方撕裂的蓝紫高压离子雷暴链在多具机械剪影间弹射跳弧，全出血无字 |
| 9 | 电磁卡面 | `assets/art/cards/surge_coil.jpg` | `1152×864` RGB JPG (q=92) | 超导线圈：三环缠绕旧铜线的超导蓄能线圈在过载白蓝电光中凝出护盾光环，全出血无字 |
| 10–15 | 6 格动态漫 | `assets/prologue/comic/trappist_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.3 6 格分镜（共振行星与极光→天线塔群→旧 K 船残骸→三巨型线圈→E-1 苏醒→星图指向 LHS 1140 b）；保持 K-7 四翼切面一致性，无字无框 |
| 16 | 下站星球真球体 | `assets/prologue/star/lhs_1140_b.png` | `512×512` RGBA PNG | **CH07 预告球体**（参考 `world_07_lhs1140.jpg`）：透明底圆形致密暗黑玄武岩超级地球，覆厚重灰靛大气层与红矮星微弱边缘光，无卫星无环 |

### 3.2 CH07 LHS 1140 b《高重》— **16 张**

- **官方概念参考图**：`03-全流程总策划与接力包/06-设定集/01-星球设定/world_07_lhs1140.jpg`、`03-全流程总策划与接力包/06-设定集/03-章节照片/CH07/ch07_01.jpg` / `ch07_02.jpg` / `ch07_03.jpg`（含 CH08 球体参考 `world_08_toi700.jpg`）。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/lhs_canyon/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视高重玄武岩峡谷：左重压下沉的 K-7 着陆坪、中被重力压弯的旧钢桁架与慢尘裂谷、右高耸旧矿站外壁与电梯塔基座；无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/lhs_mine/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视旧矿站配重升降层：左电梯井道与三组粗铁链巨型配重块、中旧工程台与 L-1 握手总线、右深矿钻探大厅 L-1 交战坪；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_lhs_mine_2d.png` | `1672×941` RGB PNG | 下半 ~55% 深黑玄武岩与重型矿站承重钢板；背景压弯钢梁、笔直拉紧的巨型铁链与峡谷外低悬暗红矮星（仅一颗恒星，无卫星） |
| 4 | 左向精抠单位 | `assets/art/units/lhs_ore_hauler.png` | `~850–1050px` RGBA PNG | **朝左**：高重矿机——低矮粗壮的六轮/重履带高重钻矿车，带液压压桩臂与暗紫重力稳压核；白底精抠 |
| 5 | 左向精抠单位 | `assets/art/units/lhs_mine_guard.png` | `~850–1050px` RGBA PNG | **朝左**：旧矿站守卫——浑厚配重盾甲与重锤臂的矿道重装守卫机；白底精抠 |
| 6 | 左向精抠 Boss | `assets/art/units/boss_l1.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch07_03.jpg`，匍匐压地的巨型钢兽状钻探锚定机 L-1，液压四足扎入岩层、机身环绕引力漩涡碎石；无字 |
| 7 | 重力卡面 | `assets/art/cards/ballast_drop.jpg` | `1152×864` RGB JPG (q=92) | 配重坠落：重力靛紫 `#9B7BFF` + 重铁灰，巨型铸铁配重块扯断链条在 1.87g 下轰然砸裂玄武岩地面，全出血无字 |
| 8 | 重力卡面 | `assets/art/cards/deep_well.jpg` | `1152×864` RGB JPG (q=92) | 深重力井：地层深处扭曲塌陷的同心重力漩涡井口，将周边碎石钢屑向中心深渊吸拽，全出血无字 |
| 9 | 重力卡面 | `assets/art/cards/heavy_press.jpg` | `1152×864` RGB JPG (q=92) | 重压：厚重半透明引力力场压板自上而下将金属机械剪影死死钉裂在玄武岩板上，全出血无字 |
| 10–15 | 6 格动态漫《六次失败》 | `assets/prologue/comic/lhs1140_six_failures/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.4《六次失败》6 格分镜（312 地下工作台六排烧毁接口→波形熄灭→孤坐按额→婴儿保温舱放核心→双频光脉亮起→矿站内 417 与 418）；冷灰+琥珀光，不血腥、无文字数字、无外星/井主 |
| 16 | 下站星球真球体 | `assets/prologue/star/toi_700_d.png` | `512×512` RGBA PNG | **CH08 预告球体**（参考 `world_08_toi700.jpg`）：透明底圆形潮汐锁定行星——大片深蓝冰封海洋与泛白冰脊、边缘一线暖红晨昏带与淡绿极光弧，无卫星 |

### 3.3 CH08 TOI-700 d《长夜》— **16 张**（含 CH09 `k2_18b.png` 真球体！）

- **官方概念参考图**：`03-全流程总策划与接力包/06-设定集/01-星球设定/world_08_toi700.jpg`、`03-全流程总策划与接力包/06-设定集/03-章节照片/CH08/ch08_01.jpg` / `ch08_02.jpg` / `ch08_03.jpg`（含 CH09 球体参考 `world_09_k218b.jpg`）。

| # | 类别 | 目标路径（相对 `01-Godot工程/`） | 规格 / 格式 | 构图与精抠要求 |
|---:|---|---|---|---|
| 1 | 3/4 俯视探索图 | `assets/prologue/map/toi700_night/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视永夜冰海风塔群：左泛蓝挤压冰脊与 K-7 锚泊区、中冻裂冰面木钢栈桥与气象风标、右高大旧风带发电塔基座与极光映雪；无人/无字/无卫星 |
| 2 | 3/4 俯视探索图 | `assets/prologue/map/toi700_tower/background.png` | `1920×1080` RGB PNG | 原创 40° 俯视风带发电站控制室：左防风气闸、上中三组结霜巨型涡轮调角机构、中冷存导航台（空白几何屏无字）、右全景冰窗 N-1 交战甲板；无人/无字 |
| 3 | 2D 战斗底图 | `assets/art/backgrounds/bg_toi700_tower_2d.png` | `1672×941` RGB PNG | 下半 ~55% 结霜铆接钢板与蓝白冰面；背景风带涡轮剪影、漫天冷绿极光帘幕与地平线一线暗红矮星（无卫星） |
| 4 | 左向精抠单位 | `assets/art/units/toi700_night_guard.png` | `~850–1050px` RGBA PNG | **朝左**：夜航守卫——带流线风翼、防冰涂装与寒霜切割刃的轻快巡航机兵；白底精抠 |
| 5 | 左向精抠单位 | `assets/art/units/toi700_reclaimer.png` | `~850–1050px` RGBA PNG | **朝左**：风带回收机——加装抗风尾舵与双钩锁的冰原回收机兵；白底精抠 |
| 6 | 左向精抠 Boss | `assets/art/units/boss_n1.png` | `~900–1100px` RGBA PNG | **朝左（2-tile 巨体）**：参考 `ch08_03.jpg`，帆状宽幅双翼自动风带守卫 N-1，流线冷铁机身、尾涡喷口与极光冰刃翼面；无字 |
| 7 | 动能卡面 | `assets/art/cards/aurora_dash.jpg` | `1152×864` RGB JPG (q=92) | 极光冲刺：动能冷蓝 `#58A6FF` + 极光冷绿，右臂义体推进残影在冰面高速折线突进划出极光尾迹，全出血无字 |
| 8 | 动能卡面 | `assets/art/cards/gale_combo.jpg` | `1152×864` RGB JPG (q=92) | 风带连击：暴风切线中连续三道交错冲击拳影撕开冰屑气浪，全出血无字 |
| 9 | 动能卡面 | `assets/art/cards/wind_shear.jpg` | `1152×864` RGB JPG (q=92) | 风切：两股反向冰蓝色高压风刃在空中对撞撕裂钢板护甲，全出血无字 |
| 10–15 | 6 格动态漫 | `assets/prologue/comic/toi700_arrival/panel_01.png` .. `panel_06.png` | `1920×1080` RGB PNG ×6 | 对应 §2.5 6 格分镜（永夜冰海极光→风塔降落→三涡轮调角室→12 星标+第 13 空槽孤红纯几何图→N-1 张翼现身→星图指向深蓝 K2-18b）；绝对无文字数字 |
| 16 | **CH09 预告真球体** | **`assets/prologue/star/k2_18b.png`** | **`512×512` RGBA PNG** | **CH09 K2-18b 必含真球体**（参考 `world_09_k218b.jpg`）：透明底圆形全海洋亚海王星——无任何陆地！深蓝偏青无尽洋面、白色巨型大气风暴涡旋与隐约青绿生物荧光云纹，透明外圈、无卫星无环无字 |

> **Batch 2 美术资产总计**：`16 (CH06) + 16 (CH07) + 16 (CH08，含 CH09 k2_18b.png) = 48 张`全新 100% 真美术资产（零占位、零重叠）。

---

## 四、音频（BGM / SFX）与 BreezeBlue 配音方案

### 4.1 3 首无缝循环环境 BGM（44.1 kHz 立体声 OGG，`-18~-19 LUFS`，`loop=true`）

延续 Batch 1 自研离线程序化合成管线（Python + `ffmpeg` `libvorbis` q=5 + 两遍 `loudnorm` + 4.0s 等功率环形交叉淡化，100% 原创可商用，无第三方采样），并接入 `PrologueAudio.BGM_PATHS` 与区域路由映射（Boss 战、动态漫、星图继续沿用 `main_bgm.ogg`）：

| 目标文件（`01-Godot工程/assets/audio/bgm/`） | 路由区域 | 时长 / 响度 | 声学设计与情绪 |
|---|---|---|---|
| `trappist_ambient.ogg` | `trappist_plain`、`trappist_relay` | `26.0s` / `-18.5 LUFS` | 稀薄高频气流噪声 + 60 Hz 稀疏正弦电磁脉冲 + 轻微静电劈啪与低频磁暴抖动；无鼓、不压人声 |
| `lhs1140_ambient.ogg` | `lhs_canyon`、`lhs_mine` | `28.0s` / `-18.5 LUFS` | 极慢深沉的 41.2 Hz 亚低频压迫 Drone + 稠密空气沉坠闷响 + 稀疏重铁链绷紧金属共鸣 |
| `toi700_ambient.ogg` | `toi700_night`、`toi700_tower` | `28.0s` / `-18.5 LUFS` | 永夜冰原稳定带通寒风 + 远空高薄空灵泛音（极光感）+ 冰脊轻微深层裂响；辽阔冷静而不恐怖 |

- **新增程序化 SFX（`SfxSynth` & `PrologueAudio`，严禁重命名任何既有 SFX）**：
  - CH06：`magnet_pulse`（磁暴脉冲格触发）、`coil_switch`（磁层线圈相位切换）、`fuse_pop`（保险丝烧断短爆）
  - CH07：`heavy_thud`（高重砸地闷响）、`chain_clank`（矿站配重铁链拉动）、`core_unlock`（417 右臂核心晶振握手解密）
  - CH08：`wind_gust`（极夜风带顺风推格）、`blade_pitch`（风塔涡轮叶片调角）、`aurora_shimmer`（极光冲刺 0 费切态）

### 4.2 BreezeBlue 配音预算与个人音色槽位规划（**0 新增槽位，0 API Key 入仓**）

- **个人音色槽位现状**：账号当前占用 **`12/20`**（Phase 0-B 已按实拍立绘重做 8 名核心配角 + 保留原版 417/418/旁白 + 1 历史其他用途槽位），剩余 **`8` 个空位**。
- **Batch 2 新增个人槽位数 = `0`**（维持 **`12/20`**，保留全部 `8` 个空位给 CH12–CH14 的 `井主` / `守巢者` 等终局存在）：
  - 全 8 位 K-7 船员（`417` `voc_548ttgz4v6pd`、`418` `voc_rw3gy8k6ea72`、`老陈` `voc_mvhtw9vnmsz8`、`托马` `voc_fknycf4tmgsc`、`伊内斯` `voc_gfnujayzu94r`、`苗岚` `voc_vbgpgayg9rmb`、`7` `voc_dmygncacknrm`、`林砚` `voc_mbxnyzdjwqv9`）与 `312`（`voc_37rfhedn863n`）100% 复用 Phase 0-B 定稿独占音色；
  - 站内旧终端与三位 Boss（`磁暴中继 E-1` / `沉锚 L-1` / `夜航守卫 N-1`）复用 `narr`（`voc_dbcqe5r7ua5a`）配冷感机械指令 `instructions`；
  - 可选回收机/守卫通讯复用非独占中文预设 `recycler`（`voc_cc9mhfrqw4z2`，`speed=0.94, pitch=0.80`）。
- **逐章精炼配音条数预算（共 `130` 条，零废话注水）**：

| 章节 | 关键对白 | 6 格动态漫语音 | Boss / 战斗语音 | 章节小计 | 覆盖重点 |
|---|---:|---:|---:|---:|---|
| **CH06 TRAPPIST-1e** | 34 | 6 | 2 | **42** | 稀薄大气抵港、林砚/伊内斯物理细节、磁层天线提示、312 第 5 段、E-1 两阶段、S4 与 EP 6 模块 |
| **CH07 LHS 1140 b** | 36 | 8 | 2 | **46** | 1.87g 压迫、配重与慢尘、苗岚公开 417 排异零波动、L-1 核心解密 312 第 6 段 +《六次失败》312/418 旁白、L-1 两阶段、S4 |
| **CH08 TOI-700 d** | 34 | 6 | 2 | **42** | 永夜冰海、7 发现 13 槽位被抹零、312 第 7 段首次合法揭示「第十三颗被删」、林砚统计反证、N-1 两阶段、S4 解锁 K2-18b |
| **Batch 2 合计** | **104** | **20** | **6** | **130** | 统一登记 `data/prologue/voice_manifest.json`，通过 `tools/voice/generate_voice_breeze.py --workers 2` 生成 |

- **密钥安全铁律**：本文档与仓库**严禁写入任何 `BREEZE_API_KEY` / Ark Key / Token / `.env`**；配音合成时仅通过当前 shell 环境变量注入，跑完立即校验工作区无任何密钥残留。

---

## 五、自动化门禁、战斗模拟与 `macmini` 真机 Metal GPU 验收清单

### 5.1 全量自动化无头门禁（27 套 → **30 套**，0 失败 / 0 `SCRIPT ERROR`）

1. **既有回归测试同步**：
   - `test_data_loader.gd`（89 卡 / 19 天气 / 19 超频 / 11 地形 / 35 敌人 / 3 新遭遇池）；
   - `test_seven_elements_foundation.gd`（89 卡 / 19 天气 / 19 超频 + 验证 `high_g_reflex` 在 `high_gravity` 天气自动触发）；
   - `test_prologue_data.gd`（23 区域 / 31 战斗 + CH06–CH08 分章剧透边界校验）；
   - `test_ui_layout.gd`（89 卡加载 + 顶栏选格零撞角回归）；
   - `test_prologue_vfx_bgm_brand.gd`（登记 3 首新无缝环境 BGM 与新增 SFX）。
2. **永久本体论与品质门禁升级（`test_ontology_integrity.gd`）**：
   - **全敌 `.ctex` 与真渲染门禁（`test_10`）**：升级断言 `enemies >= 35`，全 35 敌必须具备 `ResourceLoader` 纹理 + `.import` + `.godot/imported/*.ctex` + `unit_layout.json` 有效包围盒，并在真实 `BattleStage` 实例化 `e6_mag_guards` / `e6_boss_e1` / `l7_ore_haulers` / `l7_boss_l1` / `n8_night_guards` / `n8_boss_n1`；
   - **多敌错列门禁（在 `test_10` 追加）**：遍历所有章节 `>=2` 敌遭遇，强制断言任意两敌 `col` 互异 **AND** `row` 互异，永久杜绝贴图重叠；
   - **全字库 OTF `cmap` 缺字 + CJK 避头尾折行门禁（`test_09`）**：自动扫描 CH06–CH08 全部新增 JSON/GDScript 字符 0 豆腐块，并新增 CH07《六次失败》与 CH08 第 13 颗关键长句避头尾回归测试；
   - **解谜防平庸门禁（`test_11_puzzle_anti_triviality_gate`）**：追加 CH06/07/08 禁字面剧透词表（`"3-4-2"` / `"4-2-3"` / `"2-4-3"` / `"X=3"` / `"A=4"` / `"W1=2"` 等），并实机实例化 `TrappistAntennaPuzzleUI`、`LhsCounterweightPuzzleUI`、`Toi700BladePuzzleUI` 断言「立即确认失败 + 全 1 档失败 + 伪解陷阱失败 + 唯一推导解成功」；
   - **星图全真球体门禁（`test_07`）**：扩展覆盖至 `["earth", ..., "trappist_1e", "lhs_1140_b", "toi_700_d", "k2_18b"]` 共 **10 颗真球体 PNG + `.import` + `ResourceLoader.exists`**。
3. **新增 3 套章节专项无头测试**：
   - `01-Godot工程/tests/test_prologue_trappist.gd`（EP=5 入章、稀薄大气/磁暴脉冲格、`charge_primer`/`ion_storm`/`surge_coil`、磁层天线谜题、E-1 两阶段、312 第 5 段、`resonance_capacitor` 发放后跨存档 EP=6）；
   - `01-Godot工程/tests/test_prologue_lhs1140.gd`（EP=6 继承、高重位移惩罚 + `high_g_reflex`、`ballast_drop`/`deep_well`/`heavy_press`、配重谜题、L-1 两阶段、右臂核心解密 312 第 6 段 +《六次失败》漫画触发、零 CH08+ 剧透）；
   - `01-Godot工程/tests/test_prologue_toi700.gd`（EP=6 继承、长夜/风带顺风推格、`aurora_dash`/`gale_combo`/`wind_shear`、风带叶片谜题、N-1 两阶段双动、312 第 7 段合法首提第十三颗且零坐标/归巢/井主泄密、S4 解锁 `k2_18b` 存档读写）。
4. **编译、工程完整性与无头战斗模拟**：
   - `godot --headless --path 01-Godot工程 --import`（0 errors, 0 warnings）；
   - `check_scripts_compile.gd`（全脚本 0 broken）+ `check_godot_project.py`（0 errors, 0 warnings）；
   - `sim_runner.gd` 扩展至 **8 套件**（`--trials=100`, `--prologue`, `--ch03`, `--ch04`, `--ch05`, **`--ch06`**, **`--ch07`**, **`--ch08`**）：验证基础 4 系卡组胜率 `≥ 55%`（无死锁）、本章主题协同卡组胜率 **`75%–90%`**、Boss 无一击秒杀。

### 5.2 `macmini` 真机 Metal GPU 精选实拍验收清单（共 12 帧）

> **硬件铁律**：绝不在主力 MacBook 弹窗启动 GUI 版 Godot；全部真机实拍通过 SSH 在 `macmini` 使用 `CARD_ROGUE_PROLOGUE_STAGE` 确定性直达执行并逐帧人工读图复核（查 0 豆腐块、0 孤立行首标点、0 贴图白边/重影、0 敌方重叠、0 星图程序圆、0 HUD 遮挡）。

| 序号 | 截图文件名 | QA 预设 | 核心验收点 |
|---:|---|---|---|
| 1 | `shot_b2_01_ch06_comic.jpg` | `trappist_comic` | CH06 动态漫：暗红矮星+共振行星（无卫星）、CJK 避头尾换行 |
| 2 | `shot_b2_02_ch06_puzzle.jpg` | `trappist_puzzle` | 磁层天线 4 档耦合 UI、零字面答案、波形与 3 表清晰无裁切 |
| 3 | `shot_b2_03_ch06_guards.jpg` | `trappist_battle_guard` | `e6_mag_guards` 双敌异列异行零重叠、`charged_field` 特效、横幅安全走廊 |
| 4 | `shot_b2_04_ch06_boss_e1.jpg` | `trappist_boss_e1` | `boss_e1` 2-tile 左向精抠、磁暴场地、EP=5 / 存熵卡面无糊 |
| 5 | `shot_b2_05_ch07_canyon.jpg` | `lhs1140_canyon` | CH07 3/4 俯视高重峡谷、角色点地与 NPC/热区碰撞净距 |
| 6 | `shot_b2_06_ch07_six_failures.jpg` | `lhs1140_comic` | 《六次失败》6 格动态漫情感高潮帧、无字无血腥、避头尾字幕 |
| 7 | `shot_b2_07_ch07_puzzle.jpg` | `lhs1140_puzzle` | 配重升降 3 表耦合 UI、零字面剧透、高重主题配色 |
| 8 | `shot_b2_08_ch07_boss_l1.jpg` | `lhs1140_boss_l1` | `boss_l1` 2-tile 左向精抠、EP=6 稳定继承、`high_gravity` 星象盘 |
| 9 | `shot_b2_09_ch08_night.jpg` | `toi700_night` | CH08 永夜冰海与极光风塔 3/4 俯视底图、热点可交互 |
| 10 | `shot_b2_10_ch08_puzzle.jpg` | `toi700_puzzle` | 风带叶片 3 级调角 UI + 风线 Canvas、零字面剧透 |
| 11 | `shot_b2_11_ch08_boss_n1.jpg` | `toi700_boss_n1` | `boss_n1` 2-tile 帆翼左向精抠、`wind_band` 风带与极光特效 |
| 12 | `shot_b2_12_ch08_starmap_k218b.jpg` | `toi700_s4` → 星图 | CH08 S4 解锁 K2-18b 后打开星图：确认 `trappist_1e`/`lhs_1140_b`/`toi_700_d`/`k2_18b` **全为 512×512 透明真球体，0 程序圆回退** |
