class_name SoundEffects
extends Node

const VOICE_COUNT: int = 8
const ACTION_REJECTED_VOLUME_DB: float = -2.5

const SWORD_SWINGS: Array[AudioStream] = [
	preload("res://assets/sound_effects/sword_slash_01.ogg"),
	preload("res://assets/sound_effects/sword_slash_02.ogg"),
	preload("res://assets/sound_effects/sword_slash_03.ogg"),
]
const DAGGER_SWINGS: Array[AudioStream] = [
	preload("res://assets/sound_effects/dagger_slash_01.ogg"),
	preload("res://assets/sound_effects/dagger_slash_02.ogg"),
	preload("res://assets/sound_effects/dagger_slash_03.ogg"),
]
const BOW_RELEASES: Array[AudioStream] = [
	preload("res://assets/sound_effects/bow_release_01.ogg"),
	preload("res://assets/sound_effects/bow_release_02.ogg"),
	preload("res://assets/sound_effects/bow_release_03.ogg"),
]
const MELEE_IMPACTS: Array[AudioStream] = [
	preload("res://assets/sound_effects/damage_01.ogg"),
	preload("res://assets/sound_effects/damage_02.ogg"),
	preload("res://assets/sound_effects/damage_03.ogg"),
]
const RANGED_IMPACTS: Array[AudioStream] = [
	preload("res://assets/sound_effects/arrow_pierce_01.ogg"),
	preload("res://assets/sound_effects/arrow_pierce_02.ogg"),
	preload("res://assets/sound_effects/arrow_pierce_03.ogg"),
]
const ARMOURED_IMPACTS: Array[AudioStream] = [
	preload("res://assets/sound_effects/shield_block_01.ogg"),
	preload("res://assets/sound_effects/shield_block_02.ogg"),
	preload("res://assets/sound_effects/shield_block_03.ogg"),
]

const MINING_STRIKE := preload("res://assets/sound_effects/mining_strike_01.mp3")
const WOODCUTTING_CHOP := preload("res://assets/sound_effects/woodcutting_chop_01.mp3")
const COOKING_SUCCESS := preload("res://assets/sound_effects/cooking_success_01.mp3")
const FLETCHING_CUT := preload("res://assets/sound_effects/fletching_cut_01.mp3")
const FLETCHING_ASSEMBLE := preload("res://assets/sound_effects/fletching_assemble_01.mp3")
const HEAVY_SWING := preload("res://assets/sound_effects/heavy_swing_01.mp3")
const HEAVY_HIT := preload("res://assets/sound_effects/heavy_hit_01.mp3")
const SPELL_CAST := preload("res://assets/sound_effects/spell_cast_01.mp3")
const SPELL_HIT := preload("res://assets/sound_effects/spell_hit_01.mp3")
const MISS_DODGE := preload("res://assets/sound_effects/miss_dodge_01.mp3")
const PRAYER_ACTIVATE := preload("res://assets/sound_effects/prayer_activate_01.mp3")
const COOKING_BURN := preload("res://assets/sound_effects/cooking_burn_01.mp3")
const FLETCHING_STRING := preload("res://assets/sound_effects/fletching_string_01.mp3")
const BOOST_ACTIVATE := preload("res://assets/sound_effects/boost_activate_01.mp3")

const CUES: Dictionary[StringName, AudioStream] = {
	&"agility_land": preload("res://assets/sound_effects/agility_land_01.mp3"),
	&"alchemy_convert": preload("res://assets/sound_effects/alchemy_convert_01.mp3"),
	&"altar_offering": preload("res://assets/sound_effects/altar_offering_01.mp3"),
	&"altar_restore": preload("res://assets/sound_effects/altar_restore_01.mp3"),
	&"boss_arcane_burst": preload("res://assets/sound_effects/boss_arcane_burst_01.mp3"),
	&"boss_slam": preload("res://assets/sound_effects/boss_slam_01.mp3"),
	&"boss_volley": preload("res://assets/sound_effects/boss_volley_01.mp3"),
	&"boss_warning": preload("res://assets/sound_effects/boss_warning_01.mp3"),
	&"brewing_mix": preload("res://assets/sound_effects/brewing_mix_01.mp3"),
	&"brewing_murky": preload("res://assets/sound_effects/brewing_murky_01.mp3"),
	&"campfire_bed": preload("res://assets/sound_effects/campfire_bed_01.mp3"),
	&"chest_open": preload("res://assets/sound_effects/chest_open_01.mp3"),
	&"crossbow_release": preload("res://assets/sound_effects/crossbow_release_01.mp3"),
	&"equip_item": preload("res://assets/sound_effects/equip_item_01.mp3"),
	&"fire_light": preload("res://assets/sound_effects/fire_light_01.mp3"),
	&"fishing_cage_set": preload("res://assets/sound_effects/fishing_cage_set_01.mp3"),
	&"fishing_cast": preload("res://assets/sound_effects/fishing_cast_01.mp3"),
	&"fishing_catch": preload("res://assets/sound_effects/fishing_catch_01.mp3"),
	&"food_eat": preload("res://assets/sound_effects/food_eat_01.mp3"),
	&"furnace_bed": preload("res://assets/sound_effects/furnace_bed_01.mp3"),
	&"gem_cut": preload("res://assets/sound_effects/gem_cut_01.mp3"),
	&"jewellery_cast": preload("res://assets/sound_effects/jewellery_cast_01.mp3"),
	&"level_up": preload("res://assets/sound_effects/level_up_01.mp3"),
	&"loot_pickup": preload("res://assets/sound_effects/loot_pickup_01.mp3"),
	&"mining_gem_find": preload("res://assets/sound_effects/mining_gem_find_01.mp3"),
	&"player_defeat": preload("res://assets/sound_effects/player_defeat_01.mp3"),
	&"player_respawn": preload("res://assets/sound_effects/player_respawn_01.mp3"),
	&"potion_drink": preload("res://assets/sound_effects/potion_drink_01.mp3"),
	&"rune_craft": preload("res://assets/sound_effects/rune_craft_01.mp3"),
	&"shop_trade": preload("res://assets/sound_effects/shop_trade_01.mp3"),
	&"smelting_bar": preload("res://assets/sound_effects/smelting_bar_01.mp3"),
	&"smithing_forge": preload("res://assets/sound_effects/smithing_forge_01.mp3"),
	&"smithing_upgrade": preload("res://assets/sound_effects/smithing_upgrade_01.mp3"),
	&"water_bed": preload("res://assets/sound_effects/water_bed_01.mp3"),
}

const CONFIRMATIONS := {
	"last_pickup_completed_sequence": &"loot_pickup",
	"alchemy_conversions": &"alchemy_convert",
	"last_gem_cut_sequence": &"gem_cut",
	"last_fire_sequence": &"fire_light",
	"last_merchant_sequence": &"shop_trade",
}

var _ambient_voices: Dictionary[StringName, AudioStreamPlayer] = {}
var _last_confirmations: Dictionary = {}

var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _rejection_sound: AudioStreamWAV
var _last_rejection_sound_msec: int = -1000


func _ready() -> void:
	for index: int in range(VOICE_COUNT):
		var voice := AudioStreamPlayer.new()
		voice.name = "Voice%d" % (index + 1)
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)
	_rejection_sound = _make_rejection_sound()


func play_cue(cue: StringName, volume_db: float = -5.0) -> void:
	_play_stream(CUES[cue], volume_db, 1.0)


# A new connection seeds the counters from its first snapshot.
func observe_confirmations(player: Dictionary) -> void:
	for field: String in CONFIRMATIONS:
		var value := int(player.get(field, _last_confirmations.get(field, 0)))
		if value > int(_last_confirmations.get(field, value)):
			play_cue(CONFIRMATIONS[field])
		_last_confirmations[field] = value


func reset_world_audio() -> void:
	_last_confirmations.clear()
	for voice: AudioStreamPlayer in _ambient_voices.values():
		voice.stop()


func update_ambience(listener: Vector3, spots: Dictionary, spot_views: Dictionary, fires: Dictionary) -> void:
	# One loop per material keeps overlapping ponds or fires from multiplying the volume.
	var distances := {&"water_bed": INF, &"furnace_bed": INF, &"campfire_bed": INF}
	for id: String in spot_views:
		var station: String = spots.get(id, {}).get("station", "")
		if station != "fishing" and station != "smelting":
			continue
		var cue := &"water_bed" if station == "fishing" else &"furnace_bed"
		var spot: Node3D = spot_views[id]
		distances[cue] = minf(distances[cue], listener.distance_to(spot.global_position))
	for fire: Node3D in fires.values():
		distances[&"campfire_bed"] = minf(distances[&"campfire_bed"], listener.distance_to(fire.global_position))
	for cue: StringName in distances:
		var voice := _ambient_voices.get(cue) as AudioStreamPlayer
		var gain := clampf(1.0 - float(distances[cue]) / 12.0, 0.0, 1.0)
		if gain <= 0.0:
			if voice != null and voice.playing:
				voice.stop()
			continue
		if voice == null:
			voice = AudioStreamPlayer.new()
			voice.bus = &"SFX"
			voice.stream = CUES[cue]
			add_child(voice)
			_ambient_voices[cue] = voice
		voice.volume_db = -19.0 + linear_to_db(gain)
		if not voice.playing:
			voice.play()


func play_boss_transition(previous: Dictionary, current: Dictionary, pulse: int) -> void:
	var old_impact := int(previous.get("telegraph_impact_pulse", 0))
	var new_impact := int(current.get("telegraph_impact_pulse", 0))
	if old_impact == new_impact or bool(current.get("defeated", false)):
		return
	if old_impact > 0 and pulse >= old_impact and not str(current.get("target_id", "")).is_empty():
		var attack := str(previous.get("telegraph_type", ""))
		if attack.begins_with("heavy_strike"):
			play_cue(&"boss_slam", -2.0)
		elif attack == "piercing_shot" or attack.begins_with("arrow_volley"):
			play_cue(&"boss_volley", -3.0)
		elif attack.begins_with("quadrant_blast") or attack.begins_with("elemental_zone"):
			play_cue(&"boss_arcane_burst", -3.0)
	if new_impact > pulse:
		play_cue(&"boss_warning", -3.0)


func play_weapon_attack(weapon_id: String) -> void:
	if weapon_id.ends_with("_crossbow"):
		play_cue(&"crossbow_release", -1.0)
	elif _is_ranged_weapon(weapon_id):
		_play_variant(BOW_RELEASES, -1.0, 0.94, 1.06)
	elif _is_heavy_weapon(weapon_id):
		_play_stream(HEAVY_SWING, -1.0, randf_range(0.9, 1.04))
	elif weapon_id.ends_with("_dagger"):
		_play_variant(DAGGER_SWINGS, -2.0, 0.96, 1.08)
	elif weapon_id != "unarmed" and weapon_id != "mages_staff":
		_play_variant(SWORD_SWINGS, -2.0, 0.9, 1.04)


func play_spell_cast() -> void:
	_play_stream(SPELL_CAST, -2.0, randf_range(0.94, 1.06))


func play_combat_impact(weapon_id: String, armoured: bool = false, spell_id: String = "") -> void:
	if not spell_id.is_empty():
		_play_stream(SPELL_HIT, -1.0, randf_range(0.92, 1.08))
		return
	if armoured:
		_play_variant(ARMOURED_IMPACTS, -1.5, 0.92, 1.06)
	elif _is_ranged_weapon(weapon_id):
		_play_variant(RANGED_IMPACTS, -1.5, 0.96, 1.06)
	elif _is_heavy_weapon(weapon_id):
		_play_stream(HEAVY_HIT, -0.5, randf_range(0.9, 1.04))
	else:
		_play_variant(MELEE_IMPACTS, -2.5, 0.94, 1.05)


func play_feedback(feedback: StringName) -> void:
	match feedback:
		&"miss", &"dodge": _play_stream(MISS_DODGE, -4.0, randf_range(0.96, 1.08))
		&"block": _play_variant(ARMOURED_IMPACTS, -2.0, 0.9, 1.0)
		&"boost": _play_stream(BOOST_ACTIVATE, -3.0, randf_range(0.96, 1.08))
		&"prayer_on": _play_stream(PRAYER_ACTIVATE, -3.0, randf_range(0.96, 1.08))
		&"action_rejected": _play_action_rejected()


func _play_action_rejected() -> void:
	var now_msec: int = Time.get_ticks_msec()
	if now_msec - _last_rejection_sound_msec < 350:
		return
	_last_rejection_sound_msec = now_msec
	_play_stream(_rejection_sound, ACTION_REJECTED_VOLUME_DB, randf_range(0.99, 1.01))


func _is_ranged_weapon(weapon_id: String) -> bool:
	return (
		weapon_id in ["shortbow", "one_handed_crossbow"]
		or weapon_id.ends_with("_bow")
		or weapon_id.ends_with("_shortbow")
		or weapon_id.ends_with("_crossbow")
	)


func _is_heavy_weapon(weapon_id: String) -> bool:
	return (
		weapon_id in ["mace", "battle_axe", "halberd"]
		or weapon_id.ends_with("_mace")
		or weapon_id.ends_with("_battle_axe")
		or weapon_id.ends_with("_halberd")
	)


func play_action(action: StringName) -> void:
	match action:
		&"mining": _play_stream(MINING_STRIKE, -3.0, randf_range(0.94, 1.06))
		&"woodcutting": _play_stream(WOODCUTTING_CHOP, -3.0, randf_range(0.92, 1.04))
		&"cooking_burn": _play_stream(COOKING_BURN, -5.0, randf_range(0.96, 1.05))
		&"cooking": _play_stream(COOKING_SUCCESS, -5.0, randf_range(0.96, 1.05))
		&"fletching_string": _play_stream(FLETCHING_STRING, -4.0, randf_range(0.96, 1.08))
		&"fletching_cut": _play_stream(FLETCHING_CUT, -4.0, randf_range(0.94, 1.06))
		&"fletching_assemble": _play_stream(FLETCHING_ASSEMBLE, -4.0, randf_range(0.96, 1.08))


func _play_variant(
	variants: Array[AudioStream],
	volume_db: float,
	minimum_pitch: float,
	maximum_pitch: float,
) -> void:
	if variants.is_empty():
		return
	_play_stream(
		variants[randi_range(0, variants.size() - 1)],
		volume_db,
		randf_range(minimum_pitch, maximum_pitch),
	)


func _play_stream(stream: AudioStream, volume_db: float, pitch_scale: float) -> void:
	if stream == null or _voices.is_empty():
		return
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	voice.stream = stream
	voice.volume_db = volume_db
	voice.pitch_scale = pitch_scale
	voice.play()


func _make_rejection_sound() -> AudioStreamWAV:
	# Two compact descending pulses make failed interactions recognisable without
	# sounding like a combat impact or a successful skilling action.
	const SAMPLE_RATE: int = 22050
	const DURATION: float = 0.24
	const PULSE_DURATION: float = 0.085
	var sample_count: int = roundi(DURATION * SAMPLE_RATE)
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	for index: int in range(sample_count):
		var time: float = float(index) / float(SAMPLE_RATE)
		var sample_value: float = 0.0
		for pulse_start: float in [0.0, 0.125]:
			var local_time: float = time - pulse_start
			if local_time < 0.0 or local_time >= PULSE_DURATION:
				continue
			var progress: float = local_time / PULSE_DURATION
			var frequency: float = lerpf(480.0, 250.0, progress)
			var envelope: float = sin(PI * progress) * (1.0 - progress * 0.25)
			var phase: float = TAU * frequency * local_time
			sample_value += (sin(phase) * 0.78 + sin(phase * 2.0) * 0.22) * envelope
		var sample: int = clampi(roundi(sample_value * 18500.0), -32768, 32767)
		samples.encode_s16(index * 2, sample)
	var result := AudioStreamWAV.new()
	result.format = AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate = SAMPLE_RATE
	result.stereo = false
	result.data = samples
	return result
