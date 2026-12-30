# CH02 → CH03 跨 AI 接力交接文档（2026-12-27）

> 本文档为《逆熵：候鸟》**第二章·金星《熔压》完工验收 → 第三章·比邻星 b《永昼》启动**的跨 AI 接力基准。
> 接手 CH03 前请务必完整阅读本文；所有文件路径、提交哈希与音色 ID 均已按仓库实态核验。

---

## 1. 当前进度快照（2026-12-27）

- **接力暂停点**：Sembo 要求于 `2026-12-27 02:52` 暂停保留额度，当前工作树与远端 Release 均已收口至干净基线。
- **上游仓库（只读，严禁直推）**：`https://github.com/wangshenbo001-bot/nishang-houniao`
- **工作 Fork**：`https://github.com/Dm4ever1997/nishang-houniao`
- **当前分支**：`feature/ch02-venus-vertical-slice`（已验证代码基线 commit：`301daf74`）
- **正式试玩 Release**：`https://github.com/Dm4ever1997/nishang-houniao/releases/tag/v0.14.0-ch02-venus`
  - **Windows 试玩包（378.1 MB）**：`NiShang-HouNiao-CH02-Venus-Windows.zip`
    - SHA-256：`a40ff3ea16ff9209ecb68ef797c3c654ebd363b711f2ffdbe0d14fedbfb8e9bf`
  - **macOS arm64 试玩包（372.4 MB，已签名校验）**：`NiShang-HouNiao-CH02-Venus-macOS-arm64.zip`
    - SHA-256：`571b6e14011610ef25d7d494b370287b8aca854d649a1644438a0669d273359e`
  - **8 张 `macmini` 二轮 Metal GPU 实拍验收图**（均随 Release 归档）：
    1. `r2_01_comic.jpg`（金星抵达 6 格动态漫）
    2. `v02_venus_cloud.jpg`（云层浮锚外甲板探索区）
    3. `r2_02_anchor_clickmove.jpg`（旧锚内廊卷屏点地寻路）
    4. `r2_03_puzzle_balanced.jpg`（三阀配平独立谜题通关态）
    5. `r2_04_battle_valve.jpg`（金星常规战 + 气压元素）
    6. `r2_05_boss_action.jpg`（旧锚 A-1 两阶段 Boss 实战）
    7. `r2_06_venus_s4.jpg`（金星 S4 留下 / 启程抉择）
    8. `r2_07_starmap.jpg`（星图节点与跃迁状态）

### 已完成里程碑链路

| 阶段 | 基线 Commit | 核心交付 |
|---|---|---|
| 序章 + CH01 基线 | `ea513ee` / `v0.13-full-plan` | 序章《断光》+ 第一章火星《赤沙》S1–S5 + 全流程策划与设定图集 |
| 7 元素底层底座 | `de3e7e9d` | 7 元素架构、3 新状态/天气、`ep_max_bonus`（4→8）与 8 新模块、气压 8 卡、12 形态卡 7 元素分支 |
| CH02 垂直切片 | `d014cd9d` | 金星 2 探索区、三阀谜题、旧锚 A-1 Boss、6 格动态漫、船员前史、`venus_ambient.ogg`、49 条语音 |
| 专属角色配音升级 | `2f278b0e` | BreezeBlue 7 位核心船员/反派专属设计音色落库，49 条 CH02 语音全量升级 |
| CH02 美术真资产 | `b6c0fb76` | 24/24 张 Nano Banana 真资产（探索图/战斗底图/4 左向精抠单位/3 元素徽章/8 卡面/6 漫格），0 占位 |
| 合并校准与打包 | `db33adf1` | 24 资产全接线、探索地图/碰撞/单位锚点/`BG_GRID` 透视网格校准、macOS 导出预设 |
| 两轮真机 GPU QA | `301daf74` | `macmini` Metal GPU 两轮实测清零全部 3 P0 + 4 P1 + 4 P2 缺陷 |

### 下一章起点

- **第三章 · 比邻星 b《永昼》**：策划细案见 [`02-CHAPTERS/CH03-PROXIMA-B.md`](02-CHAPTERS/CH03-PROXIMA-B.md)。
- 核心规格：第一次虫洞跳跃后的第一站；主元素 **辐射（新解锁）**、次元素 **电磁**；环境为潮汐锁定永昼/永夜与红矮星耀斑；2 探索区 `proxima_term`（晨昏线旧基地外沿）与 `proxima_base`（基地内部核心）；主谜题 **晨昏镜**（三面反光镜定向）；强制战斗为 永昼守卫 → 旧基地 B-1（两阶段），可选战为 暗区潜伏者。

---

## 2. 新 AI 5 分钟上手必读顺序

按以下顺序读取（路径均已核验，相对本文件所在目录 `03-全流程总策划与接力包/`）：

1. [`START-HERE.md`](START-HERE.md) — 项目总览与锁定星球表
2. [`SKILL.md`](SKILL.md) — 接力开发角色定位、步骤规范与 DoD 检查表
3. [`01-MASTER-ARC.md`](01-MASTER-ARC.md) — 全作 13 颗星球总纲、EP/元素曲线与剧透红线
4. [`03-SYSTEMS/IMPLEMENTATION_ROADMAP.md`](03-SYSTEMS/IMPLEMENTATION_ROADMAP.md) — 跨章工程路线图与数据扩展约定
5. [`HANDOVER-CH02-TO-CH03.md`](HANDOVER-CH02-TO-CH03.md) — 本文（CH02 基线、模板映射、待拍板项与门禁）
6. [`../01-Godot工程/docs/CREW_BACKSTORIES_V1_0.md`](../01-Godot工程/docs/CREW_BACKSTORIES_V1_0.md) — 7 名核心船员前史设定 + 林砚 / E-04 提案附注
7. [`../01-Godot工程/docs/VENUS_ART_ASSET_MANIFEST.md`](../01-Godot工程/docs/VENUS_ART_ASSET_MANIFEST.md) — CH02 24/24 美术资产清单、精抠管线与禁忌审校标准
8. [`03-SYSTEMS/VOICE_API.md`](03-SYSTEMS/VOICE_API.md) — BreezeBlue 配音工作流、音色路由表与密钥安全守则
9. [`03-SYSTEMS/MUSIC.md`](03-SYSTEMS/MUSIC.md) — 12 星环境 BGM 清单与音频规格
10. [`02-CHAPTERS/CH03-PROXIMA-B.md`](02-CHAPTERS/CH03-PROXIMA-B.md) — 第三章·比邻星 b《永昼》完整策划细案

---

## 3. 已搭好的工程基础设施与 CH02 模板映射

### 3.1 7 元素与机制底座（已就绪，CH03 直接复用）

- **元素解锁节奏**：`pressure`（气压，CH02 金星已解锁）→ `radiation`（辐射，CH03 比邻星 b 解锁）→ `biochemical`（生化，CH09 K2-18b 解锁）。
- **操作与 HUD**：战斗内 `4+3` 元素栏与数字键 `1–7` 快捷键切换已打通。
- **状态与新机制**：
  - 气压系：`high_pressure`（高压）/ `hyper_pressure`（超压）。
  - 辐射系：`pollution`（污染）与裂变机制底座已预埋。
  - 生化系：`lifesteal_pct`（吸血）与增殖机制底座已预埋。
  - 单位标签：`is_mechanical`（机械单位判定，用于电磁/生化差异化结算）。
- **EP 上限成长（`ep_max_bonus`，4 → 8）**：已新增 8 个模块（`phase_battery`、`resonance_capacitor`、`bio_reactor`、`phase_sink` 四个 EP 上限模块，以及 `high_g_reflex`、`solar_furnace`、`bio_loop`、`phase_anchor_kit`）。
- **卡牌扩展**：气压 8 张专属卡（`pressure_bullet`、`gale_wall`、`compressed_chamber`、`high_pressure_tank`、`vacuum_cavity`、`pressure_valve`、`sonic_cannon`、`asphyxia_field`）已实装；12 张基础形态卡全部补齐 7 元素分支。
- **数值硬约束**：全作保持 **×100** 数值尺度，HP、护盾与伤害等数值必须严格为 **50 的倍数**。

### 3.2 CH02 模板源码清单（CH03 照抄结构扩展）

| 能力域 | 仓库真实路径 | CH03 复用方式 |
|---|---|---|
| 探索区 A/B | `01-Godot工程/src/prologue/world/area_venus_cloud.gd`<br>`01-Godot工程/src/prologue/world/area_venus_anchor.gd` | 对应新建 `proxima_term` / `proxima_base` 探索区脚本与 `.tscn` |
| 卷屏点地坐标 | `01-Godot工程/src/prologue/world/player_controller.gd` | 已修复相机卷屏下的鼠标世界坐标换算，宽幅探索区直接复用 |
| 独立谜题 UI | `01-Godot工程/src/prologue/ui/venus_valve_puzzle_ui.gd` | 参考三阀配平 UI 实现 CH03 晨昏镜（三面反光镜定向） |
| 动态漫数据 | `01-Godot工程/data/prologue/comics/venus_arrival.json` | 按同等 JSON 结构编写 CH03 抵达动态漫，复用 `PrologueComicPlayer` |
| 两阶段 Boss | `boss_a1`（`01-Godot工程/data/enemies.json`、`data/encounters.json` 遭遇 `v2_boss_a1`、`data/prologue/battles.json`、`src/ui/battle_stage.gd`） | 参考两阶段切换、护盾机制与 2-tile 缩放登记实现旧基地 B-1 |
| 星图与星球 | `01-Godot工程/data/prologue/star_worlds.json`<br>`01-Godot工程/src/prologue/ui/prologue_star_map.gd`<br>`01-Godot工程/src/prologue/ui/prologue_star_globe.gd` | 激活比邻星 b 节点跳转与状态标记 |
| 确定性测试预设 | `01-Godot工程/src/prologue/scenes/prologue_main.gd`（`CARD_ROGUE_PROLOGUE_STAGE`） | 金星已配 7 个预设：`venus_comic`、`venus_cloud`、`venus_anchor`、`venus_puzzle`、`venus_battle_valve`、`venus_boss_a1`、`venus_s4`；CH03 须配齐同等覆盖预设 |
| 章节综合测试 | `01-Godot工程/tests/test_prologue_venus.gd`<br>`01-Godot工程/tests/test_seven_elements_foundation.gd` | CH03 新增 `test_prologue_proxima.gd`，同步校验禁用词、剧透红线、谜题、Boss 与预设 |

### 3.3 美术标准与登记链路

- **真资产标准**：CH02 实现 **24/24 真资产、0 程序回退**（完整台账与禁忌审校见 `01-Godot工程/docs/VENUS_ART_ASSET_MANIFEST.md`）。
- **战斗单位精抠与登记**：所有敌方战斗立绘必须**严格朝左**、纯白底生成后经 `01-Godot工程/tools/cutout_clean.swift` 去白边并复检内部封闭白洞；入库后须在 `01-Godot工程/assets/art/units/unit_layout.json` 填入真实 alpha 边界与脚底锚点，防止悬浮或裁切。
- **战斗背景与透视网格**：战斗底图按 `1672×941` 规格制作，并在 `01-Godot工程/src/ui/battle_stage.gd` 的 `BG_GRID` 中逐底图校准 6×3 地面透视四角与列分割线。

### 3.4 BreezeBlue 音色表（个人槽位已占 `11/20`，空余 `9` 槽位）

> 工程内已绑定 **10 个核心独占个人音色**（9 位核心角色 + 旁白/系统/终端统一声线，连同账号原有 1 个历史个人槽位共计占用 `11/20`，剩余 `9` 个个人槽位留给 CH03+ 重要新角色）。普通杂兵、一次性终端与回收机兵严禁占用个人槽位。
> 来源核验：`03-SYSTEMS/VOICE_API.md` 与 `01-Godot工程/tools/voice/generate_voice_breeze.py`。

| 内部 key | 角色 / 路由 speaker | BreezeBlue 音色名 | `voice_id` | Speed | Pitch | 用途与定位 |
|---|---|---|---|---:|---:|---|
| `hero` | `417` | 男主·417 | `voc_548ttgz4v6pd` | `0.94` | `0.97` | 主角（17–18 岁），独占 |
| `guide` | `418` / `418（通讯器）` | 女主·418 | `voc_rw3gy8k6ea72` | `0.97` | `0.98` | 女主（17–18 岁），独占 |
| `narr` | `旁白` / `系统` / `逆熵核心` / `旧终端` / `废弃终端` / `空船日志` / `喇叭` / `旧锚 A-1` | 夜城旁白·男声 | `voc_dbcqe5r7ua5a` | `0.95` | `0.97` | 旁白、动态漫解说、系统及各类旧终端/AI 统一声线，独占 |
| `chen` | `老陈` | 老陈·陈守义 | `voc_mvhtw9vnmsz8` | `0.93` | `1.00` | 核心船员，独占 |
| `toma` | `托马` | 托马·机械师 | `voc_fknycf4tmgsc` | `0.96` | `1.00` | 核心船员，独占 |
| `ines` | `伊内斯` | 伊内斯·厨娘 | `voc_gfnujayzu94r` | `0.96` | `1.00` | 核心船员，独占 |
| `miao` | `苗岚` | 苗岚·医生 | `voc_vbgpgayg9rmb` | `0.96` | `1.00` | 核心船员，独占 |
| `seven` | `7` | 七·黑客少年 | `voc_dmygncacknrm` | `1.02` | `1.00` | 核心船员，独占 |
| `v312` | `312` / `312（旧终端）` / `312（旧录音）` / `顾长明` | 三一二·顾长明 | `voc_37rfhedn863n` | `0.93` | `1.00` | 关键历史人物/录音，独占 |
| `fann` | `凡恩` / `凡恩（通讯器）` | 凡恩·隐藏之王 | `voc_z62npu3sytxz` | `0.94` | `1.00` | 核心反派，独占 |

- **非独占公共预设（仅限杂兵与回收机兵通讯）**：
  - `translator`（门房老李 / 老板）：`voc_cc9mhfrqw4z2`（speed `0.86`, pitch `0.86`）
  - `recycler`（回收机兵通讯）：`voc_cc9mhfrqw4z2`（speed `0.94`, pitch `0.80`）
  - `xiangnong`（备用清冷女声）：`voc_b86bfwct4cjn`（speed `0.90`, pitch `0.98`）
  - 其余路人杂兵沿用 `edge-tts` 预设。
- **密钥使用铁律**：仓库与本文档**绝不存放任何 API Key**。合成 CH03 语音时，请向 Sembo 索取轮换后的新 `BREEZE_API_KEY`，仅写入本机临时 `.env`（或当前 shell 环境变量），生成完毕后**立即删除临时 `.env`**。

### 3.5 BGM 与音效规范

- **CH02 环境 BGM 标杆**：`01-Godot工程/assets/audio/bgm/venus_ambient.ogg` — `26.00s` 无缝循环立体声、`44.1 kHz`、响度 `-18.99 LUFS`、`.import` 设为 `loop=true`，在 `01-Godot工程/src/prologue/audio/prologue_audio.gd` 中按区域 ID 路由。CH03 环境曲须按同等无缝循环与响度规范制作。
- **程序化元素音效模板**：
  - 战斗音效：`01-Godot工程/src/ui/sfx_synth.gd`（气压参考 `shift_pressure`、`hit_pressure`、`pressure_hiss`、`pressure_thump`）。
  - 探索环境底噪与交互音效：`01-Godot工程/src/prologue/audio/prologue_audio.gd`（参考 `_make_bed_venus`、`_make_pressure_hiss`、`_make_pressure_thump`）。
  - CH03 辐射系盖革脉冲、耀斑警示与晨昏镜折射音效可直接沿此程序合成模板扩展。

---

## 4. 红线约束与 Sembo 待拍板的 3 项决策

### 4.1 不可逾越的红线约束

1. **锁定 13 颗星球表**：严格按 `START-HERE.md` §3 的 13 颗星球顺序推进（火星 → 金星 → 比邻星 b → … → Kepler-452b → 第 13 颗「归巢」），不得增删改序。
2. **禁用卫星内容**：严禁新增木卫二、海卫一、土卫六等任何卫星章节，且美术背景天空**严禁出现卫星/月球圆盘**。
3. **禁用废弃旧稿设定**：严禁在剧情、对白、档案或道具文案中出现旧稿遗留的“先遣队 / 第一批 / 凡恩名单受害者”等词条。
4. **剧透闸门铁律**：
   - **CH08** 才首次提及“第 13 颗被删”；
   - **CH11** 才首次提及“井”；
   - **CH12** 才完整揭露井主、交易与换体真相；
   - **CH13** 凡恩才当面承认。
   - CH03 严禁越线提前剧透上述任何节点。
5. **主角年龄锚定**：417 与 418 均为 **17–18 岁**，立绘、台词语气与配音均不得老化或幼态化。
6. **品质只升不降**：每一章的可玩完成度、美术精度、演出与音效质量**只许高于序章与 CH02**，禁止用粗糙占位图或缩水流程交付。
7. **安全与仓库卫生**：0 密钥入仓（严禁提交任何 API Key、Token、私钥或 `.env`）；严禁提交 `build/` 导出包与测试临时存档。

### 4.2 待 Sembo 拍板的 3 项决策（开工 CH03 前先确认）

1. **CH02 金星试玩反馈与极轻微 P2 处置**：确认 `v0.14.0-ch02-venus` 试玩体验是否放行；另存在 1 处已知极轻微 P2（战斗出牌选格提示条左右边缘略碰 HUD 内角约 `20px`），确认是否顺手微调。
2. **CH03 新船员「林砚 / E-04」是否转正**：确认 CH03 比邻星 b 是否正式加入冷冻舱幸存勘测员 **林砚 / E-04**（CH02 已埋入非剧透工牌伏笔，设计提案见 `01-Godot工程/docs/CREW_BACKSTORIES_V1_0.md` §8）。
3. **上游 PR 合并时机**：确认是否将 `Dm4ever1997/nishang-houniao` 的 `feature/ch02-venus-vertical-slice` 提交 PR 回上游只读仓库 `wangshenbo001-bot/nishang-houniao`。

---

## 5. 质量门禁与常用验证命令

> **硬件与弹窗铁律**：**严禁在主人主力 MacBook 上弹窗启动 GUI 版 Godot**。本机仅执行 `--headless` 编译、测试、平衡模拟与静态检查；所有实机窗口运行、鼠标交互 QA 与 Metal GPU 实拍截图一律放到测试机（如 `macmini`）上执行。

### 5.1 无头回归测试（当前基准：23 套脚本 / 5,116 断言，0 失败）

```bash
PROJ="$PWD/01-Godot工程"
TMP_APPDATA="$(mktemp -d)"

# 跑单套 CH02 / 7 元素测试
HOME="$TMP_APPDATA" godot --headless --path "$PROJ" --script res://tests/test_seven_elements_foundation.gd
HOME="$TMP_APPDATA" godot --headless --path "$PROJ" --script res://tests/test_prologue_venus.gd

# 跑全量 23 套测试（隔离存档目录）
for t in "$PROJ"/tests/test_*.gd; do
  echo "=== $(basename "$t") ==="
  HOME="$TMP_APPDATA" godot --headless --path "$PROJ" --script "res://tests/$(basename "$t")" || exit 1
done
rm -rf "$TMP_APPDATA"
```

### 5.2 全脚本编译与资源路径静态门禁

```bash
PROJ="$PWD/01-Godot工程"

# 1) 全项目 GDScript 编译检查（0 报错）
godot --headless --path "$PROJ" --script \
  "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-gdscript/assets/check_scripts_compile.gd"

# 2) 资源 / 场景 / 路径完整性检查（0 errors, 0 warnings）
python3 "/Users/lee/.orca/bots/card-rogue-dev/.agents/skills/godot-nodes-scenes/scripts/check_godot_project.py" "$PROJ"
```

### 5.3 数值平衡模拟（双档 + 章内验证）

```bash
PROJ="$PWD/01-Godot工程"

# 标准档模拟（100 局快速抽检；去掉 --trials 则跑满 28×50=1400 局）
godot --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=100

# 高难档模拟（+35% HP / +25% 伤害）
godot --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --trials=100 --hp-mult=135 --dmg-mult=125

# 序章/章内战斗模拟验证
godot --headless --path "$PROJ" --script res://src/sim/sim_runner.gd -- --prologue --trials=20
```

### 5.4 `CARD_ROGUE_PROLOGUE_STAGE` 预设与测试机 Metal GPU 实拍清单

在测试机（如 `macmini`）通过环境变量直达各验收场景并核查 Metal GPU 渲染效果：

```bash
# CH02 全部 7 个确定性预设（CH03 须按同等标准补齐 proxima_* 预设）
# venus_comic | venus_cloud | venus_anchor | venus_puzzle | venus_battle_valve | venus_boss_a1 | venus_s4
CARD_ROGUE_PROLOGUE_STAGE=venus_boss_a1 godot --path "$PROJ"
```

**每章实机 Metal GPU 验收必查 8 项**：
1. 动态漫字幕、分镜裁切、翻页与配音播放无重叠/无静音；
2. 探索区背景、玩家立绘比例、热区高亮与碰撞边界严丝合缝；
3. 宽幅探索区卷屏状态下鼠标点地寻路准确无偏移；
4. 独立谜题 UI 交互、重置与通关态反馈清晰；
5. 常规战斗 6×3 透视网格（`BG_GRID`）、左向精抠单位脚底落点与新元素 HUD 正常；
6. Boss 两阶段演出、行动意图、状态图标与伤害飘字无遮挡；
7. 章节 S4 留下 / 启程抉择演出与存档读写正常；
8. 星图节点解锁、航线高亮与跨章切换正常，且无任何控制台红错。
