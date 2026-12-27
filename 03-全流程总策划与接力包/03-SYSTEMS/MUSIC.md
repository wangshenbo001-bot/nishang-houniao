# 系统 · 音乐与音效（v1.0）

> 原则：探索阶段安静、低频、环境循环；主界面/战斗/章末/结局用 `main_bgm`（现有）；新曲只为不同星球和剧情主题，不做每颗星一套战斗曲。所有新曲在无正式曲前可用 `planet_ambient` 占位，但**第 2/3/9/12 章必须有专属环境循环**（否则星球同质化）。

## 1. 现有曲目

| 文件 | 长度/用途 |
|---|---|
| `assets/audio/bgm/main_bgm.ogg` | 240s；主界面/动态漫/星图/战斗/章末/结局 |
| `assets/audio/bgm/planet_ambient.ogg` | 20s 循环；探索安静备用 |
| `assets/audio/bgm/intro_bgm.wav` | 32s；夜城/序章（保留） |

- `PrologueAudio` 通过 `active_bgm_mode`（title/explore/battle/ending/star_map）+ `current_area_id` 切换；新增章节需要加 `area → ambient` 的映射，不要让新区域回落成静音或 `main_bgm`（探索时）。
- 现有三总线：master/bgm/sfx/ambience 音量保留；新曲不得压过语音（BGM 到 -18~-22dB 左右，按现有测试听感）。

## 2. 后续曲目（13 首 + 2 主题，见 MASTER-ARC §9）

| 曲 | 章节 | 时长/形式 | 情绪/配器（给作曲或AI生成提示） | 循环 |
|---|---|---|---|---|
| venus_ambient | 2 | 20–30s | 低频地压、蒸汽嘶声、黄铜/金属受热；无鼓；像压在耳膜上的云海 | 无缝 |
| proxima_ambient | 3 | 25–35s | 红矮星低频脉冲（约 50–70BPM 感）、昼夜两段音色过渡；冷/热对撞 | 无缝 |
| tauceti_ambient | 4 | 20–30s | 高速颗粒、碎屑擦金属、稳定的类太阳长音；轻微不稳定泛音 | 无缝 |
| teegarden_ambient | 5 | 20–30s | 热风、干裂、低鸣；偶尔金属热胀声 | 无缝 |
| trappist_ambient | 6 | 20–30s | 静电、薄空气、磁暴的低频抖动；稀疏正弦 | 无缝 |
| lhs1140_ambient | 7 | 25–35s | 很慢的低频、沉重；像在大气里往下坠 | 无缝 |
| toi700_ambient | 8 | 25–35s | 冷夜、风带、远处极光（高而薄的泛音）；有风但不恐怖 | 无缝 |
| k218b_ambient | 9 | 25–35s | 水下/潮汐/心跳式低频；湿润的合成长音；偶尔鲸歌式滑音 | 无缝 |
| kepler186_ambient | 10 | 20–30s | 寒风、冰裂、微弱的暖火噼啪；冷暖共存 | 无缝 |
| kepler442_ambient | 11 | 25–35s | 古老的风、慢钟、长音；K 型恒星的温暖但遥远 | 无缝 |
| kepler452_ambient | 12 | 30–40s | 旧太阳、相位井的呼吸、不和谐但庄严（低弦+金属共鸣） | 无缝 |
| earth_final_ambient | 13 | 30–40s | 夜城底噪+紧急广播的模糊回响+远处的警笛；最后 8s 渐入希望 | 无缝 |
| homecoming_theme | 14 | 2–3min | 主旋律的温柔变奏；前半安静、后半大调/合唱感（无歌词）；结尾可接 `main_bgm` 或静默 | 一次性 |
| van_theme | 12/13 | 2–3min | 低弦/管风琴/金属长音；凡恩/初航/交易主题；不写成“反派恶役” | 一次性 |
| final_battle (可选) | 13 | 2–3min | 高压、脉冲、七元素主题交织；没有则 `main_bgm` | 一次性 |

- 归属/版权：每首新曲必须记录来源、作曲/生成服务/模型、日期、授权范围。不用未授权商业曲；AI 曲也要保存服务条款/生成证明。不要用“知名电影/游戏原声”做参考曲（只在 prompt 里描述情绪，不写曲名）。
- 质量：44.1kHz 立体声/单声道均可；循环曲首尾必须无缝（在 DAW/工具里做交叉淡化或在端点匹配）；不要突然静音；不要有语音/歌词；响度不要过载（目标 -16 LUFS 左右，BGM 比语音低）。 
- 切点：S0 进章节、S1 进入新区域、S2 进入旧站、Boss 前、S4 离站；`PrologueAudio` 已有淡入淡出接口（`set_area_ambience` 等），按现状扩展。Boss 用 `main_bgm` 切歌即可。

## 3. 音效（新增）

- 新元素/新机制：气压（泄压/蒸汽/金属压力）、辐射（计数器滴答/嘶嘶/盖革）、生化（黏滑/孢子/心跳）、相位（低频脉冲/玻璃共鸣）、旧锚/井（金属呻吟/巨大呼吸）。每章 5–8 个新 sfx；总预算约 60–80 个。可先用本地合成/现有 sfx 变调占位。
- 不要重命名现有 sfx；`PrologueAudio.get_sfx_names()` 测试会枚举，新增要通过现有校验。

## 4. 实现清单

- `data/` 新章节场景数据；`PrologueAudio` 增加章节→环境轨映射；如新的 BGM 文件放 `assets/audio/bgm/`；`docs`/`06-设定集`登记来源。
- 测试：`test_prologue_vfx_bgm_brand` 会查 BGM/品牌；新曲需在测试中登记并在无音频设备 headless 下不报错。
- 验收：每章探索不播 `main_bgm`（除 Boss/章末/动态漫）；新曲能在章节中循环；音量/静音开关正常。

## 5. 已落地曲目登记

| 文件 | 章节 / 区域映射 | 参数 | 合成来源 / 授权 | 日期 |
|---|---|---|---|---|
| `01-Godot工程/assets/audio/bgm/venus_ambient.ogg` | CH02 金星《熔压》（`venus_cloud`、`venus_anchor`）；Boss / 动态漫 / 星图仍用 `main_bgm.ogg` | 26.00s，44.1 kHz 立体声，Ogg Vorbis（q=5），`-18.99 LUFS` / `-10.02 dBTP`，4.0s 等功率环形交叉淡化无缝循环（seam delta `0.0039`），无鼓、无人声 | 本项目自研程序化离线合成（Python `numpy` + `imageio-ffmpeg` `libvorbis` 两遍 `loudnorm`）：46.25 Hz 深层地压低频 Drone + 黄铜/铸铁受热谐波 + 硫酸云带通粉红蒸汽嘶声 + 稀疏金属受热泛音；100% 原创自产，无第三方采样或商用曲参考，可随工程自由商用分发 | 2026-12-26 |
| `01-Godot工程/assets/audio/bgm/proxima_ambient.ogg` | CH03 比邻星 b《永昼》（`proxima_term`、`proxima_base`）；Boss / 动态漫 / 星图仍用 `main_bgm.ogg` | 28.00s，44.1 kHz 立体声，Ogg Vorbis（q=5），`-18.51 LUFS` / `-8.59 dBTP`，4.0s 等功率环形交叉淡化无缝循环（seam delta `0.00553`），无鼓、无人声 | 本项目自研程序化离线合成（Python stdlib + `ffmpeg` `libvorbis` 两遍 `loudnorm`）：55 Hz 红矮星 58 BPM 低频脉动 + 永昼暖谐波/永夜冷泛音 28s 晨昏过渡 + 辐射尘带通气流 + 稀疏冷晶脉冲；100% 原创自产，无第三方采样或商用曲参考，可随工程自由商用分发 | 2026-12-27 |
| `01-Godot工程/assets/audio/bgm/tauceti_ambient.ogg` | CH04 Tau Ceti e《碎环》（`tauceti_ring`、`tauceti_surface`）；Boss / 动态漫 / 星图仍用 `main_bgm.ogg` | 26.00s，44.1 kHz 立体声，Ogg Vorbis（q=5），`-18.49 LUFS` / `-9.26 dBTP`，4.0s 等功率环形交叉淡化无缝循环（seam delta `0.00534`），无鼓、无人声 | 本项目自研程序化离线合成（Python stdlib + `ffmpeg` `libvorbis` 两遍 `loudnorm`）：65.4 Hz G 型类太阳稳定长音铺底 + 26s 周期轨道泛音漂移 + 细密金属船壳微碎屑颗粒擦声 + 稀疏轨道金属谐振；100% 原创自产，无第三方采样或商用曲参考，可随工程自由商用分发 | 2026-12-27 |
| `01-Godot工程/assets/audio/bgm/teegarden_ambient.ogg` | CH05 蒂加登星 b《灼缘》（`teegarden_hot`、`teegarden_station`）；Boss / 动态漫 / 星图仍用 `main_bgm.ogg` | 26.00s，44.1 kHz 立体声，Ogg Vorbis（q=5），`-18.37 LUFS` / `-6.60 dBTP`，4.0s 等功率环形交叉淡化无缝循环（seam delta `0.00067`），无鼓、无人声 | 本项目自研程序化离线合成（Python stdlib + `ffmpeg` `libvorbis` 两遍 `loudnorm`）：51.9 Hz 玄武岩地热低频闷鸣 + 干热风带通噪 + 26s 潮汐热流呼吸 + 稀疏金属受热膨胀泛音；100% 原创自产，无第三方采样或商用曲参考，可随工程自由商用分发 | 2026-12-27 |

> **新增气压、辐射、动能碎环与热边音效**（不重命名既有音效）：`PrologueAudio` 与 `SfxSynth` 均已新增气压系 `pressure_hiss` / `pressure_thump` / `sonic_shock`、辐射系 `geiger_tick`（盖革计数滴答）/ `fission_burst`（裂变引爆脉冲）、CH04 动能碎环系 `debris_impact`（碎屑撞击）/ `rail_catapult`（质量弹射）/ `deflector_lock`（偏转器锁定），以及 CH05 热边系 `thermal_hiss`（超温喷汽嘶声）/ `coolant_valve`（冷却阀档位机械声）/ `fissure_flare`（地热裂隙涌喷）；`PrologueAudio` 另含 `mirror_rotate`（晨昏镜转动）；`SfxSynth` 另含 `shift_pressure` / `hit_pressure`、`shift_radiation` / `hit_radiation`（3 take 池）。
