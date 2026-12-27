# 《逆熵：候鸟》游戏本体论（Game Ontology）创作与接入指南

> **适用范围**：CH06（TRAPPIST-1e）至 CH14（归巢）所有后续章节的内容创作、战斗配置、场景搭建与自动门禁验收。
> **设计目标**：将人物正史与剧透锁、战斗克制标签、章节装配模板沉淀为单一真相源（Single Source of Truth），减少每章重复上下文与样板代码，并在无头测试阶段自动拦截设定漂移、剧透泄露与缺图回退。

---

## 一、三大本体文件与运行时入口

| 本体文件 | 职责 | 运行时查询入口 |
|---|---|---|
| `data/ontology/crew_lore_graph.json` | 全员 10 位核心角色档案（年龄、职能、独占 BreezeBlue `voice_id`、入队章节、`survival_invariants`）、世界观生存铁律、分章剧透闸门（`ch08`/`ch11`/`ch12`/`ch13`）与伏笔回收账本 | `OntologyRegistry.get_crew_entry()` / `validate_text_spoiler_gate()` / `get_foreshadowing_ledger()` |
| `data/ontology/combat_synergy_tags.json` | 统一战斗标签词表（42 个规范标签）、星象协同边、敌人特性克制规则、Boss 针对性破局档案与章节备战提示；配合 `cards.json` / `modules.json` / `weathers.json` / `enemies.json` 的增量 `tags` 数组 | `OntologyRegistry.get_tag_vocab()` / `get_weather_synergies()` / `get_enemy_counters()` / `get_chapter_deck_prep()` |
| `data/ontology/chapter_templates.json` | 声明式章节装配清单（CH00–CH05 已登记）：星球、解锁元素、探索区域、主谜题、Boss 遭遇、动态漫、BGM、S4 抉择对白与落点、下一站解锁、QA 预设、配音前缀与必填真美术路径 | `OntologyRegistry.get_chapter_template()` / `get_chapter_ids()` |

> 运行时与工具脚本均通过 `01-Godot工程/src/core/ontology_registry.gd`（`class_name OntologyRegistry`）以纯只读方式查询，无头模式与未来战前准备 UI 可直接复用，不引入任何数值副作用。

---

## 二、新增章节（CH06–CH14）标准 5 步工作流

### 第 1 步：先查《人物与时间线本体》，再写对白
1. 从 `crew_lore_graph.json` 核对出场船员的 `join_chapter`、`age`、`voice_id` 与 `survival_invariants`（例如 417/418 同龄且序章 17 岁、林砚 CH03 入队且金星 0 活人、禁用所有天然卫星名）。
2. 新写的所有对白、线索与动态漫文本必须遵守 `epistemic_spoiler_gates`：
   - **全局禁词**：`先遣队 / 第一批 / 哈尔登 / 沃斯 / 名单受害者 / 外星人 / 外星文明 / 圈养`；
   - **CH12 前主线禁词**：`牧者 / 外方 / 保留地`；
   - **分章解锁闸门**：`ch08` 前不得提第 13 颗/归巢；`ch11` 前不得提相位井/那口井（非剧透复合词如 `通风井/钻井/井水/重力井` 走白名单）；`ch12` 前不得提井主/永生换体/第 13 颗坐标；`ch13` 前不得写凡恩亲口承认隐藏之王。
3. 本章埋下或回收的关键伏笔（例如 CH07 六次失败、CH08 第 13 颗初现），将其真实 `dialogue_id` 或 `clue_id` 登记进 `foreshadowing_ledger`。

### 第 2 步：新增卡牌 / 模块 / 天气 / 敌人时同步打 `tags`
1. 在 `cards.json` / `modules.json` / `weathers.json`（含 `overclocks`）/ `enemies.json` 新增条目时，直接附加非空 `"tags": [...]` 数组。
2. 所有标签必须出自 `combat_synergy_tags.json` 的 `tag_vocabulary`；如需新机制标签（如 CH09 生化 `lifesteal` / `corrode`），先在 `tag_vocabulary` 登记再引用。
3. 为本章新天气补齐 `weather_synergies`，为本章 Boss 补齐 `boss_counter_profiles` 与 `chapter_deck_prep`，确保 `OntologyRegistry.get_enemy_counters(boss_id, gd, unlocked_flags)` 至少解析出 `>= 2` 张当前已解锁的反制协同牌。

### 第 3 步：在 `chapter_templates.json` 注册本章声明式清单
复制 `ch05` 条目为 `ch06`（`trappist_1e`）并填写：
- `areas`、`puzzle_id`、`boss_battle_id`、`boss_encounter_id`、`boss_enemy_id`
- `comic_id`、`bgm_id`、`s4_decision_dialogue`、`s4_spawn`、`next_planet_unlock`
- `qa_presets`、`voice_prefix`、`required_art_paths`（全量真资产路径，零占位回退）

### 第 4 步：探索场景直接复用 `PrologueAreaBase` 公共辅助函数
编写新区域脚本（继承 `PrologueAreaBase`）时，优先使用以下向后兼容辅助方法，减少重复样板代码：
- **S4 落点与相机瞬移无拖影**：
  ```gdscript
  register_s4_spawn(Vector2(1340.0, 645.0))
  # 切入 S4 时：
  area.place_player_at_spawn(player, "s4_decision", "right", camera)
  ```
- **弹窗安全隐藏地图标记与传送垫**：
  ```gdscript
  current_area.sync_modal_visibility(modal_open)
  ```
- **标准化热点 / NPC 注册与状态同步**：
  ```gdscript
  register_marker_hotspot("T6-02", Vector2(780.0, 600.0), "main", "磁层天线台", "校准磁层天线", { "type": "trappist_puzzle" })
  register_npc_hotspot("T6-10", Vector2(540.0, 760.0), "npc_seven.png", "7", "与 7 交谈", { "dialogue_id": "d_t6_seven" })
  # 在 refresh_visual_state 中一行同步显隐、标记与可交互性：
  sync_hotspot_state("T6-02", true, true, not puzzle_done, "main")
  ```

### 第 5 步：运行本体论完整性门禁与全量回归
```bash
GODOT=/Users/lee/.local/bin/godot
"$GODOT" --headless --path 01-Godot工程 --import
"$GODOT" --headless --path 01-Godot工程 --script res://tests/test_ontology_integrity.gd
```
`test_ontology_integrity.gd` 会自动完成 7 项端到端交叉校核：
1. `crew_lore_graph.json` 音色 ID 与 `tools/voice/generate_voice_breeze.py` / `voice_manifest.json` 一致；
2. 船员入队前零台词越界（如林砚在 CH00–CH02 严格 0 句）；
3. 全量对白、线索、动态漫通过分章剧透闸门与禁词表；
4. 伏笔账本中每个引用 ID 均真实存在于工程 JSON 中；
5. 100% 卡牌/模块/天气/敌人携带非空且已定义的规范 `tags`；
6. 每位章节 Boss 均可通过 `OntologyRegistry` 解析出 `>= 2` 张已解锁克制牌；
7. `chapter_templates.json` 每章的区域、动态漫、BGM OGG、Boss 遭遇、星图解锁、QA 预设与 100% 真美术文件全部真实存在。
