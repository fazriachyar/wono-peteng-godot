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
}

enum ForestZone {
	LOOP_FOREST = 0,
	JURANG_AKAR = 1,
	RAWA_KABUT = 2,
	RIMBA_PEMBALAK = 3,
}

signal state_changed(new_state: GameState)
signal chapter_changed(new_chapter: ChapterId)
signal forest_zone_changed(zone: ForestZone, loop_count: int)
signal stats_changed(health: float, stamina: float, hunger: float, battery: float)
signal time_changed(day: int, hour: float)
signal notification_pushed(title: String, body: String, duration: float)
signal horror_pulse(intensity: float)

const SAVE_PATH: String = "user://wono_peteng_save.json"

var state: GameState = GameState.MAIN_MENU
var current_chapter: ChapterId = ChapterId.CHAPTER_1
var ch2_zone: ForestZone = ForestZone.LOOP_FOREST
var ch2_loop_count: int = 0
var ch2_loop_target: int = 3
var ch2_locked_branch: String = ""
var ch2_loop_seed: int = 0
var intro_cutscene_pending: bool = false

var health: float = 100.0
var stamina: float = 100.0
var hunger: float = 100.0
var flashlight_battery: float = 100.0
var flashlight_on: bool = false

var current_day: int = 1
var hour_of_day: float = 13.00 # Mulai siang hari jam 13:00 (1 siang)
var horror_tension: float = 0.25

var force_touch_controls: bool = false
var look_sensitivity: float = 0.0032
var quality_low: bool = false

var _time_emit_accum: float = 0.0
var _stats_emit_accum: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	quality_low = OS.has_feature("android") or OS.has_feature("mobile")
	force_touch_controls = DisplayServer.is_touchscreen_available() or OS.has_feature("android")


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if state == GameState.PLAYING:
				set_paused(true)
				save_game()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if state == GameState.PLAYING:
				set_paused(true)
			elif state == GameState.PAUSED:
				set_paused(false)


func _process(delta: float) -> void:
	if state != GameState.PLAYING:
		return

	# Siklus waktu perlahan: 1 jam in-game ~= 55 detik nyata
	var time_speed: float = 0.018 if current_chapter == ChapterId.CHAPTER_1 else 0.012
	hour_of_day += delta * time_speed
	if hour_of_day >= 24.0:
		hour_of_day -= 24.0
		current_day += 1

	# Lapar turun perlahan; bila lapar habis, nyawa perlahan berkurang
	hunger = maxf(0.0, hunger - delta * 0.22)
	if hunger <= 0.5:
		health = maxf(1.0, health - delta * 0.75)

	# Baterai senter berkurang pelan agar menegangkan tetapi tidak menyiksa
	if flashlight_on:
		flashlight_battery = maxf(0.0, flashlight_battery - delta * 0.35)
		if flashlight_battery <= 0.0:
			flashlight_on = false
			push_notification("Senter Mati", "Baterai senter habis! Isi ulang di pos atau gunakan getah/suplai.", 4.0)
	else:
		flashlight_battery = minf(100.0, flashlight_battery + delta * 0.12)

	_time_emit_accum += delta
	if _time_emit_accum >= 0.5:
		_time_emit_accum = 0.0
		time_changed.emit(current_day, hour_of_day)

	_stats_emit_accum += delta
	if _stats_emit_accum >= 0.12:
		_stats_emit_accum = 0.0
		stats_changed.emit(health, stamina, hunger, flashlight_battery)


func is_touch_mode() -> bool:
	return force_touch_controls or DisplayServer.is_touchscreen_available()


func get_night_factor() -> float:
	if current_chapter == ChapterId.CHAPTER_2:
		return 0.88 # Hutan Larangan selalu malam berkabut pekat
	if hour_of_day >= 19.0 or hour_of_day < 5.0:
		return 1.0
	if hour_of_day >= 17.0:
		return clampf((hour_of_day - 17.0) / 2.0, 0.0, 1.0)
	if hour_of_day < 7.0:
		return clampf(1.0 - (hour_of_day - 5.0) / 2.0, 0.0, 1.0)
	return 0.0


func get_formatted_clock() -> String:
	var h: int = int(floorf(hour_of_day)) % 24
	var m: int = int(floorf((hour_of_day - floorf(hour_of_day)) * 60.0)) % 60
	return "DAY %d | %02d:%02d" % [current_day, h, m]


func start_new_game(play_intro: bool = true) -> void:
	health = 100.0
	stamina = 100.0
	hunger = 100.0
	flashlight_battery = 100.0
	flashlight_on = false
	current_day = 1
	hour_of_day = 13.00
	horror_tension = 0.25
	current_chapter = ChapterId.CHAPTER_1
	reset_forest_loop_state()
	intro_cutscene_pending = play_intro
	QuestManager.reset_all()
	set_state(GameState.PLAYING)
	chapter_changed.emit(current_chapter)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	time_changed.emit(current_day, hour_of_day)
	save_game()


func continue_saved_game() -> bool:
	if not has_save_file():
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	health = float(data.get("health", 100.0))
	stamina = float(data.get("stamina", 100.0))
	hunger = float(data.get("hunger", 100.0))
	flashlight_battery = float(data.get("battery", 100.0))
	current_day = int(data.get("day", 1))
	hour_of_day = float(data.get("hour", 13.00))
	var ch_val: int = int(data.get("chapter", 1))
	current_chapter = ChapterId.CHAPTER_2 if ch_val == 2 else ChapterId.CHAPTER_1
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
	ch2_loop_target = clampi(int(data.get("ch2_loop_target", 3)), 3, 5)
	ch2_locked_branch = str(data.get("ch2_locked_branch", ""))
	ch2_loop_seed = int(data.get("ch2_loop_seed", 0))
	intro_cutscene_pending = false
	if data.has("quest_state") and data["quest_state"] is Dictionary:
		QuestManager.deserialize(data["quest_state"])
	set_state(GameState.PLAYING)
	chapter_changed.emit(current_chapter)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	time_changed.emit(current_day, hour_of_day)
	return true


func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var payload: Dictionary = {
		"version": 1,
		"chapter": int(current_chapter),
		"ch2_zone": int(ch2_zone),
		"ch2_loop_count": ch2_loop_count,
		"ch2_loop_target": ch2_loop_target,
		"ch2_locked_branch": ch2_locked_branch,
		"ch2_loop_seed": ch2_loop_seed,
		"health": health,
		"stamina": stamina,
		"hunger": hunger,
		"battery": flashlight_battery,
		"day": current_day,
		"hour": hour_of_day,
		"quest_state": QuestManager.serialize(),
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(payload, "\t"))
		file.close()


func transition_to_chapter(chapter: ChapterId) -> void:
	current_chapter = chapter
	intro_cutscene_pending = false
	if chapter == ChapterId.CHAPTER_2:
		reset_forest_loop_state()
		hour_of_day = 19.20
		horror_tension = 0.65
		flashlight_on = true
		flashlight_battery = maxf(flashlight_battery, 75.0)
	chapter_changed.emit(current_chapter)
	save_game()


func set_state(new_state: GameState) -> void:
	state = new_state
	get_tree().paused = (state == GameState.PAUSED)
	if state == GameState.PLAYING and not is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	state_changed.emit(state)


func set_paused(paused: bool) -> void:
	if state != GameState.PLAYING and state != GameState.PAUSED:
		return
	set_state(GameState.PAUSED if paused else GameState.PLAYING)


func return_to_main_menu() -> void:
	intro_cutscene_pending = false
	save_game()
	set_state(GameState.MAIN_MENU)


func trigger_ending() -> void:
	save_game()
	set_state(GameState.ENDING)


func apply_damage(amount: float, reason: String) -> void:
	health = maxf(0.0, health - amount)
	horror_pulse.emit(clampf(amount / 25.0, 0.35, 1.0))
	stats_changed.emit(health, stamina, hunger, flashlight_battery)
	if health <= 0.0:
		health = 70.0
		hunger = maxf(hunger, 50.0)
		push_notification("Pingsan di Hutan", "%s - Kamu tersadar kembali di titik aman." % reason, 5.0)
		chapter_changed.emit(current_chapter)


func heal_and_feed(hp_add: float, hunger_add: float, stamina_add: float, battery_add: float = 0.0) -> void:
	health = minf(100.0, health + hp_add)
	hunger = minf(100.0, hunger + hunger_add)
	stamina = minf(100.0, stamina + stamina_add)
	flashlight_battery = minf(100.0, flashlight_battery + battery_add)
	stats_changed.emit(health, stamina, hunger, flashlight_battery)


func push_notification(title: String, body: String, duration: float = 4.5) -> void:
	notification_pushed.emit(title, body, duration)


func reset_forest_loop_state() -> void:
	ch2_zone = ForestZone.LOOP_FOREST
	ch2_loop_count = 0
	ch2_loop_target = randi_range(3, 5)
	ch2_locked_branch = ""
	ch2_loop_seed = 0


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


func choose_forest_branch(dir: String) -> void:
	if current_chapter != ChapterId.CHAPTER_2 or ch2_zone != ForestZone.LOOP_FOREST:
		return
	if ch2_locked_branch.is_empty():
		ch2_locked_branch = dir
		ch2_loop_target = randi_range(3, 5)
	ch2_loop_count += 1
	ch2_loop_seed += 1
	horror_tension = minf(1.0, horror_tension + 0.08)

	if ch2_loop_count >= ch2_loop_target:
		var arrive_voice: String = "res://assets/audio/voices/voice_bima_arrive_rawa_kabut.wav"
		var arrive_line: String = "Kabutnya pekat banget... tanahnya berlumpur dan berbau amis. Senter pun hampir tidak tembus ke depan."
		match ch2_locked_branch:
			"right":
				ch2_zone = ForestZone.JURANG_AKAR
				arrive_voice = "res://assets/audio/voices/voice_bima_arrive_jurang_akar.wav"
				arrive_line = "\"Gila... akar-akar pohon raksasa ini melilit sampai menutup langit. Seperti wilayah yang tidak boleh diinjak manusia.\""
			"straight":
				ch2_zone = ForestZone.RAWA_KABUT
				arrive_voice = "res://assets/audio/voices/voice_bima_arrive_rawa_kabut.wav"
				arrive_line = "\"Kabutnya pekat banget... tanahnya berlumpur dan berbau amis. Senter pun hampir tidak tembus ke depan.\""
			"left":
				ch2_zone = ForestZone.RIMBA_PEMBALAK
				arrive_voice = "res://assets/audio/voices/voice_bima_arrive_rimba_pembalak.wav"
				arrive_line = "\"Ini hutan gundul bekas tebangan liar... kamp pembalak di depan kosong melompong. Apa yang membuat mereka kabur?\""
			_:
				ch2_zone = ForestZone.RAWA_KABUT
		AudioManager.play_sfx("res://assets/audio/sfx/kentongan.ogg", -7.0, 0.05)
		AudioManager.play_voice(arrive_voice)
		push_notification("Memasuki %s" % get_forest_zone_name(), arrive_line, 6.5)
	else:
		# P.T.-style loop: Bima mulai sadar & ngomong sendiri dengan voice acting khusus!
		horror_pulse.emit(0.45)
		match ch2_loop_count:
			1:
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_pt_loop_1.wav")
				push_notification("Bima", "\"Tunggu... bukannya tadi aku baru saja lewat jalan setapak ini? Gerbang belakang juga menghilang...\"", 6.0)
			2:
				AudioManager.play_sfx("res://assets/audio/sfx/distant_night_bird.ogg", -8.0, 0.08)
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_pt_loop_2.wav")
				push_notification("Bima", "\"Muter-muter lagi... GPS di HP juga mati total. Ada sesuatu di hutan ini yang membelokkan langkahku.\"", 6.0)
			_:
				AudioManager.play_voice("res://assets/audio/voices/voice_bima_pt_loop_3.wav")
				push_notification("Bima", "\"Astaga... pertigaan tanpa tanda lagi! Hawanya makin dingin... tapi pasti ada ujungnya.\"", 6.0)

	forest_zone_changed.emit(ch2_zone, ch2_loop_count)
	save_game()
