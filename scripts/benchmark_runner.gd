class_name BenchmarkRunner
extends CanvasLayer

signal finished()

const WARMUP_SEC: float = 1.5

var active: bool = false

var _main: Node = null
var _stages: Array[Dictionary] = []
var _stage_idx: int = -1
var _stage_elapsed: float = 0.0
var _in_warmup: bool = true

var _frame_ms_samples: PackedFloat32Array = PackedFloat32Array()
var _cpu_ms_samples: PackedFloat32Array = PackedFloat32Array()
var _phys_ms_samples: PackedFloat32Array = PackedFloat32Array()
var _dc_samples: PackedInt32Array = PackedInt32Array()
var _prim_samples: PackedInt32Array = PackedInt32Array()
var _ram_peak_mb: float = 0.0
var _node_peak_count: int = 0
var _stage_results: Array[Dictionary] = []

var _saved_state: Dictionary = {}
var _live_ui_accum: float = 0.0
var _last_report_text: String = ""
var _last_saved_paths: PackedStringArray = PackedStringArray()
var _thermal_start: Dictionary = {}
var _thermal_end: Dictionary = {}
var _peak_bat_c: float = -1.0
var _peak_cpu_c: float = -1.0
var _peak_gpu_c: float = -1.0
var _peak_thermal_status: int = -1
var _peak_headroom: float = -1.0

var _last_selected_ids: PackedStringArray = PackedStringArray()

# UI Nodes
var _hud_bar: PanelContainer = null
var _stage_lbl: Label = null
var _metrics_lbl: Label = null
var _progress_bar: ProgressBar = null
var _picker_overlay: Control = null
var _picker_checks: Dictionary = {}
var _picker_count_lbl: Label = null
var _picker_start_btn: Button = null
var _result_overlay: Control = null
var _result_title_lbl: Label = null
var _result_box: TextEdit = null
var _copy_btn: Button = null
var _path_lbl: Label = null


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false


func setup(main_node: Node) -> void:
	_main = main_node


func _get_all_stage_defs() -> Array[Dictionary]:
	return [
		{
			"id": "indoor_pos",
			"name": "Bab 1: Indoor Pos Sektor IV",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"day": 1,
			"hour": 20.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "forest_grass",
			"name": "Bab 1: Hutan Terbuka & Rumput Siang",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"day": 1,
			"hour": 14.5,
			"flashlight": false,
			"rebuild": false,
		},
		{
			"id": "night_rain",
			"name": "Bab 1: Malam Hujan Deras + Kabut",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"day": 4,
			"hour": 22.5,
			"flashlight": true,
			"rebuild": false,
		},
		{
			"id": "ch1_kalirejo",
			"name": "Bab 1: Desa Kalirejo (Gang & Sawah)",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"sub_zone": GameManager.Ch1SubZone.DESA_PENYANGGA,
			"day": 4,
			"hour": 15.0,
			"flashlight": false,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch1_kantor_dinas",
			"name": "Bab 1: Kantor Dinas Kehutanan",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"sub_zone": GameManager.Ch1SubZone.KANTOR_DINAS,
			"day": 5,
			"hour": 14.5,
			"flashlight": false,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch1_kalirejo_trail",
			"name": "Bab 1: Jalur Setapak Gunung Kalirejo",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_1,
			"sub_zone": GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO,
			"day": 6,
			"hour": 16.0,
			"flashlight": false,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch2_forest",
			"name": "Bab 2: Hutan Larangan (Kabut Pekat)",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_2,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"ch2_zone": GameManager.ForestZone.LOOP_FOREST,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch2_jurang",
			"name": "Bab 2: Bioma Jurang Akar",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_2,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"ch2_zone": GameManager.ForestZone.JURANG_AKAR,
			"day": 1,
			"hour": 22.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch2_rawa",
			"name": "Bab 2: Bioma Rawa Kabut",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_2,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"ch2_zone": GameManager.ForestZone.RAWA_KABUT,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch2_pembalak",
			"name": "Bab 2: Bioma Rimba Pembalak",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_2,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"ch2_zone": GameManager.ForestZone.RIMBA_PEMBALAK,
			"day": 1,
			"hour": 22.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch2b_bridge",
			"name": "Bab 2B: Ngarai & Jembatan Gantung",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_2B,
			"sub_zone": GameManager.Ch1SubZone.POS_SEKTOR_IV,
			"day": 1,
			"hour": 22.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch3_village",
			"name": "Bab 3: Hub Desa Tua Dukuh Sela",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_3,
			"ch3_sub": GameManager.Ch3SubZone.DUKUH_SELA_HUB,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch3_sub_ladang",
			"name": "Bab 3 Sub: Ladang Tembakau & Los",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_3,
			"ch3_sub": GameManager.Ch3SubZone.LADANG_TEMBAKAU,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch3_sub_sendang",
			"name": "Bab 3 Sub: Pemakaman & Sendang 1966",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_3,
			"ch3_sub": GameManager.Ch3SubZone.PEMAKAMAN_SENDANG,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch3_sub_lereng",
			"name": "Bab 3 Sub: Pos Ronda Lereng Selatan",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_3,
			"ch3_sub": GameManager.Ch3SubZone.POS_LERENG_SELATAN,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch4_station",
			"name": "Bab 4: Hub Stasiun Loko Tua",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_4,
			"ch4_sub": GameManager.Ch4SubZone.STASIUN_HUB,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch4_sub_gerbong",
			"name": "Bab 4 Sub: Jalur Gerbong Mati",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_4,
			"ch4_sub": GameManager.Ch4SubZone.JALUR_GERBONG,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch4_sub_sinyal",
			"name": "Bab 4 Sub: Gardu Sinyal & Wesel",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_4,
			"ch4_sub": GameManager.Ch4SubZone.MENARA_SINYAL,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch4_sub_bengkel",
			"name": "Bab 4 Sub: Bangsal Bengkel Loko",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_4,
			"ch4_sub": GameManager.Ch4SubZone.BENGKEL_LOKO,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch5_hq",
			"name": "Bab 5: Hub Pos Induk Kehutanan",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_5,
			"ch5_sub": GameManager.Ch5SubZone.POS_INDUK_HUB,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch5_sub_genset",
			"name": "Bab 5 Sub: Rumah Genset & Gardu",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_5,
			"ch5_sub": GameManager.Ch5SubZone.RUMAH_GENSET,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch5_sub_radio",
			"name": "Bab 5 Sub: Menara Pemancar Radio",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_5,
			"ch5_sub": GameManager.Ch5SubZone.MENARA_RADIO,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch5_sub_garasi",
			"name": "Bab 5 Sub: Garasi & Insinerator",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_5,
			"ch5_sub": GameManager.Ch5SubZone.GARASI_INSINERATOR,
			"day": 1,
			"hour": 23.0,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch6_swamp",
			"name": "Bab 6: Hub Rawa Paku Bumi",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_6,
			"ch6_sub": GameManager.Ch6SubZone.RAWA_HUB,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch6_sub_camp",
			"name": "Bab 6 Sub: Perkemahan Polhut 1996",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_6,
			"ch6_sub": GameManager.Ch6SubZone.PERKEMAHAN_1996,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch6_sub_dermaga",
			"name": "Bab 6 Sub: Dermaga Bakau Tenggelam",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_6,
			"ch6_sub": GameManager.Ch6SubZone.DERMAGA_TENGGELAM,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch6_sub_sumur",
			"name": "Bab 6 Sub: Reruntuhan Candi & Sumur",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_6,
			"ch6_sub": GameManager.Ch6SubZone.SUMUR_TUA,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch7_sanctum",
			"name": "Bab 7: Hub Pendopo Inti Wono Peteng",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_7,
			"ch7_sub": GameManager.Ch7SubZone.INTI_HUB,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
		},
		{
			"id": "ch7_sub_akar",
			"name": "Bab 7 Sub: Lorong Akar Beringin",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_7,
			"ch7_sub": GameManager.Ch7SubZone.AKAR_BERINGIN,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch7_sub_gamelan",
			"name": "Bab 7 Sub: Bale Gamelan Keramat",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_7,
			"ch7_sub": GameManager.Ch7SubZone.BALE_GAMELAN,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
		{
			"id": "ch7_sub_petilasan",
			"name": "Bab 7 Sub: Petilasan Sesepuh 1966",
			"duration": 7.0,
			"chapter": GameManager.ChapterId.CHAPTER_7,
			"ch7_sub": GameManager.Ch7SubZone.PETILASAN_SESEPUH,
			"day": 1,
			"hour": 23.5,
			"flashlight": true,
			"rebuild": true,
			"is_subzone": true,
		},
	]

func open_benchmark_picker() -> void:
	if active or _main == null:
		return
	visible = true
	_hud_bar.visible = false
	_result_overlay.visible = false
	_picker_overlay.visible = true
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_picker_summary()


func _close_picker() -> void:
	_picker_overlay.visible = false
	if not _saved_state.is_empty():
		_finish_and_restore()
	else:
		visible = false


func _set_all_picker_checks(checked: bool) -> void:
	for sid_k: Variant in _picker_checks.keys():
		var cb: CheckBox = _picker_checks[sid_k] as CheckBox
		if cb != null:
			cb.button_pressed = checked
	_refresh_picker_summary()


func _set_subzone_picker_checks() -> void:
	for sdef: Dictionary in _get_all_stage_defs():
		var sid: String = str(sdef["id"])
		var cb: CheckBox = _picker_checks.get(sid, null) as CheckBox
		if cb != null:
			cb.button_pressed = bool(sdef.get("is_subzone", false))
	_refresh_picker_summary()


func _get_checked_stage_ids() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for sdef: Dictionary in _get_all_stage_defs():
		var sid: String = str(sdef["id"])
		var cb: CheckBox = _picker_checks.get(sid, null) as CheckBox
		if cb != null and cb.button_pressed:
			out.append(sid)
	return out


func _refresh_picker_summary() -> void:
	var all_defs: Array[Dictionary] = _get_all_stage_defs()
	var selected: PackedStringArray = _get_checked_stage_ids()
	var count: int = selected.size()
	var total: int = all_defs.size()
	var est_sec: int = int(roundf(float(count) * (7.0 + WARMUP_SEC)))
	if _picker_count_lbl != null:
		if count == 0:
			_picker_count_lbl.text = "Belum ada scene dipilih (pilih minimal 1 scene atau klik Pilih Semua)"
		elif count == total:
			_picker_count_lbl.text = "Semua scene dipilih (%d/%d) | Estimasi durasi ~%d detik" % [count, total, est_sec]
		else:
			_picker_count_lbl.text = "%d dari %d scene dipilih | Estimasi durasi ~%d detik" % [count, total, est_sec]
	if _picker_start_btn != null:
		_picker_start_btn.disabled = (count == 0)
		_picker_start_btn.text = "MULAI BENCHMARK (%d SCENE)" % count if count > 0 else "PILIH MINIMAL 1 SCENE"


func start_benchmark(selected_ids: PackedStringArray = PackedStringArray()) -> void:
	if active or _main == null:
		return
	var all_defs: Array[Dictionary] = _get_all_stage_defs()
	var chosen_defs: Array[Dictionary] = []
	if selected_ids.is_empty():
		for d: Dictionary in all_defs:
			chosen_defs.append(d.duplicate())
	else:
		var allow_map: Dictionary = {}
		for sid: String in selected_ids:
			allow_map[sid] = true
		for d: Dictionary in all_defs:
			if allow_map.has(str(d["id"])):
				chosen_defs.append(d.duplicate())
	if chosen_defs.is_empty():
		return

	_last_selected_ids = PackedStringArray()
	var total_sel: int = chosen_defs.size()
	for ci: int in range(total_sel):
		var st_d: Dictionary = chosen_defs[ci]
		_last_selected_ids.append(str(st_d["id"]))
		st_d["name"] = "%d/%d %s" % [ci + 1, total_sel, str(st_d["name"])]

	active = true
	visible = true
	_stage_results.clear()
	_last_report_text = ""
	_last_saved_paths = PackedStringArray()
	_picker_overlay.visible = false
	_result_overlay.visible = false
	_hud_bar.visible = true
	_peak_bat_c = -1.0
	_peak_cpu_c = -1.0
	_peak_gpu_c = -1.0
	_peak_thermal_status = -1
	_peak_headroom = -1.0
	_thermal_start = DeviceThermalMonitor.force_refresh().duplicate()
	_thermal_end = _thermal_start.duplicate()
	_track_thermal_peaks(_thermal_start)

	# Simpan state lama sekali saja agar save/progress pemain tidak berubah meski ulangi beberapa kali
	if _saved_state.is_empty():
		_saved_state = {
			"state": GameManager.state,
			"chapter": GameManager.current_chapter,
			"day": GameManager.current_day,
			"hour": GameManager.hour_of_day,
			"flashlight_on": GameManager.flashlight_on,
			"ch1_sub_zone": GameManager.ch1_sub_zone,
			"ch2_zone": GameManager.ch2_zone,
			"ch3_sub_zone": GameManager.ch3_sub_zone,
			"ch4_sub_zone": GameManager.ch4_sub_zone,
			"ch5_sub_zone": GameManager.ch5_sub_zone,
			"ch6_sub_zone": GameManager.ch6_sub_zone,
			"ch7_sub_zone": GameManager.ch7_sub_zone,
			"health": GameManager.health,
			"stamina": GameManager.stamina,
			"mouse_mode": Input.get_mouse_mode(),
		}

	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Hentikan cutscene / audio sementara agar tidak mengganggu pengukuran
	AudioManager.stop_voice()
	if _main.mobile_hud != null and _main.mobile_hud.has_method("set_benchmark_mode"):
		_main.mobile_hud.call("set_benchmark_mode", true)

	_stages = chosen_defs
	_stage_idx = -1
	_advance_stage()


func cancel_benchmark() -> void:
	if not active:
		return
	active = false
	_finish_and_restore()


func step(delta: float) -> void:
	if not active or _stage_idx < 0 or _stage_idx >= _stages.size():
		return

	# Jaga agar pemain tidak mati atau kehabisan stamina saat melintasi arena boss/stalker
	GameManager.health = 100.0
	GameManager.stamina = 100.0

	var st: Dictionary = _stages[_stage_idx]
	var dur: float = float(st["duration"])
	_stage_elapsed += delta

	# Gerakkan kamera & pemain sesuai skenario tahap aktif
	_animate_stage_camera(str(st["id"]), _stage_elapsed, dur + WARMUP_SEC)

	if _in_warmup:
		if _stage_elapsed >= WARMUP_SEC:
			_in_warmup = false
			_stage_elapsed = 0.0
			_frame_ms_samples.clear()
			_cpu_ms_samples.clear()
			_phys_ms_samples.clear()
			_dc_samples.clear()
			_prim_samples.clear()
			_ram_peak_mb = 0.0
			_node_peak_count = 0
	else:
		var ms: float = maxf(delta * 1000.0, 0.1)
		_frame_ms_samples.append(ms)
		_cpu_ms_samples.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		_phys_ms_samples.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		var dc: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var prims: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var ram_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		var nodes_cnt: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		_dc_samples.append(dc)
		_prim_samples.append(prims)
		if ram_mb > _ram_peak_mb:
			_ram_peak_mb = ram_mb
		if nodes_cnt > _node_peak_count:
			_node_peak_count = nodes_cnt

		if _stage_elapsed >= dur:
			_record_stage_result(st)
			_advance_stage()
			return

	_live_ui_accum += delta
	if _live_ui_accum >= 0.15:
		_live_ui_accum = 0.0
		_update_live_hud(st, dur)


func _advance_stage() -> void:
	_stage_idx += 1
	if _stage_idx >= _stages.size():
		_complete_benchmark()
		return

	var st: Dictionary = _stages[_stage_idx]
	_stage_elapsed = 0.0
	_in_warmup = true
	_frame_ms_samples.clear()
	_cpu_ms_samples.clear()
	_phys_ms_samples.clear()
	_dc_samples.clear()
	_prim_samples.clear()
	_ram_peak_mb = 0.0
	_node_peak_count = 0

	GameManager.current_day = int(st["day"])
	GameManager.hour_of_day = float(st["hour"])
	GameManager.flashlight_on = bool(st["flashlight"])
	var target_sub: GameManager.Ch1SubZone = st.get("sub_zone", GameManager.Ch1SubZone.POS_SEKTOR_IV) as GameManager.Ch1SubZone
	var sub_changed: bool = (GameManager.ch1_sub_zone != target_sub)
	GameManager.ch1_sub_zone = target_sub
	var target_ch2_zone: GameManager.ForestZone = st.get("ch2_zone", GameManager.ForestZone.LOOP_FOREST) as GameManager.ForestZone
	var ch2_zone_changed: bool = (GameManager.ch2_zone != target_ch2_zone)
	GameManager.ch2_zone = target_ch2_zone
	var target_ch3_sub: GameManager.Ch3SubZone = st.get("ch3_sub", GameManager.Ch3SubZone.DUKUH_SELA_HUB) as GameManager.Ch3SubZone
	var target_ch4_sub: GameManager.Ch4SubZone = st.get("ch4_sub", GameManager.Ch4SubZone.STASIUN_HUB) as GameManager.Ch4SubZone
	var target_ch5_sub: GameManager.Ch5SubZone = st.get("ch5_sub", GameManager.Ch5SubZone.POS_INDUK_HUB) as GameManager.Ch5SubZone
	var target_ch6_sub: GameManager.Ch6SubZone = st.get("ch6_sub", GameManager.Ch6SubZone.RAWA_HUB) as GameManager.Ch6SubZone
	var target_ch7_sub: GameManager.Ch7SubZone = st.get("ch7_sub", GameManager.Ch7SubZone.INTI_HUB) as GameManager.Ch7SubZone
	var chap_sub_changed: bool = (
		GameManager.ch3_sub_zone != target_ch3_sub
		or GameManager.ch4_sub_zone != target_ch4_sub
		or GameManager.ch5_sub_zone != target_ch5_sub
		or GameManager.ch6_sub_zone != target_ch6_sub
		or GameManager.ch7_sub_zone != target_ch7_sub
	)
	GameManager.ch3_sub_zone = target_ch3_sub
	GameManager.ch4_sub_zone = target_ch4_sub
	GameManager.ch5_sub_zone = target_ch5_sub
	GameManager.ch6_sub_zone = target_ch6_sub
	GameManager.ch7_sub_zone = target_ch7_sub
	var sid: String = str(st["id"])
	GameManager.horror_tension = 0.25 if (sid.begins_with("ch2_") or sid.begins_with("ch6_") or sid.begins_with("ch7_")) else 0.0

	var target_chap: GameManager.ChapterId = st["chapter"] as GameManager.ChapterId
	if _stage_idx == 0 or bool(st["rebuild"]) or GameManager.current_chapter != target_chap or sub_changed or ch2_zone_changed or chap_sub_changed:
		GameManager.current_chapter = target_chap
		_main.call("_rebuild_world", target_chap)

	if _main.player != null:
		_main.player.input_locked = true
		_main.player.visible = true
		_main.player.camera.current = true
		if _main.menu_camera != null:
			_main.menu_camera.current = false
		_main.player.call("_apply_flashlight_state")

	_main._atmo_update_accum = 1.0
	_animate_stage_camera(sid, 0.0, float(st["duration"]) + WARMUP_SEC)
	_update_live_hud(st, float(st["duration"]))


func _animate_stage_camera(stage_id: String, t: float, total_t: float) -> void:
	if _main == null or _main.player == null:
		return
	var p: Node3D = _main.player as Node3D
	var u: float = clampf(t / maxf(total_t, 0.1), 0.0, 1.0)

	match stage_id:
		"indoor_pos":
			# Dalam Pos Sektor IV menghadap rak arsip (-4.04, fy, -0.75) & interior ruangan
			var px: float = lerpf(-1.0, -1.6, sin(u * PI))
			var pz: float = lerpf(-1.6, 0.8, u)
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.35
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, lerpf(deg_to_rad(55.0), deg_to_rad(135.0), u), 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-6.0), 0.0, 0.0))
		"forest_grass":
			# Jalan cepat menyusuri jalan setapak hutan untuk uji chunking, rumput dinamis, & terrain shader
			var pz: float = lerpf(-16.0, -54.0, u)
			var px: float = sin(u * TAU) * 1.4
			var py: float = TerrainBuilder.height_at(px, pz, false)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.5) * 0.65, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-10.0), 0.0, 0.0))
		"night_rain":
			# Hutan malam hujan deras + kabut + sapuan 360 derajat penuh
			var pz: float = lerpf(-22.0, -48.0, u)
			var px: float = cos(u * TAU) * 1.8
			var py: float = TerrainBuilder.height_at(px, pz, false)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, u * TAU, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-4.0 + sin(u * TAU) * 8.0), 0.0, 0.0))
		"ch1_kalirejo":
			# Desa Kalirejo asli: menyusuri gang kampung selatan (warung, rumah warga, sumur, lincak, sampai sawah)
			var pz: float = lerpf(32.0, 148.0, u)
			var px: float = TerrainBuilder.kalirejo_gang_x(pz)
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.18
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, PI + sin(u * TAU * 1.5) * 0.48, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-4.5), 0.0, 0.0))
		"ch1_kantor_dinas":
			# Kantor Dinas Kehutanan (halaman depan, gedung kantor, & area parkir belakang)
			var pz: float = lerpf(26.0, -14.0, u)
			var px: float = sin(u * PI) * 2.2
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.15
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU) * 0.55, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-5.0), 0.0, 0.0))
		"ch1_kalirejo_trail":
			# Jalur Setapak Gunung dari belakang Pos Sektor IV menuju pematang sawah Desa Kalirejo
			var pz: float = lerpf(-74.0, 74.0, u)
			var px: float = TerrainBuilder.ch1_mountain_trail_x(pz)
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.22
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, PI + sin(u * TAU) * 0.45, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-6.0), 0.0, 0.0))
		"ch2_forest":
			# Hutan Larangan Bab 2 berkabut pekat + vegetasi terpadat
			var pz: float = lerpf(46.0, 2.0, u)
			var px: float = TerrainBuilder.ch2_trail_x(pz)
			var py: float = TerrainBuilder.height_at(px, pz, true)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.5) * 0.75, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-6.0), 0.0, 0.0))
		"ch2_jurang":
			# Bioma Jurang Akar: jalur akar raksasa & lencana Pak Darma
			var pz: float = lerpf(42.0, -8.0, u)
			var px: float = TerrainBuilder.ch2_trail_x(pz)
			var py: float = TerrainBuilder.height_at(px, pz, true)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU) * 0.65, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-7.0), 0.0, 0.0))
		"ch2_rawa":
			# Bioma Rawa Kabut: hamparan air rawa dangkal + shader swamp_water
			var pz: float = lerpf(44.0, -10.0, u)
			var px: float = TerrainBuilder.ch2_trail_x(pz)
			var py: float = maxf(TerrainBuilder.height_at(px, pz, true), -0.32)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.25) * 0.70, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-8.0), 0.0, 0.0))
		"ch2_pembalak":
			# Bioma Rimba Pembalak: hutan gundul & bekas kamp pembalak
			var pz: float = lerpf(32.0, -24.0, u)
			var px: float = TerrainBuilder.ch2_trail_x(pz)
			var py: float = TerrainBuilder.height_at(px, pz, true)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU) * 0.70, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-5.5), 0.0, 0.0))
		"ch2b_bridge":
			# Melintas di atas Jembatan Gantung Ngarai menuju Gapura Dukuh Sela
			var pz: float = lerpf(42.0, -34.0, u)
			var px: float = sin(u * TAU) * 0.45
			var py: float = maxf(TerrainBuilder.height_at(px, pz, false), 2.35)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU) * 0.55, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-7.0), 0.0, 0.0))
		"ch3_village":
			# Menyusuri poros Desa Tua Dukuh Sela (rumah kayu, lentera, & balai desa)
			var pz: float = lerpf(62.0, 8.0, u)
			var px: float = sin(u * TAU) * 1.8
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.15
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.2) * 0.65, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-5.0), 0.0, 0.0))
		"ch4_station":
			# Stasiun Loko Tua & Depo Rel (peron, gerbong besi, lokomotif, dan lampu stasiun)
			var pz: float = lerpf(54.0, 6.0, u)
			var px: float = lerpf(-3.5, 4.5, sin(u * PI))
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.18
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU) * 0.70, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-4.0), 0.0, 0.0))
		"ch5_hq":
			# Pos Induk Kehutanan (halaman, gerbang utara, dan bangunan kantor utama)
			var pz: float = lerpf(24.0, -10.0, u)
			var px: float = sin(u * PI * 1.5) * 3.0
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.15
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU) * 0.60, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-5.0), 0.0, 0.0))
		"ch6_swamp":
			# Rawa Paku Bumi menyusuri boardwalk kayu di atas air rawa melewati petilasan tengah
			var pz: float = lerpf(50.0, -18.0, u)
			var px: float = sin(u * TAU) * 0.65
			var py: float = maxf(TerrainBuilder.height_at(px, pz, false) + 0.12, 0.05)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.25) * 0.75, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-7.0), 0.0, 0.0))
		"ch7_sanctum":
			# Jantung Wono Peteng mengorbit halaman depan Pendopo Segel Inti & Pohon Beringin Raksasa
			var ang: float = lerpf(-0.65, 0.65, u)
			var rad: float = lerpf(26.0, 14.5, u)
			var px: float = sin(ang) * rad
			var pz: float = cos(ang) * rad
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.25
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, atan2(-px, -pz) + sin(u * TAU) * 0.22, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(4.0 + sin(u * PI) * 6.0), 0.0, 0.0))
		"ch3_sub_ladang", "ch3_sub_sendang", "ch3_sub_lereng", "ch4_sub_gerbong", "ch4_sub_sinyal", "ch4_sub_bengkel", "ch5_sub_genset", "ch5_sub_radio", "ch5_sub_garasi", "ch7_sub_akar", "ch7_sub_gamelan", "ch7_sub_petilasan":
			# Sapuan kamera menyusuri jalur utama sub-zona menuju bangunan/landmark inti di utara
			var pz: float = lerpf(50.0, -16.0, u)
			var px: float = sin(u * TAU) * 1.4
			var py: float = TerrainBuilder.height_at(px, pz, false) + 0.35
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.2) * 0.55, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-5.0), 0.0, 0.0))
		"ch6_sub_camp", "ch6_sub_dermaga", "ch6_sub_sumur":
			# Sapuan kamera sub-zona Rawa Paku Bumi di atas titian/pelataran rawa
			var pz: float = lerpf(50.0, -18.0, u)
			var px: float = sin(u * TAU) * 0.85
			var py: float = maxf(TerrainBuilder.height_at(px, pz, false) + 0.35, 0.28)
			p.global_position = Vector3(px, py, pz)
			p.rotation = Vector3(0.0, sin(u * TAU * 1.2) * 0.60, 0.0)
			if p.has_node("Head"):
				_set_player_head_rot(p, Vector3(deg_to_rad(-6.0), 0.0, 0.0))

	if _main.forest_spawner != null:
		_main.forest_spawner.update_player_focus(p.global_position)


func _record_stage_result(st: Dictionary) -> void:
	var n: int = _frame_ms_samples.size()
	if n == 0:
		return

	var sum_ms: float = 0.0
	var max_ms: float = 0.0
	var sorted_ms: Array[float] = []
	sorted_ms.resize(n)
	for i: int in range(n):
		var v: float = _frame_ms_samples[i]
		sum_ms += v
		if v > max_ms:
			max_ms = v
		sorted_ms[i] = v
	sorted_ms.sort()

	var avg_ms: float = sum_ms / float(n)
	var avg_fps: float = 1000.0 / maxf(avg_ms, 0.1)
	var min_fps: float = 1000.0 / maxf(max_ms, 0.1)
	# 1% Low FPS = 1000 / frame time persentil ke-99 (indikator stutter paling akurat)
	var p99_idx: int = clampi(int(floorf(float(n) * 0.99)), 0, n - 1)
	var p99_ms: float = sorted_ms[p99_idx]
	var low1_fps: float = 1000.0 / maxf(p99_ms, 0.1)

	var sum_dc: int = 0
	var max_dc: int = 0
	for dc: int in _dc_samples:
		sum_dc += dc
		if dc > max_dc:
			max_dc = dc
	var avg_dc: float = float(sum_dc) / float(maxi(1, _dc_samples.size()))

	var sum_prim: int = 0
	for pr: int in _prim_samples:
		sum_prim += pr
	var avg_prim: int = int(float(sum_prim) / float(maxi(1, _prim_samples.size())))

	var sum_cpu: float = 0.0
	var max_cpu: float = 0.0
	for cm: float in _cpu_ms_samples:
		sum_cpu += cm
		if cm > max_cpu:
			max_cpu = cm
	var avg_cpu: float = sum_cpu / float(maxi(1, _cpu_ms_samples.size()))

	var sum_phys: float = 0.0
	var max_phys: float = 0.0
	for pm: float in _phys_ms_samples:
		sum_phys += pm
		if pm > max_phys:
			max_phys = pm
	var avg_phys: float = sum_phys / float(maxi(1, _phys_ms_samples.size()))

	_stage_results.append({
		"name": str(st["name"]),
		"frames": n,
		"avg_fps": avg_fps,
		"low1_fps": low1_fps,
		"min_fps": min_fps,
		"avg_ms": avg_ms,
		"max_ms": max_ms,
		"avg_cpu_ms": avg_cpu,
		"max_cpu_ms": max_cpu,
		"avg_phys_ms": avg_phys,
		"max_phys_ms": max_phys,
		"nodes": _node_peak_count,
		"avg_dc": avg_dc,
		"max_dc": max_dc,
		"avg_prim": avg_prim,
		"ram_mb": _ram_peak_mb,
		"thermal_str": DeviceThermalMonitor.format_compact_bench(),
	})
	_track_thermal_peaks(DeviceThermalMonitor.get_snapshot())


func _complete_benchmark() -> void:
	active = false
	_hud_bar.visible = false
	_thermal_end = DeviceThermalMonitor.force_refresh().duplicate()
	_track_thermal_peaks(_thermal_end)
	_last_report_text = _build_report_text()
	_last_saved_paths = _export_report_txt(_last_report_text)

	_result_box.text = _last_report_text
	if _last_saved_paths.is_empty():
		_path_lbl.text = "Gagal menulis file .txt (gunakan tombol Salin Hasil di bawah)."
	else:
		_path_lbl.text = "Tersimpan ke:\n" + "\n".join(_last_saved_paths)
	if _result_title_lbl != null:
		var all_cnt_t: int = _get_all_stage_defs().size()
		_result_title_lbl.text = "HASIL BENCHMARK SEMUA MAP - WONO PETENG" if _stage_results.size() >= all_cnt_t else ("HASIL BENCHMARK (%d/%d SCENE) - WONO PETENG" % [_stage_results.size(), all_cnt_t])
	_copy_btn.text = "SALIN HASIL (CLIPBOARD)"
	_result_overlay.visible = true


func _build_report_text() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var ts_str: String = "%04d-%02d-%02d %02d:%02d:%02d" % [
		int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1)),
		int(dt.get("hour", 0)), int(dt.get("minute", 0)), int(dt.get("second", 0))
	]
	var app_ver: String = PatchLoader.get_display_version().trim_prefix("v") if PatchLoader != null else str(ProjectSettings.get_setting("application/config/version", "0.79.0"))
	var eng_v: Dictionary = Engine.get_version_info()
	var godot_ver: String = "%d.%d.%d" % [int(eng_v.get("major", 4)), int(eng_v.get("minor", 8)), int(eng_v.get("patch", 0))]
	var win_sz: Vector2i = DisplayServer.window_get_size()
	var vp: Viewport = get_viewport()
	var sc3d: float = vp.scaling_3d_scale if vp != null else GameManager.gfx_render_scale
	var render_w: int = int(roundf(float(win_sz.x) * sc3d))
	var render_h: int = int(roundf(float(win_sz.y) * sc3d))

	var lines: PackedStringArray = PackedStringArray()
	lines.append("============================================================")
	var all_count: int = _get_all_stage_defs().size()
	var rep_scope: String = "SEMUA MAP" if _stage_results.size() >= all_count else ("%d/%d SCENE PILIHAN" % [_stage_results.size(), all_count])
	var ren_method: String = RenderingServer.get_current_rendering_method()
	var ren_tag: String = "VULKAN" if (ren_method == "mobile" or ren_method == "forward_plus") else "GLES3"
	lines.append("WONO PETENG - LAPORAN BENCHMARK %s (%s)" % [rep_scope, ren_tag])
	lines.append("============================================================")
	lines.append("Waktu Uji     : %s" % ts_str)
	lines.append("Versi Game    : v%s (Godot %s | %s)" % [app_ver, godot_ver, RenderingServer.get_current_rendering_method()])
	lines.append("Perangkat     : %s | %s" % [OS.get_name(), OS.get_model_name()])
	lines.append("CPU           : %s (%d core)" % [OS.get_processor_name(), OS.get_processor_count()])
	lines.append("GPU           : %s (%s)" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()])
	lines.append("Resolusi      : Layar %dx%d | Render 3D %dx%d (Skala %.2fx)" % [win_sz.x, win_sz.y, render_w, render_h, sc3d])
	var live_msaa: String = "2X" if (vp != null and vp.msaa_3d == Viewport.MSAA_2X) else "OFF"
	var live_fsr: String = "FSR1" if (vp != null and vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR) else "BILINEAR"
	var live_glow: String = "ON" if (_main != null and _main.world_env != null and _main.world_env.environment != null and _main.world_env.environment.glow_enabled) else "OFF"
	var live_pfx: String = "ON" if (_main != null and _main._post_fx_layer != null and _main._post_fx_layer.visible) else "OFF"
	lines.append("Preset Grafis : %s | Max FPS: %d (Engine:%d) | Shadows: %s | LowFX: %s | Rumput: %.0fm" % [
		GameManager.gfx_preset.to_upper(),
		GameManager.gfx_max_fps,
		Engine.max_fps,
		"ON" if GameManager.gfx_shadows_enabled else "OFF",
		"ON" if GameManager.gfx_low_fx else "OFF",
		GameManager.gfx_grass_distance
	])
	var live_swappy: String = "ON" if bool(ProjectSettings.get_setting("display/window/frame_pacing/android/enable_frame_pacing", true)) else "OFF"
	var live_vsync: int = DisplayServer.window_get_vsync_mode()
	lines.append("Pipeline 3D   : MSAA %s | Scale %s | Glow %s | PostFX %s | Swappy %s | VSync %d" % [live_msaa, live_fsr, live_glow, live_pfx, live_swappy, live_vsync])
	lines.append("Total Skenario: %d Map / Skenario" % _stage_results.size())
	lines.append("------------------------------------------------------------")

	var total_avg_fps: float = 0.0
	var total_low1: float = 0.0
	var total_dc: float = 0.0
	var peak_dc_all: int = 0
	var peak_ram_all: float = 0.0
	var worst_name: String = "-"
	var worst_fps: float = 9999.0
	var best_name: String = "-"
	var best_fps: float = 0.0

	for r: Dictionary in _stage_results:
		var r_avg: float = float(r["avg_fps"])
		var r_name: String = str(r["name"])
		lines.append("%s (%d frame)" % [r_name, int(r["frames"])])
		lines.append("  FPS        : Avg %.1f | 1%% Low %.1f | Min %.1f" % [r_avg, float(r["low1_fps"]), float(r["min_fps"])])
		lines.append("  Frame Time : Avg %.1f ms | Max %.1f ms" % [float(r["avg_ms"]), float(r["max_ms"])])
		lines.append("  Render     : Avg DC %.0f (Max %d) | Avg Primitives %dK | RAM %.0f MB" % [
			float(r["avg_dc"]), int(r["max_dc"]), int(int(r["avg_prim"]) / 1000), float(r["ram_mb"])
		])
		lines.append("  CPU / Phys : Process Avg %.2f ms (Max %.2f ms) | Physics Avg %.2f ms (Max %.2f ms) | Nodes %d" % [
			float(r.get("avg_cpu_ms", 0.0)), float(r.get("max_cpu_ms", 0.0)),
			float(r.get("avg_phys_ms", 0.0)), float(r.get("max_phys_ms", 0.0)),
			int(r.get("nodes", 0))
		])
		var t_str: String = str(r.get("thermal_str", ""))
		if not t_str.is_empty():
			lines.append("  Suhu       : %s" % t_str)
		lines.append("")
		total_avg_fps += r_avg
		total_low1 += float(r["low1_fps"])
		total_dc += float(r["avg_dc"])
		peak_dc_all = maxi(peak_dc_all, int(r["max_dc"]))
		peak_ram_all = maxf(peak_ram_all, float(r["ram_mb"]))
		if r_avg < worst_fps:
			worst_fps = r_avg
			worst_name = r_name
		if r_avg > best_fps:
			best_fps = r_avg
			best_name = r_name

	var st_cnt: float = float(maxi(1, _stage_results.size()))
	var ov_fps: float = total_avg_fps / st_cnt
	var ov_low1: float = total_low1 / st_cnt
	var ov_dc: float = total_dc / st_cnt

	var rating: String = "PERLU OPTIMASI / TURUNKAN PRESET"
	if ov_fps >= 52.0 and ov_low1 >= 40.0:
		rating = "SANGAT LANCAR (60 FPS CLASS)"
	elif ov_fps >= 38.0 and ov_low1 >= 28.0:
		rating = "LANCAR (45 FPS CLASS)"
	elif ov_fps >= 26.0 and ov_low1 >= 20.0:
		rating = "STABIL PLAYABLE (30 FPS CLASS)"

	lines.append("------------------------------------------------------------")
	lines.append("RINGKASAN KESELURUHAN (%d MAP)" % _stage_results.size())
	lines.append("  Rata-rata FPS     : %.1f FPS (1%% Low: %.1f FPS)" % [ov_fps, ov_low1])
	lines.append("  Map Terberat      : %s (%.1f FPS)" % [worst_name, worst_fps if worst_fps < 9000.0 else 0.0])
	lines.append("  Map Paling Ringan : %s (%.1f FPS)" % [best_name, best_fps])
	lines.append("  Rata-rata DC      : %.0f (Puncak: %d DC)" % [ov_dc, peak_dc_all])
	lines.append("  Puncak RAM Statis : %.0f MB" % peak_ram_all)
	var bat_s: float = float(_thermal_start.get("battery_c", -1.0))
	var bat_e: float = float(_thermal_end.get("battery_c", -1.0))
	if bat_s > 0.0 or bat_e > 0.0 or _peak_bat_c > 0.0:
		lines.append("  Suhu Baterai      : %.1f°C -> %.1f°C (Puncak: %.1f°C)" % [
			bat_s if bat_s > 0.0 else _peak_bat_c,
			bat_e if bat_e > 0.0 else _peak_bat_c,
			maxf(_peak_bat_c, maxf(bat_s, bat_e))
		])
	var cpu_s: float = float(_thermal_start.get("cpu_c", -1.0))
	var cpu_e: float = float(_thermal_end.get("cpu_c", -1.0))
	if cpu_s > 0.0 or cpu_e > 0.0 or _peak_cpu_c > 0.0:
		lines.append("  Suhu CPU          : %.1f°C -> %.1f°C (Puncak: %.1f°C)" % [
			cpu_s if cpu_s > 0.0 else _peak_cpu_c,
			cpu_e if cpu_e > 0.0 else _peak_cpu_c,
			maxf(_peak_cpu_c, maxf(cpu_s, cpu_e))
		])
	var gpu_s: float = float(_thermal_start.get("gpu_c", -1.0))
	var gpu_e: float = float(_thermal_end.get("gpu_c", -1.0))
	if gpu_s > 0.0 or gpu_e > 0.0 or _peak_gpu_c > 0.0:
		lines.append("  Suhu GPU          : %.1f°C -> %.1f°C (Puncak: %.1f°C)" % [
			gpu_s if gpu_s > 0.0 else _peak_gpu_c,
			gpu_e if gpu_e > 0.0 else _peak_gpu_c,
			maxf(_peak_gpu_c, maxf(gpu_s, gpu_e))
		])
	var ts_s: String = str(_thermal_start.get("thermal_label", ""))
	var ts_e: String = str(_thermal_end.get("thermal_label", ""))
	var ts_pk: String = DeviceThermalMonitor.thermal_status_to_label(_peak_thermal_status)
	if not ts_s.is_empty() or not ts_e.is_empty() or not ts_pk.is_empty():
		var hr_txt: String = (" | Beban Termal Puncak: %d%%" % int(roundf(_peak_headroom * 100.0))) if _peak_headroom >= 0.0 else ""
		lines.append("  Status Termal OS  : %s -> %s (Puncak: %s%s)" % [
			ts_s if not ts_s.is_empty() else "-",
			ts_e if not ts_e.is_empty() else "-",
			ts_pk if not ts_pk.is_empty() else "-",
			hr_txt
		])
	var pct_s: int = int(_thermal_start.get("battery_pct", -1))
	var pct_e: int = int(_thermal_end.get("battery_pct", -1))
	if pct_s >= 0 and pct_e >= 0:
		lines.append("  Baterai           : %d%% -> %d%% (%+d%%)" % [pct_s, pct_e, pct_e - pct_s])
	var diag_str: String = DeviceThermalMonitor.get_diag_string()
	if not diag_str.is_empty() and _peak_bat_c <= 0.0 and _peak_thermal_status < 0:
		lines.append("  Diagnostik Termal : %s" % diag_str)
	lines.append("  Status Performa   : %s" % rating)
	lines.append("============================================================")
	return "\n".join(lines)


func _export_report_txt(report_text: String) -> PackedStringArray:
	var saved: PackedStringArray = PackedStringArray()
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var fname: String = "wono_peteng_bench_%04d%02d%02d_%02d%02d%02d_%s.txt" % [
		int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1)),
		int(dt.get("hour", 0)), int(dt.get("minute", 0)), int(dt.get("second", 0)),
		GameManager.gfx_preset
	]

	# 1. Selalu simpan di user://benchmarks/ (100% aman di Android tanpa izin storage tambahan)
	DirAccess.make_dir_recursive_absolute("user://benchmarks")
	var user_path: String = "user://benchmarks/" + fname
	var f1: FileAccess = FileAccess.open(user_path, FileAccess.WRITE)
	if f1 != null:
		f1.store_string(report_text)
		f1.close()
		saved.append(ProjectSettings.globalize_path(user_path))

	# 2. Coba simpan salinan di folder Download agar mudah dibuka lewat File Manager
	var dl_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if not dl_dir.is_empty():
		var dl_path: String = dl_dir.path_join(fname)
		var f2: FileAccess = FileAccess.open(dl_path, FileAccess.WRITE)
		if f2 != null:
			f2.store_string(report_text)
			f2.close()
			saved.append(dl_path)

	return saved


func _update_live_hud(st: Dictionary, dur: float) -> void:
	var fps_v: int = int(Performance.get_monitor(Performance.TIME_FPS))
	var ms_v: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var dc_v: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var prim_k: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0)
	var ram_mb: int = int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)

	if _in_warmup:
		_stage_lbl.text = "%s  (Pemanasan Shader...)" % str(st["name"])
		_progress_bar.value = 0.0
	else:
		var rem: float = maxf(0.0, dur - _stage_elapsed)
		_stage_lbl.text = "%s  (Sisa %.1f dtk)" % [str(st["name"]), rem]
		_progress_bar.value = clampf((_stage_elapsed / maxf(dur, 0.1)) * 100.0, 0.0, 100.0)

	var t_snap: Dictionary = DeviceThermalMonitor.get_snapshot()
	_track_thermal_peaks(t_snap)
	var t_live: String = DeviceThermalMonitor.format_compact_bench()
	var t_suffix: String = "" if t_live.is_empty() else ("  |  " + t_live)
	_metrics_lbl.text = "FPS: %d (%.1f ms)  |  DC: %d  |  Tris: %dK  |  RAM: %d MB  |  Preset: %s%s" % [
		fps_v, ms_v, dc_v, prim_k, ram_mb, GameManager.gfx_preset.to_upper(), t_suffix
	]


func _track_thermal_peaks(snap: Dictionary) -> void:
	var bc: float = float(snap.get("battery_c", -1.0))
	if bc > _peak_bat_c:
		_peak_bat_c = bc
	var cc: float = float(snap.get("cpu_c", -1.0))
	if cc > _peak_cpu_c:
		_peak_cpu_c = cc
	var gc: float = float(snap.get("gpu_c", -1.0))
	if gc > _peak_gpu_c:
		_peak_gpu_c = gc
	var st_code: int = int(snap.get("thermal_status", -1))
	if st_code > _peak_thermal_status:
		_peak_thermal_status = st_code
	var hr: float = float(snap.get("headroom", -1.0))
	if hr > _peak_headroom:
		_peak_headroom = hr


func _finish_and_restore() -> void:
	visible = false
	_picker_overlay.visible = false
	_result_overlay.visible = false
	_hud_bar.visible = false

	if not _saved_state.is_empty():
		GameManager.current_day = int(_saved_state.get("day", 1))
		GameManager.hour_of_day = float(_saved_state.get("hour", 17.65))
		GameManager.flashlight_on = bool(_saved_state.get("flashlight_on", false))
		GameManager.ch1_sub_zone = _saved_state.get("ch1_sub_zone", GameManager.Ch1SubZone.POS_SEKTOR_IV)
		GameManager.ch2_zone = _saved_state.get("ch2_zone", GameManager.ForestZone.LOOP_FOREST)
		GameManager.ch3_sub_zone = _saved_state.get("ch3_sub_zone", GameManager.Ch3SubZone.DUKUH_SELA_HUB)
		GameManager.ch4_sub_zone = _saved_state.get("ch4_sub_zone", GameManager.Ch4SubZone.STASIUN_HUB)
		GameManager.ch5_sub_zone = _saved_state.get("ch5_sub_zone", GameManager.Ch5SubZone.POS_INDUK_HUB)
		GameManager.ch6_sub_zone = _saved_state.get("ch6_sub_zone", GameManager.Ch6SubZone.RAWA_HUB)
		GameManager.ch7_sub_zone = _saved_state.get("ch7_sub_zone", GameManager.Ch7SubZone.INTI_HUB)
		GameManager.health = float(_saved_state.get("health", 100.0))
		GameManager.stamina = float(_saved_state.get("stamina", 100.0))
		GameManager.current_chapter = GameManager.ChapterId.CHAPTER_1
		GameManager.set_state(GameManager.GameState.MAIN_MENU)
		_saved_state.clear()

	if _main != null:
		_main.call("_rebuild_world", GameManager.ChapterId.CHAPTER_1)
		if _main.player != null:
			_main.player.input_locked = false
		if _main.mobile_hud != null and _main.mobile_hud.has_method("set_benchmark_mode"):
			_main.mobile_hud.call("set_benchmark_mode", false)

	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	finished.emit()


func _style_clean_button(btn: Button, primary: bool = false) -> void:
	var n_sb: StyleBoxFlat = StyleBoxFlat.new()
	n_sb.bg_color = Color(0.92, 0.94, 0.96, 0.94) if primary else Color(0.11, 0.12, 0.14, 0.88)
	n_sb.border_color = Color(1.0, 1.0, 1.0, 0.22)
	n_sb.set_border_width_all(1)
	n_sb.set_corner_radius_all(8)
	n_sb.set_content_margin_all(8)

	var h_sb: StyleBoxFlat = n_sb.duplicate() as StyleBoxFlat
	h_sb.bg_color = Color(1.0, 1.0, 1.0, 1.0) if primary else Color(0.18, 0.20, 0.23, 0.94)
	h_sb.border_color = Color(1.0, 1.0, 1.0, 0.42)

	var p_sb: StyleBoxFlat = n_sb.duplicate() as StyleBoxFlat
	p_sb.bg_color = Color(0.80, 0.83, 0.86, 0.94) if primary else Color(0.08, 0.09, 0.11, 0.95)

	btn.add_theme_stylebox_override("normal", n_sb)
	btn.add_theme_stylebox_override("hover", h_sb)
	btn.add_theme_stylebox_override("pressed", p_sb)
	btn.add_theme_stylebox_override("focus", h_sb)
	var txt_col: Color = Color(0.06, 0.07, 0.09) if primary else Color(0.92, 0.94, 0.96)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", txt_col)
	btn.add_theme_color_override("font_pressed_color", txt_col)


func _build_ui() -> void:
	# 1. Bar Live Benchmark di bagian atas layar (Clean Monochrome Glass)
	_hud_bar = PanelContainer.new()
	_hud_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hud_bar.offset_left = 18
	_hud_bar.offset_right = -18
	_hud_bar.offset_top = 14
	_hud_bar.offset_bottom = 96
	var bar_sb: StyleBoxFlat = StyleBoxFlat.new()
	bar_sb.bg_color = Color(0.05, 0.055, 0.065, 0.88)
	bar_sb.border_color = Color(1.0, 1.0, 1.0, 0.18)
	bar_sb.set_border_width_all(1)
	bar_sb.set_corner_radius_all(10)
	bar_sb.set_content_margin_all(10)
	_hud_bar.add_theme_stylebox_override("panel", bar_sb)
	add_child(_hud_bar)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	_hud_bar.add_child(hb)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	hb.add_child(vb)

	_stage_lbl = Label.new()
	_stage_lbl.text = "Menyiapkan Benchmark Semua Map..."
	_stage_lbl.add_theme_font_size_override("font_size", 15)
	_stage_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	vb.add_child(_stage_lbl)

	_metrics_lbl = Label.new()
	_metrics_lbl.text = "FPS: -- | DC: --"
	_metrics_lbl.add_theme_font_size_override("font_size", 13)
	_metrics_lbl.add_theme_color_override("font_color", Color(0.76, 0.79, 0.84))
	vb.add_child(_metrics_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(0, 6)
	var pb_bg: StyleBoxFlat = StyleBoxFlat.new()
	pb_bg.bg_color = Color(1.0, 1.0, 1.0, 0.12)
	pb_bg.set_corner_radius_all(3)
	var pb_fill: StyleBoxFlat = StyleBoxFlat.new()
	pb_fill.bg_color = Color(0.94, 0.96, 0.99, 0.95)
	pb_fill.set_corner_radius_all(3)
	_progress_bar.add_theme_stylebox_override("background", pb_bg)
	_progress_bar.add_theme_stylebox_override("fill", pb_fill)
	vb.add_child(_progress_bar)

	var cancel_btn: Button = Button.new()
	cancel_btn.text = "BATALKAN"
	cancel_btn.custom_minimum_size = Vector2(108, 44)
	cancel_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(cancel_btn, false)
	cancel_btn.pressed.connect(cancel_benchmark)
	hb.add_child(cancel_btn)

	# 1B. Popup Pilih Scene Benchmark (Pilih Spesifik atau Check All)
	_picker_overlay = ColorRect.new()
	_picker_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picker_overlay.color = Color(0.02, 0.025, 0.03, 0.88)
	_picker_overlay.visible = false
	add_child(_picker_overlay)

	var p_center: CenterContainer = CenterContainer.new()
	p_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picker_overlay.add_child(p_center)

	var p_card: PanelContainer = PanelContainer.new()
	p_card.custom_minimum_size = Vector2(680, 500)
	var p_card_sb: StyleBoxFlat = StyleBoxFlat.new()
	p_card_sb.bg_color = Color(0.06, 0.065, 0.075, 0.96)
	p_card_sb.border_color = Color(1.0, 1.0, 1.0, 0.18)
	p_card_sb.set_border_width_all(1)
	p_card_sb.set_corner_radius_all(14)
	p_card_sb.set_content_margin_all(18)
	p_card.add_theme_stylebox_override("panel", p_card_sb)
	p_center.add_child(p_card)

	var pvb: VBoxContainer = VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 10)
	p_card.add_child(pvb)

	var p_title: Label = Label.new()
	p_title.text = "PILIH SCENE BENCHMARK - WONO PETENG"
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_title.add_theme_font_size_override("font_size", 17)
	p_title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	pvb.add_child(p_title)

	_picker_count_lbl = Label.new()
	_picker_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_picker_count_lbl.add_theme_font_size_override("font_size", 12)
	_picker_count_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.81))
	pvb.add_child(_picker_count_lbl)

	var quick_row: HBoxContainer = HBoxContainer.new()
	quick_row.add_theme_constant_override("separation", 10)
	pvb.add_child(quick_row)

	var btn_all: Button = Button.new()
	btn_all.text = "PILIH SEMUA (CHECK ALL)"
	btn_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_all.custom_minimum_size = Vector2(0, 38)
	btn_all.add_theme_font_size_override("font_size", 12)
	_style_clean_button(btn_all, false)
	btn_all.pressed.connect(func() -> void: _set_all_picker_checks(true))
	quick_row.add_child(btn_all)

	var btn_sub: Button = Button.new()
	btn_sub.text = "HANYA SUB-ZONA (18)"
	btn_sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_sub.custom_minimum_size = Vector2(0, 38)
	btn_sub.add_theme_font_size_override("font_size", 12)
	_style_clean_button(btn_sub, false)
	btn_sub.pressed.connect(_set_subzone_picker_checks)
	quick_row.add_child(btn_sub)

	var btn_none: Button = Button.new()
	btn_none.text = "HAPUS PILIHAN (UNCHECK ALL)"
	btn_none.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_none.custom_minimum_size = Vector2(0, 38)
	btn_none.add_theme_font_size_override("font_size", 12)
	_style_clean_button(btn_none, false)
	btn_none.pressed.connect(func() -> void: _set_all_picker_checks(false))
	quick_row.add_child(btn_none)

	var sc_panel: PanelContainer = PanelContainer.new()
	sc_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc_panel.custom_minimum_size = Vector2(0, 290)
	var sc_sb: StyleBoxFlat = StyleBoxFlat.new()
	sc_sb.bg_color = Color(0.035, 0.04, 0.048, 0.96)
	sc_sb.border_color = Color(1.0, 1.0, 1.0, 0.12)
	sc_sb.set_border_width_all(1)
	sc_sb.set_corner_radius_all(8)
	sc_sb.set_content_margin_all(10)
	sc_panel.add_theme_stylebox_override("panel", sc_sb)
	pvb.add_child(sc_panel)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc_panel.add_child(sc)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	sc.add_child(grid)

	_picker_checks.clear()
	var all_stage_defs: Array[Dictionary] = _get_all_stage_defs()
	for s_idx: int in range(all_stage_defs.size()):
		var sdef: Dictionary = all_stage_defs[s_idx]
		var sid_str: String = str(sdef["id"])
		var cb: CheckBox = CheckBox.new()
		cb.text = "%d. %s" % [s_idx + 1, str(sdef["name"])]
		cb.button_pressed = true
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.custom_minimum_size = Vector2(0, 38)
		cb.add_theme_font_size_override("font_size", 12)
		cb.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95))
		cb.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
		cb.add_theme_color_override("font_pressed_color", Color(0.96, 0.98, 1.0))
		cb.toggled.connect(func(_pressed: bool) -> void: _refresh_picker_summary())
		grid.add_child(cb)
		_picker_checks[sid_str] = cb

	var p_btn_row: HBoxContainer = HBoxContainer.new()
	p_btn_row.add_theme_constant_override("separation", 10)
	pvb.add_child(p_btn_row)

	_picker_start_btn = Button.new()
	_picker_start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picker_start_btn.custom_minimum_size = Vector2(0, 44)
	_picker_start_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(_picker_start_btn, true)
	_picker_start_btn.pressed.connect(func() -> void:
		var chosen: PackedStringArray = _get_checked_stage_ids()
		if not chosen.is_empty():
			start_benchmark(chosen)
	)
	p_btn_row.add_child(_picker_start_btn)

	var p_cancel_btn: Button = Button.new()
	p_cancel_btn.text = "BATAL"
	p_cancel_btn.custom_minimum_size = Vector2(120, 44)
	p_cancel_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(p_cancel_btn, false)
	p_cancel_btn.pressed.connect(_close_picker)
	p_btn_row.add_child(p_cancel_btn)

	_refresh_picker_summary()

	# 2. Popup Hasil Benchmark + Export .txt + Salin ke Clipboard
	_result_overlay = ColorRect.new()
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.color = Color(0.02, 0.025, 0.03, 0.88)
	_result_overlay.visible = false
	add_child(_result_overlay)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 480)
	var card_sb: StyleBoxFlat = StyleBoxFlat.new()
	card_sb.bg_color = Color(0.06, 0.065, 0.075, 0.96)
	card_sb.border_color = Color(1.0, 1.0, 1.0, 0.18)
	card_sb.set_border_width_all(1)
	card_sb.set_corner_radius_all(14)
	card_sb.set_content_margin_all(18)
	card.add_theme_stylebox_override("panel", card_sb)
	center.add_child(card)

	var cvb: VBoxContainer = VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	card.add_child(cvb)

	_result_title_lbl = Label.new()
	_result_title_lbl.text = "HASIL BENCHMARK SEMUA MAP - WONO PETENG"
	_result_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title_lbl.add_theme_font_size_override("font_size", 17)
	_result_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	cvb.add_child(_result_title_lbl)

	_path_lbl = Label.new()
	_path_lbl.text = ""
	_path_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_path_lbl.add_theme_font_size_override("font_size", 11)
	_path_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.81))
	cvb.add_child(_path_lbl)

	_result_box = TextEdit.new()
	_result_box.editable = false
	_result_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_result_box.custom_minimum_size = Vector2(0, 290)
	_result_box.add_theme_font_size_override("font_size", 12)
	var tb_sb: StyleBoxFlat = StyleBoxFlat.new()
	tb_sb.bg_color = Color(0.035, 0.04, 0.048, 0.96)
	tb_sb.border_color = Color(1.0, 1.0, 1.0, 0.12)
	tb_sb.set_border_width_all(1)
	tb_sb.set_corner_radius_all(8)
	tb_sb.set_content_margin_all(10)
	_result_box.add_theme_stylebox_override("normal", tb_sb)
	_result_box.add_theme_stylebox_override("read_only", tb_sb)
	_result_box.add_theme_color_override("font_readonly_color", Color(0.90, 0.92, 0.95))
	cvb.add_child(_result_box)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	cvb.add_child(btn_row)

	_copy_btn = Button.new()
	_copy_btn.text = "SALIN HASIL (CLIPBOARD)"
	_copy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_copy_btn.custom_minimum_size = Vector2(0, 44)
	_copy_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(_copy_btn, true)
	_copy_btn.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(_last_report_text)
		_copy_btn.text = "TERSALIN KE CLIPBOARD!"
	)
	btn_row.add_child(_copy_btn)

	var pick_btn: Button = Button.new()
	pick_btn.text = "PILIH SCENE"
	pick_btn.custom_minimum_size = Vector2(124, 44)
	pick_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(pick_btn, false)
	pick_btn.pressed.connect(func() -> void:
		_result_overlay.visible = false
		open_benchmark_picker()
	)
	btn_row.add_child(pick_btn)

	var retry_btn: Button = Button.new()
	retry_btn.text = "ULANGI"
	retry_btn.custom_minimum_size = Vector2(104, 44)
	retry_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(retry_btn, false)
	retry_btn.pressed.connect(func() -> void:
		_result_overlay.visible = false
		start_benchmark(_last_selected_ids)
	)
	btn_row.add_child(retry_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "TUTUP"
	close_btn.custom_minimum_size = Vector2(120, 44)
	close_btn.add_theme_font_size_override("font_size", 13)
	_style_clean_button(close_btn, false)
	close_btn.pressed.connect(_finish_and_restore)
	btn_row.add_child(close_btn)

func _set_player_head_rot(p: Node, rot: Vector3) -> void:
	if p == null or not is_instance_valid(p):
		return
	var head: Node3D = p.get_node_or_null("Head") as Node3D
	if head != null:
		head.rotation = rot
