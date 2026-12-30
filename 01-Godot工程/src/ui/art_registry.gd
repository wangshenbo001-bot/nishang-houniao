class_name ArtRegistry
extends RefCounted

const FRAME_SOCKETS: Dictionary = {
	"attack": {
		"cavity": Rect2(0.115, 0.078, 0.770, 0.405),
		"cost": Rect2(0.045, 0.032, 0.215, 0.145),
		"name": Rect2(0.160, 0.478, 0.680, 0.082),
		"desc": Rect2(0.105, 0.592, 0.790, 0.335),
	},
	"defense": {
		"cavity": Rect2(0.138, 0.125, 0.724, 0.395),
		"cost": Rect2(0.035, 0.040, 0.220, 0.145),
		"name": Rect2(0.150, 0.525, 0.700, 0.085),
		"desc": Rect2(0.110, 0.640, 0.780, 0.258),
	},
	"special": {
		"cavity": Rect2(0.105, 0.098, 0.790, 0.395),
		"cost": Rect2(0.035, 0.025, 0.220, 0.145),
		"name": Rect2(0.150, 0.512, 0.700, 0.072),
		"desc": Rect2(0.110, 0.610, 0.780, 0.295),
	},
	"rare": {
		"cavity": Rect2(0.095, 0.120, 0.810, 0.415),
		"cost": Rect2(0.035, 0.032, 0.215, 0.140),
		"name": Rect2(0.170, 0.538, 0.660, 0.072),
		"desc": Rect2(0.105, 0.635, 0.790, 0.275),
	},
	"status": {
		"cavity": Rect2(0.115, 0.078, 0.770, 0.455),
		"cost": Rect2(0.042, 0.024, 0.215, 0.140),
		"name": Rect2(0.130, 0.542, 0.740, 0.078),
		"desc": Rect2(0.105, 0.642, 0.790, 0.270),
	},
}

const V2_FRAME_SOCKETS: Dictionary = {
	"universal": {
		"cavity": Rect2(0.142, 0.098, 0.716, 0.422),
		"cost": Rect2(0.068, 0.048, 0.172, 0.116),
		"name": Rect2(0.130, 0.524, 0.740, 0.068),
		"desc": Rect2(0.120, 0.624, 0.760, 0.268),
	},
	"kinetic_gravity": {
		"cavity": Rect2(0.148, 0.106, 0.704, 0.408),
		"cost": Rect2(0.082, 0.058, 0.170, 0.116),
		"name": Rect2(0.165, 0.534, 0.670, 0.066),
		"desc": Rect2(0.130, 0.624, 0.740, 0.264),
	},
	"thermal_pressure": {
		"cavity": Rect2(0.178, 0.116, 0.644, 0.404),
		"cost": Rect2(0.080, 0.060, 0.186, 0.124),
		"name": Rect2(0.190, 0.542, 0.620, 0.062),
		"desc": Rect2(0.145, 0.628, 0.710, 0.254),
	},
	"em_radiation_bio": {
		"cavity": Rect2(0.168, 0.124, 0.664, 0.410),
		"cost": Rect2(0.088, 0.070, 0.170, 0.116),
		"name": Rect2(0.155, 0.525, 0.690, 0.062),
		"desc": Rect2(0.140, 0.620, 0.720, 0.264),
	},
	"overcap_mythic": {
		"cavity": Rect2(0.170, 0.136, 0.660, 0.384),
		"cost": Rect2(0.086, 0.082, 0.174, 0.116),
		"name": Rect2(0.170, 0.534, 0.660, 0.056),
		"desc": Rect2(0.140, 0.622, 0.720, 0.262),
	},
}

const V2_CARD_ART_MAP: Dictionary = {
	"ult_kinetic_orbital_drop": "res://assets/art/v2_commercial/cards/ult_kinetic_starlight_pierce.png",
	"ult_thermal_supernova": "res://assets/art/v2_commercial/cards/ult_thermal_zero_supernova.png",
	"ult_gravity_event_horizon": "res://assets/art/v2_commercial/cards/ult_gravity_event_horizon.png",
	"ult_em_global_blackout": "res://assets/art/v2_commercial/cards/ult_em_skyfall_thundergrid.png",
	"ult_pressure_hyperbaric_collapse": "res://assets/art/v2_commercial/cards/ult_pressure_atmospheric_collapse.png",
	"ult_radiation_critical_core": "res://assets/art/v2_commercial/cards/ult_radiation_gamma_burst.png",
	"ult_bio_apex_bloom": "res://assets/art/v2_commercial/cards/ult_bio_gaia_overgrowth.png",
	"ult_uni_entropy_reversal": "res://assets/art/v2_commercial/cards/ult_universal_negentropy_awakening.png",
	"ult_uni_migratory_ark": "res://assets/art/v2_commercial/cards/ult_universal_migratory_ark.png",
}

# v3.0 Flagship Hero 417 Front-Facing Combat Avatar, Battle Stance & v3.0.1 Unified Standing / Regional Map Postures
const HERO_417_COMBAT_AVATAR_V3: String = "res://assets/art/v3_flagship/portraits/hero_417_combat_avatar.png"
const HERO_417_FALLBACK_AVATAR: String = "res://assets/prologue/avatars/417.png"
const HERO_417_FALLBACK_PORTRAIT: String = "res://assets/prologue/portraits/417.png"
const HERO_417_BATTLE_V3: String = "res://assets/art/v3_flagship/units/hero_417_battle_v3.png"
const HERO_417_STANDING_DEFAULT: String = "res://assets/art/v3_flagship/portraits/417_standing_default.png"
const HERO_417_STANDING_COMBAT: String = "res://assets/art/v3_flagship/portraits/417_standing_combat.png"
const HERO_417_STANDING_THOUGHTFUL: String = "res://assets/art/v3_flagship/portraits/417_standing_thoughtful.png"
const HERO_417_STANDING_DAMAGED: String = "res://assets/art/v3_flagship/portraits/417_standing_damaged.png"
const HERO_417_ACTOR_HUB: String = "res://assets/art/v3_flagship/actors/actor_417_mature.png"
const HERO_417_ACTOR_HAZARD: String = "res://assets/art/v3_flagship/actors/actor_417_hazard_field.png"

# v3.0.1 Unified 417 Signature Starter Cards (anchored 1:1 to hero_417_battle_v3.png)
const V301_417_CARD_ART_MAP: Dictionary = {
	"phase_blink": "res://assets/art/v3_flagship/cards/v301_417_phase_flash.png",
	"tactical_evac_matrix": "res://assets/art/v3_flagship/cards/v301_417_phase_flash.png",
	"tactical_dash": "res://assets/art/v3_flagship/cards/v301_417_tactical_slide.png",
	"focus": "res://assets/art/v3_flagship/cards/v301_417_focus_reactor.png",
	"harmonic_cannon_form": "res://assets/art/v3_flagship/cards/v301_417_focus_reactor.png",
	"hard_shell": "res://assets/art/v3_flagship/cards/v301_417_hard_shell.png",
	"flux_shield_form": "res://assets/art/v3_flagship/cards/v301_417_hard_shell.png",
	"insulation_tape": "res://assets/art/v3_flagship/cards/v301_417_field_patch.png",
	"forward_lunge": "res://assets/art/v3_flagship/cards/v301_417_rush_strike.png",
	"rocket_punch": "res://assets/art/v3_flagship/cards/v301_417_rush_strike.png",
	"kinetic_hyper_ram": "res://assets/art/v3_flagship/cards/v301_417_rush_strike.png",
}

# v3.0 Flagship 10 Multi-Frame 2x2 Painted VFX Flipbooks (ResourceLoader-guarded until Wave 3 merge)
const V3_VFX_FLIPBOOKS: Dictionary = {
	"prosthetic": "res://assets/art/v3_flagship/vfx/vfx_prosthetic_mecha_cannon.png",
	"kinetic": "res://assets/art/v3_flagship/vfx/vfx_kinetic_rail_slash.png",
	"thermal": "res://assets/art/v3_flagship/vfx/vfx_thermal_supernova_blast.png",
	"cryo": "res://assets/art/v3_flagship/vfx/vfx_cryo_frost_shatter.png",
	"gravity": "res://assets/art/v3_flagship/vfx/vfx_gravity_singularity_hole.png",
	"electromagnetic": "res://assets/art/v3_flagship/vfx/vfx_em_thunder_chain.png",
	"pressure": "res://assets/art/v3_flagship/vfx/vfx_pressure_cyclone_burst.png",
	"radiation": "res://assets/art/v3_flagship/vfx/vfx_radiation_gamma_fission.png",
	"biochemical": "res://assets/art/v3_flagship/vfx/vfx_bio_abyssal_tendrils.png",
	"overcap": "res://assets/art/v3_flagship/vfx/vfx_overcap_cosmic_cataclysm.png",
}

# v3.0 Expansion B2 (Track 2E — 8 bespoke paintings merged in assets/art/v3_expansion_b2/cards/)
const V3_CARD_B2_ART_MAP: Dictionary = {
	"uni_twin_blades": "res://assets/art/v3_expansion_b2/cards/v3_card_universal_blade_flurry.png",
	"uni_flurry_combo": "res://assets/art/v3_expansion_b2/cards/v3_card_universal_blade_flurry.png",
	"uni_arm_blade_mod": "res://assets/art/v3_expansion_b2/cards/v3_card_prosthetic_chain_hook.png",
	"uni_counter_parry": "res://assets/art/v3_expansion_b2/cards/v3_card_counter_aegis_slam.png",
	"uni_reactive_armor": "res://assets/art/v3_expansion_b2/cards/v3_card_counter_aegis_slam.png",
	"uni_laser_drone": "res://assets/art/v3_expansion_b2/cards/v3_card_drone_orbital_laser.png",
	"uni_orbital_beam": "res://assets/art/v3_expansion_b2/cards/v3_card_drone_orbital_laser.png",
	"uni_swarm_command": "res://assets/art/v3_expansion_b2/cards/v3_card_overcap_reactor_surge.png",
	"uni_killzone_grid": "res://assets/art/v3_expansion_b2/cards/v3_card_overcap_reactor_surge.png",
	"uni_shatter_round": "res://assets/art/v3_expansion_b2/cards/v3_card_cryo_shatter_shot.png",
	"uni_ricochet_salvo": "res://assets/art/v3_expansion_b2/cards/v3_card_rad_isotope_volley.png",
	"uni_gatling_sweep": "res://assets/art/v3_expansion_b2/cards/v3_card_rad_isotope_volley.png",
	"uni_rail_snipe": "res://assets/art/v3_expansion_b2/cards/v3_card_pressure_sonic_lance.png",
}

# v3.0 Expansion 10 Bespoke Card Paintings (Track 2C — merged in assets/art/v3_expansion/cards/)
const V3_CARD_ART_MAP: Dictionary = {
	"uni_rapid_burst": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png",
	"uni_twin_blades": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png",
	"uni_triple_barrage": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png",
	"uni_flurry_combo": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png",
	"uni_ricochet_salvo": "res://assets/art/v3_expansion/cards/v3_card_kinetic_breach_charge.png",
	"uni_momentum_volley": "res://assets/art/v3_expansion/cards/v3_card_kinetic_breach_charge.png",
	"uni_gatling_sweep": "res://assets/art/v3_expansion/cards/v3_card_multihit_barrage.png",
	"uni_pierce_shot": "res://assets/art/v3_expansion/cards/v3_card_ap_rail_sniper.png",
	"uni_rail_snipe": "res://assets/art/v3_expansion/cards/v3_card_ap_rail_sniper.png",
	"uni_weakpoint_lock": "res://assets/art/v3_expansion/cards/v3_card_ap_rail_sniper.png",
	"uni_shatter_round": "res://assets/art/v3_expansion/cards/v3_card_gravity_rail_hammer.png",
	"uni_orbital_beam": "res://assets/art/v3_expansion/cards/v3_card_thermal_plasma_lance.png",
	"uni_longrange_laser": "res://assets/art/v3_expansion/cards/v3_card_thermal_plasma_lance.png",
	"uni_execution_rail": "res://assets/art/v3_expansion/cards/v3_card_gravity_rail_hammer.png",
	"uni_overwatch_stance": "res://assets/art/v3_expansion/cards/v3_card_overwatch_tripwire.png",
	"uni_claymore_mine": "res://assets/art/v3_expansion/cards/v3_card_bio_acid_flechette.png",
	"uni_counter_parry": "res://assets/art/v3_expansion/cards/v3_card_em_arc_execution.png",
	"uni_tripwire_snare": "res://assets/art/v3_expansion/cards/v3_card_overwatch_tripwire.png",
	"uni_reactive_armor": "res://assets/art/v3_expansion/cards/v3_card_overwatch_tripwire.png",
	"uni_killzone_grid": "res://assets/art/v3_expansion/cards/v3_card_em_arc_execution.png",
	"uni_arm_blade_mod": "res://assets/art/v3_expansion/cards/v3_card_prosthetic_overdrive.png",
	"uni_arm_cleave_mod": "res://assets/art/v3_expansion/cards/v3_card_kinetic_breach_charge.png",
	"uni_arm_twin_actuator": "res://assets/art/v3_expansion/cards/v3_card_prosthetic_overdrive.png",
	"uni_arm_siphon_mod": "res://assets/art/v3_expansion/cards/v3_card_bio_acid_flechette.png",
	"uni_arm_shock_knuckle": "res://assets/art/v3_expansion/cards/v3_card_em_arc_execution.png",
	"uni_arm_overdrive_core": "res://assets/art/v3_expansion/cards/v3_card_prosthetic_overdrive.png",
	"uni_gun_drone": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png",
	"uni_laser_drone": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png",
	"uni_shield_drone": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png",
	"uni_flak_drone": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png",
	"uni_drone_salvo": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png",
	"uni_swarm_command": "res://assets/art/v3_expansion/cards/v3_card_combat_drone_swarm.png",
}

# v3.0 Expansion B2 Sub-Boss Wardens (Track 2E, ResourceLoader.exists-guarded until Wave 3 merge)
const V3_WARDEN_B2_UNIT_PATHS: Dictionary = {
	"v3_subboss_teegarden_warden": "res://assets/art/v3_expansion_b2/units/warden_teegarden_spore.png",
	"v3_subboss_trappist_warden": "res://assets/art/v3_expansion_b2/units/warden_trappist_tidal.png",
	"v3_subboss_lhs_warden": "res://assets/art/v3_expansion_b2/units/warden_lhs1140_drill.png",
	"v3_subboss_k218_warden": "res://assets/art/v3_expansion_b2/units/warden_k218_leviathan.png",
	"v3_subboss_k186_warden": "res://assets/art/v3_expansion_b2/units/warden_kepler186_crimson.png",
	"v3_subboss_k442_warden": "res://assets/art/v3_expansion_b2/units/warden_kepler442_relic.png",
	"v3_subboss_k452_warden": "res://assets/art/v3_expansion_b2/units/warden_kepler452_chronos.png",
	"v3_subboss_guichao_warden": "res://assets/art/v3_expansion_b2/units/warden_ross128_flare.png",
}

# v3.0 Expansion 6 Merged Sub-Boss Warden Sprites (Track 2C) + fallback bindings for all 14 Sub-Bosses
const V3_WARDEN_UNIT_PATHS: Dictionary = {
	"v3_subboss_mars_warden": "res://assets/art/v3_expansion/units/warden_mars_siege.png",
	"v3_subboss_venus_arbiter": "res://assets/art/v3_expansion/units/warden_venus_furnace.png",
	"v3_subboss_proxima_warden": "res://assets/art/v3_expansion/units/warden_proxima_cryo.png",
	"v3_subboss_tauceti_warden": "res://assets/art/v3_expansion/units/warden_tau_corsair.png",
	"v3_subboss_teegarden_warden": "res://assets/art/v3_expansion/units/warden_venus_furnace.png",
	"v3_subboss_trappist_warden": "res://assets/art/v3_expansion/units/warden_tau_corsair.png",
	"v3_subboss_lhs_warden": "res://assets/art/v3_expansion/units/warden_mars_siege.png",
	"v3_subboss_toi700_warden": "res://assets/art/v3_expansion/units/warden_toi700_crystal_archon.png",
	"v3_subboss_k218_warden": "res://assets/art/v3_expansion/units/warden_proxima_cryo.png",
	"v3_subboss_k186_warden": "res://assets/art/v3_expansion/units/warden_proxima_cryo.png",
	"v3_subboss_k442_warden": "res://assets/art/v3_expansion/units/warden_toi700_crystal_archon.png",
	"v3_subboss_k452_warden": "res://assets/art/v3_expansion/units/warden_earth_aegis.png",
	"v3_subboss_earth_warden": "res://assets/art/v3_expansion/units/warden_earth_aegis.png",
	"v3_subboss_guichao_warden": "res://assets/art/v3_expansion/units/warden_toi700_crystal_archon.png",
}

# v3.0.2 Biome-Authentic Painted Unit Textures for ALL 28 v3 Deep-Sector Support/Elite Variants
const V3_SUPPORT_UNIT_PATHS: Dictionary = {
	"v3_mars_sand_skirmisher": "res://assets/art/units/mars_sweeper.png",
	"v3_mars_rail_mortar": "res://assets/art/units/mortar_unit.png",
	"v3_venus_acid_condenser": "res://assets/art/units/venus_pressure_valve.png",
	"v3_venus_steam_lancer": "res://assets/art/units/venus_furnace_unit.png",
	"v3_proxima_flare_drone": "res://assets/art/units/proxima_day_guard.png",
	"v3_proxima_shadow_hound": "res://assets/art/units/proxima_stalker.png",
	"v3_tauceti_shrapnel_ram": "res://assets/art/units/tauceti_sweeper.png",
	"v3_tauceti_sling_turret": "res://assets/art/units/tauceti_reclaimer.png",
	"v3_teegarden_magma_strider": "res://assets/art/units/teegarden_patrol.png",
	"v3_teegarden_vent_blaster": "res://assets/art/units/teegarden_recycler.png",
	"v3_trappist_arc_pylon": "res://assets/art/units/trappist_mag_guard.png",
	"v3_trappist_pulse_hound": "res://assets/art/units/trappist_reclaimer.png",
	"v3_lhs_grav_crusher": "res://assets/art/units/lhs_ore_hauler.png",
	"v3_lhs_anchor_drone": "res://assets/art/units/lhs_mine_guard.png",
	"v3_toi700_frost_blade": "res://assets/art/units/toi700_night_guard.png",
	"v3_toi700_crystal_turret": "res://assets/art/units/toi700_reclaimer.png",
	"v3_k218_abyss_leech": "res://assets/art/units/k218b_biomass.png",
	"v3_k218_hydro_turret": "res://assets/art/units/k218b_diver.png",
	"v3_k186_frost_sentinel": "res://assets/art/units/k186_coast_guard.png",
	"v3_k186_geyser_mortar": "res://assets/art/units/k186_reclaimer.png",
	"v3_k442_tide_lancer": "res://assets/art/units/k442_long_guard.png",
	"v3_k442_prism_weaver": "res://assets/art/units/k442_reclaimer.png",
	"v3_k452_chrono_warden": "res://assets/art/units/k452_guard.png",
	"v3_k452_void_reclaimer": "res://assets/art/units/k452_reclaimer.png",
	"v3_earth_dome_praetorian": "res://assets/art/units/earth_guard.png",
	"v3_earth_relay_enforcer": "res://assets/art/units/earth_reclaimer.png",
	"v3_guichao_echo_sentinel": "res://assets/art/units/rail_enforcer.png",
	"v3_guichao_amber_weaver": "res://assets/art/units/steam_walker.png",
}

# v3.0.2 Summon / Drone Painted Texture Bindings (ensures 0 missing summon textures across all 224 cards)
const SUMMON_UNIT_PATHS: Dictionary = {
	"ember_furnace": "res://assets/art/units/summon_ember_furnace.png",
	"gravity_beacon": "res://assets/art/units/summon_gravity_beacon.png",
	"sentry_drone": "res://assets/art/units/summon_sentry_drone.png",
	"auto_turret": "res://assets/art/units/summon_sentry_drone.png",
	"flak_drone": "res://assets/art/units/summon_sentry_drone.png",
	"interceptor_drone": "res://assets/art/units/summon_sentry_drone.png",
	"laser_drone": "res://assets/art/units/summon_gravity_beacon.png",
	"bio_hive": "res://assets/art/units/summon_ember_furnace.png",
	"spore_turret": "res://assets/art/units/summon_ember_furnace.png",
}

const V3_BATTLE_DECK_REACTOR: String = "res://assets/art/v3_flagship/maps/battle_deck_derelict_reactor.png"
const V3_BATTLE_DECK_VOID: String = "res://assets/art/v3_flagship/maps/battle_deck_void_sanctum.png"
const V3_BATTLE_DECK_PINK_ABYSS: String = "res://assets/art/v3_expansion/maps/battle_deck_pink_crystal_abyss.png"

# v3.0.2 Exact alpha-measured boot-sole foot_row_norm (alpha >= 48) for flagship hero, 14 Wardens & all mapped support/summon/obstacle textures
const V3_UNIT_FOOT_NORM: Dictionary = {
	"hero_417_battle_v3": 0.9678,
	"warden_earth_aegis": 0.9707,
	"warden_mars_siege": 0.9707,
	"warden_proxima_cryo": 0.9707,
	"warden_tau_corsair": 0.9707,
	"warden_toi700_crystal_archon": 0.9707,
	"warden_venus_furnace": 0.9697,
	"warden_k218_leviathan": 0.9648,
	"warden_kepler186_crimson": 0.9648,
	"warden_kepler442_relic": 0.9648,
	"warden_kepler452_chronos": 0.9648,
	"warden_lhs1140_drill": 0.9648,
	"warden_ross128_flare": 0.9648,
	"warden_teegarden_spore": 0.9648,
	"warden_trappist_tidal": 0.9648,
	"mars_sweeper": 0.9850,
	"mortar_unit": 0.9918,
	"venus_pressure_valve": 0.9883,
	"venus_furnace_unit": 0.9884,
	"proxima_day_guard": 0.9890,
	"proxima_stalker": 0.9859,
	"tauceti_sweeper": 0.9848,
	"tauceti_reclaimer": 0.9885,
	"teegarden_patrol": 0.9878,
	"teegarden_recycler": 0.9898,
	"trappist_mag_guard": 0.9892,
	"trappist_reclaimer": 0.9902,
	"lhs_ore_hauler": 0.9798,
	"lhs_mine_guard": 0.9894,
	"toi700_night_guard": 0.9891,
	"toi700_reclaimer": 0.9899,
	"k218b_biomass": 0.9889,
	"k218b_diver": 0.9889,
	"k186_coast_guard": 0.9882,
	"k186_reclaimer": 0.9898,
	"k442_long_guard": 0.9897,
	"k442_reclaimer": 0.9892,
	"k452_guard": 0.9897,
	"k452_reclaimer": 0.9898,
	"earth_guard": 0.9895,
	"earth_reclaimer": 0.9898,
	"rail_enforcer": 0.9910,
	"steam_walker": 0.9929,
	"summon_ember_furnace": 0.9903,
	"summon_gravity_beacon": 0.9916,
	"summon_sentry_drone": 0.9881,
	"obstacle_barrel": 0.9920,
	"obstacle_force_wall": 0.9920,
}

# v3.0.2 Authoritative Per-Backdrop Physical Floor Perspective Metadata (29/29 Battle Backdrops PIL-calibrated)
# Synchronized 1:1 with tools/verify_battle_grounding.py and BattleStage.BG_GRID.
const BACKDROP_FLOOR_META: Dictionary = {
	"battle_deck_derelict_reactor": {
		"tl": Vector2(0.14, 0.525), "tr": Vector2(0.86, 0.525), "bl": Vector2(0.06, 0.672), "br": Vector2(0.94, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.108, "raw_curb_y": 0.618, "is_rail_deck": true,
		"ambient_tint": Color(1.0, 0.80, 0.62), "shadow_color": Color(0.047, 0.035, 0.055), "light_dir_x": 0.35,
	},
	"battle_deck_void_sanctum": {
		"tl": Vector2(0.14, 0.528), "tr": Vector2(0.86, 0.528), "bl": Vector2(0.06, 0.672), "br": Vector2(0.94, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.108, "raw_curb_y": 0.620, "is_rail_deck": true,
		"ambient_tint": Color(0.84, 0.78, 1.0), "shadow_color": Color(0.035, 0.024, 0.078), "light_dir_x": 0.0,
	},
	"battle_deck_pink_crystal_abyss": {
		"tl": Vector2(0.11, 0.546), "tr": Vector2(0.89, 0.546), "bl": Vector2(0.04, 0.672), "br": Vector2(0.96, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.118, "raw_curb_y": 0.650, "is_rail_deck": true,
		"ambient_tint": Color(0.96, 0.76, 0.94), "shadow_color": Color(0.071, 0.027, 0.094), "light_dir_x": -0.15,
	},
	"pink_planet_battle_deck": {
		"tl": Vector2(0.14, 0.530), "tr": Vector2(0.86, 0.530), "bl": Vector2(0.06, 0.672), "br": Vector2(0.94, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.105, "raw_curb_y": 0.618, "is_rail_deck": true,
		"ambient_tint": Color(0.94, 0.78, 0.97), "shadow_color": Color(0.063, 0.031, 0.094), "light_dir_x": 0.10,
	},
	"bg_lhs_mine_2d": {
		"tl": Vector2(0.11, 0.534), "tr": Vector2(0.89, 0.540), "bl": Vector2(0.04, 0.672), "br": Vector2(0.96, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.098, "raw_curb_y": 0.615, "is_rail_deck": true,
		"ambient_tint": Color(0.93, 0.72, 0.64), "shadow_color": Color(0.055, 0.035, 0.039), "light_dir_x": 0.25,
	},
	"bg_teegarden_station_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.98, 0.83, 0.70), "shadow_color": Color(0.063, 0.039, 0.031), "light_dir_x": 0.20,
	},
	"bg_trappist_relay_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.77, 0.81, 0.98), "shadow_color": Color(0.039, 0.039, 0.078), "light_dir_x": -0.10,
	},
	"bg_toi700_tower_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.71, 0.88, 0.97), "shadow_color": Color(0.031, 0.051, 0.086), "light_dir_x": -0.18,
	},
	"bg_k218b_lab_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.65, 0.89, 0.95), "shadow_color": Color(0.024, 0.059, 0.086), "light_dir_x": 0.05,
	},
	"bg_k186_station_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.74, 0.83, 0.95), "shadow_color": Color(0.035, 0.047, 0.078), "light_dir_x": -0.22,
	},
	"bg_k442_observatory_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.96, 0.81, 0.70), "shadow_color": Color(0.055, 0.039, 0.055), "light_dir_x": 0.15,
	},
	"bg_k452_well_2d": {
		"tl": Vector2(0.11, 0.525), "tr": Vector2(0.89, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.96, 0.88, 0.74), "shadow_color": Color(0.059, 0.047, 0.039), "light_dir_x": 0.10,
	},
	"bg_earth_tower_2d": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.83, 0.86, 0.91), "shadow_color": Color(0.039, 0.043, 0.059), "light_dir_x": 0.0,
	},
	"bg_earth_receiver_2d": {
		"tl": Vector2(0.11, 0.525), "tr": Vector2(0.89, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.502, "is_rail_deck": true,
		"ambient_tint": Color(0.97, 0.83, 0.67), "shadow_color": Color(0.055, 0.039, 0.047), "light_dir_x": 0.05,
	},
	"bg_home_tower_2d": {
		"tl": Vector2(0.10, 0.536), "tr": Vector2(0.90, 0.536), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.518, "is_rail_deck": true,
		"ambient_tint": Color(0.98, 0.94, 0.84), "shadow_color": Color(0.086, 0.075, 0.055), "light_dir_x": 0.22,
	},
	"bg_zone1_dock_2d": {
		"tl": Vector2(0.10, 0.512), "tr": Vector2(0.90, 0.512), "bl": Vector2(0.03, 0.670), "br": Vector2(0.97, 0.670),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.415, "is_rail_deck": false,
		"ambient_tint": Color(0.95, 0.81, 0.66), "shadow_color": Color(0.055, 0.043, 0.035), "light_dir_x": 0.18,
	},
	"bg_zone2_smelter_2d": {
		"tl": Vector2(0.10, 0.515), "tr": Vector2(0.90, 0.515), "bl": Vector2(0.03, 0.670), "br": Vector2(0.97, 0.670),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.425, "is_rail_deck": false,
		"ambient_tint": Color(1.0, 0.76, 0.57), "shadow_color": Color(0.071, 0.035, 0.024), "light_dir_x": -0.25,
	},
	"bg_zone2_gale_shaft_2d": {
		"tl": Vector2(0.10, 0.515), "tr": Vector2(0.90, 0.515), "bl": Vector2(0.03, 0.670), "br": Vector2(0.97, 0.670),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.462, "is_rail_deck": true,
		"ambient_tint": Color(0.73, 0.84, 0.94), "shadow_color": Color(0.031, 0.047, 0.071), "light_dir_x": 0.28,
	},
	"bg_zone3_arbiter_2d": {
		"tl": Vector2(0.12, 0.515), "tr": Vector2(0.88, 0.515), "bl": Vector2(0.04, 0.670), "br": Vector2(0.96, 0.670),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.432, "is_rail_deck": false,
		"ambient_tint": Color(0.96, 0.88, 0.73), "shadow_color": Color(0.055, 0.047, 0.071), "light_dir_x": 0.08,
	},
	"bg_venus_anchor_2d": {
		"tl": Vector2(0.10, 0.515), "tr": Vector2(0.90, 0.515), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.422, "is_rail_deck": false,
		"ambient_tint": Color(1.0, 0.85, 0.63), "shadow_color": Color(0.071, 0.043, 0.024), "light_dir_x": 0.15,
	},
	"bg_proxima_base_2d": {
		"tl": Vector2(0.10, 0.515), "tr": Vector2(0.90, 0.515), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.422, "is_rail_deck": false,
		"ambient_tint": Color(0.88, 0.82, 0.89), "shadow_color": Color(0.047, 0.039, 0.063), "light_dir_x": 0.0,
	},
	"bg_tauceti_ring_2d": {
		"tl": Vector2(0.10, 0.515), "tr": Vector2(0.90, 0.515), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.422, "is_rail_deck": false,
		"ambient_tint": Color(0.96, 0.88, 0.73), "shadow_color": Color(0.055, 0.047, 0.039), "light_dir_x": 0.0,
	},
	"bg_mars_utopia": {
		"tl": Vector2(0.20, 0.555), "tr": Vector2(0.82, 0.555), "bl": Vector2(0.14, 0.672), "br": Vector2(0.88, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.055, "raw_curb_y": 0.560, "is_rail_deck": false,
		"ambient_tint": Color(0.98, 0.76, 0.60), "shadow_color": Color(0.086, 0.039, 0.027), "light_dir_x": -0.22,
	},
	"bg_mars_valles": {
		"tl": Vector2(0.24, 0.535), "tr": Vector2(0.78, 0.535), "bl": Vector2(0.08, 0.672), "br": Vector2(0.92, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.065, "raw_curb_y": 0.560, "is_rail_deck": false,
		"ambient_tint": Color(0.96, 0.75, 0.62), "shadow_color": Color(0.071, 0.035, 0.031), "light_dir_x": -0.15,
	},
	"bg_mars_polar": {
		"tl": Vector2(0.16, 0.528), "tr": Vector2(0.86, 0.528), "bl": Vector2(0.10, 0.672), "br": Vector2(0.94, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.490, "is_rail_deck": false,
		"ambient_tint": Color(0.80, 0.89, 0.97), "shadow_color": Color(0.047, 0.071, 0.110), "light_dir_x": -0.20,
	},
	"bg_prologue_p2_homes": {
		"tl": Vector2(0.10, 0.525), "tr": Vector2(0.90, 0.525), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.505, "is_rail_deck": true,
		"ambient_tint": Color(0.71, 0.84, 0.91), "shadow_color": Color(0.027, 0.047, 0.071), "light_dir_x": -0.18,
	},
	"bg_prologue_p4_market": {
		"tl": Vector2(0.10, 0.512), "tr": Vector2(0.90, 0.512), "bl": Vector2(0.03, 0.670), "br": Vector2(0.97, 0.670),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.435, "is_rail_deck": false,
		"ambient_tint": Color(0.96, 0.85, 0.68), "shadow_color": Color(0.055, 0.047, 0.039), "light_dir_x": 0.12,
	},
	"bg_prologue_p5_dock": {
		"tl": Vector2(0.10, 0.512), "tr": Vector2(0.90, 0.512), "bl": Vector2(0.03, 0.670), "br": Vector2(0.97, 0.670),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.435, "is_rail_deck": false,
		"ambient_tint": Color(0.72, 0.85, 0.93), "shadow_color": Color(0.027, 0.047, 0.071), "light_dir_x": 0.08,
	},
	"bg_prologue_p6_launch": {
		"tl": Vector2(0.10, 0.532), "tr": Vector2(0.90, 0.532), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
		"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.515, "is_rail_deck": true,
		"ambient_tint": Color(0.75, 0.87, 0.93), "shadow_color": Color(0.031, 0.047, 0.071), "light_dir_x": 0.0,
	},
}

const BACKDROP_FLOOR_META_DEFAULT: Dictionary = {
	"tl": Vector2(0.10, 0.520), "tr": Vector2(0.90, 0.520), "bl": Vector2(0.03, 0.672), "br": Vector2(0.97, 0.672),
	"v": [0.0, 0.30, 0.63, 1.0], "bg_y_shift": 0.0, "raw_curb_y": 0.480, "is_rail_deck": false,
	"ambient_tint": Color(0.92, 0.88, 0.84), "shadow_color": Color(0.04, 0.04, 0.06), "light_dir_x": 0.12,
}

const CARD_ART_ALIASES: Dictionary = {
	"tactical_dash": "phase_blink",
	"forward_lunge": "rocket_punch",
}

const UNIT_ART_FALLBACKS: Dictionary = {}

## 元素徽章图标（res://assets/icons/elem_<id>.png）。7 系图标已全部就位。
const ELEMENT_ICON_IDS: Dictionary = {
	"kinetic": "elem_kinetic",
	"thermal": "elem_thermal",
	"gravity": "elem_gravity",
	"electromagnetic": "elem_electromagnetic",
	"pressure": "elem_pressure",
	"radiation": "elem_radiation",
	"biochemical": "elem_biochemical",
}

static var _tex_cache: Dictionary[String, Texture2D] = {}
static var _frame_layout_loaded: bool = false
static var _frame_cavities: Dictionary[String, Rect2] = {}
static var _unit_layout_loaded: bool = false
static var _unit_layout: Dictionary = {}
static var _runtime_unit_meta_cache: Dictionary[String, Dictionary] = {}
static var _avatar_cache: Dictionary[String, Texture2D] = {}
static var _card_art_paths_loaded: bool = false
static var _card_art_paths: Dictionary[String, String] = {}
static var _enemy_art_paths_loaded: bool = false
static var _enemy_art_paths: Dictionary[String, String] = {}


## Square portrait crop (head / upper body) of a unit cut-out, used by the top unit info bar.
## v3.0: For player "417", ALWAYS use a genuine front-facing bust portrait (hero_417_combat_avatar.png
## or front-facing dialogue/avatar portrait) — NEVER crop the rear-facing unit_player_417.png back-of-head sprite!
static func get_unit_avatar(kind: String, def_id: String) -> Texture2D:
	var key: String = "%s:%s" % [kind, def_id]
	if _avatar_cache.has(key):
		return _avatar_cache[key]
	if kind == "player":
		# Priority 1: v3.0 Flagship 896x896 front-3/4 bust portrait
		if ResourceLoader.exists(HERO_417_COMBAT_AVATAR_V3):
			var v3_av: Texture2D = _load_tex(HERO_417_COMBAT_AVATAR_V3)
			if v3_av != null:
				_avatar_cache[key] = v3_av
				return v3_av
		# Priority 2: Front-facing square 417 avatar in prologue/avatars
		if ResourceLoader.exists(HERO_417_FALLBACK_AVATAR):
			var fb_av: Texture2D = _load_tex(HERO_417_FALLBACK_AVATAR)
			if fb_av != null:
				_avatar_cache[key] = fb_av
				return fb_av
		# Priority 3: Front-facing 417 half-body portrait framed cleanly around the face
		if ResourceLoader.exists(HERO_417_FALLBACK_PORTRAIT):
			var fb_p: Texture2D = _load_tex(HERO_417_FALLBACK_PORTRAIT)
			if fb_p != null:
				var psz: Vector2 = fb_p.get_size()
				if psz.x > 0.0 and psz.y > 0.0:
					var pside: float = minf(psz.x, psz.y) * 0.62
					var pat: AtlasTexture = AtlasTexture.new()
					pat.atlas = fb_p
					pat.region = Rect2((psz.x - pside) * 0.5, psz.y * 0.04, pside, pside)
					_avatar_cache[key] = pat
					return pat
				_avatar_cache[key] = fb_p
				return fb_p
	var base: Texture2D = get_unit_texture(kind, def_id)
	if base == null:
		return null
	var sz: Vector2 = base.get_size()
	if sz.x <= 0.0 or sz.y <= 0.0:
		return base
	var side: float = minf(sz.x, sz.y) * (0.46 if sz.y >= sz.x else 0.64)
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = base
	at.region = Rect2((sz.x - side) * 0.5, sz.y * 0.02, side, side)
	_avatar_cache[key] = at
	return at


static func get_v3_vfx_flipbook(vfx_key: String) -> Texture2D:
	if not V3_VFX_FLIPBOOKS.has(vfx_key):
		return null
	var p: String = str(V3_VFX_FLIPBOOKS[vfx_key])
	if ResourceLoader.exists(p):
		return _load_tex(p)
	return null


static func _load_tex(res_path: String) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = ResourceLoader.load(res_path) as Texture2D
	if tex != null:
		_tex_cache[res_path] = tex
	return tex


static func _ensure_frame_layout_loaded() -> void:
	if _frame_layout_loaded:
		return
	_frame_layout_loaded = true
	var json_path: String = "res://assets/art/ui/frame_layout.json"
	if not FileAccess.file_exists(json_path):
		return
	var f: FileAccess = FileAccess.open(json_path, FileAccess.READ)
	if f == null:
		return
	var raw_txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw_txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var dict: Dictionary = parsed as Dictionary
	var bleed: float = 0.015
	for key_var: Variant in dict.keys():
		var ft: String = str(key_var)
		var entry: Variant = dict[key_var]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var entry_dict: Dictionary = entry as Dictionary
		var cn_var: Variant = entry_dict.get("cavity_norm", {})
		if typeof(cn_var) != TYPE_DICTIONARY:
			continue
		var cn: Dictionary = cn_var as Dictionary
		var lx: float = clampf(float(cn.get("left", 0.12)) - bleed, 0.0, 1.0)
		var ty: float = clampf(float(cn.get("top", 0.10)) - bleed, 0.0, 1.0)
		var rx: float = clampf(float(cn.get("left", 0.12)) + float(cn.get("width", 0.75)) + bleed, 0.0, 1.0)
		var by: float = clampf(float(cn.get("top", 0.10)) + float(cn.get("height", 0.38)) + bleed, 0.0, 1.0)
		_frame_cavities[ft] = Rect2(lx, ty, maxf(0.1, rx - lx), maxf(0.1, by - ty))


const PINK_PLANET_BATTLE_DECK: String = "res://assets/art/v2_commercial/pink_planet/pink_planet_battle_deck.png"

static func get_backdrop_for_encounter(gd: GameData, encounter_id: String, backdrop_override: String = "") -> Texture2D:
	# v3.0 CH08 TOI-700 d Pink Crystal Abyss (Deep-Sector & Sub-Boss) & v2.0 Pink Planet battle deck (Mainline n8_*)
	var is_v3_pink_abyss: bool = (
		encounter_id.begins_with("v3_ch08_")
		or backdrop_override.contains("pink_crystal")
	)
	if is_v3_pink_abyss and ResourceLoader.exists(V3_BATTLE_DECK_PINK_ABYSS):
		var v3_pink: Texture2D = _load_tex(V3_BATTLE_DECK_PINK_ABYSS)
		if v3_pink != null:
			return v3_pink
	var is_pink_planet_battle: bool = (
		encounter_id.begins_with("n8_")
		or encounter_id.begins_with("v3_ch08_")
		or backdrop_override.contains("toi700")
		or backdrop_override.contains("pink_planet")
		or backdrop_override.contains("pink_crystal")
	)
	if is_pink_planet_battle:
		if ResourceLoader.exists(PINK_PLANET_BATTLE_DECK):
			var pink_tex: Texture2D = _load_tex(PINK_PLANET_BATTLE_DECK)
			if pink_tex != null:
				return pink_tex
		if ResourceLoader.exists(V3_BATTLE_DECK_PINK_ABYSS):
			var v3_pink_fb: Texture2D = _load_tex(V3_BATTLE_DECK_PINK_ABYSS)
			if v3_pink_fb != null:
				return v3_pink_fb
	if backdrop_override != "":
		if backdrop_override.contains("derelict_reactor") and ResourceLoader.exists(V3_BATTLE_DECK_REACTOR):
			var r_tex: Texture2D = _load_tex(V3_BATTLE_DECK_REACTOR)
			if r_tex != null:
				return r_tex
		if backdrop_override.contains("void_sanctum") and ResourceLoader.exists(V3_BATTLE_DECK_VOID):
			var v_tex: Texture2D = _load_tex(V3_BATTLE_DECK_VOID)
			if v_tex != null:
				return v_tex
		var ov_path: String = backdrop_override if backdrop_override.begins_with("res://") else ("res://assets/prologue/battle_bg/%s.png" % backdrop_override)
		if ResourceLoader.exists(ov_path):
			var ov_tex: Texture2D = _load_tex(ov_path)
			if ov_tex != null:
				return ov_tex
	var edef: Dictionary = gd.get_encounter(encounter_id) if gd != null else {}
	var zone: int = int(roundf(float(edef.get("zone", 1))))
	var pool: String = str(edef.get("weather_pool", ""))
	if encounter_id.begins_with("v3_"):
		if (zone >= 3 or encounter_id.begins_with("v3_ch11_") or encounter_id.begins_with("v3_ch12_") or encounter_id.begins_with("v3_ch13_") or encounter_id.begins_with("v3_ch14_")) and ResourceLoader.exists(V3_BATTLE_DECK_VOID):
			var v3_v: Texture2D = _load_tex(V3_BATTLE_DECK_VOID)
			if v3_v != null:
				return v3_v
		if ResourceLoader.exists(V3_BATTLE_DECK_REACTOR):
			var v3_r: Texture2D = _load_tex(V3_BATTLE_DECK_REACTOR)
			if v3_r != null:
				return v3_r
	if zone == 1:
		return _load_tex("res://assets/art/backgrounds/bg_zone1_dock_2d.png")
	if zone == 2 and pool == "zone_2_thermal":
		return _load_tex("res://assets/art/backgrounds/bg_zone2_smelter_2d.png")
	if zone == 2:
		return _load_tex("res://assets/art/backgrounds/bg_zone2_gale_shaft_2d.png")
	return _load_tex("res://assets/art/backgrounds/bg_zone3_arbiter_2d.png")


static func _ensure_enemy_art_paths_loaded() -> void:
	if _enemy_art_paths_loaded:
		return
	_enemy_art_paths_loaded = true
	var p: String = "res://data/enemies.json"
	if not FileAccess.file_exists(p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var doc: Dictionary = parsed as Dictionary
	for list_key: String in ["enemies", "campaign_v3_enemies"]:
		for e_raw: Variant in (doc.get(list_key, []) as Array):
			if typeof(e_raw) != TYPE_DICTIONARY:
				continue
			var ed: Dictionary = e_raw as Dictionary
			var eid: String = str(ed.get("id", ""))
			var ap: String = str(ed.get("art_path", ed.get("sprite", "")))
			if eid != "" and ap != "":
				_enemy_art_paths[eid] = ap


static func get_unit_texture(kind: String, def_id: String) -> Texture2D:
	if kind == "player":
		# v3.0 3/4 Front-Right Heroic Stance showing 417's face & glowing mechanical right arm (guarded until Wave 3 merge)
		if ResourceLoader.exists(HERO_417_BATTLE_V3):
			var v3_hero: Texture2D = _load_tex(HERO_417_BATTLE_V3)
			if v3_hero != null:
				return v3_hero
		return _load_tex("res://assets/art/units/unit_player_417.png")
	if kind == "obstacle":
		var obs_p: String = "res://assets/art/units/obstacle_%s.png" % def_id
		if ResourceLoader.exists(obs_p):
			var obs_tex: Texture2D = _load_tex(obs_p)
			if obs_tex != null:
				return obs_tex
		return _load_tex("res://assets/art/units/obstacle_barrel.png")
	if kind == "summon":
		var sum_p: String = "res://assets/art/units/summon_%s.png" % def_id
		if ResourceLoader.exists(sum_p):
			var sum_tex: Texture2D = _load_tex(sum_p)
			if sum_tex != null:
				return sum_tex
		if SUMMON_UNIT_PATHS.has(def_id):
			var sp_map: String = str(SUMMON_UNIT_PATHS[def_id])
			if ResourceLoader.exists(sp_map):
				var sm_tex: Texture2D = _load_tex(sp_map)
				if sm_tex != null:
					return sm_tex
		return _load_tex("res://assets/art/units/summon_sentry_drone.png")
	# v3.0 Track 2E Sub-Boss Wardens (ResourceLoader.exists-guarded primary before Track 2C fallback)
	if V3_WARDEN_B2_UNIT_PATHS.has(def_id):
		var wb2: String = str(V3_WARDEN_B2_UNIT_PATHS[def_id])
		if ResourceLoader.exists(wb2):
			var wb2_tex: Texture2D = _load_tex(wb2)
			if wb2_tex != null:
				return wb2_tex
	# v3.0 Track 2C Sub-Boss Wardens (merged)
	if V3_WARDEN_UNIT_PATHS.has(def_id):
		var wp: String = str(V3_WARDEN_UNIT_PATHS[def_id])
		if ResourceLoader.exists(wp):
			var wtex: Texture2D = _load_tex(wp)
			if wtex != null:
				return wtex
	# v3.0.2 Biome-Authentic Painted Textures for ALL 28 v3 Support/Elite Variants
	if V3_SUPPORT_UNIT_PATHS.has(def_id):
		var sup_p: String = str(V3_SUPPORT_UNIT_PATHS[def_id])
		if ResourceLoader.exists(sup_p):
			var sup_tex: Texture2D = _load_tex(sup_p)
			if sup_tex != null:
				return sup_tex
	var v3_exp_b2_unit: String = "res://assets/art/v3_expansion_b2/units/%s.png" % def_id
	if ResourceLoader.exists(v3_exp_b2_unit):
		var v3_b2_utex: Texture2D = _load_tex(v3_exp_b2_unit)
		if v3_b2_utex != null:
			return v3_b2_utex
	var v3_exp_unit: String = "res://assets/art/v3_expansion/units/%s.png" % def_id
	if ResourceLoader.exists(v3_exp_unit):
		var v3_utex: Texture2D = _load_tex(v3_exp_unit)
		if v3_utex != null:
			return v3_utex
	var unit_path: String = "res://assets/art/units/%s.png" % def_id
	if ResourceLoader.exists(unit_path):
		var utex: Texture2D = _load_tex(unit_path)
		if utex != null:
			return utex
	if UNIT_ART_FALLBACKS.has(def_id):
		return _load_tex("res://assets/art/units/%s.png" % str(UNIT_ART_FALLBACKS[def_id]))
	_ensure_enemy_art_paths_loaded()
	if _enemy_art_paths.has(def_id):
		var json_ap: String = str(_enemy_art_paths[def_id])
		if ResourceLoader.exists(json_ap):
			var jtex: Texture2D = _load_tex(json_ap)
			if jtex != null:
				return jtex
	return null


static func get_all_backdrop_floor_keys() -> Array[String]:
	var out: Array[String] = []
	for k_var: Variant in BACKDROP_FLOOR_META.keys():
		out.append(str(k_var))
	return out


## Returns calibrated physical floor perspective metadata for any battle backdrop path or basename.
## Includes exact 1080p coordinates (`floor_y_back`, `floor_y_front`, perspective X bounds, `rail_curb_y`),
## normalized quad (`tl`/`tr`/`bl`/`br`/`v`), shader framing (`bg_y_shift`), and lighting (`ambient_tint`,
## `shadow_color`, `light_dir_x`).
static func get_backdrop_floor_meta(backdrop_path: String) -> Dictionary:
	var key: String = backdrop_path.get_file().get_basename() if backdrop_path != "" else ""
	var raw: Dictionary = BACKDROP_FLOOR_META.get(key, BACKDROP_FLOOR_META_DEFAULT) as Dictionary
	var tl: Vector2 = raw["tl"] as Vector2
	var tr: Vector2 = raw["tr"] as Vector2
	var bl: Vector2 = raw["bl"] as Vector2
	var br: Vector2 = raw["br"] as Vector2
	var vb: Array = raw.get("v", [0.0, 0.30, 0.63, 1.0]) as Array
	var v_r0: float = (float(vb[0]) + float(vb[1])) * 0.5
	var v_r2: float = (float(vb[2]) + float(vb[3])) * 0.5
	var y_back_norm: float = lerpf((tl.y + tr.y) * 0.5, (bl.y + br.y) * 0.5, v_r0)
	var y_front_norm: float = lerpf((tl.y + tr.y) * 0.5, (bl.y + br.y) * 0.5, v_r2)
	var xl_back_norm: float = lerpf(tl.x, bl.x, v_r0)
	var xr_back_norm: float = lerpf(tr.x, br.x, v_r0)
	var xl_front_norm: float = lerpf(tl.x, bl.x, v_r2)
	var xr_front_norm: float = lerpf(tr.x, br.x, v_r2)
	var bg_shift: float = float(raw.get("bg_y_shift", 0.0))
	var raw_curb: float = float(raw.get("raw_curb_y", 0.48))
	var screen_curb_norm: float = 0.5 + (raw_curb - 0.5 - bg_shift) / 0.965
	return {
		"key": key,
		"tl": tl,
		"tr": tr,
		"bl": bl,
		"br": br,
		"v": vb.duplicate(),
		"bg_y_shift": bg_shift,
		"raw_curb_y": raw_curb,
		"rail_curb_y": screen_curb_norm * 1080.0,
		"is_rail_deck": bool(raw.get("is_rail_deck", false)),
		"floor_y_back": y_back_norm * 1080.0,
		"floor_y_front": y_front_norm * 1080.0,
		"floor_x_left_back": xl_back_norm * 1920.0,
		"floor_x_right_back": xr_back_norm * 1920.0,
		"floor_x_left_front": xl_front_norm * 1920.0,
		"floor_x_right_front": xr_front_norm * 1920.0,
		"ambient_tint": raw.get("ambient_tint", Color(0.92, 0.88, 0.84)) as Color,
		"shadow_color": raw.get("shadow_color", Color(0.04, 0.04, 0.06)) as Color,
		"light_dir_x": float(raw.get("light_dir_x", 0.12)),
	}


static func _measure_texture_foot_meta(tex: Texture2D) -> Dictionary:
	if tex == null:
		return { "aspect": 0.78, "foot_row_norm": 0.985 }
	var rp: String = tex.resource_path
	if rp != "" and _runtime_unit_meta_cache.has(rp):
		return _runtime_unit_meta_cache[rp]
	var sz: Vector2 = tex.get_size()
	var w: int = maxi(1, int(roundf(sz.x)))
	var h: int = maxi(1, int(roundf(sz.y)))
	var aspect: float = float(w) / float(h)
	var foot_norm: float = 0.985
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		var ur: Rect2i = img.get_used_rect()
		if ur.size.y > 0:
			var lowest_y: int = clampi(ur.end.y - 1, 0, h - 1)
			# Refine bottom scan with strict alpha >= 48/255 (~0.188) to ignore faint anti-alias dust
			var found_solid: bool = false
			for y_scan: int in range(lowest_y, maxi(0, ur.position.y) - 1, -1):
				for x_scan: int in range(ur.position.x, ur.end.x, 2):
					if img.get_pixel(x_scan, y_scan).a >= 0.188:
						lowest_y = y_scan
						found_solid = true
						break
				if found_solid:
					break
			foot_norm = clampf(float(lowest_y + 1) / float(h), 0.5, 1.0)
	var res: Dictionary = { "aspect": aspect, "foot_row_norm": foot_norm, "width": w, "height": h }
	if rp != "":
		_runtime_unit_meta_cache[rp] = res
	return res


static func get_unit_meta(kind: String, def_id: String) -> Dictionary:
	# v3.0.2 Exact PIL-measured boot-sole foot_row_norm for Hero 417 & 14/14 Sub-Boss Wardens (0.0px air gap!)
	var tex: Texture2D = get_unit_texture(kind, def_id)
	if tex != null and tex.resource_path != "":
		var stem: String = tex.resource_path.get_file().get_basename()
		if V3_UNIT_FOOT_NORM.has(stem):
			var sz_v3: Vector2 = tex.get_size()
			var w_v3: int = maxi(1, int(roundf(sz_v3.x)))
			var h_v3: int = maxi(1, int(roundf(sz_v3.y)))
			return {
				"aspect": float(w_v3) / float(h_v3),
				"file": tex.resource_path.get_file(),
				"foot_row_norm": float(V3_UNIT_FOOT_NORM[stem]),
				"width": w_v3,
				"height": h_v3,
			}
	if not _unit_layout_loaded:
		_unit_layout_loaded = true
		var path: String = "res://assets/art/units/unit_layout.json"
		if FileAccess.file_exists(path):
			var f: FileAccess = FileAccess.open(path, FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if typeof(parsed) == TYPE_DICTIONARY:
					_unit_layout = parsed as Dictionary
	var key: String = def_id
	if kind == "player":
		key = "unit_player_417"
	elif kind == "obstacle":
		key = "obstacle_%s" % def_id
	elif kind == "summon":
		key = "summon_%s" % def_id
	if _unit_layout.has(key) and typeof(_unit_layout[key]) == TYPE_DICTIONARY:
		return _unit_layout[key] as Dictionary
	if tex != null and tex.resource_path != "":
		var resolved_stem: String = tex.resource_path.get_file().get_basename()
		if _unit_layout.has(resolved_stem) and typeof(_unit_layout[resolved_stem]) == TYPE_DICTIONARY:
			return _unit_layout[resolved_stem] as Dictionary
	if tex != null:
		return _measure_texture_foot_meta(tex)
	return { "aspect": 0.78, "foot_row_norm": 0.985 }


static func get_hud_texture(hud_name: String) -> Texture2D:
	return _load_tex("res://assets/art/ui/%s_cutout.png" % hud_name)


static func get_card_frame_texture(frame_type: String) -> Texture2D:
	var ft: String = frame_type if FRAME_SOCKETS.has(frame_type) else "attack"
	return _load_tex("res://assets/art/ui/card_frame_%s_cutout.png" % ft)


static func get_v2_frame_key(cdef: Dictionary) -> String:
	var cost: int = int(roundf(float(cdef.get("cost", 0))))
	var rar: String = str(cdef.get("rarity", "common"))
	var scope: String = str(cdef.get("scope", "universal"))
	var elem: String = str(cdef.get("element", ""))
	if cost >= 11 or rar == "mythic":
		return "overcap_mythic"
	if scope == "element":
		if elem == "kinetic" or elem == "gravity":
			return "kinetic_gravity"
		if elem == "thermal" or elem == "pressure":
			return "thermal_pressure"
		if elem == "electromagnetic" or elem == "radiation" or elem == "biochemical":
			return "em_radiation_bio"
	return "universal"


static func get_v2_frame_path(cdef: Dictionary) -> String:
	var key: String = get_v2_frame_key(cdef)
	return "res://assets/art/v2_commercial/frames/card_frame_%s.png" % key


static func has_v2_card_frame(cdef: Dictionary) -> bool:
	return ResourceLoader.exists(get_v2_frame_path(cdef))


## Guarded v2 commercial frame lookup (overcap mythic -> grouped element -> universal) with legacy cutout fallback.
static func get_v2_card_frame_texture(cdef: Dictionary) -> Texture2D:
	var v2_p: String = get_v2_frame_path(cdef)
	if ResourceLoader.exists(v2_p):
		var t: Texture2D = _load_tex(v2_p)
		if t != null:
			return t
	var uni_p: String = "res://assets/art/v2_commercial/frames/card_frame_universal.png"
	if ResourceLoader.exists(uni_p):
		var ut: Texture2D = _load_tex(uni_p)
		if ut != null:
			return ut
	return get_card_frame_texture(get_frame_type_for_card(cdef))


static func get_v2_frame_sockets(cdef: Dictionary) -> Dictionary:
	var key: String = get_v2_frame_key(cdef)
	if has_v2_card_frame(cdef) and V2_FRAME_SOCKETS.has(key):
		var base: Dictionary = V2_FRAME_SOCKETS[key] as Dictionary
		return {
			"cavity": base["cavity"] as Rect2,
			"cost": base["cost"] as Rect2,
			"name": base["name"] as Rect2,
			"desc": base["desc"] as Rect2,
		}
	return get_frame_sockets(get_frame_type_for_card(cdef))


static func get_icon_texture(icon_id: String) -> Texture2D:
	if icon_id == "":
		return null
	return _load_tex("res://assets/icons/%s.png" % icon_id)


static func get_element_icon(elem: String) -> Texture2D:
	if not ELEMENT_ICON_IDS.has(elem):
		return null
	var icon_id: String = str(ELEMENT_ICON_IDS[elem])
	var path: String = "res://assets/icons/%s.png" % icon_id
	# 后续三系图标尚未合入时安静返回 null（不触发加载报错），由调用方矢量绘制兜底
	if not ResourceLoader.exists(path):
		return null
	return get_icon_texture(icon_id)


## 元素图标是否已就位（无头测试/兜底渲染判断用）。
static func has_element_icon(elem: String) -> bool:
	return get_element_icon(elem) != null


static func get_intent_icon(kind: String) -> Texture2D:
	match kind:
		"attack", "attack_ff":
			return get_icon_texture("intent_attack")
		"defend", "shield":
			return get_icon_texture("intent_defend")
		"pursuit":
			return get_icon_texture("intent_pursuit")
		"hazard":
			return get_icon_texture("intent_hazard")
		"special", "skill":
			return get_icon_texture("intent_special")
	return get_icon_texture("intent_special")


static func get_status_icon(status_key: String) -> Texture2D:
	match status_key:
		"hp":
			return get_icon_texture("stat_hp")
		"shield":
			return get_icon_texture("stat_shield")
		"ep":
			return get_icon_texture("stat_ep")
		"overload", "overdrive":
			return get_icon_texture("stat_overload")
		"burn", "burn_mult_turn", "next_thermal_extra_turn", "fire", "lava", "thermal_fissure", "heat_stack", "warm_core", "frostburn", "chill":
			return get_icon_texture("stat_burn")
		"emp", "emp_vuln", "emp_field", "charged_field", "em_overclock":
			return get_icon_texture("stat_emp")
		"dodge":
			return get_icon_texture("stat_dodge")
		"weak", "weaken", "vulnerable":
			return get_icon_texture("stat_weak")
		"pollution", "radiation_field":
			return get_icon_texture("elem_radiation")
		"blight_mat", "corrode":
			return get_icon_texture("elem_biochemical")
		"next_turn_draw":
			return get_icon_texture("stat_shield")
		"rad_barrier":
			return get_icon_texture("stat_shield")
		"push_retaliate":
			return get_icon_texture("stat_shield")
		"debris_field":
			return get_icon_texture("elem_kinetic")
		"pressure_boost":
			return get_icon_texture("stat_resist")
		"stun":
			return get_icon_texture("stat_emp")
		"charge":
			return get_icon_texture("stat_emp")
		"resist", "anchor_self", "anchored", "channel_transfer", "mass_barrier":
			return get_icon_texture("stat_resist")
		"gravity_well", "singularity_well", "collapse":
			return get_icon_texture("tile_gravity_well")
		"oxygen":
			return get_icon_texture("tile_oxygen")
	return null


static func get_frame_sockets(frame_type: String) -> Dictionary:
	_ensure_frame_layout_loaded()
	var ft: String = frame_type if FRAME_SOCKETS.has(frame_type) else "attack"
	var base: Dictionary = FRAME_SOCKETS[ft] as Dictionary
	var cavity_rect: Rect2 = base["cavity"] as Rect2
	if _frame_cavities.has(ft):
		cavity_rect = _frame_cavities[ft]
	return {
		"cavity": cavity_rect,
		"cost": base["cost"] as Rect2,
		"name": base["name"] as Rect2,
		"desc": base["desc"] as Rect2,
	}


static func _ensure_card_art_paths_loaded() -> void:
	if _card_art_paths_loaded:
		return
	_card_art_paths_loaded = true
	var p: String = "res://data/cards.json"
	if not FileAccess.file_exists(p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	for c_raw: Variant in ((parsed as Dictionary).get("cards", []) as Array):
		if typeof(c_raw) != TYPE_DICTIONARY:
			continue
		var cd: Dictionary = c_raw as Dictionary
		var cid: String = str(cd.get("id", ""))
		var ap: String = str(cd.get("art_path", ""))
		if cid != "" and ap != "":
			_card_art_paths[cid] = ap


static func get_card_texture(card_id: String) -> Texture2D:
	# v3.0.1 Unified 417 signature starter cards (anchored 1:1 to hero_417_battle_v3.png)
	if V301_417_CARD_ART_MAP.has(card_id):
		var v301_p: String = str(V301_417_CARD_ART_MAP[card_id])
		if ResourceLoader.exists(v301_p):
			var v301_tex: Texture2D = _load_tex(v301_p)
			if v301_tex != null:
				return v301_tex
	# v3.0 Expansion B2 bespoke paintings (Track 2E, ResourceLoader.exists-guarded until Wave 3 merge)
	if V3_CARD_B2_ART_MAP.has(card_id):
		var v3_b2_mapped: String = str(V3_CARD_B2_ART_MAP[card_id])
		if ResourceLoader.exists(v3_b2_mapped):
			var v3_b2_tex: Texture2D = _load_tex(v3_b2_mapped)
			if v3_b2_tex != null:
				return v3_b2_tex
	# v3.0 Expansion bespoke paintings (Track 2C merged)
	if V3_CARD_ART_MAP.has(card_id):
		var v3_mapped: String = str(V3_CARD_ART_MAP[card_id])
		if ResourceLoader.exists(v3_mapped):
			var v3_mtex: Texture2D = _load_tex(v3_mapped)
			if v3_mtex != null:
				return v3_mtex
	var v3_b2_direct: String = "res://assets/art/v3_expansion_b2/cards/v3_card_%s.png" % card_id
	if ResourceLoader.exists(v3_b2_direct):
		var v3_b2_dtex: Texture2D = _load_tex(v3_b2_direct)
		if v3_b2_dtex != null:
			return v3_b2_dtex
	var v3_direct: String = "res://assets/art/v3_expansion/cards/v3_card_%s.png" % card_id
	if ResourceLoader.exists(v3_direct):
		var v3_dtex: Texture2D = _load_tex(v3_direct)
		if v3_dtex != null:
			return v3_dtex
	if V2_CARD_ART_MAP.has(card_id):
		var mapped_p: String = str(V2_CARD_ART_MAP[card_id])
		if ResourceLoader.exists(mapped_p):
			var mapped_tex: Texture2D = _load_tex(mapped_p)
			if mapped_tex != null:
				return mapped_tex
	var v2_path: String = "res://assets/art/v2_commercial/cards/%s.png" % card_id
	if ResourceLoader.exists(v2_path):
		var v2_tex: Texture2D = _load_tex(v2_path)
		if v2_tex != null:
			return v2_tex
	var png_tex: Texture2D = _load_tex("res://assets/art/cards/%s.png" % card_id)
	if png_tex != null:
		return png_tex
	var jpg_tex: Texture2D = _load_tex("res://assets/art/cards/%s.jpg" % card_id)
	if jpg_tex != null:
		return jpg_tex
	if CARD_ART_ALIASES.has(card_id):
		var alias_id: String = str(CARD_ART_ALIASES[card_id])
		var apng: Texture2D = _load_tex("res://assets/art/cards/%s.png" % alias_id)
		if apng != null:
			return apng
		return _load_tex("res://assets/art/cards/%s.jpg" % alias_id)
	_ensure_card_art_paths_loaded()
	if _card_art_paths.has(card_id):
		return _load_tex(_card_art_paths[card_id])
	return null


static func get_frame_type_for_card(cdef: Dictionary) -> String:
	var cat: String = str(cdef.get("category", "attack"))
	var rar: String = str(cdef.get("rarity", "common"))
	if cat == "status" or rar == "status":
		return "status"
	if rar == "rare" or rar == "mythic" or cat == "summon":
		return "rare"
	if cat == "defense":
		return "defense"
	if cat == "special" or cat == "buff":
		return "special"
	return "attack"


static func clear_cache() -> void:
	_tex_cache.clear()
	_avatar_cache.clear()
	_frame_cavities.clear()
	_frame_layout_loaded = false
	_unit_layout.clear()
	_unit_layout_loaded = false
	_runtime_unit_meta_cache.clear()
	_card_art_paths.clear()
	_card_art_paths_loaded = false
	_enemy_art_paths.clear()
	_enemy_art_paths_loaded = false
