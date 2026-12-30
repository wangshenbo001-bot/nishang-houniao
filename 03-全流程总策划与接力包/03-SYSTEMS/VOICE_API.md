# 系统 · 配音 API 与工作流（v1.2 · Phase 0-B 肖像对齐重构版）

> 本文件写给接手做第 2–14 章的人。不要自己猜 API；本工程已有可重复的生成器，照抄即可。
> 所有密钥是作者私有，**禁止提交到公开仓库**。本包公开副本已将配音脚本里的 key 改为环境变量；本地再跑时向作者要 key。

## 1. 当前使用的服务

| 用途 | 服务 | 端点/模型 | 说明 |
|---|---|---|---|
| 主角/核心角色配音 | BreezeBlue TTS | `https://api.breeze.blue/v1/text-to-speech/{voice_id}/stream?output_format=mp3`，模型由 voice_id 决定 | 请求体：`{ "text", "language_code":"zh", "instructions", "voice_settings":{"speed":..,"volume":1.0} }`；头：`xi-api-key: <KEY>`、`content-type: application/json`；返回 mp3 流 |
| 普通 NPC / 回收机兵 / 离线备选 | BreezeBlue 非独占预设 + edge-tts（pip `edge-tts`） | BreezeBlue 中文预设（`voc_cc9mhfrqw4z2` / `voc_b86bfwct4cjn`）；微软 Edge TTS：`zh-CN-YunxiNeural`/`YunjianNeural`/`YunyangNeural`/`YunxiaNeural`/`XiaoxiaoNeural` 等 | 杂兵与回收机兵通讯走非独占预设，绝不复用 11 个核心独占音色；edge-tts 保留为普通杂兵与无 key 离线备选 |
| 后处理 | 本机 `ffmpeg`（环境变量 `FFMPEG`，默认 `ffmpeg`） | — | 24 kHz 单声道、高通/齿音衰减/轻压缩/响度归一、可降调（`asetrate`）与裁首尾静音 |
| 离线备选（可选） | Piper/Coqui/Sherpa TTS 本地模型 | — | 若 Breeze/edge 都不可用，可改用本地开源模型，但必须保持“417/418/旁白/凡恩”独占音色不与其他角色混同，并记录模型/授权 |

- **11 个核心角色独占音色（互不混用，绝不给普通 NPC/杂兵；2026-12-27 Phase 0-B 结合实拍立绘重构 8 名配角并全量重合成序章→CH05，417/418/旁白原版 100% 保留）**：

| 内部 key | 角色 / 路由 speaker | BreezeBlue 音色名 | `voice_id` | Speed | Pitch | 来源 / 声学定位 |
|---|---|---|---|---:|---:|---|
| `hero` | `417` | 男主·417 | `voc_548ttgz4v6pd` | `0.94` | `0.97` | Personal（cloned · 原版保留 · F0 ~121 Hz） |
| `guide` | `418` / `418（通讯器）` | 女主·418 | `voc_rw3gy8k6ea72` | `0.97` | `0.98` | Personal（cloned · 原版保留 · F0 ~211 Hz） |
| `narr` | `旁白` / `系统` / `逆熵核心` / `旧终端` / `废弃终端` / `空船日志` / `喇叭` / `播种机` / `旧锚 A-1` / `旧基地 B-1` / `清道夫 C-1` / `灼缘热站 T-1` | 夜城旁白·男声 | `voc_dbcqe5r7ua5a` | `0.95` | `0.97` | Personal（cloned · 原版保留 · F0 ~105 Hz） |
| `chen` | `老陈` / `陈守义` / `老陈（通讯）` | 老陈·陈守义 | `voc_mvhtw9vnmsz8` | `0.93` | `1.00` | Personal（designed · Phase 0-B · 62岁白发老修船工 · F0 ~90–96 Hz） |
| `toma` | `托马` | 托马·机械师 | `voc_fknycf4tmgsc` | `0.96` | `1.00` | Personal（designed · Phase 0-B · 35岁刀疤硬朗前安保 · F0 ~127 Hz） |
| `ines` | `伊内斯` | 伊内斯·厨娘 | `voc_gfnujayzu94r` | `0.96` | `1.00` | Personal（designed · Phase 0-B · 55岁白发食堂厨娘 · F0 ~182 Hz） |
| `miao` | `苗岚` | 苗岚·医生 | `voc_vbgpgayg9rmb` | `0.96` | `1.00` | Personal（designed · Phase 0-B · 35岁短发眼镜清冷女医生 · F0 ~200 Hz） |
| `seven` | `7` / `七` | 七·黑客少年 | `voc_dmygncacknrm` | `1.02` | `1.00` | Personal（designed · Phase 0-B · 19岁街头男黑客 · F0 ~170–182 Hz） |
| `v312` | `312` / `312（旧终端）` / `312（旧录音）` / `顾长明` | 三一二·顾长明 | `voc_37rfhedn863n` | `0.93` | `1.00` | Personal（designed · Phase 0-B · 42岁清瘦工程师父亲 · F0 ~99–103 Hz） |
| `fann` | `凡恩` / `凡恩（通讯器）` | 凡恩·隐藏之王 | `voc_z62npu3sytxz` | `0.94` | `1.00` | Personal（designed · Phase 0-B · 48岁银鬓贵族执政官 · F0 ~90–91 Hz） |
| `linyan` | `林砚` / `E-04` | 林砚·勘测员 | `voc_mbxnyzdjwqv9` | `0.96` | `1.00` | Personal（designed · Phase 0-B · 28岁青年地质勘测员 · F0 ~114–136 Hz） |
| `well_master` | `井主` / `天幕·牧者` / `牧者` | 井主·天幕牧者 | `voc_hbnv799kc7bz` | `0.88` | `0.91` | Personal（designed · Batch 4 CH13 · 古老沉静低沉非人压迫威严男声 · F0 ~80–84 Hz / 质心 950–1150 Hz；账号共 `13/20`，余 `7` 槽位） |

- **非独占预设（仅限普通杂兵 / 回收机兵通讯）**：
  - `translator`（`门房老李` / `老板`）：专业翻译官 `voc_cc9mhfrqw4z2`（speed `0.86`, pitch `0.86`）
  - `recycler`（`回收机兵（通讯）`）：专业翻译官 `voc_cc9mhfrqw4z2`（speed `0.94`, pitch `0.80`，配合冷感机械指令）
  - `xiangnong`（备用清冷女声预设）：香农小姐 `voc_b86bfwct4cjn`（speed `0.90`, pitch `0.98`）
  - 其余路人杂兵（情报商/维修工/船工/地头蛇/孩子/园丁）保留 edge-tts 预设。后续新增 AI/旧终端复用旁白音色 `voc_dbcqe5r7ua5a`，不要给普通 AI 新开独占音色。
- 后处理参数见 `tools/voice/generate_voice_breeze.py`（`BREEZE_SPEED`/`BREEZE_PITCH`/`postprocess`）。不要自己调乱；需要时可加 per-chapter override 表。

## 2. 生成器现状与文件

```
01-完整可运行Godot工程/
  tools/voice/generate_voice_breeze.py     # 主生成器（清单驱动）
  tools/voice/generate_voice.py            # 旧 edge 版（历史）
  data/prologue/voice_manifest.json         # 全部已生成条目（dialogues/comics/battle/banks）
  assets/prologue/voice/lines/              # 对白/教学：<dialogue_id>_<node_index>.mp3
  assets/prologue/voice/banks/              # 角色短句：417_0..2 等
  assets/prologue/voice/comics/             # 动态漫旁白
  assets/prologue/voice/battle/             # 战斗开场/收尾
```

- 清单条目字段（dialogues）：`id` = `<dialogue_id>_<node_index>`；`path` = `res://assets/prologue/voice/lines/<id>.mp3`；`text`、`spoken_text`、`speaker`、`voice`、`dialogue_id`、`node_index`、`portrait_id`、`provider`、`pitch_factor`、`breeze_voice_id`、`breeze_instructions`、`tone`、`duration_s`。
- **新增对白的标准做法**：①在 `dialogues.json` 加节点；②在 `voice_manifest.json` 的 `dialogues` 里加 `<id>` 条目（`provider:""` 触发重建）；③若 417/418 需要特别语气，在生成器 `TONES` 加;④运行 `python tools/voice/generate_voice_breeze.py --ids "id1,id2" --workers 2`；⑤在 Godot 导入（`--headless --import`）；⑥跑相关测试。
- 新章节建议在 `manifest` 增加“章节前缀”（如 `m2_…`/`venus_…`）但**不要拆清单文件**（现有加载在 `PrologueData`/测试依赖单清单）。可以后续另开 `data/chapters/` 清单，但要保持加载器向后兼容。
- 动态漫：`comics` 段，条目形如 `<comic_id>_<index>`，path 在 `voice/comics/`；Boss 战斗开场/收尾在 `battle`；角色短句在 `banks`（不逐句改动短句，除非要换音色/语气）。

## 3. 密钥与安全（必须照做）

- 本包公开副本把 `generate_voice_breeze.py` 的 `KEY` 改为 `os.environ.get("BREEZE_API_KEY","")`（或 `.env` 读取）。**不要把 key 写回仓库**。
- 也不要提交 `D:\DSH\逆熵\工具\style.py`（内含图像 API key）、`~/.dsh/.credentials.yaml`、浏览器 cookie、GitHub token、`gho_*`/`brz_*`/`ark-*`、`xi-api-key` 等。`.gitignore` 要包含 `.env`、`*.key`、`tools/.secrets/`。
- 给接手者单独发 key（不要发在群/公开页面）。若 key 泄露，立刻在 Breeze / 火山 (Ark) 控制台轮换。
- `xi-api-key` 是 Breeze 的；不要把它和 OpenAI/火山 Ark 的 key 混用（图像用 Ark 的 `Authorization: Bearer ...`，端点是 `https://ark.cn-beijing.volces.com/api/v3/images/generations`）。

## 4. 每章配音清单与预算（最低）

| 章 | 条数（约） | 必须覆盖 |
|---|---|---|
| 2 金星 | 42–50 | S0 抵达、S1 压力阀教学、S2 解锁气压、Boss 前后、S4 |
| 3 比邻星 b | 42–50 | 永昼/永夜、辐射解锁、B-1 两阶段 |
| 4 天仓五 e | 36–44 | 碎屑带/弹射、C-1 |
| 5 蒂加登星 b | 34–42 | 热边/热伤、T-1 |
| 6 TRAPPIST-1e | 36–44 | 稀薄/磁暴、E-1、余熵电容 |
| 7 LHS 1140 b | 40–48 | 高重、六次失败漫画、L-1 |
| 8 TOI-700 d | 34–42 | 长夜/风带、N-1、第 13 颗首提 |
| 9 K2-18b | 44–52 | 深蓝/全海洋、8 格漫画、D-1 |
| 10 Kepler-186f | 34–42 | 寒潮、Boss |
| 11 Kepler-442b | 36–44 | 引力潮汐、K-11、井首提 |
| 12 Kepler-452b | 50–65 | 12 格漫画、井主、凡恩交易 |
| 13 地球 | 60–75 | 凡恩长对话、牧者、312 最后留言 |
| 14 归巢 | 30–40 | 守巢者、迁徙、结局 |
| 合计 | 约 560–690 | 加上序章/火星现有 200+，全作约 800 条 |

- 每条 2–12 秒；批量合成用 `--workers 2`，不要超过 3（API 可能限流）。文件名按规则，不要手工起名。
- 长句要拆（现有生成器按 38 字/句拆；`clean_text` 会把数字/编号/英文读顺）；新词（气压压/辐射/生化/归巢等）如读得怪，在 `TTS_OVERRIDES` 加读音。
- **不要把没有配音的句子硬塞进 manifest**；缺音会 fallback 到 banks 短句。先保证关键台词有音，次要旁白可静音/只字幕。

## 5. 质量检查

- 合成后用 ffprobe 检查时长/码率；在游戏里听 S0 与 Boss 前后；检查音色是否跑（417/418 不能变成普通 NPC）。
- 生成后 `voice_manifest.json` 的 `counts` 要更新（生成器会自动写）；`provider` 为空/旧的条目说明未生成或已过期，跑生成器即可。
- 跑 `test_prologue_data`、语音/动态漫相关测试（`test_prologue_comic_player`等）；不要只跑新章节。
- 若用新 provider/模型，记录在 `03-SYSTEMS/MUSIC.md` 或本章文件末尾：服务名、模型、日期、授权/可商用性、音色 id、生成参数。不要用来源不明的音色。

## 6. 本节“我可替你做什么”的边界

- 我现在不在本包内再生成新的一批语音（只有已有 14 条教学语音与火星 4 句路由换字是已生成）；第 2–14 章的对白尚未写全、未合成。**接手者按本文件流程填 `dialogue_id`/清单后生成即可**。
- 本包已附：`06-设定集/tools/` 中的图集作业表与生成器说明；配音清单的 schema 是 `voice_manifest.json` 现有条目；不另做“一键全生成”脚本，以免误跑整池。
