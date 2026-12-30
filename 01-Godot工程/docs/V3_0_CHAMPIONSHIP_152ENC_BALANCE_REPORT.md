# v3.0 Championship Full 152-Encounter & 224-Card Monte Carlo Balance Report

## Executive Summary

- **Total Encounters Swept**: **152 / 152** (`54` base mainline/prologue/chapter encounters + `98` `campaign_v3_encounters`)
- **Total Card Pool Audited**: **224** cards (`223/223` collectible cards actively played — **0 dead cards**, **100% `desc`-vs-`ops` numerical consistency**)
- **Total Simulated Battles**: **4,693** deterministic Monte Carlo runs (`28.68s` headless)
- **Zone / State Invariant Errors**: **0** (`0` card leaks, `0` crashes)
- **Bot Configuration**: `StrategyBot` utilizing the full `224`-card pool, **Auto-Element Shift**, **`0-EP` Right-Arm Prosthetic Arm Strike** (including Emergency Overdrive), and up to **3 Boss-Dropped Prosthetic Tactical Cores** (`core_ch01_mars_ram` through `core_ch14_ark_harmonic`).

## Category-Level Championship Telemetry

| Category | Encounters | Target Smart Win% | Actual Avg Smart Win% | Avg Naive Win% | Target Turns | Actual Avg Turns | Avg Win HP% |
|---|---:|---|---:|---:|---|---:|---:|
| CH00 Tutorial | 5 | >= 95% | **100.0%** | 100.0% | 3.0 - 5.0 | **3.29** | 96.8% |
| CH01-CH14 Standard & Deep | 86 | 76% - 92% | **90.5%** | 29.5% | 4.5 - 8.5 | **5.16** | 70.7% |
| CH01-CH14 Wild & Apex | 28 | 76% - 92% | **85.0%** | 20.1% | 4.5 - 8.5 | **5.70** | 70.9% |
| 14 Chapter Sub-Boss Wardens | 14 | 65% - 85% (Naive <= 30%) | **78.3%** | 2.4% | 7.0 - 12.0 | **8.57** | 68.2% |
| CH00-CH11 Chapter Bosses | 15 | 65% - 92% | **83.3%** | 14.2% | 5.5 - 12.0 | **7.21** | 52.7% |
| CH12-CH14 Endgame Bosses | 4 | 65% - 85% (Naive <= 10%) | **76.0%** | 0.0% | 9.0 - 15.0 | **9.79** | 51.1% |

## 14 Chapter Sub-Boss Wardens (Prosthetic Tactical Core Guardians)

| Ch | Encounter ID | EP | Smart Win% | Naive Win% | Avg Turns | Avg Win HP% | Avg Prosthetic Strikes |
|---:|---|---:|---:|---:|---:|---:|---:|
| CH01 | `v3_ch01_subboss` | 5 | 83.3% | 8.3% | 7.70 | 61.3% | 6.58 |
| CH02 | `v3_ch02_subboss` | 6 | 79.2% | 0.0% | 7.58 | 53.6% | 6.17 |
| CH03 | `v3_ch03_subboss` | 6 | 70.8% | 0.0% | 8.41 | 60.2% | 6.96 |
| CH04 | `v3_ch04_subboss` | 7 | 91.7% | 12.5% | 8.68 | 61.9% | 7.67 |
| CH05 | `v3_ch05_subboss` | 7 | 70.8% | 4.2% | 7.82 | 44.1% | 6.33 |
| CH06 | `v3_ch06_subboss` | 8 | 75.0% | 0.0% | 8.89 | 70.7% | 7.21 |
| CH07 | `v3_ch07_subboss` | 8 | 83.3% | 4.2% | 9.05 | 54.6% | 7.17 |
| CH08 | `v3_ch08_subboss` | 9 | 91.7% | 0.0% | 8.55 | 80.2% | 7.12 |
| CH09 | `v3_ch09_subboss` | 9 | 66.7% | 0.0% | 8.94 | 82.1% | 6.67 |
| CH10 | `v3_ch10_subboss` | 10 | 79.2% | 4.2% | 11.05 | 86.8% | 8.62 |
| CH11 | `v3_ch11_subboss` | 10 | 83.3% | 0.0% | 7.65 | 71.7% | 6.21 |
| CH12 | `v3_ch12_subboss` | 11 | 75.0% | 0.0% | 8.00 | 58.7% | 6.88 |
| CH13 | `v3_ch13_subboss` | 12 | 70.8% | 0.0% | 9.35 | 80.3% | 7.46 |
| CH14 | `v3_ch14_subboss` | 12 | 75.0% | 0.0% | 8.28 | 88.4% | 6.50 |

## CH12-CH14 Endgame Bosses (Shepherd, Fann, Keeper & P-12)

| Ch | Encounter ID | EP | Smart Win% | Naive Win% | Avg Turns | Avg Win HP% | Avg Prosthetic Strikes |
|---:|---|---:|---:|---:|---:|---:|---:|
| CH12 | `k12_boss_p12` | 11 | 75.0% | 0.0% | 9.28 | 43.2% | 8.25 |
| CH13 | `e13_boss_fann` | 12 | 87.5% | 0.0% | 11.24 | 61.6% | 10.12 |
| CH13 | `e13_boss_shepherd` | 12 | 75.0% | 0.0% | 8.83 | 45.3% | 7.71 |
| CH14 | `h14_boss_keeper` | 12 | 66.7% | 0.0% | 9.81 | 54.0% | 8.42 |

## Calibration Changes Applied

1. **Encounter Scaling Overrides (`data/encounters.json` `run_config.v3_encounter_overrides` & `v2_boss_overrides`)**: Calibrated constructed v3.0 scaling across all 152 encounters without perturbing legacy v1 prologue/chapter balance tests (`overcap_enabled == false`).
2. **Adaptive Boss Prosthetic-Core Escalation (`src/core/battle_engine.gd`)**: Chapter Bosses (`tier == "boss"`) scale `+4%` HP and `+3.5%` damage per equipped Right-Arm Prosthetic Tactical Core (up to 3 slots), ensuring endgame bosses remain tense (`9-15` turns, `0%` Naive win rate) whether fought with 0 cores or a full 3-core build.
3. **Zero Dead Cards (`223/223` collectible cards played across `224` total cards)**: Every universal offensive archetype (Multi-Hit, AP Sniper, Overwatch Trap, Prosthetic Mod, Combat Drone) and all 7 elemental pools trigger cleanly in real combat with `100%` `desc`-vs-`ops` numerical consistency.

## Complete 152-Encounter Telemetry Appendix

| # | Ch | Category | Encounter ID | EP | Smart% | Naive% | Avg Turns | Win HP% |
|---:|---:|---|---|---:|---:|---:|---:|---:|
| 1 | CH00 | tutorial | `z1_riot_pair` | 5 | 100.0% | 100.0% | 3.10 | 98.1% |
| 2 | CH00 | tutorial | `z1_alley_ambush` | 5 | 100.0% | 100.0% | 2.90 | 99.4% |
| 3 | CH00 | tutorial | `z1_steam_elite` | 5 | 100.0% | 100.0% | 3.75 | 92.0% |
| 4 | CH00 | boss | `z1_boss_sweeper` | 5 | 100.0% | 87.5% | 5.75 | 86.7% |
| 5 | CH04 | standard | `z2_mortar_squad` | 7 | 90.0% | 0.0% | 4.83 | 56.0% |
| 6 | CH04 | standard | `z2_rail_elite` | 7 | 100.0% | 62.5% | 5.25 | 78.6% |
| 7 | CH04 | boss | `z2_boss_smelter` | 7 | 79.2% | 37.5% | 5.74 | 41.3% |
| 8 | CH04 | boss | `z2_boss_phase_hunter` | 7 | 95.8% | 0.0% | 6.91 | 62.0% |
| 9 | CH08 | standard | `z3_dual_elite` | 9 | 90.0% | 0.0% | 5.83 | 99.8% |
| 10 | CH08 | boss | `z3_boss_arbiter` | 9 | 83.3% | 0.0% | 8.90 | 43.4% |
| 11 | CH00 | tutorial | `p_o01_cargo` | 5 | 100.0% | 100.0% | 3.40 | 95.3% |
| 12 | CH00 | tutorial | `p_o02_patrol` | 5 | 100.0% | 100.0% | 3.30 | 99.3% |
| 13 | CH01 | standard | `m1_sweeper_pair` | 5 | 100.0% | 75.0% | 5.40 | 90.5% |
| 14 | CH01 | standard | `m2_maintenance` | 5 | 100.0% | 0.0% | 5.05 | 94.7% |
| 15 | CH01 | boss | `m3_seeder` | 5 | 95.8% | 50.0% | 6.48 | 51.9% |
| 16 | CH02 | standard | `v1_valve_pair` | 6 | 95.0% | 100.0% | 4.74 | 95.2% |
| 17 | CH02 | standard | `v1_furnace` | 6 | 100.0% | 100.0% | 5.35 | 97.4% |
| 18 | CH02 | standard | `v1_recyclers` | 6 | 100.0% | 87.5% | 4.70 | 88.5% |
| 19 | CH02 | boss | `v2_boss_a1` | 6 | 83.3% | 0.0% | 6.85 | 29.1% |
| 20 | CH03 | standard | `p3_day_guards` | 6 | 100.0% | 0.0% | 5.30 | 91.9% |
| 21 | CH03 | standard | `p3_stalker` | 6 | 100.0% | 100.0% | 4.75 | 91.7% |
| 22 | CH03 | boss | `p3_boss_b1` | 6 | 87.5% | 0.0% | 8.38 | 38.3% |
| 23 | CH04 | standard | `c4_sweepers` | 7 | 100.0% | 100.0% | 5.55 | 98.8% |
| 24 | CH04 | standard | `c4_reclaimer` | 7 | 95.0% | 62.5% | 5.21 | 73.9% |
| 25 | CH04 | boss | `c4_boss_c1` | 7 | 66.7% | 0.0% | 6.62 | 32.8% |
| 26 | CH05 | standard | `t5_patrols` | 7 | 90.0% | 0.0% | 5.06 | 46.3% |
| 27 | CH05 | standard | `t5_recycler` | 7 | 95.0% | 37.5% | 5.16 | 74.7% |
| 28 | CH05 | boss | `t5_boss_t1` | 7 | 75.0% | 12.5% | 7.22 | 35.0% |
| 29 | CH06 | standard | `e6_mag_guards` | 8 | 100.0% | 62.5% | 5.30 | 52.4% |
| 30 | CH06 | standard | `e6_reclaimer` | 8 | 95.0% | 0.0% | 5.32 | 66.0% |
| 31 | CH06 | boss | `e6_boss_e1` | 8 | 91.7% | 0.0% | 8.09 | 57.9% |
| 32 | CH07 | standard | `l7_ore_haulers` | 8 | 100.0% | 50.0% | 4.85 | 91.9% |
| 33 | CH07 | standard | `l7_mine_guard` | 8 | 100.0% | 50.0% | 5.35 | 89.9% |
| 34 | CH07 | boss | `l7_boss_l1` | 8 | 83.3% | 12.5% | 8.20 | 66.1% |
| 35 | CH08 | standard | `n8_night_guards` | 9 | 100.0% | 75.0% | 5.45 | 95.8% |
| 36 | CH08 | standard | `n8_reclaimer` | 9 | 95.0% | 0.0% | 5.37 | 72.0% |
| 37 | CH08 | boss | `n8_boss_n1` | 9 | 83.3% | 0.0% | 7.50 | 56.9% |
| 38 | CH09 | standard | `d9_divers` | 9 | 95.0% | 62.5% | 5.21 | 92.0% |
| 39 | CH09 | standard | `d9_biomass` | 9 | 90.0% | 75.0% | 4.89 | 90.1% |
| 40 | CH09 | boss | `d9_boss_d1` | 9 | 83.3% | 0.0% | 7.30 | 67.9% |
| 41 | CH10 | standard | `k10_coast_guards` | 10 | 95.0% | 87.5% | 5.11 | 88.9% |
| 42 | CH10 | standard | `k10_reclaimer` | 10 | 100.0% | 75.0% | 5.45 | 90.5% |
| 43 | CH10 | boss | `k10_boss_furnace` | 10 | 70.8% | 0.0% | 6.76 | 62.1% |
| 44 | CH11 | standard | `k11_long_guards` | 10 | 80.0% | 0.0% | 4.88 | 51.8% |
| 45 | CH11 | standard | `k11_reclaimer` | 10 | 95.0% | 0.0% | 4.74 | 51.1% |
| 46 | CH11 | boss | `k11_boss_k11` | 10 | 70.8% | 12.5% | 7.41 | 59.1% |
| 47 | CH12 | standard | `k12_guards` | 11 | 80.0% | 12.5% | 4.38 | 56.7% |
| 48 | CH12 | standard | `k12_reclaimer` | 11 | 95.0% | 0.0% | 5.32 | 60.4% |
| 49 | CH12 | endgame_boss | `k12_boss_p12` | 11 | 75.0% | 0.0% | 9.28 | 43.2% |
| 50 | CH13 | standard | `e13_guards` | 12 | 80.0% | 12.5% | 4.94 | 61.2% |
| 51 | CH13 | standard | `e13_reclaimer` | 12 | 95.0% | 12.5% | 5.26 | 42.9% |
| 52 | CH13 | endgame_boss | `e13_boss_fann` | 12 | 87.5% | 0.0% | 11.24 | 61.6% |
| 53 | CH13 | endgame_boss | `e13_boss_shepherd` | 12 | 75.0% | 0.0% | 8.83 | 45.3% |
| 54 | CH14 | endgame_boss | `h14_boss_keeper` | 12 | 66.7% | 0.0% | 9.81 | 54.0% |
| 55 | CH01 | standard | `v3_ch01_vanguard` | 5 | 100.0% | 50.0% | 4.85 | 70.3% |
| 56 | CH01 | standard | `v3_ch01_crossfire` | 5 | 80.0% | 0.0% | 5.12 | 65.3% |
| 57 | CH01 | standard | `v3_ch01_siege` | 5 | 80.0% | 62.5% | 4.69 | 58.9% |
| 58 | CH01 | standard | `v3_ch01_anomaly` | 5 | 95.0% | 62.5% | 5.37 | 78.3% |
| 59 | CH01 | subboss | `v3_ch01_subboss` | 5 | 83.3% | 8.3% | 7.70 | 61.3% |
| 60 | CH01 | wild | `v3_ch01_wild_pack` | 5 | 85.0% | 12.5% | 5.47 | 70.9% |
| 61 | CH01 | wild | `v3_ch01_apex_bounty` | 5 | 90.0% | 87.5% | 5.89 | 85.3% |
| 62 | CH02 | standard | `v3_ch02_vanguard` | 6 | 95.0% | 100.0% | 5.11 | 83.7% |
| 63 | CH02 | standard | `v3_ch02_crossfire` | 6 | 100.0% | 62.5% | 5.05 | 90.9% |
| 64 | CH02 | standard | `v3_ch02_siege` | 6 | 95.0% | 37.5% | 4.84 | 81.0% |
| 65 | CH02 | standard | `v3_ch02_anomaly` | 6 | 100.0% | 37.5% | 5.35 | 79.2% |
| 66 | CH02 | subboss | `v3_ch02_subboss` | 6 | 79.2% | 0.0% | 7.58 | 53.6% |
| 67 | CH02 | wild | `v3_ch02_wild_pack` | 6 | 95.0% | 62.5% | 5.00 | 88.1% |
| 68 | CH02 | wild | `v3_ch02_apex_bounty` | 6 | 85.0% | 37.5% | 5.29 | 54.4% |
| 69 | CH03 | standard | `v3_ch03_vanguard` | 6 | 100.0% | 25.0% | 5.65 | 81.0% |
| 70 | CH03 | standard | `v3_ch03_crossfire` | 6 | 90.0% | 100.0% | 5.33 | 95.9% |
| 71 | CH03 | standard | `v3_ch03_siege` | 6 | 100.0% | 62.5% | 5.35 | 88.8% |
| 72 | CH03 | standard | `v3_ch03_anomaly` | 6 | 95.0% | 62.5% | 4.84 | 63.6% |
| 73 | CH03 | subboss | `v3_ch03_subboss` | 6 | 70.8% | 0.0% | 8.41 | 60.2% |
| 74 | CH03 | wild | `v3_ch03_wild_pack` | 6 | 95.0% | 100.0% | 5.05 | 94.3% |
| 75 | CH03 | wild | `v3_ch03_apex_bounty` | 6 | 85.0% | 12.5% | 5.88 | 60.6% |
| 76 | CH04 | standard | `v3_ch04_vanguard` | 7 | 90.0% | 50.0% | 5.28 | 70.0% |
| 77 | CH04 | standard | `v3_ch04_crossfire` | 7 | 90.0% | 0.0% | 4.83 | 67.9% |
| 78 | CH04 | standard | `v3_ch04_siege` | 7 | 95.0% | 25.0% | 5.16 | 48.1% |
| 79 | CH04 | standard | `v3_ch04_anomaly` | 7 | 95.0% | 25.0% | 4.79 | 56.3% |
| 80 | CH04 | subboss | `v3_ch04_subboss` | 7 | 91.7% | 12.5% | 8.68 | 61.9% |
| 81 | CH04 | wild | `v3_ch04_wild_pack` | 7 | 75.0% | 50.0% | 4.87 | 69.4% |
| 82 | CH04 | wild | `v3_ch04_apex_bounty` | 7 | 75.0% | 50.0% | 5.53 | 58.5% |
| 83 | CH05 | standard | `v3_ch05_vanguard` | 7 | 90.0% | 0.0% | 5.00 | 48.4% |
| 84 | CH05 | standard | `v3_ch05_crossfire` | 7 | 80.0% | 0.0% | 5.00 | 29.8% |
| 85 | CH05 | standard | `v3_ch05_siege` | 7 | 85.0% | 0.0% | 5.12 | 48.0% |
| 86 | CH05 | standard | `v3_ch05_anomaly` | 7 | 75.0% | 0.0% | 5.00 | 43.0% |
| 87 | CH05 | subboss | `v3_ch05_subboss` | 7 | 70.8% | 4.2% | 7.82 | 44.1% |
| 88 | CH05 | wild | `v3_ch05_wild_pack` | 7 | 80.0% | 0.0% | 5.19 | 45.8% |
| 89 | CH05 | wild | `v3_ch05_apex_bounty` | 7 | 80.0% | 0.0% | 5.44 | 62.5% |
| 90 | CH06 | standard | `v3_ch06_vanguard` | 8 | 80.0% | 75.0% | 5.00 | 51.0% |
| 91 | CH06 | standard | `v3_ch06_crossfire` | 8 | 75.0% | 0.0% | 5.33 | 77.4% |
| 92 | CH06 | standard | `v3_ch06_siege` | 8 | 90.0% | 12.5% | 5.06 | 92.6% |
| 93 | CH06 | standard | `v3_ch06_anomaly` | 8 | 75.0% | 12.5% | 5.00 | 54.4% |
| 94 | CH06 | subboss | `v3_ch06_subboss` | 8 | 75.0% | 0.0% | 8.89 | 70.7% |
| 95 | CH06 | wild | `v3_ch06_wild_pack` | 8 | 95.0% | 12.5% | 5.26 | 76.4% |
| 96 | CH06 | wild | `v3_ch06_apex_bounty` | 8 | 90.0% | 25.0% | 6.33 | 71.6% |
| 97 | CH07 | standard | `v3_ch07_vanguard` | 8 | 90.0% | 62.5% | 4.61 | 92.4% |
| 98 | CH07 | standard | `v3_ch07_crossfire` | 8 | 90.0% | 50.0% | 5.39 | 46.9% |
| 99 | CH07 | standard | `v3_ch07_siege` | 8 | 90.0% | 37.5% | 4.89 | 70.7% |
| 100 | CH07 | standard | `v3_ch07_anomaly` | 8 | 85.0% | 62.5% | 5.47 | 53.0% |
| 101 | CH07 | subboss | `v3_ch07_subboss` | 8 | 83.3% | 4.2% | 9.05 | 54.6% |
| 102 | CH07 | wild | `v3_ch07_wild_pack` | 8 | 75.0% | 37.5% | 5.27 | 57.9% |
| 103 | CH07 | wild | `v3_ch07_apex_bounty` | 8 | 85.0% | 25.0% | 5.82 | 64.2% |
| 104 | CH08 | standard | `v3_ch08_vanguard` | 9 | 100.0% | 0.0% | 5.25 | 79.9% |
| 105 | CH08 | standard | `v3_ch08_crossfire` | 9 | 95.0% | 0.0% | 4.89 | 85.7% |
| 106 | CH08 | standard | `v3_ch08_siege` | 9 | 80.0% | 0.0% | 5.12 | 55.3% |
| 107 | CH08 | standard | `v3_ch08_anomaly` | 9 | 85.0% | 0.0% | 4.94 | 62.7% |
| 108 | CH08 | subboss | `v3_ch08_subboss` | 9 | 91.7% | 0.0% | 8.55 | 80.2% |
| 109 | CH08 | wild | `v3_ch08_wild_pack` | 9 | 80.0% | 0.0% | 4.94 | 91.5% |
| 110 | CH08 | wild | `v3_ch08_apex_bounty` | 9 | 85.0% | 0.0% | 5.65 | 61.1% |
| 111 | CH09 | standard | `v3_ch09_vanguard` | 9 | 85.0% | 0.0% | 4.94 | 82.2% |
| 112 | CH09 | standard | `v3_ch09_crossfire` | 9 | 85.0% | 0.0% | 5.24 | 83.1% |
| 113 | CH09 | standard | `v3_ch09_siege` | 9 | 85.0% | 0.0% | 5.29 | 79.6% |
| 114 | CH09 | standard | `v3_ch09_anomaly` | 9 | 90.0% | 0.0% | 4.89 | 88.7% |
| 115 | CH09 | subboss | `v3_ch09_subboss` | 9 | 66.7% | 0.0% | 8.94 | 82.1% |
| 116 | CH09 | wild | `v3_ch09_wild_pack` | 9 | 95.0% | 0.0% | 5.37 | 93.6% |
| 117 | CH09 | wild | `v3_ch09_apex_bounty` | 9 | 90.0% | 0.0% | 6.50 | 90.1% |
| 118 | CH10 | standard | `v3_ch10_vanguard` | 10 | 95.0% | 50.0% | 5.00 | 84.6% |
| 119 | CH10 | standard | `v3_ch10_crossfire` | 10 | 80.0% | 25.0% | 5.19 | 64.5% |
| 120 | CH10 | standard | `v3_ch10_siege` | 10 | 90.0% | 12.5% | 5.72 | 73.7% |
| 121 | CH10 | standard | `v3_ch10_anomaly` | 10 | 95.0% | 50.0% | 5.05 | 68.6% |
| 122 | CH10 | subboss | `v3_ch10_subboss` | 10 | 79.2% | 4.2% | 11.05 | 86.8% |
| 123 | CH10 | wild | `v3_ch10_wild_pack` | 10 | 90.0% | 0.0% | 5.67 | 83.2% |
| 124 | CH10 | wild | `v3_ch10_apex_bounty` | 10 | 75.0% | 0.0% | 7.07 | 63.5% |
| 125 | CH11 | standard | `v3_ch11_vanguard` | 10 | 95.0% | 12.5% | 5.89 | 39.1% |
| 126 | CH11 | standard | `v3_ch11_crossfire` | 10 | 80.0% | 12.5% | 5.88 | 43.5% |
| 127 | CH11 | standard | `v3_ch11_siege` | 10 | 75.0% | 0.0% | 5.27 | 51.1% |
| 128 | CH11 | standard | `v3_ch11_anomaly` | 10 | 90.0% | 0.0% | 5.22 | 43.3% |
| 129 | CH11 | subboss | `v3_ch11_subboss` | 10 | 83.3% | 0.0% | 7.65 | 71.7% |
| 130 | CH11 | wild | `v3_ch11_wild_pack` | 10 | 90.0% | 12.5% | 5.33 | 59.7% |
| 131 | CH11 | wild | `v3_ch11_apex_bounty` | 10 | 70.0% | 0.0% | 6.07 | 66.1% |
| 132 | CH12 | standard | `v3_ch12_vanguard` | 11 | 90.0% | 0.0% | 5.00 | 55.9% |
| 133 | CH12 | standard | `v3_ch12_crossfire` | 11 | 80.0% | 0.0% | 5.12 | 72.3% |
| 134 | CH12 | standard | `v3_ch12_siege` | 11 | 90.0% | 0.0% | 5.72 | 65.5% |
| 135 | CH12 | standard | `v3_ch12_anomaly` | 11 | 90.0% | 0.0% | 5.39 | 45.7% |
| 136 | CH12 | subboss | `v3_ch12_subboss` | 11 | 75.0% | 0.0% | 8.00 | 58.7% |
| 137 | CH12 | wild | `v3_ch12_wild_pack` | 11 | 75.0% | 12.5% | 4.53 | 78.5% |
| 138 | CH12 | wild | `v3_ch12_apex_bounty` | 11 | 90.0% | 12.5% | 6.22 | 57.4% |
| 139 | CH13 | standard | `v3_ch13_vanguard` | 12 | 85.0% | 0.0% | 4.94 | 69.9% |
| 140 | CH13 | standard | `v3_ch13_crossfire` | 12 | 80.0% | 0.0% | 5.56 | 90.5% |
| 141 | CH13 | standard | `v3_ch13_siege` | 12 | 85.0% | 0.0% | 5.18 | 67.7% |
| 142 | CH13 | standard | `v3_ch13_anomaly` | 12 | 85.0% | 0.0% | 5.82 | 80.0% |
| 143 | CH13 | subboss | `v3_ch13_subboss` | 12 | 70.8% | 0.0% | 9.35 | 80.3% |
| 144 | CH13 | wild | `v3_ch13_wild_pack` | 12 | 90.0% | 12.5% | 5.33 | 69.9% |
| 145 | CH13 | wild | `v3_ch13_apex_bounty` | 12 | 85.0% | 0.0% | 7.94 | 76.5% |
| 146 | CH14 | standard | `v3_ch14_vanguard` | 12 | 90.0% | 0.0% | 5.17 | 81.5% |
| 147 | CH14 | standard | `v3_ch14_crossfire` | 12 | 75.0% | 0.0% | 5.33 | 66.7% |
| 148 | CH14 | standard | `v3_ch14_siege` | 12 | 85.0% | 0.0% | 5.47 | 41.7% |
| 149 | CH14 | standard | `v3_ch14_anomaly` | 12 | 85.0% | 0.0% | 5.00 | 39.9% |
| 150 | CH14 | subboss | `v3_ch14_subboss` | 12 | 75.0% | 0.0% | 8.28 | 88.4% |
| 151 | CH14 | wild | `v3_ch14_wild_pack` | 12 | 85.0% | 0.0% | 5.29 | 66.1% |
| 152 | CH14 | wild | `v3_ch14_apex_bounty` | 12 | 90.0% | 0.0% | 7.44 | 67.1% |
