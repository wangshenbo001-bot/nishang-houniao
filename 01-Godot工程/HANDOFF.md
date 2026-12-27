# 《逆熵-候鸟》跨 Agent 开箱即用交接文档（HANDOFF）

> **最后更新**：2026-12-26（强制引导、命名后显示名字、火星/后续星球路线修正；后续全流程总策划与交接包见仓库根 `03-全流程总策划与接力包/`）  
> **适用对象**：任何即将接手开发、审阅、打包、数值调优或内容扩展的 AI Agent 与协作者。**通读本文件即可立即上手，无需翻找历史对话记录。**
>
> **后续章节接手**：先看 `03-全流程总策划与接力包/START-HERE.md`、`SKILL.md`、`01-MASTER-ARC.md`、`02-CHAPTERS/CH02-VENUS.md`、`03-SYSTEMS/IMPLEMENTATION_ROADMAP.md`；本包含 CH02–CH14 全流程设计、7 元素/50 新卡/天气/EP 变化、每星球 1 张设定图、每人 1 张设定图、每章 3 张概念照。当前实际完成仍只到序章 + 火星 S1–S5，后续为待实现设计。

---

## 1. 项目定位与不可违背的铁律

### 1.1 正式品牌与当前阶段边界
- **游戏正式名称**：**《逆熵-候鸟》**（英文副题 `NEGENTROPY : MIGRATORY BIRD`）。全仓所有用户可见 UI、窗口标题、`project.godot` 与打包产物均已统一去 `Card Rogue` 化（仅保留历史技术环境变量名 `CARD_ROGUE_PROLOGUE_STAGE`、`CARD_ROGUE_LAYOUT` 与仓库目录名 `card-rogue`）。
- **引擎版本**：**Godot 4.8-stable（Forward+）**，本机安装于 `/Applications/Godot.app`，CLI 软链 `/Users/lee/.local/bin/godot`。
- **品类红线（重要）**：本项目**不是**传统单局重开 / 永久死亡 / 肉鸽爬塔商店（Roguelike）游戏。后续大框架走向**永久解锁收藏、战前针对环境配卡、叙事推进与技能树养成**；当前阶段已完成并锁定：
  1. **2D 6×3 透视战术卡牌战斗核**（纯规则核 ×100 整数确定性结算 + 商业级战斗 UI、重做三元素 VFX 与 27 枚图标）；
  2. **序章《断光》v1.1 完整可玩主流程**（P1–P6 六张 3/4 俯视探索地图、双向物理互联、实时小地图 + `M` 全地图、12 条线索与 4 条结论线索板、4 处偶遇锚点 × 2 变体、P4 接线与 P5 终端 `417` 解谜、固定商店、7 号遗漏回收、4 必打 + 2 可选 2D 战斗桥接与 K-7 升空结局）。

### 1.2 叙事与设定红线
- **叙事基线**：[`docs/PROLOGUE_SPEC_V1_1.md`](docs/PROLOGUE_SPEC_V1_1.md)（序章；配图已归档至 `docs/prologue-spec-images/`），一致性审计见 [`docs/PROLOGUE_CONSISTENCY_AUDIT.md`](docs/PROLOGUE_CONSISTENCY_AUDIT.md)；作者 2026-12-24 定稿的夜城前史、凡恩交易与神经相位迁移见 [`docs/NIGHT_CITY_ORIGIN_V1_0.md`](docs/NIGHT_CITY_ORIGIN_V1_0.md)。
- **角色年龄铁律（2026-12-24 Sembo 修正）**：**417（17 岁）与 418（17 岁）同龄**（`data/prologue/config.json` 已锁定 `"character_ages": { "417": 17, "418": 17 }`）。全仓严禁再出现「418 为 26 岁」的旧背景表述。
- **旧稿与序章红线**：旧稿的“392 先遣队、凡恩为名单受害者、哈尔登 / 沃斯”仍不得引入。作者 2026-12-24 另定的夜城前史（约四百年前的“第一批”、凡恩是隐藏首领/换体永生者）只作为后续/前史基线，序章 P1—P6 不提前揭示；其中 312 的定位已按 2026-12-25 晚口径改为“被派出去的上一批探索队高级工程师**顾长明**，逃回后窃得 312 身份、潜伏结婚生子、被凡恩提前找到杀死”；详见 [`docs/NIGHT_CITY_ORIGIN_V1_0.md`](docs/NIGHT_CITY_ORIGIN_V1_0.md)。
- **自定义姓名占位符**：对白严禁硬编码「江渡 / 苏未晞 / 顾晚」，统一使用 `{hero}`、`{guide}` 由 `PrologueState.format_text()` 运行时替换。

### 1.3 硬件与执行纪律
- **绝对禁止在主人本机启动 GUI 窗口或 `.app`**：在开发主机上**严禁**运行不带 `--headless` 的 Godot 或打开任何 `.app` / GPU 截图！本机仅允许 `godot --headless`（测试、静态检查、无头模拟、无头导出）。所有实机 Metal GPU 画面冒烟与真机验收一律交由 `macmini` 节点执行。该纪律针对原 macOS 开发主机；Windows 构建机可按下文 §5.1 与 `WINDOWS.md` 导出并在本机做启动冒烟。
- **×100 整数数值纪律**：生命、伤害、护盾、过载统一采用 ×100 整数尺度（如 6500 血、500 伤、过载上限 10000 = 100%），EP（熵）不放大（初始 4）。**先改文档与 `data/*.json`，再改代码**，严禁在脚本内硬编码偷改数值。
- **三层解耦**：`src/core/` 严禁引用任何 `Node` / UI / 音频类，确保可纯无头固定种子复现。
- **目录边界**：严禁触碰 `/Users/lee/Documents/Sembo Games` 以外的任何目录。

### 1.4 2026-12-24 体验升级（本轮）

- **全量角色语音（v0.8 混编：BreezeBlue 主角 + 预设 NPC）**：118 个序章对白节点逐句配音（`assets/prologue/voice/lines/<dialogue_id>_<node_idx>.mp3`，清单 [`data/prologue/voice_manifest.json`](data/prologue/voice_manifest.json)），另有 42 句动态漫旁白（opening 8 + departure 8 + 火星《赤沙》26）、5 句战斗语音和 36 句 NPC 固定短句，共 201 条。**4 个独占音色互不重合、也不给任何普通 NPC**：417 = 男主·417 `voc_548ttgz4v6pd`；418/通讯器 = 女主·418 `voc_rw3gy8k6ea72`；旁白/系统/逆熵核心/终端/喇叭/空船日志 = 夜城旁白·男声 `voc_dbcqe5r7ua5a`；凡恩/通讯器 = 深思先生 `voc_reys5un5t4ed`。**普通 NPC 用预设音色**：门房老李/老板 = BreezeBlue 专业翻译官 `voc_cc9mhfrqw4z2`；苗岚 = 香农小姐 `voc_b86bfwct4cjn`；7 = Edge 云希（+5%/+4Hz）；老陈 = 云健（-8%/-14Hz）；托马/船工 = 云扬；情报商/维修工 = 云希（不同 rate/pitch 与降调）；地头蛇 = 云健（+6%/-4Hz）；伊内斯 = 晓晓；孩子 = 云夏（童声）。417/418 每一句在生成器 `TONES` 里有单独的语气提示（结合语境与标点），与基础人设一起送给 BreezeBlue；旁白固定 `voc_dbcqe5r7ua5a`。生成器 [`tools/voice/generate_voice_breeze.py`](tools/voice/generate_voice_breeze.py) 支持 `--force` / `--only` / `--ids` / `--workers` 续跑，动态漫文件自动裁首尾静音。`{hero}` / `{guide}` 读成“你”，编号读中文（四一七 / 三一二）。
- **动态对话新 UI**：对话面板改为深棕旧档案纸底纹（`assets/prologue/ui/dialogue_paper.png` + `PrologueTheme.make_paper_panel()`）；长句和显式换行会自动撑高面板，不再裁切。带完整语音的节点不再叠机械打字音。
- **战斗过场**：`PrologueBattleTransition` 统一提供 3 秒开战提示（`data/prologue/battle_intro.json`：遇敌原因 + 战斗标题，B04 用“最终阻截”红金风格）和 3 秒收尾（“暂时安全了”+ 417 叹气语音 `voice/battle/battle_end_safe.mp3`）；无头模式跳过等待以保持测试速度。
- **动态漫回归并打通章节衔接**：`PrologueComicPlayer` 复用三组数据 `data/prologue/comics/opening.json`（新游戏开场）、`departure.json`（结局“启程”按钮后的离地）、`mars_prelude.json`（下一章开场预演）。开场旁白文案已重写，不与 P1 第一段系统台词重复。结局页新增“启程 · 下一站”；以后第一章落地后，`mars_prelude` 会直接作为其开头复用。
- **动态漫同步修复（2026-12-24 深夜）**：① 字幕节奏不再依赖 `AudioStreamPlayer.playing`，改为按音频流长度计时，音频设备不可用时按文本长度兜底，解决“字幕一闪而过/与语音对不上”；② 遮罩、字幕、标题、继续提示显式抬高 `z_index`，不再被背景叠化层盖住；③ 重排 `departure` / `mars_prelude` 分镜顺序，并重绘 4 张与台词不符的图（417 按核心、导航断裂全息、火星荒原降落、火星前哨收尾）。**v0.8 进一步改成“以人声为时间轴”**：`hold` 收紧到 0.08–0.35s（末句 1.0s），切句只看音频流长度 + 小停顿，字幕与语音同帧出现，下一句/下一场背景预取，不再“一句一停一换图”；字幕淡入取消。开场 8 句实测总长 37.8s ≈ 语音和 34.3s + hold 和 3.1s + 结尾淡出；火星 26 句总长 138.9s。
- **第二章《赤沙》开场动态漫（2026-12-24，按 2026-12-21 设计稿制作）**：`data/prologue/comics/mars_prelude.json` 已从 7 场预告扩为 **18 场 / 26 句**的正式开场，依据《逆熵-第二章-赤沙-设定集 / 故事稿 / 全流程》的「序 · 四十一天」：深空接近火星 → 三十座七人驾驶舱 → 燃料/冰/大气/三十年前旧频段 → 苗岚检查 417 义体 → 导航“着陆窗口十一分钟” → 417 推杆进大气 → 抖动中老陈与 417 的短对白 → 起落架砸进沙里 → 着陆系统三行 → 出舱低重力 → K-7 陷沙 → 沙暴尘墙（7 报二十分钟）→ 结尾“先修船，再找水”。分镜在 `assets/prologue/comic/mars/m2_*.png`（18 张 1920×1080），配音在 `assets/prologue/voice/comic/mars_00..25.mp3`（旁白 `voc_dbcqe5r7ua5a`；417 男主·417；418 女主·418；7 云希；苗岚 香农小姐；老陈 云健；托马 云扬）。原 7 张预告分镜已归档到 `D:\DSH\逆熵\归档\v07-mars-prelude-旧分镜\`。它目前仍由序章结局“启程 · 下一站”在 `departure` 后播放；第二章正式接入时直接复用同一文件作为章节开头。
- **对照设计稿的取舍**：设计稿写 418 为“二十六岁”，但本工程 `config.json` / HANDOFF 已锁定 417 与 418 同为 17 岁，因此动态漫文案不写年龄，保持 17 岁设定；其余人名（老陈/托马/伊内斯/苗岚/7）、K-7、乌托邦平原、三十个座位七个人、十一分钟窗口、船体受损三处、主引擎进沙、先修船再找水均与设计稿一致。
- **线索板重做**：只显示已获得线索；每张线索贴片带 `assets/prologue/ui/clue_icons/C01..C12.png` 图标和可悬停全文；初始只显示“全部”，S01–S04 四个分组标签在拼合完成后才解锁（第七号载体 / 封闭天幕 / 父亲的线 / 上行信号）。旧的“父亲/凡恩/夜城/技术”仅保留为兼容常量。
- **B04 生存战校准**：BOSS 血量倍率 `boss_hp_mult_pct: 10000`（`boss_sweeper` 880,000 HP，8 回合内无法击杀），`enemy_dmg_mult_pct: 100`；`survive_turns` 目标下清空全部敌人时立即判胜（不再空点回合），玩家死亡仍优先于回合胜利。卡牌体验重构后 500 场模拟：**81.4% 胜率 / 平均 8.00 回合 / 过关均剩血 29.8%**（约 18.6% 阵亡，仍接近用户要求的约 20%）；固定种子 8T 胜、剩血 36.9%。
- **Windows 导出**已重新生成（含 201 个 mp3，见 `build/`）。
- **v0.7/v0.8 已完成（作者确认色调后）**：P1–P6 地图 + 4 张序章战斗背景高饱和青绿/深蓝/黄铜调色；标题页去 417 立绘、换星域主视觉（`ui/title_bg_v07.png`）；M 夜城全图换成真正绘制的垂直分层大图（`ui/world_map_v07.png`，5F/7F/8F/9F 六区域可点热点）；星际地图（`ui/star_bg_v07.png`，球体自适应、不被右侧面板遮挡）；小地图改用本区域底图；HUD/暂停/线索板/商店/接线/终端/战斗外框统一深青+黄铜。**完整地图逐张“重新绘制”仍未做**：当前是调色 + 新全图主视觉。
- **v0.8 卡牌体验重构**：`backdraft` 删除自身后退；`phase_blink` 保留后退但 safe move 不再撞墙自伤；`forward_lunge`/`rocket_punch` 前移改为安全自移；新增 `vault_strike`（前冲 + 动能特质）、`point_blank`（低费近战牌）、`shock_sweep`（AOE + 易伤 20%）、`ember_storm`（热能 AOE）、`arc_stun`（眩晕 1 回合）、`gravity_lash`（拉近 2 格 + 虚弱）；**贴脸增伤改为动能元素特质「贴脸压制」**（`data/elements.json` `kinetic.trait`：主元素为动能时，己方伤害对相邻目标 +40%、每远 1 格递减 20%、最低 0%；`point_blank`/`vault_strike` 改为形态牌，不再带卡面 `bonus_if_close_pct` 字段；战斗元素悬停提示会显示该特质）；引擎新增 `vulnerable`/`stun` 状态；起始牌组调整（`hard_shell` 3→1，加入 `point_blank`+`ember_storm`），商店 `entropy_capacitor` → `shock_sweep`，O01 奖励 `gravity_lash`+`vault_strike`，O02 奖励 `arc_stun`。全卡池 47→53 张（51 张卡图，2 张复用）。

### 1.5 第一章《赤沙》（火星）开工（2026-12-25）

- 作者选定：游戏内章名 **「第一章 · 赤沙」**；**电磁已确认（2026-12-25）**：保留第 4 元素「电磁」，做成火星的“静电 / 磁砂”，不新增稳定度条（沿用现有过载），已落地。
- **七元素确认（2026-12-25 晚）**：按旧案七系 = 动能/热能/重力/电磁（已实现）+ **气压（未实现，金星）/ 辐射（未实现，比邻星 b）/ 生化（未实现，K2-18b）**；顺序随新 12 颗星球提前。#2 金星 = 气压，下一章；详见 `docs/SEVEN_ELEMENTS_PLAN_V1_0.md`。
- **强制引导 + 命名显示（2026-12-26）**：作者新口径（覆盖 PROLOGUE_SPEC §4.6 旧的“不做强制教学/不在战斗里弹全屏教程”）：序章首次出现的新操作改为常见教学关卡的强制引导——目标高亮、其余统一压暗（非全屏黑）、只允许操作高亮位置、闪烁/箭头、每步 418 语音。已落地 `tut_p1_move`（移动/互动）、`tut_p1_clue`（首次线索卡/线索板）、`tut_clue_synth`（P3 S01 拼合）、`tut_battle_first`（首次战斗：敌人信息/弱点抗性/悬停/切元素/出牌与血盾 EP/结束回合）。新增 `src/prologue/ui/prologue_tutorial_overlay.gd`、`docs/TUTORIAL_OVERLAY_V1_0.md`、`tests/test_prologue_tutorials.gd`（48 断言）；14 条 418 教学语音（`tut_*`）。命名后对白/通讯/引导面板/线索板教学横幅显示玩家起的名字（`PrologueStateManager.display_speaker_name`）。P1 的引导语音是 418（作者新口径），与旧“P1 没有剧情通讯”不冲突。后续新系统首次出现沿用同一 overlay 即可。
- 文档：`docs/CHAPTER2_MARS_PLAN.md`（研发路线 M0–M5、工程接入点、S1–S5 已落地清单、电磁/天气系统）；`docs/TWELVE_PLANETS_V1_0.md`（**十二颗真实天体数据表**：火星→金星→比邻星 b→Tau Ceti e→蒂加登星 b→TRAPPIST-1e→LHS 1140 b→TOI-700 d→K2-18b→Kepler-186f→Kepler-442b→Kepler-452b；第 13 颗「归巢」为虚构）；`docs/SEVEN_ELEMENTS_PLAN_V1_0.md`（**七元素规划**：已实现动能/热能/重力/电磁；未实现气压/辐射/生化——落点金星/比邻星 b/K2-18b，按旧案机制）；`docs/OUTSIDER_TRUTH_V1_0.md`（**长线真相总表**：凡恩第一批第一站火星→走完 12 颗→第 12 颗遇外方并献祭 11 人；定期探索队/祭品；外方要“逆熵”、为何帮凡恩、主角为何能赢；312＝顾长明，上一批探索队高级工程师、唯一逃回者，逃回后窃得 312 身份、潜伏结婚生子、被凡恩提前找到杀死；知道交易后被杀；第 13 颗星球）；`docs/MARS_PREHISTORY_V1_0.md`（**v2.0** 火星前史口径：阿瑞斯-1 十二人是后来某次探索队而非凡恩第一批；417 一行不是「第二批」、提前到达）；`docs/CHAPTER2_ELEMENT_PROPOSAL.md`（电磁已确认，含候选对比）；`docs/TUTORIAL_OVERLAY_V1_0.md`（**强制引导**：设计、步骤字典、触发点、扩展方法）；`docs/MARS_SESSION_HANDOFF.md`（**交给会话「逆熵-火星（赤沙）」的交接**）。
- **S1 乌托邦平原已落地**（2026-12-25）：`m1_utopia` 区域/场景/碰撞/小地图；三处元素修复（起落架=重力 / 进气口=动能 / 冰层=热能，选择对话框，选错提示并重开）；7 的旧天线（『播种继续』）；`M1-01` 两台清扫机（`mars_sweeper`，HP 2500/盾 500，弱热能抗动能）；战后老陈去水手谷；K-7 舱门 `d_m1_s1_end`；S1 低重力空格跳跃；S1 28 个对白节点全部配音；`mars_prelude` 里 7 的「三十年前的老频段」已改「很久以前的老频段」并重录 `mars_07`。
- **电磁 + 火星天气系统已落地**（2026-12-25）：第 4 元素 `electromagnetic`（强起电：叠电荷最多 4 层、每层 +30% 电磁伤害；相变「放电」150×层数）；5 张电磁卡（静电针/磁盾/电弧穿刺/电磁脉冲炮/磁砂护盾）+ 12 张形态牌电磁分支；元素栏 4 项（键 1–4）；电荷 UI；`mars_pool`（静稳/热涌/尘暴/寒潮）、`duststorm` 天气（动能 ×50%、攻击牌 −20%）、`dust_apocalypse` 超频；沙暴战斗变体（每 3 回合视距归零，远程攻击牌失效；`magnet_goggles` 免疫）。
- **S2 水手谷 · 阿瑞斯-1 已落地**（2026-12-25）：`m2_valles` 8+1 热点——气闸、园丁（旧环境控制主机；新立绘/新慢音色）、前哨日志、温室、深空勘探简报、维护机 `M2-01`（`mars_maintenance`，HP 4000/盾 1000，弱电磁抗热能；沙暴 + mars_pool）、磁选机房电磁线圈（`m2_em_unlocked`，未解锁前 `locked_elements` 禁切电磁）、S2 收尾 `M2-08` 与去冰盖出口 `M2-09`；45 个 S2 对白节点全部配音。
- **S3 北极冰盖 + 播种机 A-7 已落地**（2026-12-25）：`m3_polar` 5 热点——冰桥（重力）、钻井平台电梯（7/托马/老陈）、冰下湖（苗岚取样）、BOSS `boss_mars_seeder`（HP 18000/盾 3000，弱电磁+热能、抗动能；一阶段钻头冲击 1800 / 释放维护机 1000 / 装甲回充；HP≤60% 阶段二：钻头全速 2400 无视盾 / 电磁脉冲 900 + 瘫痪电磁 2 回合 / 沙暴泵，沙暴改为每 2 回合，第 10 回合起每回合自爆 800 无视盾）、平台喇叭收尾 `m3_s3_complete`；30 个 S3 对白节点全部配音。
- 序章结局「启程 · 下一站」→ `departure` → `mars_prelude` → **直接进 `m1_utopia`**；标题「继续」：`mars_chapter_started`/`m1_*`/`m2_*`/`m3_*` → 直接回火星，否则回结局页。火星内按 M 暂不打开夜城 6 区图（toast 提示），待火星全图。
- 底图已入工程：`assets/prologue/map/{m1_utopia,m2_valles,m3_polar}/background.png`（1920×1080）+ 战斗底图 `bg_mars_{utopia,valles,polar}.png` + 道具 `mars_*`、立绘 `portraits/gardener.png`、战斗立绘 `units/mars_maintenance.png` / `units/boss_mars_seeder.png`；概念稿在 `D:\DSH\逆熵\美术\概念\第一章\`。
- **S4 决定 / S5 启程 已落地**（2026-12-25）：`m2_valles` 新增 `M2-10`（前哨结算台，S3 完成后 → 对话选项「留下 / 启程」）与 `M2-11`（登舰 · K-7 驾驶舱，S4 完成后）。S4 流程：园丁主控屏「人类在此长期生存：23%」→ 老陈「当矿场行。当家，不行。」→ 选「留下」走 `d_m4_stay`（定居点日志：第 30/47/63 天，逆熵核心启动返航）/ 选「启程」走 `d_m4_leave`（园丁把播种机改成信标；「我的线缆埋在这座前哨下面。我走不了。」）→ 两条都接 `d_m4_after`（312 号工程「K-7 改装许可 / 备注：不是唯一一艘」；园丁航线图指向木星轨道；比邻星 b / TRAPPIST-1e / K2-18b……十二颗；「从太阳系外缘节点跳」）→ `m4_s4_complete`。S5 流程：`d_m5_k7`（K-7 驾驶舱：苗岚「核心比在地球的时候安静了」「它在吃东西」「……沙。」；老陈「燃料够到金星」；418「先把火星的数据传回去」）→ **章末黑屏字幕**（`PrologueChapterEndOverlay`：「新历 398 年，冬。/ 离开火星。/ 船上七个人。/ 下一站：金星。」）→ `m5_complete` + `chapter1_done`。S4/S5 共 42 句配音；星图新增金星（`assets/prologue/star/venus.png`，`unlocked_by: m5_complete`，主场景注入 `m5_complete` 解锁）；火星内关闭星图不再弹夜城 6 区图。
- **电磁元素树（6 节点）+ 资源采集与工作台 已落地**（2026-12-25）：`data/prologue/skills.json`（静电感度 2 → 绝缘/磁偏转/场感知 3 → 静电链 5 → 脉冲炮 8，`requires` 前置；合计 24 点）与 `data/prologue/crafting.json`（5 种资源 / 3 配方）；`PrologueStateManager` 加 `skill_points` / `skills` / `resources` / `crafted_once` 与学习/制作方法、存档字段；科技点来自 `M1-01`+5 / `M2-01`+8 / `M3-01`+12；6 个节点效果在战斗核生效（电荷 +100%、开局 500 盾、开局 1 闪避、每回合多抽 1、相邻叠电荷、电磁 +20%）；`T` 键打开 `PrologueSkillTreeModal`；`M2-12` 前哨工作台（`PrologueCraftingModal`，磁选护目镜/磁砂护盾/水氧燃料包）；采集点 `M1-09..11` / `M2-13..16` / `M3-06..10`（`mars_gather`，采过一次不可重复）；`apply_stage_preset` 加 `mars_skills` / `mars_crafting`。
- **目标要求项全部落地后仍可选的加强（未做，非阻塞）**：火星专属全图（M 键在火星是 toast）、流沙/冰面（移动 ±1 格）、S1 低重力跳跃接岩架高低差、电磁树剩余 4 节点（线圈场/电磁牵引/过载/磁暴，设计稿说随后续补）、第二章金星。

### 1.6 七元素地基（第 2 章开工前 Step ①，2026-12-26）

- **元素**：`data/elements.json` 扩为 7 系，顺序 `kinetic/thermal/gravity/electromagnetic/pressure/radiation/biochemical`。新三系（气压 `#E0B04A` 相变「增压」/ 辐射 `#B7E34A`「裂变」/ 生化 `#C05A8B`「增殖」）带 `default_locked: true` + `unlock_flag`（`ch2_pressure_unlocked` / `ch3_radiation_unlocked` / `ch9_biochemical_unlocked`）：战斗核默认把它们放进 `locked_elements`，只有 `battle_opts.unlocked_elements` 显式解锁；`PrologueBattleBridge` 按 `unlock_flag` 为真自动传入。序章/火星不会切到未来元素；「下一个元素」轮换与模拟 Bot 跳过未发布元素，旧 4 系行为不变。
- **元素栏**：`ElementShiftConsole` 按 `element_order` 动态生成（最多 7 格），>4 时为两行「4 + 3」紧凑徽章（EP 反应炉右侧 116×96），键 1–7（含小键盘）；未解锁元素灰锁、不可点、快捷键忽略。新三系图标 `assets/icons/elem_{pressure,radiation,biochemical}.png` 由美术线产出，缺失时矢量兜底；金星 8 卡在专属卡图合入前经 `ArtRegistry.CARD_ART_ALIASES` 复用现有卡图。
- **状态/规则（`src/core/`）**：`pollution`（value=每回合末伤害、turns=层数，叠加上限 5，无视护盾，机械敌人 `is_mechanical`/tags `mechanical` 只受 50%）；裂变（下 1 张辐射牌：主目标有污染则全场 150×层数无视护盾并清空，否则给主目标 1 层）；`damage.lifesteal_pct`（按实际扣除生命回血、封顶上限）；增殖（下 1 张生化牌回 30% 生命、溢出转护盾，并叠腐蚀=易伤 20% 2T）；窒息=虚弱；增压（本回合气压牌位移 +1、对已位移目标 +30%）；`pressure_boost`（压缩腔 2T：气压 +30%、位移 +1）；新 op `next_element_dmg_pct`（高压罐：本回合下 2 张带伤害的气压牌 +40%）；`vent_overload.clear_pct`（泄压阀清 30% 过载转等量护盾；缺省 100 = 旧行为）；推拉 `target: adjacent_enemies`；回合末压碎护盾 `end_turn_shield_crush_pct`（battle_opts / 星象 / 敌人本体或 phase2 字段取最大，默认 0）。
- **模块/EP**：`modules.json` 增加整数 `ep_max_bonus`，`BattleEngine.create_battle` 统一累加（已移除 `entropy_expander` 硬编码）；新增 `phase_battery/resonance_capacitor/bio_reactor/phase_sink`（各 EP+1，基础 4→8，再装熵域扩容环→9）及 `high_g_reflex/solar_furnace/bio_loop/phase_anchor_kit`；共 25 模块。
- **天气/卡牌**：`high_pressure`（气压 ×200%、热能 ×150%、每出牌过载 +500）+ 超频 `hyper_pressure` + `venus_pool`（calm/high_pressure/heatwave/aurora）；金星气压 8 卡（`pressure_bullet` … `asphyxia_field`，窒息场伤害按 ×50 规则取 500）；12 张形态牌补齐气压/辐射/生化分支。卡池 58→66；序章/火星起始牌组与奖励未改。
- **测试**：新增 `tests/test_seven_elements_foundation.gd`；旧测试只更新了扩容前的数量断言（4→7 元素、58→66 卡、17→25 模块、8→9 天气/超频）。

---

## 2. GitHub 仓库与分支全景

- **远端仓库**：`https://github.com/Dm4ever1997/card-rogue`
- **各分支定位**：
  - `main`（基线 `d30b07a`）：最初 1D 6 格战斗核与商业战斗 UI 快照。
  - `feature/2d-battle-grid`（基线 `4c4d066`）：2D 6×3 透视战场重构、全局 Z-index 层级、敌方顺序播报、近战追击 AI、`emp_field` 干扰场与 `move_to_tile` 双向换位体系。
  - `feature/prologue-map`（**当前主研发分支**，从 `4c4d066` 切出）：
    1. `b8ed756` — M0 底座：`survive_turns` 生存目标、外部战斗桥接模式、`PrologueData`/`PrologueState`/`PrologueBattleBridge` 与 6 套无头测试。
    2. `7559942` — 63 项序章美术资产、P1–P6 可玩探索世界、商业级 UI 弹窗、分区音频与 E2E 测试。
    3. `3defd3a` — 实机 GPU 视觉巡检精修（417/418 抠图、平滑径向光照、字体与 UI 边界）。
    4. `449e503` — Wave 1B 全盘一致性审计（418=17 岁对齐）、P1↔P6 双向物理互联、实时小地图 + `M` 全地图总览、初步去 `Card Rogue` 化。
    5. `51777f7` — Wave 2：集成品牌 Logo / `app_icon.icns` / 标题纹章、3 轨《逆熵》原版 BGM（`main_bgm.ogg` / `planet_ambient.ogg` / `intro_bgm.wav`）、27 枚 Mipmap 商业战斗与地图图标、重做 2D 三元素战斗特效与 6×3 无色环地面视觉、清零英文状态键泄漏与悬停提示框微裁、新增 `battle_vfx_showcase` 预设、归档规格配图与本交接文档。
    6. `17e2d72` — Wave 3–4：基于 `macmini` 实机 Metal GPU 12 画面验收完成商业质感精修（6 P1 + 7 P2 + 5 商业升级）：玩家多状态自动换行圆角胶囊（0 右裁切）、同帧多段护盾漂浮字 `28px` Y 轴错峰防叠字、过载条 `>=55%` 高对比深底胶囊、手牌基线上移 `12px` 与 `VfxLayer(24) < FannedHand(30)` Z-Index 单调序、单位深度锁定 `5+row` 与格内 `危 XXX`（右上）/ 地形标（左下）彻底分隅、敌方血条高对比加粗描边 + 小图标深底背板、选牌瞄准线精准锚定选中牌顶中心、火格丝带火焰与重力光束两端羽化、P1 径向蒸汽避让标记、P3 暖铜冷青锚钩盘绳地贴与 P3/P4 芯片缩放、P4 电梯铭牌避让双下箭头、合并顶部冗余绿血条、对话聚焦隐去重复小方头像并压暗顶部 HUD、设置页实时 `%` 与快捷键条、世界地图自动隐滚动条、全仓「战术演练」去 Demo 腔、标题页黄铜铆钉工业框、敌方悬停框智能锚定上方大门背景区，以及原创透明底 `assets/prologue/props/k7_liftoff.png`（`512×384`）K-7 升空动态尾焰结局原画。
    7. **Wave 5（当前最新）** — 清零最后 3 处视觉收口微瑕 + 探索/战斗高价值体验升级 + 双难度 100 场模拟与序章 6 战验证：
       - **视觉收口清零**：顶栏生存目标槽放宽至 `156px` 且关闭 `clip_text`（`生存目标：第 1~10 / 10 回合` 0 截断）；悬停中排 Boss 严格保持 `z_index = 5 + row` 绝不盖住前排炮台，改以高亮金边描边 + 柔和轮廓发光 + 轻微缩放呼吸 + 前排 32% 淡化呈现聚焦；标题页「序章 · 断光」铭牌左右内边距各 `+14px`（32px）宽敞框住首尾汉字。
       - **探索便利性与手感升级**：`M` 全地图右侧详情面板新增「前往此区域」一键 `0.25s` 淡入淡出快速传送并自动存档（未解锁区域置灰显示条件、P6 决战后锁定离开，保留全双向物理门洞/电梯）；点击右上角小地图画布或标题栏直达全地图；新增主角行走足尘微粒、`±6%` 脚步音高微变、就近 `[E]` 交互物体暖金呼吸柔光、以及可选鼠标左键按住寻向行走（自动避让 UI/模态/对话且 `WASD`/方向键完全优先）。
       - **「战术演练」双难度切换与模拟验证**：战术演练面板新增「标准模式（100%/100%）」与「逆熵高压（+35% 敌血 / +25% 敌攻）」切换器；`sim_runner.gd` 新增可选 `--hp-mult`、`--dmg-mult` 与 `--prologue` 验证参数（默认数值零改动）。

---

## 3. 三层架构与目录全景

```text
card-rogue-prologue/
├── project.godot                  # config/name="逆熵-候鸟", icon=res://assets/branding/app_icon.png, Autoload: PrologueState
├── export_presets.cfg             # Windows Desktop 导出预设（exe 图标/版本信息/排除清单）
├── WINDOWS.md                     # Windows 打包、启动、存档与验证指南
├── 打包Windows版.bat               # 一键无头导入 + release 导出 + 生成便携启动脚本
├── 启动游戏.bat                    # 根目录便携启动（APPDATA → build/.appdata）
├── 打开工程.bat                    # 自动定位 Godot 4.8 并打开编辑器
├── HANDOFF.md                     # 本文件（跨 Agent 开箱即用总览）
├── README.md                      # 仓库入口说明
├── data/                          # 数据驱动 JSON（×100 整数尺度）
│   ├── cards.json                 # 58 张卡牌（动能/热能/重力/电磁/形态/通用/状态）
│   ├── elements.json              # 四系元素与相变红利 + 元素特质（动能「贴脸压制」、电磁「强起电」）
│   ├── enemies.json               # 敌人行动表与近战追击参数
│   ├── encounters.json            # 10 个标准遭遇 + 序章遭遇配置
│   ├── weathers.json / tiles.json / starter_cores.json / modules.json / mutations.json / obstacles.json / summons.json
│   └── prologue/                  # 序章《断光》完整数据表（config/areas/dialogues/clues/events/battles/shop.json）
│       ├── battle_intro.json      # 每场战斗的开战提示原因/标题
│       ├── voice_manifest.json    # 118 对白 + 42 动态漫 + 5 战斗 + 36 NPC 短句（共 201）配音台账
│       └── comics/                # opening.json / departure.json / mars_prelude.json
├── assets/
│   ├── branding/                  # logo_emblem.png (512²), app_icon.png (1024²), app_icon.icns, title_banner_ornament.png (768×96)
│   ├── icons/                     # 28 枚 128×128 RGBA Mipmap 商业图标（4元素 + 5意图 + 11状态/地块 + 8地图标记）
│   ├── audio/bgm/                 # 《逆熵》原版 3 轨：main_bgm.ogg (240s), planet_ambient.ogg (20s), intro_bgm.wav (32s)
│   ├── fonts/                     # NotoSansSC-Regular.otf, NotoSansSC-Bold.otf (OFL 内置字体，杜绝 macOS 缺字)
│   ├── art/                       # 2D 战斗背景、56 张卡面（58 卡中 2 张复用）、5 套抠图卡框、16 单位立绘、4 件 HUD 部件
│   └── prologue/                  # 序章专属资产
│       ├── voice/                 # lines/（118 逐句）、comic/（23 旁白）、battle/（5）、banks/（36 NPC 短句）
│       ├── comic/                 # opening / departure / mars 三组动态漫分镜
│       └── ui/                    # dialogue_paper.png、clue_board_bg.png、clue_icons/C01..C12.png
├── src/
│   ├── core/                      # 纯确定性战斗规则核（BattleEngine, BattleState, BattleRng, CardInstance, GridSystem）
│   ├── data_loader/               # DataLoader, GameData
│   ├── sim/                       # 无头战斗模拟器与策略 Bot（sim_runner.gd, strategy_bot.gd）
│   ├── shaders/                   # 场景氛围、24×32 动态单位网格、卡面箔光、EP 反应炉、过载锅炉管着色器
│   ├── ui/                        # 2D 战斗表现层（BattleScreen, BattleStage, UnitToken, VfxLayer, ArenaJuice, FannedHand, CardView, ElementShiftConsole, EpReactorWidget, OverloadBoilerBar, SfxSynth, ArtRegistry, UiTheme 等）
│   └── prologue/                  # 序章《断光》完整模块
│       ├── state/                 # PrologueData, PrologueStateManager (Autoload: PrologueState)
│       ├── battle/                # PrologueBattleBridge（序章持久牌组/模块 ↔ BattleScreen 外部战斗桥接）
│       ├── audio/                 # PrologueAudio（BGM / Ambient / SFX 三总线 + 原版 3 轨无缝淡入淡出）
│       ├── world/                 # PrologueAreaBase + P1–P6 六区域脚本 + ProloguePlayerController + PrologueMapActor
│       ├── ui/                    # TitleOverlay, PrologueHud, MinimapWidget, WorldMapOverlay, DialogueBox, ClueBoard, WiringPuzzle, TerminalPuzzle, ShopRecovery, EndingOverlay, PrologueComicPlayer, PrologueBattleTransition 等
│       └── scenes/                # prologue_main.tscn / prologue_main.gd + areas/p1_pipe..p6_launch.tscn
├── tests/                         # 14 套无头自动化测试套件（SceneTree Runner，失败严格返回非零）
├── tools/                         # 实机截图脚本、Swift 抠图清理工具、windows/ 打包脚本、voice/ 配音生成器
└── docs/                          # PROLOGUE_SPEC_V1_1.md, NIGHT_CITY_ORIGIN_V1_0.md, prologue-spec-images/, PROLOGUE_CONSISTENCY_AUDIT.md, GDD.md, ART_BIBLE.md, features/
```

### 3.1 关键 Autoload、核心类与信号速查

| 类 / Autoload | 文件路径 | 职责与核心信号 / 接口 |
|---|---|---|
| `PrologueState` (`PrologueStateManager`) | `src/prologue/state/prologue_state.gd` | 全局序章存档与状态机（持久牌组 11→21/25 张、光铸点、12 线索、4 结论、偶遇变体、原子存档）；信号：`clue_added(clue_id, recovered)`、`save_completed(ok, path)`；方法：`can_transition(from, to)`、`format_text(raw)` |
| `PrologueData` | `src/prologue/state/prologue_data.gd` | 加载并 Schema 校验 `data/prologue/*.json` 与核心 `GameData` 的交叉引用 |
| `PrologueBattleBridge` | `src/prologue/battle/prologue_battle_bridge.gd` | 将序章持久牌组、模块、自定义战斗背景与生存目标注入 `BattleScreen`；信号：`battle_started`、`battle_finished(battle_id, outcome, final_state)`、`return_to_menu_requested` |
| `PrologueAudio` | `src/prologue/audio/prologue_audio.gd` | 三总线（`PrologueBgm` / `PrologueAmb` / `PrologueSfx`）+ 3 轨原版 BGM 0.8–1.2s 淡入淡出；无头校验接口：`get_bgm_track_info()` |
| `PrologueMinimapWidget` | `src/prologue/ui/minimap_widget.gd` | 右上角实时缩略小地图（真实可行走多边形轮廓 + 8 枚地图图标 + 折叠按钮）；信号：`world_map_requested` |
| `PrologueWorldMapOverlay` | `src/prologue/ui/world_map_overlay.gd` | 按 `M` 呼出夜城 5F→9F 垂直路线总览、双向物理通道状态、区域线索/战斗详情与已解锁区域一键快速传送；信号：`closed`、`fast_travel_requested(area_id)` |
| `BattleScreen` / `BattleStage` / `VfxLayer` | `src/ui/` | 2D 6×3 透视战场（`BG_GRID` 逐图地平线标定）、三元素差异化特效、六边形护盾涟漪/破盾晶格、无色环地面特效与中文状态栏 |

### 3.2 `CARD_ROGUE_PROLOGUE_STAGE` 全量预设取值表（零侵入跳转钩子）

启动 `prologue_main.tscn` 时设置环境变量 `CARD_ROGUE_PROLOGUE_STAGE=<key>` 即可确定性直达对应画面（正常游玩时为空，不产生任何残留状态）：

| 预设值 | 效果说明 |
|---|---|
| `title` | 品牌主标题页（`logo_emblem` + 金属金「逆熵 · 候鸟」+ `title_banner_ornament` + 星域主视觉 `ui/title_bg_v07.png`（无 417 立绘）+ `main_bgm`） |
| `p1` / `p1_minimap` | P1 管廊起点 / 修补 1 漏点后中段小地图展示 |
| `p2` | P2 聚居区起点 |
| `p3` / `p3_clue_board` | P3 断桥东侧 / 打开线索板 S01 教学态 |
| `p4_market` / `p4_wiring` / `p4_shop` | P4 黑市仓探索 / 接线解谜弹窗 / 固定商店弹窗 |
| `p5_dock` / `p5_terminal` | P5 旧船坞探索 / CRT 终端密码 `417` 解谜弹窗 |
| `p6` / `p6_boss` | P6 发射台探索 / 直接切入 BOSS 凡恩 B04 战斗（生存 8 回合） |
| `world_map` | P4 进度下直接展开按 `M` 夜城全地图总览 |
| `battle_vfx_showcase` | **Wave 2 新增**：带 `fire` + `emp_field` + `gravity_well` + `oxygen` 地面特效、丰富中文状态增益与 `stat_*` 图标、且触发三元素/护盾/弱点交叉斩特效的 2D 实战展示画面 |
| `ending` | 序章《断光》K-7 升空通关结算页（`main_bgm`；其后“启程”按钮播 `departure` + 火星《赤沙》开场动态漫） |

---

## 4. 已完成内容与当前验证基线

- **美术与品牌资产**：64 项序章地图/角色/道具/战斗背景（含 Wave 4 原创 `k7_liftoff.png` 512×384 升空透明原画）+ 3 项品牌资产（`logo_emblem.png`、`app_icon.png`/`.icns`、`title_banner_ornament.png`）+ 27 枚 `128×128` Mipmap 商业战斗/地图图标（3 元素 + 5 意图 + 11 状态/资源/地块 + 8 地图标记），全部经 0 溢边质检。
- **原版音乐与音频架构（v0.8 重新分工）**：3 轨音频仍加载（`main_bgm.ogg` 240s / `planet_ambient.ogg` 20s / `intro_bgm.wav` 32s；`intro_bgm` 仅保留资源与三轨测试，不再作为主要 BGM）。**正常探索（P1–P6 行走/调查/普通对话/解谜/商店）只播放安静循环 `planet_ambient.ogg`**；**主界面、动态漫、星际地图、章节衔接/结局、战斗播放激昂的 `main_bgm.ogg`**。`PrologueAudio` 新增 `set_external_music_active()`（comic 自带 BGM 时静音 PrologueAudio）与 `set_star_map_active()`（星图切换 main_bgm），`prologue_main.gd` 已接线；`_hide_all_modals` 会按实际播放/打开状态恢复音乐。
- **玩法闭环**：P1↔P6 全双向物理通道（含 P3 断桥过桥后防软锁折返）+ `M` 全地图已解锁区域一键快速传送、点击小地图直达全图、鼠标左键按住寻向行走（`WASD`/方向键优先）与足尘/交互柔光反馈、4 必打 + 2 可选 2D 战斗、「战术演练」标准/逆熵高压双难度切换、重做三元素 VFX & 无色环地面特效、0 英文 `snake_case` 状态键泄漏、悬停中排 Boss 严守 `z_index = 5 + row` 与顶栏生存目标 0 截断。
- **自动化验证基线（Wave 5 终版）**：
  - **21 套无头测试（2026-12-26，含强制引导 + 命名显示 + 第一章 S1/S2/S3/S4-S5 + 电磁系统 + 元素树 + 采集/工作台）**：累计 **3,364 passed, 0 failed**（0 `SCRIPT ERROR` / 0 内存泄漏），含 `test_data_loader`(124)、`test_battle_core`(270)、`test_ui_layout`(240)、`test_prologue_data`(642)、`test_prologue_state`(77)、`test_prologue_clues`(73)、`test_prologue_events`(80)、`test_prologue_battle_goal`(60)、`test_prologue_bridge`(129)、`test_prologue_scenes_and_ui`(222)、`test_prologue_e2e_flow`(66)、`test_prologue_worldmap_and_portals`(231)、`test_prologue_vfx_bgm_brand`(149)、`test_prologue_comic_player`(629)、`test_prologue_mars_s1`(67)、`test_prologue_mars_s2`(47)、`test_prologue_mars_s3`(67)、`test_prologue_mars_s4_s5`(36)、`test_prologue_mars_skills`(51)、`test_prologue_mars_crafting`(56)、`test_prologue_tutorials`(48)；
  - **全仓 `.gd` 严格静态编译与警告检查**：`0` Error / `0` Warning（检查完毕自动清理临时 `override.cfg`）；
  - **`check_godot_project.py` 资源/路径完整性检查**：`0 errors, 0 warnings`（346 files checked）；
  - **双档 100 场无头平衡模拟 + 序章 6 战验证**：全部 `0` 崩溃 / `0` 牌区不变量异常，详细统计见 §4.1。

### 4.1 双档 100 场无头平衡模拟与序章 6 战验证统计（Wave 5）

| 模拟档位 / 分组 | 场次 | 胜率 | 过关平均剩血 | 过关平均剩熵 | 平均回合数 | 崩溃 / 异常 |
|---|---:|---:|---:|---:|---:|---:|
| **标准模式（100% HP / 100% DMG）· ALL** | 100 | **98.0%** | 83.5% | 1.87 | 5.70 | 0 |
| └ 标准 · Bucket A（区域 1 初始牌组） | 64 | 100.0% | 88.5% | 1.84 | 4.61 | 0 |
| └ 标准 · Bucket B（区域 2–3 成型 Boss） | 36 | 94.4% | 74.0% | 1.91 | 7.76 | 0 |
| └ 标准 · Zone 3 Boss 仲裁者 | 12 | 83.3% | 65.8% | 1.50 | 8.90 | 0 |
| **逆熵高压（+35% 敌血 / +25% 敌攻）· ALL** | 100 | **95.0%** | 73.6% | 1.72 | 6.75 | 0 |
| └ 高压 · Bucket A（区域 1 初始牌组） | 64 | 96.9% | 85.9% | 2.02 | 5.24 | 0 |
| └ 高压 · Bucket B（区域 2–3 成型 Boss） | 36 | 91.7% | 50.5% | 1.15 | 9.58 | 0 |
| └ 高压 · Zone 3 Boss 仲裁者 | 12 | 83.3% | 46.2% | 0.90 | 11.50 | 0 |

**序章《断光》全 6 战无头 Bot 驱动验证（固定种子 + 变种子；B01–B03/O01–O02 为 20 场，B04 为 500 场，0 崩溃）**：

| 战斗 ID | 名称 | 胜利目标 | 固定种子 | 固定种子结果 / 回合 / 剩血 | 变种子胜率 / 均回合 / 均剩血 |
|---|---|---|---:|---|---|
| `B01` | 治安队核对组 | 歼灭全敌 | `39801` | 胜 / 2T / 93.8% | 100.0% / 2.80T / 92.8% |
| `B02` | 黑市地头蛇 | 歼灭全敌 | `39802` | 胜 / 3T / 83.8% | 100.0% / 3.25T / 96.2% |
| `O01` | 失控搬运机（可选） | 歼灭全敌 | `39811` | 胜 / 2T / 96.9% | 100.0% / 2.15T / 95.7% |
| `B03` | 船坞守卫机 | 歼灭全敌 | `39803` | 胜 / 4T / 90.8% | 100.0% / 4.80T / 86.8% |
| `O02` | 废弃巡逻机（可选） | 歼灭全敌 | `39812` | 胜 / 3T / 100.0% | 100.0% / 2.50T / 99.0% |
| `B04` | 凡恩清道机群 | 生存 8 回合 | `39804` | 胜 / 8T / 49.2% | 83.2% / 8.00T / 32.4%（500 场；约 16.8% 阵亡） |

> 2026-12-24 卡牌体验重构后复核（6 战各 200 场；B04 另跑 500 场，0 崩溃）：B01/B02/O01/B03/O02 仍为 100%，B04 固定种子 8T 剩血 36.9%、变种子 81.4%（500 场；200 场为 82.0%）。B04 与基线 83.2% 的差值在 2 个百分点内。详见 `docs/PROLOGUE_SPEC_V1_1.md` 附录 B 与 `data/cards.json`。

---

## 5. 常用命令手册（复制即用）

> ⚠️ 以下命令全部为**无头 CLI 命令**，严禁在开发主机去掉 `--headless`！

```bash
PROJ="/Users/lee/Documents/Sembo Games/card-rogue-prologue"
GODOT="/Users/lee/.local/bin/godot"

# 1. 首次或新增资产后重新导入缓存
"$GODOT" --headless --path "$PROJ" --import

# 2. 运行全部 21 套无头自动化测试
for t in \
  tests/test_data_loader.gd \
  tests/test_battle_core.gd \
  tests/test_ui_layout.gd \
  tests/test_prologue_data.gd \
  tests/test_prologue_state.gd \
  tests/test_prologue_clues.gd \
  tests/test_prologue_events.gd \
  tests/test_prologue_battle_goal.gd \
  tests/test_prologue_bridge.gd \
  tests/test_prologue_scenes_and_ui.gd \
  tests/test_prologue_e2e_flow.gd \
  tests/test_prologue_worldmap_and_portals.gd \
  tests/test_prologue_vfx_bgm_brand.gd \
  tests/test_prologue_comic_player.gd \
  tests/test_prologue_tutorials.gd \
  tests/test_prologue_mars_s1.gd \
  tests/test_prologue_mars_s2.gd \
  tests/test_prologue_mars_s3.gd \
  tests/test_prologue_mars_s4_s5.gd \
  tests/test_prologue_mars_skills.gd \
  tests/test_prologue_mars_crafting.gd \
  tests/test_seven_elements_foundation.gd \
  tests/test_prologue_venus.gd; do
  echo "=== $t ==="
  "$GODOT" --headless --path "$PROJ" --script "res://$t" || exit 1
done

# 3. 检查全仓脚本编译（含 Autoload / class_name 注册）
"$GODOT" --headless --path "$PROJ" --script \
  "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd"

# 4. 校验场景、资源路径与 UID 完整性
python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"

# 5. 运行双档 100 场无头战斗平衡模拟与序章 6 战验证
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=100
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=100 --hp-mult=135 --dmg-mult=125
"$GODOT" --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --prologue --trials=20

# 6. 生成 macOS .icns（修改 app_icon.png 后重生成）
ICONSET=$(mktemp -d)/app_icon.iconset && mkdir -p "$ICONSET"
for sz in 16 32 128 256 512; do
  sips -z $sz $sz "$PROJ/assets/branding/app_icon.png" --out "$ICONSET/icon_${sz}x${sz}.png" >/dev/null
  sips -z $((sz*2)) $((sz*2)) "$PROJ/assets/branding/app_icon.png" --out "$ICONSET/icon_${sz}x${sz}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$PROJ/assets/branding/app_icon.icns"

# 7. 无头导出 macOS .app 与校验签名
mkdir -p /tmp/build-nishang
"$GODOT" --headless --path "$PROJ" --export-release "macOS" /tmp/build-nishang/NiShang-HouNiao.app
codesign --verify --deep --strict /tmp/build-nishang/NiShang-HouNiao.app
```

### 5.1 Windows 打包（仅 Windows 构建机）

> 前置：Godot 4.8-stable Windows 64-bit + `4.8.stable` 导出模板（至少 `version.txt`、`windows_release_x86_64.exe`、`windows_release_x86_64_console.exe`）。完整说明见 [`WINDOWS.md`](WINDOWS.md)。

```bat
:: 一键：无头导入 → release 导出 → 生成 build/启动游戏.bat 与使用说明
打包Windows版.bat

:: 可选：打包前顺带跑全部 14 套测试 / 跳过 --import / 指定引擎或输出路径
打包Windows版.bat -RunTests
打包Windows版.bat -SkipImport
打包Windows版.bat -GodotPath "D:\Godot\Godot_v4.8-stable_win64_console.exe"
打包Windows版.bat -ExportPath "D:\输出\NiShang-HouNiao.exe"
```

等价手动命令（PowerShell）：

```powershell
$godot = "D:\DSH\逆熵\工具\godot\Godot_v4.8-stable_win64_console.exe"
Set-Location "D:\DSH\逆熵\逆熵-候鸟-全套可编辑工程与资料包-v0.4.0\01-完整可运行Godot工程"
& $godot --headless --path . --import
& $godot --headless --path . --export-release "Windows Desktop" "build\NiShang-HouNiao.exe"
```

产物：单文件 `build/NiShang-HouNiao.exe`（PCK 内嵌）+ `build/启动游戏.bat` + `build/使用说明.txt`。启动脚本把 `APPDATA`/`LOCALAPPDATA` 重定向到 `build/.appdata`，存档随目录拷贝；直接双击 exe 则存档走系统 `%APPDATA%\Godot\app_userdata\逆熵-候鸟\`。`CARD_ROGUE_PROLOGUE_STAGE` 预设仍可用（在 bat 中 `set` 后启动）。

---

## 6. 已知未完成项与接手建议路线图

1. **Wave 3–4 真机 Metal GPU 验收（macmini）**：在具备 Metal GPU 的 `macmini` 上运行全部 `CARD_ROGUE_PROLOGUE_STAGE` 预设（尤其是 `title`、`p1_minimap`、`world_map`、`battle_vfx_showcase`、`ending`），采集高清截图核对视觉、帧率与 BGM 混音听感。
2. **可选原版短音效补提（11 枚）**：原试玩版 PCK 内还有 11 枚轻量战斗/UI 短音效（`attack/burn/card/click/element/heal/hit/shield/turn/win/lose.wav`，已记录于 Wave 1A `manifest.json`），后续可按同一 QOA 解码管线评估替换或混搭程序化 `SfxSynth`。
3. **战斗数值与卡池平衡精调**：结合 100/500 场 `sim_runner.gd` 报告（目标胜率 55%–75%、过关剩血 ≤20%、BOSS 战 ≥8 回合），按「先改 `data/*.json` 再跑批验证」原则微调数值。**B04 例外**：用户指定其定位为“8 回合生存 + 约 20% 阵亡”，当前 500 场模拟为 83.2% 胜 / 16.8% 阵亡。
4. **后续章节与外围养成（火星线）**：序章结尾已预留「下一站：火星」接口，动态漫 `mars_prelude.json` 已准备好在第一章开头复用；待主策划 Sembo 下发新版外围规格后，沿**永久卡库收藏 + 战前针对环境配卡 + 技能树养成**方向推进，严禁回退肉鸽爬塔模式。
5. **视觉升级（v0.7/v0.8 已落地，后续可继续打磨）**：已按作者确认的青绿/深蓝/黄铜色调完成 P1–P6 + 4 张战斗背景调色、标题页星域主视觉、M 夜城垂直分层全图（`ui/world_map_v07.png`）+ 六区域热点、星际地图（球体不被面板遮挡）、小地图底图化、HUD/线索板/商店/接线/战斗外框深青+黄铜统一。**尚未真正逐张“重新绘制”6 张区域地图**（当前是调色 + 新全图主视觉），也未做标题/战斗外框的进一步像素级质检。
6. **跨平台正式发行准备**：Windows 导出预设、一键打包与 [`WINDOWS.md`](WINDOWS.md) 已补齐（单文件 exe 已在本机完成无头启动冒烟）；macOS Developer ID 公证（Notarization）与 Steam/Itch 打包管线仍待做。

---

## 7. 关键踩坑提醒（务必避雷）

1. **macOS FreeType 空字体路径回退**：macOS 15 将 `PingFang` 移出了 `/System/Library/Fonts`，若用 `SystemFont` 会把空路径喂给 FreeType 导致汉字全变豆腐块或崩溃。全项目已强制使用内置 `res://assets/fonts/NotoSansSC-Regular.otf` / `Bold.otf` 并设置 `allow_system_fallback = false`（见 `UiTheme`），**切勿改回 `SystemFont`**。
2. **隐藏 `Label` 自动换行宽度 = 0 导致高度爆炸**：Godot 4 中 `PanelContainer` 包裹带 `AUTOWRAP_WORD_SMART` 的隐藏 `Label` 时，首次计算最小尺寸会以宽度 `0` 折行成几十行超高竖条。参见 `battle_screen.gd` `_build_floating_tooltip()`：用普通 `Control` 解耦并通过 `font.get_multiline_string_size()` 手动算高（并预留 `+16px` 底部安全留白）。
3. **QOA 解码与 Ogg 重封装**：Godot 4.8 原试玩版 PCK 中的 `.sample` 使用 `FORMAT_QOA` 压缩，不能直接调用 `save_to_wav()`；`.oggvorbisstr` 是 `OggPacketSequence` 需按 RFC 3533 重封装为标准 Ogg Vorbis 才能作为源资产导入。Wave 1A 已完成 3 轨标准还原，导入后务必确保 `.import` 中 `loop=true` 且代码里二次赋值 `loop = true`。
4. **2D 战斗背景地平线标定（`BG_GRID`）**：`BattleStage.BG_GRID` 为每张战斗背景独立标定了 6×3 透视地板四角；**任何新增或替换战斗背景图都必须同步校准其 `BG_GRID` 条目**，否则角色会悬空或踩进 UI。
5. **Shader `COLOR` 调制暗化**：在 `src/shaders/*.gdshader` 的 `canvas_item` 着色器中，必须在 `vertex()` 捕获 `varying vec4 v_modulate = COLOR;`，避免在 `fragment()` 中直接连乘 `COLOR` 导致 RGB 平方变暗。
6. **大包 Git Push（HTTP/1.1）**：本项目含高清 PNG 与 5MB Ogg 音轨，推送 GitHub 若遇 HTTP/2 `RPC failed / curl 55/92`，请临时加 `-c http.version=HTTP/1.1 -c http.postBuffer=524288000` 推送（注：本地开发 Worker 严禁擅自 `git push`，须由协调者统一发版）。
7. **无头测试退出码与 Hitstop**：Godot `--headless` 不会因 `SCRIPT ERROR` 自动返回非零，所有测试必须走 `SceneTree` Runner 计数并调用 `quit(1 if failed > 0 else 0)`；同时 `ArenaJuice.hit_stop()` 已在 headless 模式下自动旁路，避免测试卡死。
8. **Windows 导出与 `project.binary`**：Windows 导出的 `version.txt` 必须是 `4.8.stable`；若导出日志报 `Couldn't save project.binary` 或启动弹 `ALERT! ... Couldn't load project data`，说明 Godot 的临时目录不可写——用 `打包Windows版.bat`（已把 `TEMP`/`TMP` 指到 `build/.godot-temp`）重新导出即可。便携启动脚本依赖 `build/.appdata` 重定向存档，分发时两者要一起打包。
9. **语音与对白文本必须同步**：`assets/prologue/voice/lines` 的每句文件按 `<dialogue_id>_<node_index>` 对应 `data/prologue/dialogues.json`；改对白后运行 `python tools/voice/generate_voice_breeze.py --only dialogues` 重新补齐（旧的 `generate_voice.py` 是 edge-tts 历史方案，不要再用它覆盖），并看 `data/prologue/voice_manifest.json` 的 `provider` 与 `sources` 哈希是否更新。动态漫旁白统一使用 BreezeBlue 的“夜城旁白·男声”`voc_dbcqe5r7ua5a`，不要混用其它旁白音色。带完整配音的节点在对话 UI 里不要再叠加打字 blip。BreezeBlue 并发高了会挂起/429，建议 `--workers 2` 或 3，脚本会自动重试。
