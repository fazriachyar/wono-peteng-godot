extends Node

enum GameState {
	MAIN_MENU,
	PLAYING,
	PAUSED,
	ENDING,
}

enum ChapterId {
	CHAPTER_1 = 1,
	CHAPTER_2 = 2,
	CHAPTER_3 = 3,
	CHAPTER_4 = 4,
	CHAPTER_5 = 5,
	CHAPTER_6 = 6,
	CHAPTER_7 = 7,
	CHAPTER_2B = 8,
}

enum ForestZone {
	LOOP_FOREST = 0,
	JURANG_AKAR = 1,
	RAWA_KABUT = 2,
	RIMBA_PEMBALAK = 3,
}

enum Ch1SubZone {
	POS_SEKTOR_IV = 0,
	DESA_PENYANGGA = 1,
	KANTOR_DINAS = 2,
	JALUR_SETAPAK_KALIREJO = 3,
}

enum Ch3SubZone {
	DUKUH_SELA_HUB = 0,
	LADANG_TEMBAKAU = 1,
	PEMAKAMAN_SENDANG = 2,
	POS_LERENG_SELATAN = 3,
}

enum Ch4SubZone {
	STASIUN_HUB = 0,
	JALUR_GERBONG = 1,
	MENARA_SINYAL = 2,
	BENGKEL_LOKO = 3,
}

enum Ch5SubZone {
	POS_INDUK_HUB = 0,
	RUMAH_GENSET = 1,
	MENARA_RADIO = 2,
	GARASI_INSINERATOR = 3,
}

enum Ch6SubZone {
	RAWA_HUB = 0,
	PERKEMAHAN_1996 = 1,
	DERMAGA_TENGGELAM = 2,
	SUMUR_TUA = 3,
}

enum Ch7SubZone {
	INTI_HUB = 0,
	AKAR_BERINGIN = 1,
	BALE_GAMELAN = 2,
	PETILASAN_SESEPUH = 3,
}

enum Difficulty {
	STORY = 0,
	NORMAL = 1,
	NIGHTMARE = 2,
}

enum WorldPhase {
	ALIVE = 0,
	UNEASY = 1,
	SILENT = 2,
}

signal state_changed(new_state: GameState)
signal chapter_changed(new_chapter: ChapterId)
signal forest_zone_changed(zone: ForestZone, loop_count: int)
signal ch1_sub_zone_changed(new_zone: Ch1SubZone)
signal ch3_sub_zone_changed(new_zone: Ch3SubZone)
signal ch4_sub_zone_changed(new_zone: Ch4SubZone)
signal ch5_sub_zone_changed(new_zone: Ch5SubZone)
signal ch6_sub_zone_changed(new_zone: Ch6SubZone)
signal ch7_sub_zone_changed(new_zone: Ch7SubZone)
signal world_phase_changed(new_phase: WorldPhase)
signal stats_changed(health: float, stamina: float, hunger: float, battery: float)
signal player_damaged(amount: float, fatal: bool, reason: String)
signal time_changed(day: int, hour: float)
signal language_changed(lang_code: String)
signal notification_pushed(title: String, body: String, duration: float)
signal horror_pulse(intensity: float)
signal cutscene_requested(cutscene_id: String)
signal final_decision_requested()
signal graphics_settings_changed()
signal noise_emitted(world_pos: Vector3, loudness: float, source_id: String)
signal distraction_stone_thrown(origin: Vector3, velocity: Vector3)
signal autosave_triggered(label_text: String)
signal gamepad_mode_changed(active: bool)

const SAVE_PATH: String = "user://wono_peteng_save.json"
const SETTINGS_PATH: String = "user://wono_peteng_settings.json"
const PROFILE_PATH: String = "user://wono_peteng_profile.json"
const ENDING_CATALOG: Array[Dictionary] = [
	{"id": "break_pact", "title": "True Ending - Memutus Perjanjian", "hint": "Kumpulkan Berkas 1966, patahkan Paku Bumi, dan hancurkan Altar Segel."},
	{"id": "replace_keeper", "title": "Sacrifice Ending - Penjaga Baru 15 Tahun", "hint": "Ambil alih sumpah Pak Darma di depan Altar Segel Pendopo Inti."},
	{"id": "cover_up", "title": "Dark Ending - Bungkam & Tutup Arsip", "hint": "Perkuat segel lama atau ikuti jejak penutupan arsip."},
	{"id": "wono_peteng_rises", "title": "Bad Ending - Wono Peteng Bangkit", "hint": "Gagal menahan Sang Penunggu di Pendopo Inti."},
]
var profile_unlocked_endings: Array[String] = []
var profile_discovered_evidence: Array[String] = []
var profile_completions: int = 0
var profile_nightmare_cleared: bool = false

var state: GameState = GameState.MAIN_MENU
var difficulty: Difficulty = Difficulty.NORMAL
var current_chapter: ChapterId = ChapterId.CHAPTER_1
var ch2_zone: ForestZone = ForestZone.LOOP_FOREST
var ch2_return_from_zone: ForestZone = ForestZone.LOOP_FOREST
var ch1_sub_zone: Ch1SubZone = Ch1SubZone.POS_SEKTOR_IV
var ch3_sub_zone: Ch3SubZone = Ch3SubZone.DUKUH_SELA_HUB
var ch3_return_from_subzone: int = 0
var ch4_sub_zone: Ch4SubZone = Ch4SubZone.STASIUN_HUB
var ch4_return_from_subzone: int = 0
var ch5_sub_zone: Ch5SubZone = Ch5SubZone.POS_INDUK_HUB
var ch5_return_from_subzone: int = 0
var ch6_sub_zone: Ch6SubZone = Ch6SubZone.RAWA_HUB
var ch6_return_from_subzone: int = 0
var ch7_sub_zone: Ch7SubZone = Ch7SubZone.INTI_HUB
var ch7_return_from_subzone: int = 0
var ch1_trail_from_kalirejo: bool = false
var ch2_loop_count: int = 0
var ch2_loop_target: int = 3
var ch2_locked_branch: String = ""
var ch2_loop_seed: int = 0
var ch2_visited_biomes: Array[int] = []
var ch2_cave_biome: int = 0
var ch2_returned_to_post: bool = false
var world_phase: WorldPhase = WorldPhase.ALIVE
var ch2_day_patrol_mode: bool = false
var ch1_return_at_north_gate: bool = false
var ch1_return_from_shortcut: bool = false
var ending_type: String = ""
var intro_cutscene_pending: bool = false

# Flag keputusan lintas-chapter (disimpan & dimuat di JSON save file)
var ch3_choice: String = "" # "save_villagers" atau "chase_hendra"
var ch4_ally_saved: bool = false
var ch5_hendra_fate: String = "" # "redeemed" atau "abandoned"
var ch5_archive_1966_found: bool = false
var ch6_patok_broken: int = 0 # 0..3
var ch6_patok_reinforced: int = 0 # 0..3

var health: float = 100.0
var stamina: float = 100.0
var hunger: float = 100.0
var flashlight_battery: float = 100.0
var flashlight_on: bool = false
var is_holding_breath: bool = false
var is_hiding: bool = false
var breath_ratio: float = 1.0
var is_flashlight_focused: bool = false
var stone_throw_cooldown: float = 0.0

var current_day: int = 1
var hour_of_day: float = 13.00 # Mulai siang hari jam 13:00 (1 siang)
var horror_tension: float = 0.25
var god_mode_enabled: bool = false

var force_touch_controls: bool = false
var look_sensitivity: float = 0.0032
var qte_high_contrast: bool = false
var quality_low: bool = false
var language_mode: String = "auto"
var gfx_preset: String = "seimbang"
var gfx_max_fps: int = 45
var gfx_render_scale: float = 0.85
var gfx_shadows_enabled: bool = true
var gfx_grass_distance: float = 14.5
var gfx_low_fx: bool = false
var gfx_subtitle_size: int = 1  # 0=Kecil, 1=Normal, 2=Besar
var gfx_subtitle_bg: bool = true
var hud_touch_scale: float = 1.0  # 0.80 .. 1.25
var hud_touch_opacity: float = 0.85  # 0.40 .. 1.00
var hud_left_handed: bool = false
var gamepad_active: bool = false
var active_joypad_id: int = -1
var gfx_show_fps: bool = false
var debug_hud_unlocked: bool = false
var debug_rain_override: int = -1  # -1=Auto, 0=Cerah, 1=Hujan
var diegetic_hud_enabled: bool = true
var _segment_fail_counts: Dictionary = {}
var audio_bgm_vol: float = 0.65
var audio_sfx_vol: float = 0.75
var audio_voice_vol: float = 1.00
var audio_footstep_vol: float = 0.15
var haptic_enabled: bool = true
var camera_shake_scale: float = 1.0
var third_person_camera: bool = false

var active_save_slot: int = 1
var is_loading_save: bool = false
var pending_loaded_snapshot: Dictionary = {}
var _runtime_capture_cb: Callable = Callable()

const RENDERER_OVERRIDE_PATH: String = "user://override.cfg"
const RENDERER_BOOT_GUARD_PATH: String = "user://renderer_boot_guard.cfg"
const RENDERER_ROLLED_BACK_FLAG: String = "user://vulkan_rolled_back.flag"
var vulkan_rollback_notice: bool = false

var _time_emit_accum: float = 0.0
var _stats_emit_accum: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_check_renderer_boot_guard()
	_ensure_vulkan_override_pacing()
	if get_tree() != null:
		get_tree().quit_on_go_back = false
	DisplayServer.screen_set_keep_on(true)
	quality_low = OS.has_feature("android") or OS.has_feature("mobile")
	load_graphics_settings()
	load_profile()
	force_touch_controls = DisplayServer.is_touchscreen_available() or OS.has_feature("android")
	SaveSystemHelper.migrate_legacy_save_if_needed()
	active_save_slot = SaveSystemHelper.get_most_recent_slot()
	_register_gamepad_bindings()
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	gamepad_active = not Input.get_connected_joypads().is_empty()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if state == GameState.PLAYING:
				set_paused(true)
				save_game()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			# Workaround Godot #126419: paksa Swappy Android Vulkan sinkron ulang ke target max_fps setelah resume
			Engine.max_fps = clampi(gfx_max_fps, 24, 120)


func _process(delta: float) -> void:
	if state != GameState.PLAYING:
		return

	# Siklus waktu hibrida santai: 1 jam in-game ~= 8 menit nyata (0.00208 jam/detik),
	# dengan batas atas (soft cap) mengikuti fase cerita agar eksplorasi lama tidak merusak atmosfer siang/malam.
	var time_speed: float = 0.00208
	if current_chapter == ChapterId.CHAPTER_1 or (current_chapter == ChapterId.CHAPTER_2 and ch2_day_patrol_mode):
		var is_day_patrol_now: bool = (current_chapter == ChapterId.CHAPTER_2 and ch2_day_patrol_mode)
		if is_day_patrol_now and (hour_of_day < 8.5 or hour_of_day > 16.0):
			hour_of_day = 11.5
		var cap_hour: float = 15.5 if is_day_patrol_now else _get_ch1_story_hour_cap()
		if hour_of_day < cap_hour:
			hour_of_day = minf(hour_of_day + delta * time_speed, cap_hour)
	else:
		# Bab 2 sampai 7 adalah bab malam horor: jam tetap berjalan pelan lewat tengah malam lalu tertahan di 03:45 sebelum fajar
		var prev_h: float = hour_of_day
		var next_h: float = prev_h + delta * time_speed
		if next_h >= 24.0:
			next_h -= 24.0
		if prev_h < 12.0 and next_h >= 3.75:
			next_h = 3.75
		hour_of_day = next_h

	if god_mode_enabled:
		health = 100.0
		stamina = 100.0
		hunger = 100.0
		flashlight_battery = 100.0
	var drain_mult: float = get_difficulty_drain_multiplier()
	# Sistem lapar aktif di seluruh bab (Bab 1-7) untuk menjaga ketegangan survival horror
	hunger = maxf(0.0, hunger - delta * 0.20 * drain_mult)
	if hunger <= 0.5:
		health = maxf(1.0, health - delta * 0.75 * drain_mult)

	# Baterai senter berkurang pelan; regen pasif di luar Ch 1 diperlambat agar mematikan senter jadi keputusan taktis
	if flashlight_on:
		var led_mult: float = 0.65 if QuestManager.has_upgrade("upg_led_module") else 1.0
		flashlight_battery = maxf(0.0, flashlight_battery - delta * 0.32 * drain_mult * led_mult)
		if flashlight_battery <= 0.0:
			flashlight_on = false
			push_notification("Senter Mati", "Baterai senter habis! Matikan sejenak untuk memulihkan daya darurat.", 3.5)
	else:
		var regen_rate: float = 0.14 if current_chapter == ChapterId.CHAPTER_1 else 0.045
		if difficulty == Difficulty.STORY:
			regen_rate *= 1.25
		elif difficulty == Difficulty.NIGHTMARE:
			regen_rate *= 0.80
		if QuestManager.has_upgrade("upg_powerbank"):
			regen_rate *= 2.0
		flashlight_battery = minf(100.0, flashlight_battery + delta * regen_rate)

	if QuestManager.has_upgrade("upg_amulet_oil") and horror_tension > 0.25:
		horror_tension = maxf(0.25, horror_tension - delta * 0.008)

	_time_emit_accum += delta
	if _time_emit_accum >= 0.5:
		_time_emit_accum = 0.0
		sync_world_phase()
		time_changed.emit(current_day, hour_of_day)

	_stats_emit_accum += delta
	if _stats_emit_accum >= 0.12:
		_stats_emit_accum = 0.0
		stats_changed.emit(health, stamina, hunger, flashlight_battery)


func _get_ch1_story_hour_cap() -> float:
	# Batas atas jam Bab 1 mengikuti progres cerita aktif; pergantian hari tetap hanya terjadi saat tidur di ranjang
	if ch2_returned_to_post:
		return 23.90
	match current_day:
		1:
			if QuestManager.ch1_day1_waited_night:
				return 23.90
			if QuestManager.ch1_day1_waited_dusk:
				return 19.25
			return 16.75
		2:
			return 23.90 if QuestManager.ch1_day2_waited_night else 16.75
		3:
			return 23.90 if QuestManager.ch1_day3_waited_d3_night else 16.75
		4:
			return 23.90 if QuestManager.ch1_day4_waited_rain else 16.75
		5:
			return 23.90 if QuestManager.ch1_day5_waited_rain else 16.75
		6:
			return 17.50
		_:
			return 23.90 if QuestManager.ch1_day3_waited_night else 16.75


func is_touch_mode() -> bool:
	if gamepad_active:
		return false
	return force_touch_controls or DisplayServer.is_touchscreen_available()


func get_active_joypad_id() -> int:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		active_joypad_id = -1
		return -1
	if active_joypad_id in pads:
		return active_joypad_id
	active_joypad_id = pads[0]
	return active_joypad_id


func notify_gamepad_activity(active: bool, device_id: int = -1) -> void:
	if active and device_id >= 0:
		active_joypad_id = device_id
	if gamepad_active == active:
		return
	gamepad_active = active
	gamepad_mode_changed.emit(active)


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		notify_gamepad_activity(true, device)
	else:
		var pads: Array[int] = Input.get_connected_joypads()
		if pads.is_empty():
			active_joypad_id = -1
			notify_gamepad_activity(false)
		elif active_joypad_id == device:
			active_joypad_id = pads[0]


func _register_gamepad_bindings() -> void:
	var axis_map: Array[Array] = [
		["move_left", JOY_AXIS_LEFT_X, -1.0],
		["move_right", JOY_AXIS_LEFT_X, 1.0],
		["move_forward", JOY_AXIS_LEFT_Y, -1.0],
		["move_back", JOY_AXIS_LEFT_Y, 1.0],
	]
	for item: Array in axis_map:
		var act: StringName = StringName(item[0])
		if not InputMap.has_action(act):
			continue
		var axis_id: JoyAxis = item[1] as JoyAxis
		var axis_val: float = float(item[2])
		var exists: bool = false
		for ev: InputEvent in InputMap.action_get_events(act):
			if ev is InputEventJoypadMotion:
				var jm: InputEventJoypadMotion = ev as InputEventJoypadMotion
				if jm.axis == axis_id and signf(jm.axis_value) == signf(axis_val):
					exists = true
					break
		if not exists:
			var new_jm: InputEventJoypadMotion = InputEventJoypadMotion.new()
			new_jm.axis = axis_id
			new_jm.axis_value = axis_val
			InputMap.action_add_event(act, new_jm)
	var btn_map: Array[Array] = [
		["interact", JOY_BUTTON_A],
		["flashlight", JOY_BUTTON_Y],
		["use_item", JOY_BUTTON_X],
		["sprint", JOY_BUTTON_LEFT_STICK],
		["sprint", JOY_BUTTON_LEFT_SHOULDER],
		["pause", JOY_BUTTON_START],
		["toggle_quest", JOY_BUTTON_BACK],
	]
	for b_item: Array in btn_map:
		var act_b: StringName = StringName(b_item[0])
		if not InputMap.has_action(act_b):
			continue
		var btn_id: JoyButton = b_item[1] as JoyButton
		var b_exists: bool = false
		for ev2: InputEvent in InputMap.action_get_events(act_b):
			if ev2 is InputEventJoypadButton and (ev2 as InputEventJoypadButton).button_index == btn_id:
				b_exists = true
				break
		if not b_exists:
			var new_jb: InputEventJoypadButton = InputEventJoypadButton.new()
			new_jb.button_index = btn_id
			InputMap.action_add_event(act_b, new_jb)
	# Pastikan aksi navigasi UI bawaan Godot juga selalu merespons D-Pad, Left Stick, A (Accept), dan B (Cancel)
	var ui_btn_map: Array[Array] = [
		["ui_accept", JOY_BUTTON_A],
		["ui_cancel", JOY_BUTTON_B],
		["ui_up", JOY_BUTTON_DPAD_UP],
		["ui_down", JOY_BUTTON_DPAD_DOWN],
		["ui_left", JOY_BUTTON_DPAD_LEFT],
		["ui_right", JOY_BUTTON_DPAD_RIGHT],
	]
	for u_item: Array in ui_btn_map:
		var u_act: StringName = StringName(u_item[0])
		if not InputMap.has_action(u_act):
			continue
		var u_btn: JoyButton = u_item[1] as JoyButton
		var u_exists: bool = false
		for u_ev: InputEvent in InputMap.action_get_events(u_act):
			if u_ev is InputEventJoypadButton and (u_ev as InputEventJoypadButton).button_index == u_btn:
				u_exists = true
				break
		if not u_exists:
			var u_jb: InputEventJoypadButton = InputEventJoypadButton.new()
			u_jb.button_index = u_btn
			InputMap.action_add_event(u_act, u_jb)
	var ui_axis_map: Array[Array] = [
		["ui_left", JOY_AXIS_LEFT_X, -1.0],
		["ui_right", JOY_AXIS_LEFT_X, 1.0],
		["ui_up", JOY_AXIS_LEFT_Y, -1.0],
		["ui_down", JOY_AXIS_LEFT_Y, 1.0],
	]
	for ua_item: Array in ui_axis_map:
		var ua_act: StringName = StringName(ua_item[0])
		if not InputMap.has_action(ua_act):
			continue
		InputMap.action_set_deadzone(ua_act, 0.5)
		var ua_axis: JoyAxis = ua_item[1] as JoyAxis
		var ua_val: float = float(ua_item[2])
		var ua_exists: bool = false
		for ua_ev: InputEvent in InputMap.action_get_events(ua_act):
			if ua_ev is InputEventJoypadMotion:
				var ua_jm: InputEventJoypadMotion = ua_ev as InputEventJoypadMotion
				if ua_jm.axis == ua_axis and signf(ua_jm.axis_value) == signf(ua_val):
					ua_exists = true
					break
		if not ua_exists:
			var new_ua: InputEventJoypadMotion = InputEventJoypadMotion.new()
			new_ua.axis = ua_axis
			new_ua.axis_value = ua_val
			InputMap.action_add_event(ua_act, new_ua)


func get_night_factor() -> float:
	if current_chapter == ChapterId.CHAPTER_2:
		if ch2_day_patrol_mode:
			return 0.0 # Patroli Polhut siang hari di Hutan Larangan: terang alami tanpa horor
		return 0.88 # Hutan Larangan malam berkabut pekat
	if current_chapter == ChapterId.CHAPTER_2B:
		return 0.86 # Jalur Jurang Kabut malam berkabut pekat
	if hour_of_day >= 19.0 or hour_of_day < 5.0:
		return 1.0
	if hour_of_day >= 17.0:
		return clampf((hour_of_day - 17.0) / 2.0, 0.0, 1.0)
	if hour_of_day < 7.0:
		return clampf(1.0 - (hour_of_day - 5.0) / 2.0, 0.0, 1.0)
	return 0.0


func is_peaceful_daytime() -> bool:
	if current_chapter == ChapterId.CHAPTER_2 and ch2_day_patrol_mode:
		return true
	if current_chapter == ChapterId.CHAPTER_1 and get_night_factor() < 0.35 and world_phase != WorldPhase.SILENT:
		return true
	return false


func sync_world_phase() -> WorldPhase:
	var target_phase: WorldPhase = WorldPhase.ALIVE
	if current_chapter == ChapterId.CHAPTER_2 and ch2_day_patrol_mode:
		target_phase = WorldPhase.ALIVE
	elif current_chapter == ChapterId.CHAPTER_1:
		if current_day >= 7:
			target_phase = WorldPhase.SILENT
		elif current_day == 6 or (current_day == 5 and hour_of_day >= 19.0):
			target_phase = WorldPhase.UNEASY
		else:
			target_phase = WorldPhase.ALIVE
	elif current_chapter == ChapterId.CHAPTER_2 or current_chapter == ChapterId.CHAPTER_2B:
		target_phase = WorldPhase.UNEASY
	else:
		target_phase = WorldPhase.SILENT
	if target_phase != world_phase:
		world_phase = target_phase
		world_phase_changed.emit(world_phase)
	return world_phase


func get_formatted_clock() -> String:
	var h: int = int(floorf(hour_of_day)) % 24
	var m: int = int(floorf((hour_of_day - floorf(hour_of_day)) * 60.0)) % 60
	var day_word: String = "DAY" if Loc.get_active_language() == "en" else "HARI"
	return "%s %d | %02d:%02d" % [day_word, current_day, h, m]


func register_runtime_capture(cb: Callable) -> void:
	_runtime_capture_cb = cb


func consume_pending_loaded_snapshot() -> Dictionary:
	var snap: Dictionary = pending_loaded_snapshot
	pending_loaded_snapshot = {}
	return snap


func get_save_slots() -> Array[Dictionary]:
	return SaveSystemHelper.get_all_slot_summaries()


func delete_save_slot(slot: int) -> bool:
	var ok: bool = SaveSystemHelper.delete_slot(slot)
	if ok and active_save_slot == slot:
		active_save_slot = SaveSystemHelper.get_most_recent_slot()
	return ok


func get_difficulty_label(diff: int = -1) -> String:
	var d: int = int(difficulty) if diff < 0 else clampi(diff, 0, 2)
	match d:
		Difficulty.STORY:
			return Loc.t("diff_story_name", "Cerita")
		Difficulty.NIGHTMARE:
			return Loc.t("diff_nightmare_name", "Mimpi Buruk")
		_:
			return Loc.t("diff_normal_name", "Bertahan")


func set_language_mode(mode: String, emit_and_save: bool = true) -> void:
	var active: String = Loc.apply_language_mode(mode)
	language_mode = Loc.get_language_mode()
	if emit_and_save:
		save_graphics_settings()
		language_changed.emit(active)


func get_difficulty_damage_multiplier() -> float:
	match difficulty:
		Difficulty.STORY:
			return 0.65
		Difficulty.NIGHTMARE:
			return 1.35
		_:
			return 1.0


func get_difficulty_drain_multiplier() -> float:
	match difficulty:
		Difficulty.STORY:
			return 0.70
		Difficulty.NIGHTMARE:
			return 1.35
		_:
			return 1.0


func get_difficulty_enemy_speed_multiplier() -> float:
	match difficulty:
		Difficulty.STORY:
			return 0.86
		Difficulty.NIGHTMARE:
			return 1.16
		_:
			return 1.0


func get_difficulty_ai_detection_multiplier() -> float:
	match difficulty:
		Difficulty.STORY:
			return 0.80
		Difficulty.NIGHTMARE:
			return 1.25
		_:
			return 1.0


func get_difficulty_qte_bonus_seconds() -> float:
	match difficulty:
		Difficulty.STORY:
			return 0.55
		Difficulty.NIGHTMARE:
			return -0.20
		_:
			return 0.0


func start_new_game(play_intro: bool = true, initial_chapter: ChapterId = ChapterId.CHAPTER_1, slot: int = -1, chosen_difficulty: int = -1, initial_sub_zone: int = 0) -> void:
	if SaveSystemHelper.is_valid_slot(slot):
		active_save_slot = slot
	if chosen_difficulty >= 0 and chosen_difficulty <= 2:
		difficulty = chosen_difficulty as Difficulty
	pending_loaded_snapshot.clear()
	is_loading_save = false
	AchievementManager.reset_run_stats(initial_chapter != ChapterId.CHAPTER_1)
	health = 100.0
	stamina = 100.0
	hunger = 100.0
	flashlight_battery = 100.0
	flashlight_on = false
	is_holding_breath = false
	is_hiding = false
	breath_ratio = 1.0
	current_day = 1
	hour_of_day = 13.00
	horror_tension = 0.25
	god_mode_enabled = false
	current_chapter = initial_chapter
	ch1_sub_zone = Ch1SubZone.POS_SEKTOR_IV
	ch3_sub_zone = Ch3SubZone.DUKUH_SELA_HUB
	ch3_return_from_subzone = 0
	ch4_sub_zone = Ch4SubZone.STASIUN_HUB
	ch4_return_from_subzone = 0
	ch5_sub_zone = Ch5SubZone.POS_INDUK_HUB
	ch5_return_from_subzone = 0
	ch6_sub_zone = Ch6SubZone.RAWA_HUB
	ch6_return_from_subzone = 0
	ch7_sub_zone = Ch7SubZone.INTI_HUB
	ch7_return_from_subzone = 0
	ch1_trail_from_kalirejo = false
	ch1_return_at_north_gate = false
	ch1_return_from_shortcut = false
	ch2_returned_to_post = false
	ch2_return_from_zone = ForestZone.LOOP_FOREST
	world_phase = WorldPhase.ALIVE
	ch2_day_patrol_mode = false
	ending_type = ""
	_segment_fail_counts.clear()
	ch3_choice = ""
	ch4_ally_saved = false
	ch5_hendra_fate = ""
	ch5_archive_1966_found = false
	ch6_patok_broken = 0
	ch6_patok_reinforced = 0
	reset_forest_loop_state()
	if initial_sub_zone > 0:
		match initial_chapter:
			ChapterId.CHAPTER_1:
				ch1_sub_zone = initial_sub_zone as Ch1SubZone
			ChapterId.CHAPTER_2:
				ch2_zone = initial_sub_zone as ForestZone
			ChapterId.CHAPTER_3:
				ch3_sub_zone = initial_sub_zone as Ch3SubZone
			ChapterId.CHAPTER_4:
				ch4_sub_zone = initial_sub_zone as Ch4SubZone
			ChapterId.CHAPTER_5:
				ch5_sub_zone = initial_sub_zone as Ch5SubZone
			ChapterId.CHAPTER_6:
				ch6_sub_zone = initial_sub_zone as Ch6SubZone
			ChapterId.CHAPTER_7:
				ch7_sub_zone = initial_sub_zone as Ch7SubZone
	intro_cutscene_pending = play_intro and initial_chapter == ChapterId.CHAPTER_1
	QuestManager.reset_all()
	if int(initial_chapter) >= 2:
		QuestManager.seed_debug_prerequisites_for(initial_chapter)
		var is_ch2b_init: bool = (initial_chapter == ChapterId.CHAPTER_2B)
		if (not is_ch2b_init) and int(initial_chapter) >= 4:
			ch3_choice = "save_villagers"
		if (not is_ch2b_init) and int(initial_chapter) >= 5:
			ch4_ally_saved = true
		if (not is_ch2b_init) and int(initial_chapter) >= 6:
			ch5_archive_1966_found = true
			ch5_hendra_fate = "redeemed"
		if (not is_ch2b_init) and int(initial_chapter) >= 7:
			ch6_patok_broken = 2
			ch6_patok_reinforced = 1
		match initial_chapter:
			ChapterId.CHAPTER_2:
				current_day = 7
				hour_of_day = 21.45
				horror_tension = 0.72
			ChapterId.CHAPTER_2B:
				current_day = 7
				hour_of_day = 22.10
				horror_tension = 0.68
			ChapterId.CHAPTER_3:
				current_day = 7
				hour_of_day = 23.15
				horror_tension = 0.72
			ChapterId.CHAPTER_4:
				current_day = 8
				hour_of_day = 0.40
				horror_tension = 0.78
			ChapterId.CHAPTER_5:
				current_day = 8
				hour_of_day = 2.10
				horror_tension = 0.80
			ChapterId.CHAPTER_6:
				current_day = 8
				hour_of_day = 3.25
				horror_tension = 0.85
			ChapterId.CHAPTER_7:
				current_day = 8
				hour_of_day = 4.15
				horror_tension = 0.92
	sync_world_phase()
	set_state(GameState.PLAYING)
	chapter_changed.emit(current_chapter)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	time_changed.emit(current_day, hour_of_day)
	QuestManager.quest_updated.emit()
	save_game()
	if initial_chapter == ChapterId.CHAPTER_2 and ch2_zone == ForestZone.LOOP_FOREST:
		cutscene_requested.emit("enter_forest")
	elif initial_chapter == ChapterId.CHAPTER_3:
		push_notification("Bab 3 - Dukuh Sela", "Selidiki rumah-rumah kosong untuk menemukan 3 petunjuk warga.", 3.5)
	elif initial_chapter == ChapterId.CHAPTER_4:
		push_notification("Bab 4 - Stasiun Loko Tua", "Kalian lolos dari kejaran. Koordinasi dengan Sari, Jaka, dan Pak Darma di dekat Depo Loko Tua, lalu cari jalan keluar lewat terowongan utara.", 6.5)
	elif initial_chapter == ChapterId.CHAPTER_5:
		push_notification("Bab 5 - Pos Induk", "Masuki Pos Induk Kehutanan dan telusuri sumber suara statis radio.", 3.5)
	elif initial_chapter == ChapterId.CHAPTER_6:
		push_notification("Bab 6 - Rawa Paku Bumi", "Periksa tiga patok keramat di tengah rawa berkabut.", 3.5)


func continue_saved_game() -> bool:
	if not has_save_file():
		return false
	return load_game_from_slot(SaveSystemHelper.get_most_recent_slot())


func load_game_from_slot(slot: int) -> bool:
	if not SaveSystemHelper.is_valid_slot(slot):
		return false
	var data: Dictionary = SaveSystemHelper.load_slot(slot)
	if data.is_empty():
		return false

	active_save_slot = slot
	is_loading_save = true
	var diff_raw: int = clampi(int(data.get("difficulty", int(Difficulty.NORMAL))), 0, 2)
	difficulty = diff_raw as Difficulty
	health = clampf(float(data.get("health", 100.0)), 1.0, 100.0)
	stamina = clampf(float(data.get("stamina", 100.0)), 0.0, 100.0)
	hunger = clampf(float(data.get("hunger", 100.0)), 0.0, 100.0)
	flashlight_battery = clampf(float(data.get("battery", 100.0)), 0.0, 100.0)
	flashlight_on = bool(data.get("flashlight_on", false))
	horror_tension = clampf(float(data.get("horror_tension", 0.25)), 0.0, 1.0)
	current_day = maxi(1, int(data.get("day", 1)))
	hour_of_day = clampf(float(data.get("hour", 13.00)), 0.0, 23.95)
	var ch_val: int = clampi(int(data.get("chapter", 1)), 1, 8)
	match ch_val:
		2:
			current_chapter = ChapterId.CHAPTER_2
		3:
			current_chapter = ChapterId.CHAPTER_3
		4:
			current_chapter = ChapterId.CHAPTER_4
		5:
			current_chapter = ChapterId.CHAPTER_5
		6:
			current_chapter = ChapterId.CHAPTER_6
		7:
			current_chapter = ChapterId.CHAPTER_7
		8:
			current_chapter = ChapterId.CHAPTER_2B
		_:
			current_chapter = ChapterId.CHAPTER_1
	match clampi(int(data.get("ch1_sub_zone", 0)), 0, 3):
		1:
			ch1_sub_zone = Ch1SubZone.DESA_PENYANGGA
		2:
			ch1_sub_zone = Ch1SubZone.KANTOR_DINAS
		3:
			ch1_sub_zone = Ch1SubZone.JALUR_SETAPAK_KALIREJO
		_:
			ch1_sub_zone = Ch1SubZone.POS_SEKTOR_IV
	match clampi(int(data.get("ch3_sub_zone", 0)), 0, 3):
		1:
			ch3_sub_zone = Ch3SubZone.LADANG_TEMBAKAU
		2:
			ch3_sub_zone = Ch3SubZone.PEMAKAMAN_SENDANG
		3:
			ch3_sub_zone = Ch3SubZone.POS_LERENG_SELATAN
		_:
			ch3_sub_zone = Ch3SubZone.DUKUH_SELA_HUB
	ch3_return_from_subzone = 0
	match clampi(int(data.get("ch4_sub_zone", 0)), 0, 3):
		1:
			ch4_sub_zone = Ch4SubZone.JALUR_GERBONG
		2:
			ch4_sub_zone = Ch4SubZone.MENARA_SINYAL
		3:
			ch4_sub_zone = Ch4SubZone.BENGKEL_LOKO
		_:
			ch4_sub_zone = Ch4SubZone.STASIUN_HUB
	ch4_return_from_subzone = 0
	match clampi(int(data.get("ch5_sub_zone", 0)), 0, 3):
		1:
			ch5_sub_zone = Ch5SubZone.RUMAH_GENSET
		2:
			ch5_sub_zone = Ch5SubZone.MENARA_RADIO
		3:
			ch5_sub_zone = Ch5SubZone.GARASI_INSINERATOR
		_:
			ch5_sub_zone = Ch5SubZone.POS_INDUK_HUB
	ch5_return_from_subzone = 0
	match clampi(int(data.get("ch6_sub_zone", 0)), 0, 3):
		1:
			ch6_sub_zone = Ch6SubZone.PERKEMAHAN_1996
		2:
			ch6_sub_zone = Ch6SubZone.DERMAGA_TENGGELAM
		3:
			ch6_sub_zone = Ch6SubZone.SUMUR_TUA
		_:
			ch6_sub_zone = Ch6SubZone.RAWA_HUB
	ch6_return_from_subzone = 0
	match clampi(int(data.get("ch7_sub_zone", 0)), 0, 3):
		1:
			ch7_sub_zone = Ch7SubZone.AKAR_BERINGIN
		2:
			ch7_sub_zone = Ch7SubZone.BALE_GAMELAN
		3:
			ch7_sub_zone = Ch7SubZone.PETILASAN_SESEPUH
		_:
			ch7_sub_zone = Ch7SubZone.INTI_HUB
	ch7_return_from_subzone = 0
	ch1_trail_from_kalirejo = false
	ch1_return_at_north_gate = false
	ch1_return_from_shortcut = false
	match clampi(int(data.get("ch2_zone", 0)), 0, 3):
		1:
			ch2_zone = ForestZone.JURANG_AKAR
		2:
			ch2_zone = ForestZone.RAWA_KABUT
		3:
			ch2_zone = ForestZone.RIMBA_PEMBALAK
		_:
			ch2_zone = ForestZone.LOOP_FOREST
	ch2_loop_count = int(data.get("ch2_loop_count", 0))
	ch2_loop_target = int(data.get("ch2_loop_target", 3))
	ch2_locked_branch = str(data.get("ch2_locked_branch", ""))
	ch2_loop_seed = int(data.get("ch2_loop_seed", 0))
	ch2_visited_biomes.clear()
	var vis_raw: Variant = data.get("ch2_visited_biomes", [])
	if vis_raw is Array:
		for v: Variant in vis_raw:
			var iv: int = int(v)
			if iv >= 1 and iv <= 3 and not ch2_visited_biomes.has(iv):
				ch2_visited_biomes.append(iv)
	ch2_cave_biome = int(data.get("ch2_cave_biome", 0))
	ch2_returned_to_post = bool(data.get("ch2_returned_to_post", false))
	world_phase = clampi(int(data.get("world_phase", int(WorldPhase.ALIVE))), 0, 2) as WorldPhase
	sync_world_phase()
	ch2_day_patrol_mode = bool(data.get("ch2_day_patrol_mode", false))
	if current_chapter == ChapterId.CHAPTER_2 and ch2_day_patrol_mode:
		if hour_of_day < 8.5 or hour_of_day > 16.0:
			hour_of_day = 11.5
		horror_tension = 0.0
	ending_type = str(data.get("ending_type", ""))
	ch3_choice = str(data.get("ch3_choice", ""))
	ch4_ally_saved = bool(data.get("ch4_ally_saved", false))
	ch5_hendra_fate = str(data.get("ch5_hendra_fate", ""))
	ch5_archive_1966_found = bool(data.get("ch5_archive_1966_found", false))
	ch6_patok_broken = clampi(int(data.get("ch6_patok_broken", 0)), 0, 3)
	ch6_patok_reinforced = clampi(int(data.get("ch6_patok_reinforced", 0)), 0, 3)
	intro_cutscene_pending = false
	QuestManager.reset_all()
	if data.has("quests") and data["quests"] is Dictionary:
		QuestManager.deserialize(data["quests"])
	sync_ch2_biome_progression()

	pending_loaded_snapshot = {
		"slot": slot,
		"player_state": data.get("player_state", {}) if data.get("player_state", null) is Dictionary else {},
		"world_state": data.get("world_state", {}) if data.get("world_state", null) is Dictionary else {},
	}

	QuestManager.quest_updated.emit()
	set_state(GameState.PLAYING)
	chapter_changed.emit(current_chapter)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	time_changed.emit(current_day, hour_of_day)
	is_loading_save = false
	return true


func has_save_file() -> bool:
	return SaveSystemHelper.has_any_save()


func save_game() -> void:
	save_game_to_slot(active_save_slot)


func save_game_to_slot(slot: int = -1) -> bool:
	if state == GameState.MAIN_MENU:
		return false
	var target_slot: int = slot if SaveSystemHelper.is_valid_slot(slot) else active_save_slot
	if not SaveSystemHelper.is_valid_slot(target_slot):
		target_slot = 1
	active_save_slot = target_slot

	var runtime_snap: Dictionary = {}
	sync_profile_evidence_from_run()
	if _runtime_capture_cb.is_valid():
		var captured: Variant = _runtime_capture_cb.call()
		if captured is Dictionary:
			runtime_snap = captured

	var p_state: Dictionary = runtime_snap.get("player_state", {}) if runtime_snap.get("player_state", null) is Dictionary else {}
	var w_state: Dictionary = runtime_snap.get("world_state", {}) if runtime_snap.get("world_state", null) is Dictionary else {}
	var loc_label: String = str(runtime_snap.get("location_label", SaveSystemHelper.format_chapter_label(int(current_chapter))))

	var payload: Dictionary = {
		"difficulty": int(difficulty),
		"health": health,
		"stamina": stamina,
		"hunger": hunger,
		"battery": flashlight_battery,
		"flashlight_on": flashlight_on,
		"horror_tension": horror_tension,
		"day": current_day,
		"hour": hour_of_day,
		"chapter": int(current_chapter),
		"ch1_sub_zone": int(ch1_sub_zone),
		"ch3_sub_zone": int(ch3_sub_zone),
		"ch4_sub_zone": int(ch4_sub_zone),
		"ch5_sub_zone": int(ch5_sub_zone),
		"ch6_sub_zone": int(ch6_sub_zone),
		"ch7_sub_zone": int(ch7_sub_zone),
		"ch2_zone": int(ch2_zone),
		"ch2_loop_count": ch2_loop_count,
		"ch2_loop_target": ch2_loop_target,
		"ch2_locked_branch": ch2_locked_branch,
		"ch2_loop_seed": ch2_loop_seed,
		"ch2_visited_biomes": ch2_visited_biomes,
		"ch2_cave_biome": ch2_cave_biome,
		"ch2_returned_to_post": ch2_returned_to_post,
		"world_phase": int(world_phase),
		"ch2_day_patrol_mode": ch2_day_patrol_mode,
		"ending_type": ending_type,
		"ch3_choice": ch3_choice,
		"ch4_ally_saved": ch4_ally_saved,
		"ch5_hendra_fate": ch5_hendra_fate,
		"ch5_archive_1966_found": ch5_archive_1966_found,
		"ch6_patok_broken": clampi(ch6_patok_broken, 0, 3),
		"ch6_patok_reinforced": clampi(ch6_patok_reinforced, 0, 3),
		"quests": QuestManager.serialize(),
		"player_state": p_state,
		"world_state": w_state,
		"meta": {
			"chapter_title": "Bab 1 - Patroli Hutan Larangan" if (current_chapter == ChapterId.CHAPTER_2 and ch2_day_patrol_mode) else SaveSystemHelper.format_chapter_label(int(current_chapter)),
			"clock_str": SaveSystemHelper.format_clock_str(current_day, hour_of_day),
			"location_label": loc_label,
			"saved_at": SaveSystemHelper.format_timestamp_now(),
			"difficulty": int(difficulty),
			"difficulty_label": get_difficulty_label(),
		},
	}
	var saved_ok: bool = SaveSystemHelper.save_slot(target_slot, payload)
	if saved_ok:
		autosave_triggered.emit("PROGRES TERSIMPAN")
	return saved_ok


func set_state(new_state: GameState) -> void:
	state = new_state
	get_tree().paused = (state == GameState.PAUSED)
	state_changed.emit(state)
	if state == GameState.PLAYING and not is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func transition_to_chapter(new_chapter: ChapterId) -> void:
	current_chapter = new_chapter
	_segment_fail_counts.clear()
	if int(new_chapter) >= 3:
		ch2_returned_to_post = false
		ch2_return_from_zone = ForestZone.LOOP_FOREST
		ch2_day_patrol_mode = false
	match new_chapter:
		ChapterId.CHAPTER_2:
			if ch2_day_patrol_mode:
				hour_of_day = clampf(hour_of_day, 9.5, 14.5)
				horror_tension = 0.0
			else:
				hour_of_day = 21.30
				horror_tension = 0.72
			reset_forest_loop_state()
		ChapterId.CHAPTER_2B:
			hour_of_day = 22.10
			horror_tension = 0.68
		ChapterId.CHAPTER_3:
			ch3_sub_zone = Ch3SubZone.DUKUH_SELA_HUB
			ch3_return_from_subzone = 0
			hour_of_day = 22.15
			horror_tension = 0.72
		ChapterId.CHAPTER_4:
			ch4_sub_zone = Ch4SubZone.STASIUN_HUB
			ch4_return_from_subzone = 0
			hour_of_day = 23.10
			horror_tension = 0.78
		ChapterId.CHAPTER_5:
			ch5_sub_zone = Ch5SubZone.POS_INDUK_HUB
			ch5_return_from_subzone = 0
			hour_of_day = 1.15
			horror_tension = 0.80
		ChapterId.CHAPTER_6:
			ch6_sub_zone = Ch6SubZone.RAWA_HUB
			ch6_return_from_subzone = 0
			hour_of_day = 2.40
			horror_tension = 0.85
		ChapterId.CHAPTER_7:
			ch7_sub_zone = Ch7SubZone.INTI_HUB
			ch7_return_from_subzone = 0
			hour_of_day = 3.50
			horror_tension = 0.92
	sync_world_phase()
	chapter_changed.emit(current_chapter)
	time_changed.emit(current_day, hour_of_day)
	QuestManager.quest_updated.emit()
	save_game()
	match new_chapter:
		ChapterId.CHAPTER_2:
			cutscene_requested.emit("enter_forest")
		ChapterId.CHAPTER_2B:
			push_notification("Bab 2B - Jalur Jurang Kabut", "Ikuti Peta Dukuh Sela yang tersimpan di Arsip Foto HP. Seberangi jembatan gantung di atas jurang.", 6.0)
		ChapterId.CHAPTER_3:
			push_notification("Bab 3 - Dukuh Sela", "Selidiki rumah-rumah kosong untuk menemukan 3 petunjuk warga.", 3.5)
		ChapterId.CHAPTER_4:
			var ch4_msg: String = "Kalian lolos dari kejaran. Koordinasi dengan Sari, Jaka, dan Pak Darma di dekat Depo Loko Tua, lalu cari jalan keluar lewat terowongan utara."
			push_notification("Bab 4 - Stasiun Loko Tua", ch4_msg, 6.5)
		ChapterId.CHAPTER_5:
			push_notification("Bab 5 - Pos Induk", "Masuki Pos Induk Kehutanan dan telusuri sumber suara statis radio.", 3.5)
		ChapterId.CHAPTER_6:
			push_notification("Bab 6 - Rawa Paku Bumi", "Periksa tiga patok keramat di tengah rawa berkabut.", 3.5)
		ChapterId.CHAPTER_7:
			push_notification("Bab 7 - Jantung Wono Peteng", "Semua jejak dan keputusanmu bermuara di sini. Hadapi kebenaran terakhir.", 6.5)


func return_to_post_after_ch2() -> void:
	ch2_returned_to_post = true
	ch2_day_patrol_mode = false
	ch1_sub_zone = Ch1SubZone.POS_SEKTOR_IV
	current_chapter = ChapterId.CHAPTER_1
	hour_of_day = 4.45
	horror_tension = 0.55
	sync_world_phase()
	chapter_changed.emit(current_chapter)
	time_changed.emit(current_day, hour_of_day)
	save_game()
	cutscene_requested.emit("return_post")


func set_paused(paused: bool) -> void:
	if state != GameState.PLAYING and state != GameState.PAUSED:
		return
	if paused:
		Engine.time_scale = 1.0
	set_state(GameState.PAUSED if paused else GameState.PLAYING)


func return_to_main_menu() -> void:
	Engine.time_scale = 1.0
	intro_cutscene_pending = false
	AudioManager.stop_voice()
	AudioManager.stop_bio_audio()
	save_game()
	set_state(GameState.MAIN_MENU)


func trigger_ending() -> void:
	trigger_ending_with_type("desa_sela")


func is_ch7_true_ending_unlocked() -> bool:
	return ch6_patok_broken >= 2 and ch5_archive_1966_found


func is_ch7_coverup_ending_unlocked() -> bool:
	return ch6_patok_reinforced >= 2 or ch3_choice == "chase_hendra"


func trigger_ending_with_type(etype: String) -> void:
	# Instant ending pasca-Chapter 2 (bad_report) dan ending di Chapter 3 dinonaktifkan — arahkan ke alur 7 Chapter!
	if current_chapter == ChapterId.CHAPTER_1 and ch2_returned_to_post:
		push_notification("Laporan Mencurigakan", "Sinyal Pak Hendra terputus statis. Bima tetap harus berangkat ke Dukuh Sela!", 5.0)
		transition_to_chapter(ChapterId.CHAPTER_3)
		return
	if current_chapter == ChapterId.CHAPTER_3:
		push_notification("Konflik Belum Berakhir", "Gerbang Segel Utara retak — cerita berlanjut ke Chapter 4!", 4.5)
		return
	ending_type = etype
	sync_profile_evidence_from_run()
	record_ending_unlocked(etype)
	AchievementManager.on_game_completed(etype)
	match etype:
		"break_pact":
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_ending_true.ogg", -1.5, "res://assets/audio/voices/voice_bima_ending_desa_sela.ogg")
		"replace_keeper":
			AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -4.0, 0.0)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_ending_keeper.ogg", -1.5, "res://assets/audio/voices/voice_bima_ending_desa_sela.ogg")
		"cover_up":
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_ending_coverup.ogg", -1.5, "res://assets/audio/voices/voice_bima_ending_report.ogg")
		"wono_peteng_rises":
			AudioManager.play_sfx("res://assets/audio/sfx/jumpscare_guardian_ch2.ogg", -2.5, 0.02)
			AudioManager.play_voice("res://assets/audio/voices/voice_ch7_ending_bad.ogg", -1.5, "res://assets/audio/voices/voice_bima_ending_report.ogg")
		"bad_report":
			AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.03)
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ending_report.ogg")
		_:
			AudioManager.play_voice("res://assets/audio/voices/voice_bima_ending_desa_sela.ogg")
	save_game()
	set_state(GameState.ENDING)


func trigger_haptic(duration_ms: int, amplitude: float = -1.0) -> void:
	if not haptic_enabled or duration_ms <= 0:
		return
	if OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("mobile"):
		Input.vibrate_handheld(clampi(duration_ms, 10, 400), amplitude)


var _death_respawn_pending: bool = false


func apply_damage(amount: float, reason: String) -> void:
	if state != GameState.PLAYING or god_mode_enabled or _death_respawn_pending:
		return
	var scaled_amount: float = maxf(1.0, amount * get_difficulty_damage_multiplier())
	health = maxf(0.0, health - scaled_amount)
	AchievementManager.record_damage(scaled_amount)
	trigger_haptic(int(clampf(scaled_amount * 3.5, 45.0, 140.0)), 0.85)
	horror_pulse.emit(clampf(scaled_amount / 25.0, 0.35, 1.0))
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	var is_fatal: bool = health <= 0.0
	player_damaged.emit(scaled_amount, is_fatal, reason)
	if is_fatal:
		if third_person_camera and get_tree() != null:
			_death_respawn_pending = true
			var death_reason: String = reason
			get_tree().create_timer(1.55).timeout.connect(func() -> void:
				_death_respawn_pending = false
				_finish_player_death(death_reason)
			)
		else:
			_finish_player_death(reason)


func _finish_player_death(reason: String) -> void:
	if current_chapter == ChapterId.CHAPTER_7:
		push_notification("Wono Peteng Bangkit", "%s - Bima tumbang di hadapan Sang Penunggu!" % reason, 5.5)
		trigger_ending_with_type("wono_peteng_rises")
		return
	if difficulty == Difficulty.STORY:
		health = 85.0
	elif difficulty == Difficulty.NIGHTMARE:
		health = 55.0
	else:
		health = 70.0
	hunger = maxf(hunger, 50.0)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	push_notification("Pingsan di Hutan", "%s - Kamu tersadar kembali di titik aman." % reason, 5.0)
	chapter_changed.emit(current_chapter)


func get_configured_renderer_id() -> String:
	if FileAccess.file_exists(RENDERER_OVERRIDE_PATH):
		var cfg: ConfigFile = ConfigFile.new()
		if cfg.load(RENDERER_OVERRIDE_PATH) == OK:
			var v: String = str(cfg.get_value("rendering", "renderer/rendering_method.mobile", "gl_compatibility"))
			if v == "mobile":
				return "mobile"
	return "gl_compatibility"


func get_active_renderer_method() -> String:
	return RenderingServer.get_current_rendering_method()


func is_active_vulkan_renderer() -> bool:
	var m: String = get_active_renderer_method()
	return m == "mobile" or m == "forward_plus"


func get_renderer_short_label() -> String:
	var active_vk: bool = is_active_vulkan_renderer()
	var base: String = "VULKAN" if active_vk else "GLES3"
	var cfg_id: String = get_configured_renderer_id()
	if cfg_id == "mobile" and not active_vk:
		return "%s (target: VULKAN)" % base
	return base


func _ensure_vulkan_override_pacing() -> void:
	if not OS.has_feature("android"):
		return
	if FileAccess.file_exists(RENDERER_BOOT_GUARD_PATH):
		return
	if not FileAccess.file_exists(RENDERER_OVERRIDE_PATH):
		return
	var ov: ConfigFile = ConfigFile.new()
	if ov.load(RENDERER_OVERRIDE_PATH) != OK:
		return
	if str(ov.get_value("rendering", "renderer/rendering_method.mobile", "")) != "mobile":
		return
	var changed: bool = false
	if int(ov.get_value("application", "run/max_fps.mobile", 0)) != 60:
		ov.set_value("application", "run/max_fps.mobile", 60)
		changed = true
	if bool(ov.get_value("display", "window/frame_pacing/android/enable_frame_pacing", true)) != false:
		ov.set_value("display", "window/frame_pacing/android/enable_frame_pacing", false)
		changed = true
	if int(ov.get_value("display", "window/frame_pacing/android/swappy_mode", -1)) != 0:
		ov.set_value("display", "window/frame_pacing/android/swappy_mode", 0)
		changed = true
	if int(ov.get_value("display", "window/vsync/vsync_mode.mobile", -1)) != 0:
		ov.set_value("display", "window/vsync/vsync_mode.mobile", 0)
		changed = true
	if changed:
		ov.save(RENDERER_OVERRIDE_PATH)
		# Restart 1x agar engine boot ulang membaca override.cfg tanpa Swappy 30 FPS lock
		if get_tree() != null:
			OS.set_restart_on_exit(true)
			get_tree().quit()


func apply_renderer_override(target_id: String, restart_now: bool = true) -> void:
	var want_vulkan: bool = (target_id == "mobile")
	if want_vulkan:
		var ov: ConfigFile = ConfigFile.new()
		ov.set_value("rendering", "renderer/rendering_method", "mobile")
		ov.set_value("rendering", "renderer/rendering_method.mobile", "mobile")
		ov.set_value("rendering", "rendering_device/driver.android", "vulkan")
		ov.set_value("application", "run/max_fps.mobile", 60)
		ov.set_value("display", "window/frame_pacing/android/enable_frame_pacing", false)
		ov.set_value("display", "window/frame_pacing/android/swappy_mode", 0)
		ov.set_value("display", "window/vsync/vsync_mode.mobile", 0)
		ov.save(RENDERER_OVERRIDE_PATH)
		var guard: ConfigFile = ConfigFile.new()
		guard.set_value("guard", "pending_vulkan", true)
		guard.set_value("guard", "attempts", 0)
		guard.save(RENDERER_BOOT_GUARD_PATH)
	else:
		if FileAccess.file_exists(RENDERER_OVERRIDE_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_OVERRIDE_PATH))
		if FileAccess.file_exists(RENDERER_BOOT_GUARD_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_BOOT_GUARD_PATH))
	if restart_now and get_tree() != null:
		OS.set_restart_on_exit(true)
		get_tree().quit()


func _check_renderer_boot_guard() -> void:
	if FileAccess.file_exists(RENDERER_ROLLED_BACK_FLAG):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_ROLLED_BACK_FLAG))
		vulkan_rollback_notice = true
	if not FileAccess.file_exists(RENDERER_BOOT_GUARD_PATH):
		return
	var guard: ConfigFile = ConfigFile.new()
	if guard.load(RENDERER_BOOT_GUARD_PATH) != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_BOOT_GUARD_PATH))
		return
	var pending: bool = bool(guard.get_value("guard", "pending_vulkan", false))
	var attempts: int = int(guard.get_value("guard", "attempts", 0))
	if not pending:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_BOOT_GUARD_PATH))
		return
	if attempts >= 1:
		# Boot Vulkan sebelumnya crash sebelum stabil: auto-rollback ke GLES3
		if FileAccess.file_exists(RENDERER_OVERRIDE_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_OVERRIDE_PATH))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_BOOT_GUARD_PATH))
		var flag_f: FileAccess = FileAccess.open(RENDERER_ROLLED_BACK_FLAG, FileAccess.WRITE)
		if flag_f != null:
			flag_f.store_string("1")
			flag_f.close()
		vulkan_rollback_notice = true
		if is_active_vulkan_renderer() and get_tree() != null:
			OS.set_restart_on_exit(true)
			get_tree().quit()
		return
	# Tandai percobaan boot Vulkan sudah dimulai; hapus guard jika bertahan stabil 4 detik
	guard.set_value("guard", "attempts", attempts + 1)
	guard.save(RENDERER_BOOT_GUARD_PATH)
	if get_tree() != null:
		get_tree().create_timer(4.0).timeout.connect(func() -> void:
			if FileAccess.file_exists(RENDERER_BOOT_GUARD_PATH):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(RENDERER_BOOT_GUARD_PATH))
		)


func enable_god_mode() -> void:
	god_mode_enabled = true
	health = 100.0
	stamina = 100.0
	hunger = 100.0
	flashlight_battery = 100.0
	horror_tension = 0.15
	stats_changed.emit(health, stamina, hunger, flashlight_battery)


func heal_and_feed(hp_add: float, hunger_add: float, stamina_add: float, battery_add: float = 0.0, tension_reduce: float = 0.0) -> void:
	health = minf(100.0, health + hp_add)
	hunger = minf(100.0, hunger + hunger_add)
	stamina = minf(100.0, stamina + stamina_add)
	flashlight_battery = minf(100.0, flashlight_battery + battery_add)
	if tension_reduce > 0.0:
		horror_tension = maxf(0.08, horror_tension - tension_reduce)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)


func push_notification(title: String, body: String, duration: float = 4.5) -> void:
	notification_pushed.emit(title, body, duration)


func emit_noise(world_pos: Vector3, loudness: float, source_id: String = "") -> void:
	noise_emitted.emit(world_pos, loudness, source_id)


func record_segment_fail(seg_id: String) -> int:
	var prev: int = int(_segment_fail_counts.get(seg_id, 0)) + 1
	_segment_fail_counts[seg_id] = prev
	return prev


func reset_segment_fail(seg_id: String) -> void:
	if _segment_fail_counts.has(seg_id):
		_segment_fail_counts.erase(seg_id)


func get_qte_bonus_seconds(seg_id: String) -> float:
	var base_bonus: float = get_difficulty_qte_bonus_seconds()
	if difficulty == Difficulty.NIGHTMARE:
		return base_bonus
	var fails: int = int(_segment_fail_counts.get(seg_id, 0))
	if fails >= 3:
		return base_bonus + 0.70
	if fails >= 2:
		return base_bonus + 0.35
	return base_bonus


func get_enemy_speed_multiplier(seg_id: String) -> float:
	var diff_mult: float = get_difficulty_enemy_speed_multiplier()
	if difficulty == Difficulty.NIGHTMARE:
		return diff_mult
	var fails: int = int(_segment_fail_counts.get(seg_id, 0))
	if fails >= 3:
		return diff_mult * 0.85
	if fails >= 2:
		return diff_mult * 0.91
	return diff_mult


func reset_forest_loop_state() -> void:
	ch1_sub_zone = Ch1SubZone.POS_SEKTOR_IV
	ch2_zone = ForestZone.LOOP_FOREST
	ch2_loop_count = 0
	ch2_loop_target = randi_range(2, 3)
	ch2_locked_branch = ""
	ch2_loop_seed = 0
	ch2_visited_biomes.clear()
	ch2_cave_biome = 0


func sync_ch2_biome_progression() -> void:
	if current_chapter != ChapterId.CHAPTER_2 or ch2_day_patrol_mode:
		return
	var clean_visited: Array[int] = []
	for v: int in ch2_visited_biomes:
		if v >= 1 and v <= 3 and not clean_visited.has(v):
			clean_visited.append(v)
	ch2_visited_biomes = clean_visited

	if QuestManager.ch2_clue_jurang and not ch2_visited_biomes.has(int(ForestZone.JURANG_AKAR)):
		ch2_visited_biomes.append(int(ForestZone.JURANG_AKAR))
	if QuestManager.ch2_clue_rawa and not ch2_visited_biomes.has(int(ForestZone.RAWA_KABUT)):
		ch2_visited_biomes.append(int(ForestZone.RAWA_KABUT))
	if QuestManager.ch2_clue_pembalak and not ch2_visited_biomes.has(int(ForestZone.RIMBA_PEMBALAK)):
		ch2_visited_biomes.append(int(ForestZone.RIMBA_PEMBALAK))

	var cur_zone_int: int = int(ch2_zone)
	if cur_zone_int >= 1 and cur_zone_int <= 3 and not ch2_visited_biomes.has(cur_zone_int):
		ch2_visited_biomes.append(cur_zone_int)

	if ch2_cave_biome < 0 or ch2_cave_biome > 3:
		ch2_cave_biome = 0

	if ch2_visited_biomes.size() >= 3 and ch2_cave_biome == 0:
		if cur_zone_int >= 1 and cur_zone_int <= 3:
			ch2_cave_biome = cur_zone_int
		else:
			ch2_cave_biome = ch2_visited_biomes[ch2_visited_biomes.size() - 1]


func return_to_forest_crossroads() -> void:
	sync_ch2_biome_progression()
	ch2_return_from_zone = ch2_zone
	ch1_sub_zone = Ch1SubZone.POS_SEKTOR_IV
	ch2_zone = ForestZone.LOOP_FOREST
	ch2_loop_count = 0
	ch2_loop_target = 1 # Setelah bioma pertama, cukup 1 loop pendek agar eksplorasi bioma berikutnya tetap seru
	ch2_locked_branch = ""
	ch2_loop_seed += 1
	forest_zone_changed.emit(ch2_zone, ch2_loop_count)
	if ch2_day_patrol_mode:
		push_notification(
			"Persimpangan Hutan Larangan (Siang)",
			"Patok batas diperiksa: %d/3 bioma. Pilih cabang lain atau kembali ke Gerbang Selatan untuk pulang ke pos." % QuestManager.ch1_day3_biome_patoks.size(),
			5.5
		)
	else:
		push_notification(
			"Kembali ke Persimpangan Hutan",
			"Pilih jalur lain di persimpangan untuk melacak sisa petunjuk di bioma lain (%d/3 area ditemukan)." % ch2_visited_biomes.size(),
			5.5
		)
	save_game()


func get_forest_zone_name() -> String:
	match ch2_zone:
		ForestZone.JURANG_AKAR:
			return "Jurang Akar Keramat"
		ForestZone.RAWA_KABUT:
			return "Rawa Lembah Kabut"
		ForestZone.RIMBA_PEMBALAK:
			return "Rimba Pembalak"
		_:
			return "Hutan Larangan"


func _pick_target_biome_from_branch(branch: String) -> ForestZone:
	sync_ch2_biome_progression()
	# Jika semua 3 bioma sudah dikunjungi dan Buku Log Gua belum ditemukan, arahkan langsung ke bioma Gua Labirin
	if ch2_visited_biomes.size() >= 3 and ch2_cave_biome >= 1 and ch2_cave_biome <= 3 and not QuestManager.ch2_final_log_found:
		return ch2_cave_biome as ForestZone
	var desired: ForestZone = ForestZone.RAWA_KABUT
	match branch:
		"right":
			desired = ForestZone.JURANG_AKAR
		"straight":
			desired = ForestZone.RAWA_KABUT
		"left":
			desired = ForestZone.RIMBA_PEMBALAK
	# Jika bioma tujuan sudah pernah dikunjungi dan masih ada bioma lain yang belum dikunjungi, arahkan ke yang belum!
	if ch2_visited_biomes.has(int(desired)) and ch2_visited_biomes.size() < 3:
		for candidate: ForestZone in [ForestZone.RIMBA_PEMBALAK, ForestZone.JURANG_AKAR, ForestZone.RAWA_KABUT]:
			if not ch2_visited_biomes.has(int(candidate)):
				return candidate
	return desired


func choose_forest_branch(dir: String) -> void:
	if current_chapter != ChapterId.CHAPTER_2 or ch2_zone != ForestZone.LOOP_FOREST:
		return
	if ch2_day_patrol_mode:
		# Patroli siang Hari 3: TANPA mekanik tersesat/loop, langsung masuk ke bioma sesuai papan arah!
		match dir:
			"right":
				ch2_zone = ForestZone.JURANG_AKAR
			"straight":
				ch2_zone = ForestZone.RAWA_KABUT
			"left":
				ch2_zone = ForestZone.RIMBA_PEMBALAK
			_:
				ch2_zone = ForestZone.RAWA_KABUT
		ch2_loop_count = 0
		ch2_locked_branch = ""
		AudioManager.play_sfx("res://assets/audio/sfx/branch_snap.ogg", -8.0, 0.06)
		push_notification("Patroli Siang: %s" % get_forest_zone_name(), "Susuri jalur %s untuk mengecek Patok Batas Sektor Hutan Larangan." % get_forest_zone_name(), 5.0)
		forest_zone_changed.emit(ch2_zone, 0)
		save_game()
		return
	sync_ch2_biome_progression()
	if ch2_locked_branch.is_empty():
		ch2_locked_branch = dir
		if ch2_visited_biomes.is_empty():
			ch2_loop_target = randi_range(2, 3)
		else:
			ch2_loop_target = 1
	ch2_loop_count += 1
	ch2_loop_seed += 1
	horror_tension = minf(1.0, horror_tension + 0.08)

	if ch2_loop_count >= ch2_loop_target:
		ch2_zone = _pick_target_biome_from_branch(ch2_locked_branch)
		sync_ch2_biome_progression()

		var arrive_voice: String = "res://assets/audio/voices/voice_bima_enter_forest.ogg"
		var arrive_line: String = "\"Kabutnya pekat banget... tanahnya berlumpur dan berbau amis. Senter pun hampir tidak tembus ke depan.\""
		match ch2_zone:
			ForestZone.JURANG_AKAR:
				arrive_voice = "res://assets/audio/voices/voice_bima_enter_forest.ogg"
				arrive_line = "\"Gila... akar-akar pohon raksasa ini melilit sampai menutup langit. Seperti wilayah yang tidak boleh diinjak manusia.\""
			ForestZone.RAWA_KABUT:
				arrive_voice = "res://assets/audio/voices/voice_bima_enter_forest.ogg"
				arrive_line = "\"Kabutnya pekat banget... tanahnya berlumpur dan berbau amis. Senter pun hampir tidak tembus ke depan.\""
			ForestZone.RIMBA_PEMBALAK:
				arrive_voice = "res://assets/audio/voices/voice_bima_enter_forest.ogg"
				arrive_line = "\"Ini hutan gundul bekas tebangan liar... kamp pembalak di depan kosong melompong. Apa yang membuat mereka kabur?\""

		AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -7.0, 0.05)
		AudioManager.play_voice(arrive_voice)
		push_notification("Memasuki %s" % get_forest_zone_name(), arrive_line, 6.5)
		forest_zone_changed.emit(ch2_zone, ch2_loop_count)
		cutscene_requested.emit("arrive_biome")
	else:
		horror_pulse.emit(0.45)
		match ch2_loop_count:
			1:
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_whisper_far.ogg", -5.0, 0.05)
				push_notification("Bima", "\"Tunggu... bukannya tadi aku baru saja lewat jalan setapak ini? Gerbang belakang juga menghilang...\"", 6.0)
			2:
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_footstep_rush.ogg", -5.0, 0.05)
				push_notification("Bima", "\"Muter-muter lagi... GPS di HP juga mati total. Ada sesuatu di hutan ini yang membelokkan langkahku.\"", 6.0)
			_:
				AudioManager.play_sfx("res://assets/audio/sfx/ghost_scratch_wood.ogg", -5.0, 0.05)
				push_notification("Bima", "\"Astaga... pertigaan tanpa tanda lagi! Hawanya makin dingin... tapi pasti ada ujungnya.\"", 6.0)
		forest_zone_changed.emit(ch2_zone, ch2_loop_count)

	save_game()


func apply_graphics_preset(preset_id: String, emit_and_save: bool = true) -> void:
	gfx_preset = preset_id
	var is_mob: bool = OS.has_feature("android") or OS.has_feature("mobile")
	match preset_id:
		"hemat":
			gfx_max_fps = 30
			gfx_render_scale = _get_capped_render_scale(540.0, 0.50, 0.45, 0.65) if is_mob else 0.50
			gfx_shadows_enabled = false
			gfx_grass_distance = 9.0
			gfx_low_fx = true
			quality_low = true
		"seimbang":
			gfx_max_fps = 45
			gfx_render_scale = _get_capped_render_scale(640.0, 0.65, 0.50, 0.75) if is_mob else 0.75
			gfx_shadows_enabled = true
			gfx_grass_distance = 13.0
			gfx_low_fx = false
			quality_low = true
		"tinggi":
			gfx_max_fps = 60
			gfx_render_scale = _get_high_render_scale() if is_mob else 1.00
			gfx_shadows_enabled = true
			gfx_grass_distance = 22.0
			gfx_low_fx = false
			quality_low = false
	apply_runtime_graphics()
	if emit_and_save:
		save_graphics_settings()
		graphics_settings_changed.emit()


func _get_capped_render_scale(target_short_side: float, fallback_scale: float, min_s: float, max_s: float) -> float:
	if not (OS.has_feature("android") or OS.has_feature("mobile")):
		return fallback_scale
	var win_sz: Vector2i = DisplayServer.window_get_size()
	var short_side: float = float(mini(win_sz.x, win_sz.y))
	if short_side > 320.0:
		return snappedf(clampf(target_short_side / short_side, min_s, max_s), 0.01)
	return fallback_scale


func _get_high_render_scale() -> float:
	# Jaga 720p (1596x718) di Android Vulkan & GLES3 agar GPU Adreno adem 60 FPS tanpa thermal throttling
	return _get_capped_render_scale(720.0, 0.70, 0.52, 0.85)


func apply_runtime_graphics() -> void:
	Engine.max_fps = clampi(gfx_max_fps, 24, 120)
	var vp: Viewport = get_viewport()
	if vp != null:
		var rm: String = RenderingServer.get_current_rendering_method()
		var is_vulkan: bool = (rm == "mobile" or rm == "forward_plus")
		var is_android: bool = OS.has_feature("android")
		vp.scaling_3d_scale = clampf(gfx_render_scale, 0.45, 1.00)
		# Tanpa penurunan kualitas grafis: preset Tinggi tetap shadow 2048px & SOFT_LOW + MSAA 2x
		vp.msaa_3d = Viewport.MSAA_2X if gfx_preset == "tinggi" else Viewport.MSAA_DISABLED
		if is_vulkan:
			# Hapus double anti-aliasing (MSAA 2x + FXAA bertumpuk) agar tajam tanpa beban ganda
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			# Debanding di tonemap pass Vulkan: hilangkan banding gelap di kabut/langit malam (<0.05ms)
			vp.use_debanding = true
			# Anisotropic 8x di Vulkan: permukaan tanah, papan & jalan jauh lebih tajam di sudut miring
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_8X if gfx_preset == "tinggi" else Viewport.ANISOTROPY_4X
			# Aktifkan FSR 1.0 khusus Vulkan (mobile) di 720p (sharpness 0.14 tajam & adem tanpa thermal throttling)
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
			vp.fsr_sharpness = 0.14
			if is_android:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				Engine.max_fps = clampi(gfx_max_fps, 24, 120)
				RenderingServer.directional_shadow_atlas_set_size(2048 if gfx_preset == "tinggi" else 1024, false)
				RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
				RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
		else:
			if is_android:
				RenderingServer.directional_shadow_atlas_set_size(2048 if gfx_preset == "tinggi" else 1024, false)
				RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
				RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)


func save_graphics_settings() -> void:
	var payload: Dictionary = {
		"language_mode": language_mode,
		"gfx_preset": gfx_preset,
		"gfx_max_fps": gfx_max_fps,
		"gfx_render_scale": gfx_render_scale,
		"gfx_shadows_enabled": gfx_shadows_enabled,
		"gfx_grass_distance": gfx_grass_distance,
		"gfx_low_fx": gfx_low_fx,
		"gfx_show_fps": gfx_show_fps,
		"diegetic_hud_enabled": diegetic_hud_enabled,
		"gfx_subtitle_size": gfx_subtitle_size,
		"gfx_subtitle_bg": gfx_subtitle_bg,
		"hud_touch_scale": hud_touch_scale,
		"hud_touch_opacity": hud_touch_opacity,
		"hud_left_handed": hud_left_handed,
		"audio_bgm_vol": audio_bgm_vol,
		"audio_sfx_vol": audio_sfx_vol,
		"audio_voice_vol": audio_voice_vol,
		"audio_footstep_vol": audio_footstep_vol,
		"haptic_enabled": haptic_enabled,
		"camera_shake_scale": camera_shake_scale,
		"third_person_camera": third_person_camera,
		"look_sensitivity": look_sensitivity,
		"qte_high_contrast": qte_high_contrast,
	}
	var json_str: String = JSON.stringify(payload, "\t")
	var tmp_path: String = SETTINGS_PATH + ".tmp"
	var tmp_file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if tmp_file != null:
		tmp_file.store_string(json_str)
		tmp_file.flush()
		tmp_file.close()
		var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
		var abs_dst: String = ProjectSettings.globalize_path(SETTINGS_PATH)
		if DirAccess.rename_absolute(abs_tmp, abs_dst) == OK:
			return
	var file: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(json_str)
		file.close()


func load_graphics_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		language_mode = "auto"
		Loc.apply_language_mode(language_mode)
		# Default aman Anti-Panas untuk Android/mobile, Tinggi untuk desktop
		if OS.has_feature("android") or OS.has_feature("mobile"):
			apply_graphics_preset("hemat", false)
		else:
			apply_graphics_preset("tinggi", false)
		return
	var file: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		if OS.has_feature("android") or OS.has_feature("mobile"):
			apply_graphics_preset("hemat", false)
		else:
			apply_graphics_preset("tinggi", false)
		return
	var d: Dictionary = parsed
	language_mode = str(d.get("language_mode", "auto"))
	Loc.apply_language_mode(language_mode)
	look_sensitivity = clampf(float(d.get("look_sensitivity", 0.0032)), 0.0014, 0.0064)
	qte_high_contrast = bool(d.get("qte_high_contrast", false))
	gfx_preset = str(d.get("gfx_preset", "hemat"))
	gfx_max_fps = clampi(int(d.get("gfx_max_fps", 30)), 24, 120)
	var is_mob_load: bool = OS.has_feature("android") or OS.has_feature("mobile")
	gfx_render_scale = clampf(float(d.get("gfx_render_scale", 0.50)), 0.45, 1.00)
	if gfx_preset == "hemat":
		var cap_low: float = _get_capped_render_scale(540.0, 0.50, 0.45, 0.65) if is_mob_load else 0.50
		if gfx_render_scale > cap_low + 0.01:
			gfx_render_scale = cap_low
	elif gfx_preset == "seimbang" and is_mob_load:
		var cap_mid: float = _get_capped_render_scale(640.0, 0.65, 0.50, 0.75)
		if gfx_render_scale > cap_mid + 0.01:
			gfx_render_scale = cap_mid
	gfx_shadows_enabled = bool(d.get("gfx_shadows_enabled", false))
	gfx_grass_distance = clampf(float(d.get("gfx_grass_distance", 9.0)), 8.0, 22.0)
	if gfx_preset == "tinggi":
		var target_high_scale: float = _get_high_render_scale()
		if is_mob_load:
			if gfx_render_scale > target_high_scale + 0.01:
				gfx_render_scale = target_high_scale
		else:
			gfx_render_scale = maxf(gfx_render_scale, 1.00)
		gfx_grass_distance = maxf(gfx_grass_distance, 22.0)
	gfx_low_fx = bool(d.get("gfx_low_fx", true))
	gfx_show_fps = bool(d.get("gfx_show_fps", false))
	diegetic_hud_enabled = bool(d.get("diegetic_hud_enabled", true))
	gfx_subtitle_size = clampi(int(d.get("gfx_subtitle_size", 1)), 0, 2)
	gfx_subtitle_bg = bool(d.get("gfx_subtitle_bg", true))
	hud_touch_scale = clampf(float(d.get("hud_touch_scale", 1.0)), 0.80, 1.25)
	hud_touch_opacity = clampf(float(d.get("hud_touch_opacity", 0.85)), 0.40, 1.00)
	hud_left_handed = bool(d.get("hud_left_handed", false))
	audio_bgm_vol = clampf(float(d.get("audio_bgm_vol", 0.65)), 0.0, 1.0)
	audio_sfx_vol = clampf(float(d.get("audio_sfx_vol", 0.75)), 0.0, 1.0)
	audio_voice_vol = clampf(float(d.get("audio_voice_vol", 1.00)), 0.0, 1.0)
	audio_footstep_vol = clampf(float(d.get("audio_footstep_vol", 0.15)), 0.0, 1.0)
	haptic_enabled = bool(d.get("haptic_enabled", true))
	camera_shake_scale = clampf(float(d.get("camera_shake_scale", 1.0)), 0.0, 1.0)
	third_person_camera = bool(d.get("third_person_camera", false))
	quality_low = gfx_low_fx or gfx_max_fps <= 45
	apply_runtime_graphics()


func save_profile() -> void:
	var payload: Dictionary = {
		"unlocked_endings": profile_unlocked_endings,
		"discovered_evidence": profile_discovered_evidence,
		"completions": profile_completions,
		"nightmare_cleared": profile_nightmare_cleared,
	}
	var json_str: String = JSON.stringify(payload, "\t")
	var tmp_path: String = PROFILE_PATH + ".tmp"
	var tmp_file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if tmp_file != null:
		tmp_file.store_string(json_str)
		tmp_file.flush()
		tmp_file.close()
		var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
		var abs_dst: String = ProjectSettings.globalize_path(PROFILE_PATH)
		if DirAccess.rename_absolute(abs_tmp, abs_dst) == OK:
			return
	var f: FileAccess = FileAccess.open(PROFILE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(json_str)
		f.close()


func load_profile() -> void:
	if not FileAccess.file_exists(PROFILE_PATH):
		return
	var f: FileAccess = FileAccess.open(PROFILE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	profile_unlocked_endings.clear()
	for e: Variant in d.get("unlocked_endings", []):
		var es: String = str(e)
		if not es.is_empty() and not profile_unlocked_endings.has(es):
			profile_unlocked_endings.append(es)
	profile_discovered_evidence.clear()
	for ev: Variant in d.get("discovered_evidence", []):
		var evs: String = str(ev)
		if not evs.is_empty() and not profile_discovered_evidence.has(evs):
			profile_discovered_evidence.append(evs)
	profile_completions = maxi(0, int(d.get("completions", 0)))
	profile_nightmare_cleared = bool(d.get("nightmare_cleared", false))


func record_ending_unlocked(etype: String) -> void:
	var changed: bool = false
	if not etype.is_empty() and not profile_unlocked_endings.has(etype):
		profile_unlocked_endings.append(etype)
		changed = true
	profile_completions += 1
	changed = true
	if difficulty == Difficulty.NIGHTMARE and not profile_nightmare_cleared:
		profile_nightmare_cleared = true
	if changed:
		save_profile()


func is_ending_unlocked(etype: String) -> bool:
	return profile_unlocked_endings.has(etype)


func get_profile_ending_count() -> int:
	var c: int = 0
	for item: Dictionary in ENDING_CATALOG:
		if profile_unlocked_endings.has(str(item.get("id", ""))):
			c += 1
	return c


func record_evidence(ev_id: String, flush_save: bool = true) -> void:
	if ev_id.is_empty() or profile_discovered_evidence.has(ev_id):
		return
	profile_discovered_evidence.append(ev_id)
	if flush_save:
		save_profile()


func has_profile_evidence(ev_id: String) -> bool:
	return profile_discovered_evidence.has(ev_id)


func get_profile_evidence_count() -> int:
	return profile_discovered_evidence.size()


func sync_profile_evidence_from_run() -> void:
	var prev_cnt: int = profile_discovered_evidence.size()
	if QuestManager.ch1_notice_board_inspected:
		record_evidence("notice_board", false)
	if QuestManager.ch1_logbook_read:
		record_evidence("logbook", false)
	if QuestManager.ch1_day5_darma_desk_checked:
		record_evidence("photo_1996", false)
	if QuestManager.ch1_torn_pages_found:
		record_evidence("torn_pages", false)
	if QuestManager.ch1_day6_halte_note_found:
		record_evidence("halte_note", false)
	if QuestManager.ch2_final_log_found:
		record_evidence("map_sela", false)
		record_evidence("ch2_final_log", false)
	if QuestManager.ch4_car_inspected:
		record_evidence("ch4_tape_1996", false)
	if ch5_archive_1966_found:
		record_evidence("archive_1966", false)
	if profile_discovered_evidence.size() != prev_cnt:
		save_profile()


func set_flashlight(on: bool) -> void:
	flashlight_on = on


func set_ch1_sub_zone(new_zone: Ch1SubZone) -> void:
	if current_chapter != ChapterId.CHAPTER_1:
		return
	if ch1_sub_zone == new_zone:
		return
	ch1_sub_zone = new_zone
	ch1_sub_zone_changed.emit(ch1_sub_zone)


func get_ch1_sub_zone_name() -> String:
	match ch1_sub_zone:
		Ch1SubZone.DESA_PENYANGGA:
			return "Warung & Desa Kalirejo"
		Ch1SubZone.KANTOR_DINAS:
			return "Kantor Dinas Kehutanan"
		Ch1SubZone.JALUR_SETAPAK_KALIREJO:
			return "Jalur Setapak Kalirejo"
		_:
			return "Pos Pengawasan Sektor IV"


func set_ch3_sub_zone(new_zone: Ch3SubZone, return_origin: int = 0) -> void:
	if current_chapter != ChapterId.CHAPTER_3:
		return
	if ch3_sub_zone == new_zone:
		return
	ch3_return_from_subzone = return_origin if new_zone == Ch3SubZone.DUKUH_SELA_HUB else 0
	ch3_sub_zone = new_zone
	ch3_sub_zone_changed.emit(ch3_sub_zone)
	save_game()


func get_ch3_sub_zone_name() -> String:
	match ch3_sub_zone:
		Ch3SubZone.LADANG_TEMBAKAU:
			return "Ladang Tembakau & Gudang Pengeringan"
		Ch3SubZone.PEMAKAMAN_SENDANG:
			return "Pemakaman Tua & Sendang Keramat"
		Ch3SubZone.POS_LERENG_SELATAN:
			return "Jalan Lereng & Pos Ronda Selatan"
		_:
			return "Alun-Alun Dukuh Sela"


func set_ch4_sub_zone(new_zone: Ch4SubZone, return_origin: int = 0) -> void:
	if current_chapter != ChapterId.CHAPTER_4:
		return
	if ch4_sub_zone == new_zone:
		return
	ch4_return_from_subzone = return_origin if new_zone == Ch4SubZone.STASIUN_HUB else 0
	ch4_sub_zone = new_zone
	ch4_sub_zone_changed.emit(ch4_sub_zone)
	save_game()


func get_ch4_sub_zone_name() -> String:
	match ch4_sub_zone:
		Ch4SubZone.JALUR_GERBONG:
			return "Jalur Rel Mati & Deretan Gerbong Kayu"
		Ch4SubZone.MENARA_SINYAL:
			return "Bukit Gardu Sinyal & Rumah Wesel"
		Ch4SubZone.BENGKEL_LOKO:
			return "Bengkel Lokomotif & Gudang Batu Bara"
		_:
			return "Stasiun Loko Tua"


func set_ch5_sub_zone(new_zone: Ch5SubZone, return_origin: int = 0) -> void:
	if current_chapter != ChapterId.CHAPTER_5:
		return
	if ch5_sub_zone == new_zone:
		return
	ch5_return_from_subzone = return_origin if new_zone == Ch5SubZone.POS_INDUK_HUB else 0
	ch5_sub_zone = new_zone
	ch5_sub_zone_changed.emit(ch5_sub_zone)
	save_game()


func get_ch5_sub_zone_name() -> String:
	match ch5_sub_zone:
		Ch5SubZone.RUMAH_GENSET:
			return "Rumah Genset & Gardu Listrik Lama"
		Ch5SubZone.MENARA_RADIO:
			return "Menara Pemancar Radio & Gudang Logistik"
		Ch5SubZone.GARASI_INSINERATOR:
			return "Garasi Dinas & Tempat Pembakaran Berkas"
		_:
			return "Pos Induk Kehutanan"


func set_ch6_sub_zone(new_zone: Ch6SubZone, return_origin: int = 0) -> void:
	if current_chapter != ChapterId.CHAPTER_6:
		return
	if ch6_sub_zone == new_zone:
		return
	ch6_return_from_subzone = return_origin if new_zone == Ch6SubZone.RAWA_HUB else 0
	ch6_sub_zone = new_zone
	ch6_sub_zone_changed.emit(ch6_sub_zone)
	save_game()


func get_ch6_sub_zone_name() -> String:
	match ch6_sub_zone:
		Ch6SubZone.PERKEMAHAN_1996:
			return "Perkemahan Survei Polhut 1996"
		Ch6SubZone.DERMAGA_TENGGELAM:
			return "Dermaga Perahu Tenggelam & Rawa Bakau"
		Ch6SubZone.SUMUR_TUA:
			return "Reruntuhan Candi & Sumur Darah Tua"
		_:
			return "Rawa Paku Bumi"


func set_ch7_sub_zone(new_zone: Ch7SubZone, return_origin: int = 0) -> void:
	if current_chapter != ChapterId.CHAPTER_7:
		return
	if ch7_sub_zone == new_zone:
		return
	ch7_return_from_subzone = return_origin if new_zone == Ch7SubZone.INTI_HUB else 0
	ch7_sub_zone = new_zone
	ch7_sub_zone_changed.emit(ch7_sub_zone)
	save_game()


func get_ch7_sub_zone_name() -> String:
	match ch7_sub_zone:
		Ch7SubZone.AKAR_BERINGIN:
			return "Lorong Akar Beringin Purba"
		Ch7SubZone.BALE_GAMELAN:
			return "Bale Gamelan & Gong Keramat"
		Ch7SubZone.PETILASAN_SESEPUH:
			return "Petilasan Sesepuh 1966 & Altar Kemenyan"
		_:
			return "Inti Wono Peteng"

func set_debug_hour(new_hour: float) -> void:
	hour_of_day = fposmod(new_hour, 24.0)
	time_changed.emit(current_day, hour_of_day)


func start_debug_ch1_sub_zone(target_zone: Ch1SubZone, slot: int = -1) -> void:
	debug_hud_unlocked = true
	if SaveSystemHelper.is_valid_slot(slot):
		active_save_slot = slot
	pending_loaded_snapshot.clear()
	is_loading_save = false
	health = 100.0
	stamina = 100.0
	hunger = 100.0
	flashlight_battery = 100.0
	flashlight_on = false
	is_holding_breath = false
	is_hiding = false
	breath_ratio = 1.0
	current_chapter = ChapterId.CHAPTER_1
	ch2_returned_to_post = false
	ch2_return_from_zone = ForestZone.LOOP_FOREST
	world_phase = WorldPhase.ALIVE
	ch2_day_patrol_mode = false
	ending_type = ""
	_segment_fail_counts.clear()
	ch3_choice = ""
	ch4_ally_saved = false
	ch5_hendra_fate = ""
	ch5_archive_1966_found = false
	ch6_patok_broken = 0
	ch6_patok_reinforced = 0
	reset_forest_loop_state()
	intro_cutscene_pending = false
	QuestManager.reset_all()
	# Tandai seluruh prasyarat quest sebelumnya secara murni via helper terpusat
	if target_zone == Ch1SubZone.JALUR_SETAPAK_KALIREJO:
		current_day = 6
		hour_of_day = 16.00
		horror_tension = 0.45
		ch1_sub_zone = Ch1SubZone.JALUR_SETAPAK_KALIREJO
	elif target_zone == Ch1SubZone.KANTOR_DINAS:
		current_day = 5
		hour_of_day = 11.50
		horror_tension = 0.42
		ch1_sub_zone = Ch1SubZone.KANTOR_DINAS
	else:
		current_day = 4
		hour_of_day = 13.50
		horror_tension = 0.35
		ch1_sub_zone = Ch1SubZone.DESA_PENYANGGA
	QuestManager.seed_debug_prerequisites_for(ChapterId.CHAPTER_1, ch1_sub_zone)
	sync_world_phase()
	set_state(GameState.PLAYING)
	chapter_changed.emit(current_chapter)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	time_changed.emit(current_day, hour_of_day)
	QuestManager.quest_updated.emit()
	save_game()
	if ch1_sub_zone == Ch1SubZone.JALUR_SETAPAK_KALIREJO:
		push_notification("Debug - Kaki Gunung Kalirejo (Hari 6)", "Langsung di Jalur Setapak Kaki Gunung Kalirejo.", 4.5)
	elif ch1_sub_zone == Ch1SubZone.KANTOR_DINAS:
		push_notification("Debug - Kantor Dinas (Hari 5)", "Langsung di Kantor Dinas Kehutanan Sektor IV. Temui Pak Hendra & cek meja Pak Darma.", 5.0)
	else:
		push_notification("Debug - Desa Kalirejo (Hari 4)", "Langsung di Desa Kalirejo. Cutscene kedatangan di Warung Pak Slamet akan segera dimulai.", 4.5)


func start_debug_map(target_chapter: ChapterId, sub_zone_idx: int = 0, map_label: String = "", slot: int = -1) -> void:
	debug_hud_unlocked = true
	if target_chapter == ChapterId.CHAPTER_1:
		if sub_zone_idx == int(Ch1SubZone.POS_SEKTOR_IV):
			start_new_game(true, ChapterId.CHAPTER_1, slot)
		else:
			start_debug_ch1_sub_zone(sub_zone_idx as Ch1SubZone, slot)
		return
	start_new_game(false, target_chapter, slot, -1, sub_zone_idx)
	if sub_zone_idx > 0 and not map_label.is_empty():
		push_notification("Debug - %s" % map_label, "Langsung masuk ke sub-zone %s." % map_label, 4.0)


func toggle_third_person_camera() -> bool:
	third_person_camera = not third_person_camera
	save_graphics_settings()
	graphics_settings_changed.emit()
	push_notification(
		"Kamera: Third Person (RE4)" if third_person_camera else "Kamera: First Person",
		"Sudut pandang over-the-shoulder aktif." if third_person_camera else "Sudut pandang orang pertama aktif.",
		2.2
	)
	return third_person_camera
