# 从这里开始（接力者 5 分钟导览）

> **[2026-12-27 最新进度接力入口]** Batch 1（序章 + CH01 火星 + 7 元素底座 + CH02 金星 + **CH03 比邻星 b《永昼》+ CH04 Tau Ceti e《碎环》+ CH05 蒂加登星 b《灼缘》+ 三大游戏本体论底座 + 首轮 GPU QA 全缺陷清零**）已全部完工并过 27 套 9,332 断言门禁；请先读 [`HANDOVER-CH05-TO-CH06.md`](HANDOVER-CH05-TO-CH06.md) 再启动 **CH06 TRAPPIST-1e《磁暴》**（[`02-CHAPTERS/CH06-TRAPPIST-1E.md`](02-CHAPTERS/CH06-TRAPPIST-1E.md)）。

> 你是接手《逆熵：候鸟》后续章节的开发/美术/写作。本包告诉你：已有什么、接下来做什么、按什么规则做、参考图在哪。

## 1. 先看这几样（按顺序）

1. 本文件。
2. [`README.md`](README.md)（包结构）。
3. [`01-MASTER-ARC.md`](01-MASTER-ARC.md) —— 全作路线、星球表、EP/元素、章节总表。
4. [`06-设定集/gallery.html`](06-设定集/gallery.html) —— 打开看全部设定图（浏览器）；对应索引 `06-设定集/00-图集索引.md`。
5. 要开工的第 2 章细案 [`02-CHAPTERS/CH02-VENUS.md`](02-CHAPTERS/CH02-VENUS.md)；系统规则 [`03-SYSTEMS/ELEMENTS_AND_CARDS.md`](03-SYSTEMS/ELEMENTS_AND_CARDS.md)、[`03-SYSTEMS/IMPLEMENTATION_ROADMAP.md`](03-SYSTEMS/IMPLEMENTATION_ROADMAP.md)。
6. 现有工程：[`01-完整可运行Godot工程/`](../01-完整可运行Godot工程/)；现文档：[`04-DOCS/`](04-DOCS/)；旧交接说明：[`01-完整可运行Godot工程/HANDOFF.md`](../01-完整可运行Godot工程/HANDOFF.md)。

## 2. 一句话现状

- **已完成并测试**：序章《断光》+ 第一章火星《赤沙》S1–S5（含电磁、元素树、采集/工作台、S4 留下/启程、S5 启程）；**21 套 3,364 断言**。
- **要做的**：第 2 章金星《熔压》→ 第 3 章比邻星 b → … → 第 12 章 Kepler-452b → 第 13 章地球 → 终章归巢。**本包给了每一章的设计、数值、图、配音/音乐计划，但代码/数据/素材尚未实现。**
- **不要做**：卫星章节（木卫二/海卫一等）；旧“先遣队/第一批”线；在第 12 章前把井主/交易/换体/第 13 颗坐标写进玩家文本。

## 3. 星球表（锁死）

| # | 星球 | 主元素 | 环境 |
|---|---|---|---|
| 1 | 火星（已完成） | 电磁 | 低重力、沙暴、稀薄大气 |
| 2 | 金星 | 气压 | 热能、92 bar、464 °C |
| 3 | 比邻星 b | 辐射 | 电磁、永昼永夜 |
| 4 | Tau Ceti e | 动能 | 碎屑撞击/尘暴 |
| 5 | 蒂加登星 b | 热能 | 内缘热边、潮汐锁定 |
| 6 | TRAPPIST-1e | 电磁 | 稀薄大气、蓄力 |
| 7 | LHS 1140 b | 重力 | 高重、致密岩石 |
| 8 | TOI-700 d | 动能 | 潮汐锁定风带 |
| 9 | K2-18b | 生化 | 气压、全海洋 |
| 10 | Kepler-186f | 热能 | 寒潮、HZ 外缘 |
| 11 | Kepler-442b | 重力 | 高重、K 型恒星 |
| 12 | Kepler-452b | 重力 | 古日、高重、相位井 |
| 13 | 第 13 颗「归巢」（虚构） | 全系 | 完美宜居、逆熵静区、古文明遗迹 |

## 4. 先做哪一步

1. 读 `CH02-VENUS.md`；把工程打开（`01-完整可运行Godot工程/打开工程.bat`）跑一次现有测试。
2. 按 `IMPLEMENTATION_ROADMAP.md` §2：先扩 7 元素 + 3 个新状态/机制 + 新天气 + `ep_max_bonus`；跑通旧测试。
3. 按 §3：做金星垂直切片（2 区 + 气压 8 卡 + 三阀谜题 + 旧锚 Boss + 3 图 + 6 格漫画 + 配音清单）；给作者验收。
4. 收下后按 CH03→CH14 顺序复制模板。

## 5. 图片 / 配音 / 音乐怎么用

- **图片**：`06-设定集/` 里每颗行星 1 张设定图、每章 3 张概念照片、所有主要人物 1 张设定图（再加实体 2 张）。它们是**概念参考**，不是 3/4 俯视可玩底图；做游戏内场景需按 `ART_BIBLE.md` 重画。重出提示词见 `06-设定集/tools/ART_JOBS.json`；画风规则 `06-设定集/05-美术规范.md`。
- **配音**：`03-SYSTEMS/VOICE_API.md`（BreezeBlue + edge-tts + ffmpeg；现有清单 `data/prologue/voice_manifest.json`、生成器 `tools/voice/generate_voice_breeze.py`）；key 不在包里，向作者要。
- **音乐**：`03-SYSTEMS/MUSIC.md`（12 首环境 + 2 主题 + 可选 final battle；现有 3 曲保留）；新曲未生成，先按清单占位/自制。
- **动态漫**：MASTER §9.1 指定 6 段必做（金星/比邻星/第 7/第 9/第 12/第 13/终章），其他章节用静态档案卡；复用 `PrologueComicPlayer`。

## 6. 给接手 AI 的直接文件

- 直接喂：`SKILL.md`（角色/规则/步骤/检查表）+ `05-STARTER-PROMPT.md`（一句话开场）。
- 不要只喂本文件；至少让它读 `SKILL.md`、`01-MASTER-ARC.md`、`02-CHAPTERS/CH02-VENUS.md`、`03-SYSTEMS/IMPLEMENTATION_ROADMAP.md`。

## 7. 现有工程/环境

- Godot 4.8-stable（Forward+）；主场景 `src/prologue/scenes/prologue_main.tscn`；命令/测试见 `01-完整可运行Godot工程/HANDOFF.md`。
- 需要隔离存档跑测试：`$env:APPDATA="<工程>\build\.test-appdata-xxx"`，`$env:LOCALAPPDATA="$env:APPDATA\Local"`，再 `--headless --path <工程> --script res://tests/<test>.gd`。
- 不要覆盖/删除现有序章/火星数据；新增章节在 `data/prologue/` 与 `src/prologue/` 内扩展，注意 `PrologueData.REQUIRED_FILES` 和测试。

## 8. 未完成/待作者确认（别自己拍板）

- 第 13 颗「归巢」名字/是否要重新命名；第 13 章凡恩下场；第 13 颗新设定图是否要另画；每章“留下=短结局卡”保留方案。
- 图集/曲/配音都只是**设计+部分素材**，不是最终验收；按各章 DoD 做。
