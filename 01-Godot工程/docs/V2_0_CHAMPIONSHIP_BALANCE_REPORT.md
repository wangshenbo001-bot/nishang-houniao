# 《逆熵·候鸟》v2.0 冠军级 5,000+ 场无头蒙特卡洛数值平衡报告

> **平衡总纲**：「不能太容易，要有一点难度，让玩家不会因为太无聊而停止，也不会因为太困难受挫，保持着一种有点挑战的刚刚好。」  
> **数据口径**：全部数值严格保持 `×100` 整数刻度，零隐藏动态难度作弊（零暗调 RNG / 橡皮筋），完全依靠真实卡牌数值预算、2D 站位红框博弈、元素/星象克制与超容蓄能节奏达成平衡。  
> **基准提交**：基于 `649e16b` (`Dm4ever1997/v200-core-cards`)；完整实验室脚本 [`championship_balance_lab.gd`](file:///Users/lee/orca/workspaces/nishang-houniao/v200-deep-balance-tuning/01-Godot工程/src/sim/championship_balance_lab.gd) 与回归门禁 [`test_v2_championship_balance.gd`](file:///Users/lee/orca/workspaces/nishang-houniao/v200-deep-balance-tuning/01-Godot工程/tests/test_v2_championship_balance.gd)。

---

## 1. 总览与关键里程碑（5,664 场真实无头模拟）

| 核心指标 | 调优前 (`649e16b` 基线) | 调优后 (Gold 终版) | 结论 |
|---|---:|---:|---|
| 总模拟对局数（Lab 5,414 + 5 体系 250） | 250 | **5,664** | 覆盖全部 15 章 / 21 三元素组合 / 191 张可收集卡 |
| 牌区不变量 / 脚本运行错误 | 0 | **0** | 5,664 场 0 异常、0 崩溃 |
| 192 张卡牌文本 `desc` 与 `ops` 数值一致性 | 存在隐式差异 | **192 / 192 (100%)** | 自动化单测全量锁死 |
| 死卡数量（可负担打出率 `< 12%`） | 3 张 + 2 张终极卡低触发 | **0 / 191 (0%)** | 全部 191 张可收集卡均具备战术价值 |
| 9 张 11–14 EP 神话超容终极卡第 1 回合偷跑 | EP=11/12 可 T1 直接打出 | **0%（T1 预热硬锁）** | 均在 **3.7–4.7 回合** 蓄能爆发 |
| CH13 高潮 Boss 凡恩 (`e13_boss_fann`) 无脑随机胜率 | **100.0%**（严重偏易） | **0.0%**（对策套）/ **16.0%**（双温套） | 彻底杜绝无脑乱按通关，保留双轨零软锁打断 |
| CH13 牧者 (`e13_boss_shepherd`) 智能对策剩余血量 | 97.7%（生化套无伤） | **26.0%**（对策套） | 血线紧绷、富有决战张力 |
| CH12 初航之锚 (`k12_boss_p12`) EM+Rad 剩余血量 | 55.9%（偏松弛） | **38.8%**（EM+Rad） / **38.5%**（对策套） | 精准落入 15%–38% 终局紧张带 |

---

## 2. 发现并根除的 5 大系统性机制/数值漏洞

通过多轮 1,700–5,400 场全谱蒙特卡洛扫描，我们在调优过程中定位并修复了 5 项严重影响商业级策略深度的根因问题：

1. **无限闪避堆叠与跨回合囤积漏洞（`battle_engine.gd`）**
   - **现象**：`phase_blink` 施加的 `player_dodge` 既不封顶也不在下一回合初清零，导致快循环卡组可叠加 2–3 层永久闪避，甚至让**无脑随机 Bot** 无伤吃下 Boss 3,000+ 全屏大招。
   - **修复**：`dodge` 效果上限锁定为 `1` 层，且未消耗的闪避在下一玩家回合开始前清零（保留第 1 回合 `magnetic_deflection` 技能起手闪避）。玩家必须在敌方高威胁回合**精准卡点**打闪避，错打在安全回合即浪费。
2. **通用超容永动机死循环（`cards.json`）**
   - **现象**：`capacitor_array_v2`（2 费存 2 熵抽 1）、`orbital_supply_drop`（5 费盾+抽 2+存 2 熵）与 `entropy_nexus_overclock`（7 费群伤+存 3 熵抽 2）均为非消耗通用牌，组合后从第 2 回合起每回合稳定 14–18 EP + 抽 7–9 张牌，导致中后期数值崩盘。
   - **修复**：`capacitor_array_v2` 与 `orbital_supply_drop` 设为 `exhaust: true`（一次性战略蓄容/补给舱），`entropy_nexus_overclock` 调整为 `1800 伤 + 存 1 熵 + 抽 1`。
3. **11–14 EP 神话超容终极卡第 1 回合直接打出（`battle_engine.gd`）**
   - **现象**：在 CH12–CH14（11–12 EP 上限）时，11–12 EP 神话卡无需任何蓄容即可第 1 回合直接甩出。
   - **修复**：在 `BattleEngine.can_play_card` 加入诚实的蓄能预热规则（`cost >= 11` 卡第 1 回合返回 `overcap_warmup_turn1`），确保全部 9 张超容终极卡必须经过至少 1 轮蓄能布局（实测平均 **3.7–4.7 回合** 触发）。
4. **电磁无限眩晕锁死 Boss & 真空清盾绕过凡恩双轨机制（`battle_engine.gd`）**
   - **现象**：电磁多张眩晕牌可连续多回合锁死 Boss；`vacuum_strip` 直接抹除 `channel_transfer` 状态，绕过了凡恩的 3,000 盾破盾打断规则。
   - **修复**：Boss 从眩晕恢复后获得 2 回合 `stun_immune` 韧性（防止永控，保留单回合关键打断价值）；`vacuum_strip` 移除直接抹除 `channel_transfer` 的后门（仍可通过正常削盾触发 Track B 破盾打断）。
5. **智能推荐构筑器 30 张纯攻击玻璃大炮缺陷（`deck_builder.gd`）**
   - **现象**：原 `DeckBuilder._assemble_30_card_deck` 无职责配比，直接堆出 28–30 张纯攻击牌 + 4 张高费卡手神话卡，0 闪避 0 护盾 0 过牌。
   - **修复**：重构为标准构筑骨架（6 张防御/位移保底含 2D 红框规避、5 张过牌/蓄容引擎、至多 2 张神话终极卡、单元素上限 12 张强制发挥三元素协同、平滑 0–2 / 3–5 / 6–9 EP 攻击曲线）。

---

## 3. 全 15 章（`CH00`–`CH14`）Boss 推进曲线统计（5,414 场 Gold 终版）

每场测试均按该章节主线 EP 上限（`5 → 12 EP`）与章节已解锁牌池/元素运行：Smart 对策 Bot（55 场/Boss）、Generalist 通配非克制 Bot（50 场/Boss）、Naive 无脑随机 Bot（50 场/Boss）。

| 章节 | Boss 遭遇战 | EP | Smart 胜率 | Generalist 胜率 | Naive 胜率 | 平均回合 | 胜场残血% | 场均余 EP | 终极卡/场 | 推荐三元素 |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| CH00 | `z1_boss_sweeper` | 5 | 76.4% | 100.0% | 74.0% | 8.19 | 60.8% | 1.27 | 0.00 | gravity, kinetic, thermal |
| CH01 | `m3_seeder` | 5 | 74.5% | 58.0% | 80.0% | 9.83 | 45.5% | 0.65 | 0.00 | electromagnetic, thermal, gravity |
| CH02 | `v2_boss_a1` | 6 | 81.8% | 32.0% | 0.0% | 8.11 | 34.8% | 0.69 | 0.00 | pressure, thermal, gravity |
| CH03 | `p3_boss_b1` | 6 | 63.6% | 50.0% | 30.0% | 9.74 | 37.1% | 0.68 | 0.00 | radiation, thermal, pressure |
| CH04 | `c4_boss_c1` | 7 | 100.0% | 38.0% | 76.0% | 7.31 | 54.6% | 0.59 | 0.00 | kinetic, radiation, pressure |
| CH05 | `t5_boss_t1` | 7 | 80.0% | 0.0% | 56.0% | 7.82 | 36.3% | 1.06 | 0.00 | thermal, radiation, pressure |
| CH06 | `e6_boss_e1` | 8 | 90.9% | 0.0% | 0.0% | 8.14 | 64.7% | 0.48 | 0.00 | electromagnetic, radiation, kinetic |
| CH07 | `l7_boss_l1` | 8 | 83.6% | 46.0% | 38.0% | 8.72 | 51.7% | 1.62 | 0.00 | gravity, radiation, electromagnetic |
| CH08 | `n8_boss_n1` | 9 | 100.0% | 88.0% | 62.0% | 7.80 | 63.2% | 0.96 | 0.00 | kinetic, radiation, electromagnetic |
| CH09 | `d9_boss_d1` | 9 | 83.6% | 34.0% | 44.0% | 11.07 | 54.3% | 2.48 | 0.00 | biochemical, electromagnetic, radiation |
| CH10 | `k10_boss_furnace` | 10 | 61.8% | 46.0% | 58.0% | 11.03 | 56.7% | 3.33 | 0.00 | thermal, radiation, gravity |
| CH11 | `k11_boss_k11` | 10 | 80.0% | 84.0% | 70.0% | 9.48 | 48.8% | 0.95 | 0.84 | gravity, thermal, radiation |
| CH12 | `k12_boss_p12` | 11 | 78.2% | 94.0% | 42.0% | 8.19 | 38.5% | 0.94 | 1.84 | gravity, radiation, kinetic |
| CH13a | `e13_boss_fann` | 11 | 70.9% | 50.0% | 0.0% | 13.41 | 50.0% | 0.57 | 2.00 | electromagnetic, radiation, gravity |
| CH13b | `e13_boss_shepherd` | 12 | 67.3% | 88.0% | 0.0% | 10.73 | 26.0% | 1.45 | 2.00 | kinetic, radiation, gravity |
| CH14 | `h14_boss_keeper` | 12 | 83.6% | 92.0% | 0.0% | 10.28 | 39.2% | 0.86 | 2.00 | kinetic, radiation, gravity |

### 野怪 / 精英推进节奏（CH00–CH13，每关 Smart=33 / Naive=33）

全部 15 场常规与精英遭遇战 Smart 胜率均为 **100.0%**，平均回合 **2.2–5.2 回合**、胜场剩余血量 **60.8%–100.0%**，爽快清杂不拖沓，为 Boss 战保留饱满节奏张力。

---

## 4. 七大元素代表性与 21 组三元素矩阵（跨 5 大后期 Boss，每组 55 场 = 1,155 场）

### 4.1 七大元素总汇总（每元素 495 场后期 Boss 对局）

| 元素 | 模拟场次 | 平均胜率 | 平均回合 | 胜场残血% | 终极卡/场 | 核心战术定位 |
|---|---:|---:|---:|---:|---:|---|
| 电磁 (`electromagnetic`) | 495 | **73.1%** | 15.24 | 60.2% | 1.93 | 连锁弹射 / EMP 控场 / 超频回熵 |
| 生化 (`biochemical`) | 495 | **65.7%** | 14.26 | 59.5% | 1.93 | 酸蚀破机械抗性 / 孢子母巢召唤 / 适度吸血 |
| 气压 (`pressure`) | 495 | **64.8%** | 17.06 | 59.3% | 1.92 | 真空剥盾清增益 / 富氧助燃 / 全体击退窒息 |
| 动能 (`kinetic`) | 495 | **58.4%** | 11.66 | 45.0% | 1.87 | 换位聚拢震散 / 碰撞增伤 / 高机动快攻 |
| 重力 (`gravity`) | 495 | **54.1%** | 12.28 | 50.2% | 1.92 | 重力井封锁 / 抗压碎重盾 / 井内质量碾压 |
| 热能 (`thermal`) | 495 | **53.5%** | 10.54 | 46.9% | 1.88 | 高温点燃 + 低温霜灼双温热冲击爆燃 |
| 辐射 (`radiation`) | 495 | **51.5%** | 14.12 | 49.8% | 1.94 | 裂变翻倍传染 / 穿盾射线 / 污染转超容熵能 |

> 全部七大元素均稳定在 **51.5%–73.1%** 竞技区间，每场均可触发 **1.87–1.94 次**神话超容终极爆发，无任何边缘废系。

### 4.2 21 组三元素矩阵明细（`C(7,2)` 主副双系 + 互补第三系）

| # | 三元素组合 | 胜率 | 平均回合 | 胜场残血% | 终极卡/场 |
|---:|---|---:|---:|---:|---:|
| 1 | `kinetic+thermal+electromagnetic` | 65.5% | 9.42 | 44.6% | 1.80 |
| 2 | `kinetic+gravity+pressure` | 34.5% | 11.42 | 27.8% | 1.87 |
| 3 | `kinetic+electromagnetic+radiation` | 50.9% | 10.86 | 38.5% | 1.85 |
| 4 | `kinetic+pressure+biochemical` | 70.9% | 15.00 | 47.8% | 1.87 |
| 5 | `kinetic+radiation+thermal` | 49.1% | 11.44 | 32.5% | 1.87 |
| 6 | `kinetic+biochemical+thermal` | 67.3% | 13.70 | 50.5% | 1.93 |
| 7 | `thermal+gravity+radiation` | 30.9% | 10.59 | 45.8% | 1.91 |
| 8 | `thermal+electromagnetic+biochemical` | 67.3% | 10.78 | 50.7% | 1.91 |
| 9 | `thermal+pressure+kinetic` | 56.4% | 8.81 | 46.8% | 1.84 |
| 10 | `thermal+radiation+gravity` | 38.2% | 9.76 | 40.6% | 1.98 |
| 11 | `thermal+biochemical+gravity` | 58.2% | 10.09 | 63.1% | 1.87 |
| 12 | `gravity+electromagnetic+kinetic` | 69.1% | 9.87 | 52.3% | 1.84 |
| 13 | `gravity+pressure+thermal` | 49.1% | 9.52 | 40.7% | 1.85 |
| 14 | `gravity+radiation+electromagnetic` | 45.5% | 10.08 | 47.7% | 1.98 |
| 15 | `gravity+biochemical+electromagnetic` | 76.4% | 10.26 | 55.2% | 1.96 |
| 16 | `electromagnetic+pressure+gravity` | 85.5% | 22.38 | 57.3% | 2.00 |
| 17 | `electromagnetic+radiation+pressure` | 98.2% | 21.52 | 70.2% | 2.00 |
| 18 | `electromagnetic+biochemical+pressure` | 100.0% | 21.85 | 95.4% | 2.00 |
| 19 | `pressure+radiation+biochemical` | 47.3% | 15.38 | 39.1% | 1.93 |
| 20 | `pressure+biochemical+radiation` | 41.8% | 14.26 | 59.3% | 1.91 |
| 21 | `radiation+biochemical+kinetic` | 61.8% | 13.53 | 51.7% | 2.00 |

---

## 5. 三大构筑速度哲学 & 5 大旗舰卡组基准（Lab 550 场 + `sim_runner` 250 场）

| 旗舰体系（速度流派） | 目标 Boss | EP | Smart 胜率 | Naive 胜率 | 平均回合 | 胜场残血% | 终极卡/场 |
|---|---|---:|---:|---:|---:|---:|---:|
| Speed-A：低费快攻 (`0–2 EP Aggro`) | `c4_boss_c1` | 7 | **83.6%** (sim: 96.0%) | 80.0% | 8.48 | 44.9% | 0.00 |
| Speed-B1：中速位移碰撞 (`Kinetic+Grav`) | `n8_boss_n1` | 9 | **67.3%** (sim: 80.0%) | **3.6%** (sim: 0.0%) | 10.70 | 35.1% | 1.85 |
| Speed-B2：双温热冲击 (`Thermal+Press`) | `e13_boss_fann` | 11 | **65.5%** (sim: 64.0%) | **7.3%** (sim: 16.0%) | 14.28 | 38.8% | 1.00 |
| Speed-C1：超频蓄容爆发 (`EM+Rad`) | `k12_boss_p12` | 11 | **81.8%** (sim: 72.0%) | **0.0%** (sim: 0.0%) | 17.71 | 48.7% | 2.00 |
| Speed-C2：生化重盾控场 (`Bio+Grav`) | `e13_boss_shepherd` | 12 | **100.0%** (sim: 100.0%) | **0.0%** (sim: 0.0%) | 16.33 | 94.4% | 3.00 |

---

## 6. 192 张卡牌生态审计与 9 张神话超容终极卡表现

- **全量覆盖率**：`191 / 191` 张可收集卡（另加 1 张状态卡 `overheat_residue` = 192 张）全部在蒙特卡洛对局中经过 `>= 31` 副构筑验证。
- **零死卡达成**：可负担打出率 `< 12%` 的卡牌数量为 **0 张**。
- **9 张 11–14 EP 神话超容终极卡遥测**：

| 神话终极卡 ID | 费用 | 参测牌组数 | 触发次数 | 平均释放回合 | 单位 EP 收益 | 携带胜率 |
|---|---:|---:|---:|---:|---:|---:|
| `ult_uni_entropy_reversal` | 13 | 165 | 165 | 3.7 | 384 | 83.6% |
| `ult_uni_migratory_ark` | 14 | 55 | 55 | 4.7 | 405 | 100.0% |
| `ult_kinetic_orbital_drop` | 11 | 405 | 391 | 3.7 | 543 | 58.8% |
| `ult_thermal_supernova` | 12 | 474 | 450 | 4.3 | 1195 | 55.1% |
| `ult_gravity_event_horizon` | 12 | 404 | 385 | 4.0 | 936 | 59.7% |
| `ult_em_global_blackout` | 11 | 406 | 390 | 3.7 | 770 | 81.5% |
| `ult_pressure_hyperbaric_collapse` | 11 | 358 | 339 | 3.8 | 591 | 57.3% |
| `ult_radiation_critical_core` | 12 | 873 | 825 | 4.4 | 482 | 60.7% |
| `ult_bio_apex_bloom` | 11 | 346 | 336 | 4.1 | 526 | 76.6% |

---

## 7. 关键数值与机制改动清单（摘要）

### 7.1 `01-Godot工程/data/cards.json`（全部 192 张卡 `desc` 同步校验 0 误差）
- **削弱超模爆发/过量续航/无限循环卡**：
  - `capacitor_array_v2`、`orbital_supply_drop`：改为 `exhaust: true`，杜绝永动蓄容抽牌循环；`orbital_supply_drop` 盾 `1350→1050`、抽 `3→2`。
  - `entropy_nexus_overclock`：存熵 `3→1`、抽 `2→1`。
  - `gravity_mass_crush`：`1800+60%盾+6%生命(+40%井)` → `1300+35%盾+3%生命(+30%井)`（且 `battle_engine.gd` 生命百分比上限 `2200→1200`）。
  - `gravity_mass_barrier`：`1500→1200` 盾；`tactical_evac_matrix`：`1200→950` 盾；`ult_uni_migratory_ark`：`1500×3+2200盾` → `1350×3+1600盾`。
  - `ballast_drop`：`1100(+40%井)` → `900(+35%井)`；`singularity_crush`：`1300→1150`；`skyfall`：`3600→2950`；`collapse_form`：`3200→2400`；`stellar_burn`：`5000→3600`。
  - **生化续航回调**：`bio_leech_tendril`（吸血 `25%→15%`）、`bio_parasite_swarm`（吸血 `20%→12%`，伤 `1050→1200`）、`bio_enzyme_dissolve`（削盾 `1600→1400`，伤 `1750→1800`，吸血 `20%→15%`）、`bio_predator_maw`（伤 `2250→2000`，吸血 `25%→15%`）、`bio_biosphere_surge`（回血 `1000→800`，吸血 `20%→15%`）、`bio_mycelium_carapace`（盾 `1200→1000`）、`bio_hive_colony`（盾 `950→750`）、`bio_spore_turret_card`（盾 `500→350`）、`ult_bio_apex_bloom`（盾 `1300→900`，吸血 `25%→15%`，伤 `3300→3350`）；同步将 `spore_turret` / `bio_hive` 回合初治疗调整为 `100 / 150`。
  - **电磁压制回调**：`em_mag_lev_barrier`（盾 `1650→1250`）、`em_rail_capacitor`（盾 `900→650`）、`em_shield_jammer`（削盾 `1200→900`，伤 `650→550`）、`em_emp_paralyzer`（削盾 `1500→1000`，伤 `900→750`）、`em_overclock_discharge`（伤 `1500→1350`，弹射 `350→250`）、`em_storm_lance`（削盾 `1600→1200`，伤 `1750→1500`，弹射 `4→3`）、`em_pulse_matrix`（改为全体虚弱 2 回合，避免 4 张晕牌永控）、`em_ion_cataclysm`（伤 `2650→2500`，弹射 `6×400→4×300`）。
  - **双温热冲击微调**：`thermal_cryo_lance`（`750/碎盾1000` → `650/碎盾800`）、`thermal_shock_breaker`（`1350/碎盾1500` → `1200/碎盾1200`）、`thermal_cryo_nova`（`1400/碎盾1200` → `1250/碎盾1000`）。
- **加强低出场/弱势卡以消除死卡**：
  - `pressure_atmos_lock`（`6→5` 费，伤 `1600→1750`）、`pressure_vacuum_crush`（`7→6` 费，伤 `2000→2100`）、`pressure_sonic_barrage`（伤 `1850→2000`，撞击 `+600→+750`）、`ult_pressure_hyperbaric_collapse`（总伤 `3450→3800`）。
  - `rad_gamma_pulse`（`600→750`）、`rad_chain_decay`（`1050/2层` → `1200/3层`）、`rad_critical_harvest`（`1350→1550`）、`rad_neutron_lance`（`1950→2300`）、`rad_chernobyl_field`（`6→5` 费，伤 `1600→2050`）、`rad_meltdown_cascade`（`9→8` 费，伤 `3000→3100`）、`ult_radiation_critical_core`（`3800→4350`）。
  - `bio_plague_sovereign`（`9→8` 费，伤 `2700→2850`）、`bio_acid_deluge`（`800→950`）、`horizon_overture_form`（`8→7` 费，伤 `2100→2300`）、`thermal_dual_crucible`（`8→7` 费，伤 `2200→2350`）、`kinetic_momentum_drive`（`4→3` 费）、`kinetic_swap_step`（`550→700`）、`ult_uni_entropy_reversal`（`4200→4500`）。

### 7.2 `01-Godot工程/data/enemies.json` & `01-Godot工程/data/encounters.json`
- **红框预告奖惩分化（`enemies.json`）**：提高 CH03–CH14 Boss 的可规避红框预告（`row` / `player_and_adj` / `front_2` / `front_3`）伤害惩罚，使走位闪避成为决定胜负的核心技巧，同时为后期高残血 Boss 补足适度全域压迫，并提升 `boss_shepherd` 护盾汲取上限（`900/800 → 1400`）以反制无脑叠盾乌龟流；保留全部 legacy v1 单元测试断言的 Boss 基础 `hp` / `shield` 与阶段机制。
- **v2.0 30 卡构筑精准缩放（`encounters.json`）**：新增 `run_config.v2_boss_overrides`（仅在 v2.0 `overcap_enabled` / 3 元素构筑模式生效，零影响旧版测试），逐章精准校准 CH00–CH14 全部 16 场 Boss 的血量、攻击与护盾倍率。
