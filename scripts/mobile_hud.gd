extends Control

# Dual-Mode HUD + Clean Monochrome Glass UI + Working Smartphone Messenger UI + Field-Journal Quest Panel
# + 5-Slot Hotbar + Instant Multi-Touch Android Controls (Zero Blocking Containers)

signal cutscene_skip_requested()
signal qte_tapped()
signal runner_action(act: String)
signal game_over_retry_requested()
signal cutscene_choice_selected(choice_id: String)
signal benchmark_requested()
signal menu_start_transition_requested(on_done: Callable)

var _player: PlayerController = null
var _cutscene_active: bool = false
var _cutscene_overlay: Control = null
var _cutscene_skip_btn: Button = null
var _cutscene_sub_bg: PanelContainer = null
var _cutscene_sub_label: Label = null
var _cutscene_sub_tween: Tween = null
var _cutscene_chat_panel: PanelContainer = null
var _cutscene_chat_sender: Label = null
var _cutscene_chat_vbox: VBoxContainer = null
var _cutscene_choice_panel: PanelContainer = null
var _cutscene_choice_title: Label = null
var _cutscene_choice_vbox: VBoxContainer = null
var _has_unread_intro_chat: bool = false

# Multi-touch tracking (diproses di _unhandled_input agar TIDAK PERNAH bentrok dengan tombol HUD!)
var _joy_touch_index: int = -1
var _joy_center: Vector2 = Vector2.ZERO
var _joy_radius: float = 68.0
var _look_touch_index: int = -1
var _hud_buttons: Array[Control] = []

# UI Nodes
var _main_menu_panel: Control
var _continue_btn: Button
var _menu_font_title: Font = null
var _menu_font_body: Font = null
var _menu_root_vbox: VBoxContainer = null
var _menu_scroll: ScrollContainer = null
var _menu_swipe_active: bool = false
var _menu_swipe_moved: bool = false
var _menu_swipe_start_y: float = 0.0
var _menu_swipe_start_scroll: int = 0
var _menu_play_sub_vbox: VBoxContainer = null
var _menu_start_continue_btn: Button = null
var _menu_sub_load_slot_btn: Button = null
var _menu_fade_curtain: ColorRect = null
var _menu_transition_busy: bool = false
var _tab_ach_btn: Button = null
var _tab_credits_btn: Button = null
var _opt_touch_toggle_btn: Button
var _opt_camera_mode_btn: Button
var _opt_renderer_btn: Button
var _renderer_confirm_modal: Control = null
var _cam_mode_hud_btn: Button = null
var _cam_mode_hud_icon: TextureRect = null
var _cam_fps_icon_tex: Texture2D = null
var _cam_tps_icon_tex: Texture2D = null
var _shoulder_fl_hud_btn: Button = null
var _gameplay_hud: Control
var _touch_layer: Control
var _pause_panel: Control
var _settings_panel: Control
var _credits_panel: Control
var _update_panel: Control = null
var _auto_update_checked: bool = false
var _auto_update_in_progress: bool = false
var _update_ver_lbl: Label = null
var _update_status_lbl: Label = null
var _update_notes_lbl: Label = null
var _update_progress_bar: ProgressBar = null
var _update_action_btn: Button = null
var _update_recheck_btn: Button = null
var _update_menu_btn: Button = null
var _update_action_mode: String = "check"
var _difficulty_panel: Control = null
var _difficulty_card_btns: Array[Button] = []
var _difficulty_title_lbls: Array[Label] = []
var _difficulty_badge_lbls: Array[Label] = []
var _pending_new_game_difficulty: int = GameManager.Difficulty.NORMAL
var _save_slot_panel: Control = null
var _save_slot_close_btn: Button = null
var _debug_popup_panel: Control = null
var _debug_hud_btn: Button = null
var _debug_quick_panel: PanelContainer = null
var _warung_shop_panel: Control = null
var _warung_card: PanelContainer = null
var _warung_saldo_label: Label = null
var _warung_saldo_pill: PanelContainer = null
var _warung_discount_badge: PanelContainer = null
var _warung_title_label: Label = null
var _warung_sub_label: Label = null
var _warung_tab_buttons: Dictionary = {}
var _warung_content_vb: VBoxContainer = null
var _warung_active_tab: String = "buy"
var _ch7_handgun_toggle_btn: Button = null
var _ch7_handgun_ammo_lbl: Label = null
var _shoot_icon_tex: Texture2D = null
var _handgun_icon_tex: Texture2D = null
var _case_board_icon_tex: Texture2D = null
var _ch7_crosshair_root: Control = null
var _ch7_hitmarker_root: Control = null
var _ch7_hitmarker_bars: Array[ColorRect] = []
var _ch7_hitmarker_tween: Tween = null
var _ch7_crosshair_ticks: Array[ColorRect] = []
var _ch7_crosshair_dot: ColorRect = null
var _ch7_crosshair_spread: float = 0.0
var _fana_logo_tap_count: int = 0
var _fana_logo_last_tap_ms: int = 0
var _save_slot_title_lbl: Label = null
var _save_slot_sub_lbl: Label = null
var _save_slot_list_vb: VBoxContainer = null
var _save_slot_mode: String = "load_game"
var _save_slot_confirm_slot: int = -1
var _save_slot_confirm_action: String = ""
var _pause_save_btn: Button = null
var _credits_scroll: ScrollContainer
var _settings_tab_active: String = "grafis"
var _tab_gfx_btn: Button
var _tab_audio_btn: Button
var _gfx_tab_box: VBoxContainer
var _audio_tab_box: VBoxContainer
var _aud_bgm_slider: HSlider
var _aud_bgm_lbl: Label
var _aud_sfx_slider: HSlider
var _aud_sfx_lbl: Label
var _aud_voice_slider: HSlider
var _aud_voice_lbl: Label
var _aud_footstep_slider: HSlider
var _aud_footstep_lbl: Label
var _perf_label: Label
var _perf_accum: float = 0.0
var _gfx_scale_lbl: Label
var _gfx_grass_lbl: Label
var _gfx_scale_slider: HSlider
var _gfx_grass_slider: HSlider
var _gfx_shadow_chk: CheckButton
var _gfx_lowfx_chk: CheckButton
var _gfx_fps_chk: CheckButton
var _gfx_preset_btns: Dictionary = {}
var _lang_btns: Dictionary = {}
var _lang_hint_lbl: Label = null
var _loc_bindings: Array[Dictionary] = []
var _gfx_fps_btns: Dictionary = {}
var _ending_panel: Control
var _quest_panel: Control
var _phone_panel: Control

var _hp_bar: ProgressBar
var _stamina_bar: ProgressBar
var _hunger_bar: ProgressBar
var _battery_bar: ProgressBar = null
var _stats_extra_vb: VBoxContainer = null
var _stats_expanded: bool = false
var _stats_toggle_btn: Button = null
var _stats_chevron_lbl: Label = null
var _phone_clean_wallpaper_tex: Texture2D = null
var _hud_battery_icon_tex: Texture2D = null
var _archive_thumb_cache: Dictionary = {}
var _hunger_alert_box: PanelContainer = null
var _hunger_alert_icon: TextureRect = null
var _hunger_minus_badge: Label = null
var _hunger_alert_style: StyleBoxFlat = null
var _hunger_last_tier: int = -1
var _hunger_alert_timer: float = 0.0
var _hunger_blink_time: float = 0.0
var _vignette_rect: ColorRect = null
var _vignette_mat: ShaderMaterial = null
var _vignette_pulse: float = 0.0
var _vignette_accum: float = 0.0
var _phone_idle_style: StyleBoxFlat = null
var _phone_blink_style: StyleBoxFlat = null
var _phone_was_blinking: int = -1
var _phone_blink_accum: float = 0.0
var _hotbar_fl_on_style: StyleBoxFlat = null
var _hotbar_fl_off_style: StyleBoxFlat = null
var _hud_last_flashlight_on: int = -1
var _sprint_styles: Array[StyleBoxFlat] = []
var _hud_last_sprint_state: int = -1
var _hud_last_stone_ready: int = -1
var _hud_last_stone_vis: int = -1
var _hud_last_breath_vis: int = -1
var _hud_last_breath_fill: float = -1.0
var _hud_last_breath_exh: int = -1
var _hud_last_breath_mode: int = -1
var _hud_last_focus_vis: int = -1
var _hud_last_melee_cd_vis: int = -1
var _hud_last_hiding_prompt: bool = false
var _hud_pulse_accum: float = 0.0
var _stats_panel: PanelContainer = null
var _top_center_hud: VBoxContainer = null
var _top_right_hud: VBoxContainer = null
var _cutscene_bar_bot: ColorRect = null
var _chapter_select_btn: Button = null
var _chapter_select_panel: Control = null
var _chapter_select_list: VBoxContainer = null
var _chapter_select_sub_lbl: Label = null
var _ach_tab_mode: String = "badges"
var _ach_tab_badges_btn: Button = null
var _ach_tab_endings_btn: Button = null
var _ach_endings_list: VBoxContainer = null
var _ach_badges_scroll: ScrollContainer = null
var _ach_endings_scroll: ScrollContainer = null
var _sub_size_btns: Array[Button] = []
var _sub_bg_chk: CheckButton = null
var _touch_scale_btns: Array[Button] = []
var _touch_opacity_slider: HSlider = null
var _touch_opacity_lbl: Label = null
var _touch_left_chk: CheckButton = null
var _autosave_pill: PanelContainer = null
var _autosave_lbl: Label = null
var _autosave_tween: Tween = null
var _shake_scale_btns: Array[Button] = []
var _haptic_chk: CheckButton = null
var _qte_hc_chk: CheckButton = null
var _sens_slider: HSlider = null
var _sens_val_lbl: Label = null
var _last_back_press_msec: int = 0
var _hotbar_panel: PanelContainer = null
var _phone_btn: Button = null
var _phone_notif_dot: Panel = null
var _quest_btn: Button = null
var _map_btn: Button = null
var _gfx_diegetic_chk: CheckButton = null
var _phone_unread_alert: bool = false
var _phone_app_badges: Dictionary = {}
var _phone_app_badge_labels: Dictionary = {}
var _phone_app_unread: Dictionary = {}
var _phone_active_contact_id: String = ""
var _phone_read_msg_counts: Dictionary = {}
var _hud_stats_wake_timer: float = 4.0
var _hud_hotbar_wake_timer: float = 4.0
var _last_stat_hp: float = 100.0
var _last_stat_stam: float = 100.0
var _last_stat_hung: float = 100.0
var _clock_label: Label
var _objective_label: Label
var _quest_btn_label: Label
var _map_btn_label: Label
var _crosshair_dot: Panel
var _center_interact_wrap: Control
var _center_interact_btn: Button
var _center_interact_icon: TextureRect
var _prompt_panel: PanelContainer
var _prompt_key_badge: PanelContainer
var _prompt_key_label: Label
var _prompt_label: Label
var _center_interact_tween: Tween = null
var _active_interact_ctx: String = "default"
var _interact_pulse_time: float = 0.0
var _interact_icon_textures: Dictionary = {}
var _notif_panel: PanelContainer
var _notif_title: Label
var _notif_body: Label
var _notif_timer: float = 0.0

# 5-Slot Hotbar (Equipment & Stat Bima kini berada di aplikasi HP)
var _hotbar_slot_btns: Array[Button] = []
var _hotbar_icons: Array[TextureRect] = []
var _hotbar_badges: Array[Label] = []
var _hotbar_item_ids: Array[String] = ["flashlight", "", "", "", ""]
var _logbook_reader: LogbookReader = null
var _keypad_modal: KeypadPuzzleModal = null
var _phone_equip_selected_id: String = ""
var _phone_equip_category: String = "tools"

# Quest & Phone content nodes
var _quest_list_vbox: VBoxContainer
var _journal_text: RichTextLabel
var _phone_messages_vbox: VBoxContainer
var _phone_clock_label: Label
var _phone_home_clock: Label
var _phone_home_sub: Label
var _phone_home_view: Control
var _phone_app_view: Control
var _phone_app_title: Label
var _phone_app_content: VBoxContainer
var _phone_active_app: String = "home"
var _phone_torch_status: Label
var _phone_call_status: Label

var _joy_base: Panel
var _joy_knob: Panel
var _interact_touch_btn: Button
var _interact_touch_icon: TextureRect
var _interact_cooldown_fill: ColorRect = null
var _interact_cooldown_mat: ShaderMaterial = null
var _hud_last_melee_cd: float = -1.0
var _hud_last_melee_idle_armed: bool = false
var _sprint_touch_btn: Button
var _stone_touch_btn: Button
var _breath_touch_btn: Button
var _breath_fill_rect: ColorRect = null
var _breath_fill_mat: ShaderMaterial = null
var _focus_touch_btn: Button
var _sprint_touch_icon: TextureRect
var _sprint_touch_label: Label
var _sprint_icon_tex: Texture2D = null
var _sneak_icon_tex: Texture2D = null
var _sprint_btn_holding: bool = false
var _sprint_stamina_fill: ColorRect = null
var _sprint_stamina_mat: ShaderMaterial = null
var _hud_last_sprint_fill: float = -1.0
var _hud_last_sprint_exhausted: bool = false
var _cutscene_fade: ColorRect
var _qte_overlay: Control
var _qte_btn: Button
var _qte_ring_bar: ProgressBar
var _qte_prompt_lbl: Label
var _qte_feedback_lbl: Label
var _qte_active: bool = false
var _qte_time_left: float = 0.0
var _qte_duration: float = 2.8
var _qte_feedback_timer: float = 0.0
var _loading_overlay: Control
var _loading_bar: ProgressBar
var _loading_status_lbl: Label
var _is_preloading: bool = false
var _preloaded_assets: Array[Resource] = []
var _runner_controls_overlay: Control
var _runner_controls_enabled: bool = false
var _runner_lane_pills: Array[PanelContainer] = []
var _runner_lane_lbls: Array[Label] = []
var _runner_hint_lbl: Label
var _runner_progress_bar: ProgressBar
var _game_over_panel: Control
var _game_over_title_lbl: Label
var _game_over_reason_lbl: Label
var _decision_panel: Control
var _ending_title_lbl: Label
var _ending_body_lbl: Label
var _ending_summary_lbl: Label


var _touch_scroll_containers: Array[ScrollContainer] = []
var _ts_active_sc: ScrollContainer = null
var _ts_touch_index: int = -1
var _ts_start_pos: Vector2 = Vector2.ZERO
var _ts_last_pos: Vector2 = Vector2.ZERO
var _ts_dragging: bool = false
var _ts_vel: float = 0.0
static var _fana_intro_played: bool = false
var _fana_intro_overlay: ColorRect = null
var _fana_intro_layer: CanvasLayer = null
var _fana_intro_t: float = 0.0
var _fana_intro_warmup: int = 0
var _fana_intro_skipping: bool = false
var _fana_intro_skip_t: float = 0.0
var _fana_intro_pieces: Array = []
var _fana_intro_sub_clip: Control = null
var _fana_intro_fallback_tr: TextureRect = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_load_interact_icons()
	_build_gameplay_hud()
	_build_quest_panel()
	_build_phone_panel()
	_build_main_menu()
	_build_pause_panel()
	_build_settings_panel()
	_build_credits_panel()
	_build_update_panel()
	_build_difficulty_panel()
	_build_save_slot_panel()
	_build_debug_popup_panel()
	_build_warung_shop_panel()
	_build_ch7_handgun_hud()
	_build_perf_overlay()
	_build_ending_panel()
	_build_decision_panel()
	_build_cutscene_overlay()
	_build_qte_overlay()
	_build_loading_overlay()
	_build_runner_controls_overlay()
	_build_game_over_panel()

	GameManager.state_changed.connect(_on_state_changed)
	if GameManager.has_signal("language_changed"):
		GameManager.language_changed.connect(_on_language_changed)
	GameManager.final_decision_requested.connect(_show_decision_panel)
	QuestManager.notice_board_opened.connect(_on_notice_board_opened)
	QuestManager.darma_photo_inspect_requested.connect(_on_darma_photo_inspect_requested)
	AchievementManager.achievement_unlocked.connect(_on_achievement_unlocked)
	AchievementManager.achievements_changed.connect(_refresh_achievements_ui)
	if AchievementManager.has_signal("bestiary_unlocked"):
		AchievementManager.bestiary_unlocked.connect(_on_bestiary_unlocked)
	GameManager.stats_changed.connect(_on_stats_changed)
	GameManager.horror_pulse.connect(_on_hud_horror_pulse)
	GameManager.time_changed.connect(_on_time_changed)
	GameManager.ch1_sub_zone_changed.connect(_on_ch1_sub_zone_changed)
	GameManager.forest_zone_changed.connect(_on_forest_zone_changed)
	GameManager.notification_pushed.connect(_on_notification)
	_logbook_reader = LogbookReader.new()
	_logbook_reader.name = "LogbookReaderOverlay"
	_logbook_reader.torn_page_confirmed.connect(_on_logbook_torn_page_confirmed)
	_logbook_reader.closed.connect(_on_logbook_reader_closed)
	add_child(_logbook_reader)
	_keypad_modal = KeypadPuzzleModal.new()
	_keypad_modal.name = "KeypadPuzzleOverlay"
	_keypad_modal.puzzle_solved.connect(_on_keypad_puzzle_solved)
	_keypad_modal.puzzle_closed.connect(_on_keypad_puzzle_closed)
	add_child(_keypad_modal)

	QuestManager.quest_updated.connect(_refresh_quest_ui)
	QuestManager.inventory_updated.connect(_refresh_inventory_ui)
	QuestManager.logbook_reader_requested.connect(_open_logbook_reader)
	QuestManager.keypad_puzzle_requested.connect(_open_keypad_puzzle)
	QuestManager.warung_shop_requested.connect(_open_warung_shop)
	QuestManager.inventory_updated.connect(_refresh_ch7_handgun_hud)
	QuestManager.handgun_fired.connect(_on_handgun_fired_hud)
	QuestManager.quest_updated.connect(_refresh_ch7_handgun_hud)
	PatchLoader.status_changed.connect(_on_patch_status_changed)
	PatchLoader.update_check_finished.connect(_on_patch_check_finished)
	PatchLoader.download_progress.connect(_on_patch_download_progress)
	PatchLoader.patch_ready.connect(_on_patch_ready)

	_on_state_changed(GameManager.state)
	_refresh_quest_ui()
	_refresh_inventory_ui()
	_build_autosave_indicator()
	GameManager.graphics_settings_changed.connect(_apply_subtitle_size_style)
	GameManager.graphics_settings_changed.connect(_apply_touch_hud_customization)
	GameManager.graphics_settings_changed.connect(func() -> void:
		_update_cam_mode_hud_icon()
	)
	GameManager.autosave_triggered.connect(_show_autosave_indicator)
	GameManager.gamepad_mode_changed.connect(_on_gamepad_mode_changed)
	_apply_subtitle_size_style()
	_apply_touch_hud_customization()
	if OS.has_feature("mobile") or OS.has_feature("android"):
		get_viewport().size_changed.connect(_apply_mobile_safe_area)
		call_deferred("_apply_mobile_safe_area")
	call_deferred("_start_auto_update_check_after_splash")
	# Boot splash native Godot langsung menampilkan logo baru FaNa Interactive sejak awal tanpa animasi tambahan


func bind_player(p: PlayerController) -> void:
	_player = p
	_player.target_changed.connect(_on_target_changed)
	_player.phone_toggle_requested.connect(toggle_phone)
	_player.map_toggle_requested.connect(toggle_map_in_phone)
	_player.equipment_changed.connect(_refresh_inventory_ui)


func toggle_phone() -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	var will_open: bool = not _phone_panel.visible
	if will_open:
		_phone_unread_alert = false
		_quest_panel.visible = false
		_reset_joystick()
		_joy_touch_index = -1
		_look_touch_index = -1
		if _has_unread_intro_chat:
			_has_unread_intro_chat = false
			_show_phone_screen("messages")
		else:
			_show_phone_screen("home")
		AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -14.0, 0.02)
	_phone_panel.visible = will_open
	if _player != null:
		_player.set_phone_open(will_open)


func _force_close_phone() -> void:
	if _phone_panel != null:
		_phone_panel.visible = false
	if _player != null:
		_player.set_phone_open(false)
	_joy_touch_index = -1
	_look_touch_index = -1


func toggle_map_in_phone() -> void:
	if GameManager.state != GameManager.GameState.PLAYING or _cutscene_active:
		return
	if _phone_panel.visible and _phone_active_app == "map":
		toggle_phone()
		return
	open_phone_to_app("map")


func open_phone_to_app(app_id: String) -> void:
	if GameManager.state != GameManager.GameState.PLAYING or _cutscene_active:
		return
	_phone_unread_alert = false
	_quest_panel.visible = false
	_reset_joystick()
	_joy_touch_index = -1
	_look_touch_index = -1
	_phone_panel.visible = true
	_show_phone_screen(app_id)
	if app_id == "map" and GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and not GameManager.ch2_day_patrol_mode and not QuestManager.ch2_final_log_found:
		AudioManager.play_sfx("res://assets/audio/sfx/crt_static.ogg", -9.0, 0.03)
	else:
		AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -15.0, 0.02)
	if _player != null:
		_player.set_phone_open(true)


func toggle_quest_panel() -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	var will_open: bool = not _quest_panel.visible
	if will_open and _phone_panel.visible:
		_phone_panel.visible = false
		if _player != null:
			_player.set_phone_open(false)
	if will_open:
		_refresh_quest_ui()
	_quest_panel.visible = will_open
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if will_open else Input.MOUSE_MODE_CAPTURED)


func _process(delta: float) -> void:
	if GameManager.gamepad_active and _get_top_active_ui_panel() != null:
		var gp_pad: int = GameManager.get_active_joypad_id()
		if gp_pad >= 0:
			var rs_y: float = Input.get_joy_axis(gp_pad, JOY_AXIS_RIGHT_Y)
			if absf(rs_y) > 0.22:
				var top_p_sc: Control = _get_top_active_ui_panel()
				for sc_gp: ScrollContainer in _touch_scroll_containers:
					if sc_gp != null and is_instance_valid(sc_gp) and sc_gp.is_visible_in_tree() and (top_p_sc == null or top_p_sc.is_ancestor_of(sc_gp)):
						sc_gp.scroll_vertical = maxi(0, sc_gp.scroll_vertical + int(round(rs_y * 620.0 * delta)))
						break
	if _fana_intro_layer != null:
		_tick_fana_intro(delta)
	# Pengaman mutlak: jika UI HP tertutup tapi tangan pemain masih terkunci memegang HP, langsung lepaskan
	if _phone_panel != null and not _phone_panel.visible and _player != null and _player.has_method("is_phone_open") and _player.is_phone_open():
		_player.set_phone_open(false)
	# Inersia smooth untuk universal touch-scroll
	if not _ts_dragging and absf(_ts_vel) > 12.0 and _ts_active_sc != null and is_instance_valid(_ts_active_sc) and _ts_active_sc.is_visible_in_tree():
		var step_px: int = int(round(_ts_vel * delta))
		if step_px != 0:
			_ts_active_sc.scroll_vertical = maxi(0, _ts_active_sc.scroll_vertical - step_px)
		_ts_vel *= exp(-7.5 * delta)
	elif not _ts_dragging:
		_ts_vel = 0.0
	_sync_debug_hud_button()
	if _perf_label != null and GameManager.gfx_show_fps and GameManager.state == GameManager.GameState.PLAYING:
		_perf_label.visible = true
		_perf_accum += delta
		if _perf_accum >= 0.5:
			_perf_accum = 0.0
			var fps_v: int = int(Performance.get_monitor(Performance.TIME_FPS))
			var frame_ms: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			var dc_v: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var mem_mb: int = int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
			var perf_line: String = "FPS: %d (%.1f ms)  |  DC: %d  |  RAM: %d MB" % [fps_v, frame_ms, dc_v, mem_mb]
			var thermal_line: String = DeviceThermalMonitor.format_hud_line()
			_perf_label.text = perf_line if thermal_line.is_empty() else (perf_line + "\n" + thermal_line)
	elif _perf_label != null and _perf_label.visible:
		_perf_label.visible = false
	_hud_pulse_accum += delta
	var do_hud_pulse: bool = (_hud_pulse_accum >= 0.05)
	if do_hud_pulse:
		_hud_pulse_accum = 0.0
	if _notif_timer > 0.0:
		_notif_timer -= delta
		if _notif_timer <= 0.0:
			_notif_panel.visible = false
	# Indikator lapar ringkas (ikon piring-garpu + tanda minus) bergaya The Sims, aktif di seluruh bab
	if _hunger_alert_box != null:
		var h_val: float = GameManager.hunger
		var h_tier: int = 0 if h_val >= 65.0 else (1 if h_val >= 35.0 else (2 if h_val >= 15.0 else 3))
		if h_tier != _hunger_last_tier:
			_hunger_last_tier = h_tier
			var h_col: Color = Color(0.32, 0.88, 0.50) if h_tier == 0 else (Color(0.98, 0.84, 0.24) if h_tier == 1 else (Color(0.98, 0.52, 0.16) if h_tier == 2 else Color(0.96, 0.24, 0.22)))
			if _hunger_alert_icon != null:
				_hunger_alert_icon.modulate = h_col
			if _hunger_minus_badge != null:
				_hunger_minus_badge.visible = (h_tier >= 1)
				_hunger_minus_badge.add_theme_color_override("font_color", h_col)
			if _hunger_alert_style != null:
				_hunger_alert_style.border_color = Color(h_col.r, h_col.g, h_col.b, 0.82)
			_hunger_blink_time = 0.0
			if h_tier == 0:
				_hunger_alert_timer = 3.5
			elif h_tier == 1:
				_hunger_alert_timer = 3.8
		if h_tier <= 1 and _hunger_alert_timer > 0.0:
			_hunger_alert_timer = maxf(0.0, _hunger_alert_timer - delta)
		var show_h_alert: bool = (h_tier >= 2) or (_hunger_alert_timer > 0.0)
		if _hunger_alert_box.visible != show_h_alert:
			_hunger_alert_box.visible = show_h_alert
		if show_h_alert:
			_hunger_blink_time += delta
			if do_hud_pulse:
				var blink_spd: float = 12.0 if h_tier == 3 else 4.8
				var blink_min: float = 0.22 if h_tier == 3 else 0.42
				_hunger_alert_box.modulate.a = blink_min + (1.0 - blink_min) * (0.5 + 0.5 * sin(_hunger_blink_time * blink_spd))
	# Diegetic HUD: auto-fade stat panel & hotbar, hide Quest/Map pills (akses lewat HP), & blinking ikon HP saat notifikasi
	var diegetic_on: bool = GameManager.diegetic_hud_enabled
	if _quest_btn != null and _quest_btn.visible == diegetic_on:
		_quest_btn.visible = not diegetic_on
	if _map_btn != null and _map_btn.visible == diegetic_on:
		_map_btn.visible = not diegetic_on
	if _hud_stats_wake_timer > 0.0:
		_hud_stats_wake_timer = maxf(0.0, _hud_stats_wake_timer - delta)
	if _hud_hotbar_wake_timer > 0.0:
		_hud_hotbar_wake_timer = maxf(0.0, _hud_hotbar_wake_timer - delta)
	if _stats_panel != null:
		var stat_critical: bool = (GameManager.health < 45.0)
		var stats_target_a: float = 1.0 if ((not diegetic_on) or stat_critical or _stats_expanded or _hud_stats_wake_timer > 0.0) else 0.18
		if absf(_stats_panel.modulate.a - stats_target_a) > 0.004:
			_stats_panel.modulate.a = lerpf(_stats_panel.modulate.a, stats_target_a, minf(1.0, delta * 4.5))
		elif _stats_panel.modulate.a != stats_target_a:
			_stats_panel.modulate.a = stats_target_a
	if _hotbar_panel != null:
		var hotbar_target_a: float = 1.0 if ((not diegetic_on) or _hud_hotbar_wake_timer > 0.0) else 0.28
		if absf(_hotbar_panel.modulate.a - hotbar_target_a) > 0.004:
			_hotbar_panel.modulate.a = lerpf(_hotbar_panel.modulate.a, hotbar_target_a, minf(1.0, delta * 4.5))
		elif _hotbar_panel.modulate.a != hotbar_target_a:
			_hotbar_panel.modulate.a = hotbar_target_a
	var phone_tut_active: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day == 1 and QuestManager.ch1_day1_unpacked and not QuestManager.ch1_phone_tutorial_done)
	var should_blink_phone: bool = (_phone_unread_alert or _has_unread_intro_chat or phone_tut_active) and (_phone_panel == null or not _phone_panel.visible) and GameManager.state == GameManager.GameState.PLAYING and not _cutscene_active
	if _phone_btn != null:
		if should_blink_phone:
			if _phone_blink_style == null:
				_phone_blink_style = _make_glow_circle_style(Color(0.14, 0.16, 0.20, 0.68), Color(0.96, 0.98, 1.0, 0.92), Color(1.0, 1.0, 1.0, 0.36), 28, 2, 10)
			if _phone_was_blinking != 1:
				_phone_btn.add_theme_stylebox_override("normal", _phone_blink_style)
				if _phone_notif_dot != null:
					_phone_notif_dot.visible = true
				_phone_was_blinking = 1
				_phone_blink_accum = 0.06
			_phone_blink_accum += delta
			if _phone_blink_accum >= 0.05:
				_phone_blink_accum = 0.0
				var pulse_p: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.011)
				_phone_btn.modulate = Color(1.0, 1.0, 1.0, 0.84 + 0.16 * pulse_p)
				if _phone_notif_dot != null:
					_phone_notif_dot.modulate.a = 0.45 + 0.55 * pulse_p
		elif _phone_was_blinking != 0:
			if _phone_idle_style == null:
				_phone_idle_style = _make_box_style(Color(0.04, 0.045, 0.06, 0.56), Color(1.0, 1.0, 1.0, 0.28), 28, 1)
			_phone_btn.add_theme_stylebox_override("normal", _phone_idle_style)
			_phone_btn.modulate = Color.WHITE
			if _phone_notif_dot != null:
				_phone_notif_dot.visible = false
			_phone_was_blinking = 0
	# Update radial soft deep vignette (throttled 20Hz + auto-hide saat tenang di mode Hemat untuk hemat fill-rate Mali-G57)
	_vignette_pulse = maxf(0.0, _vignette_pulse - delta * 1.35)
	_vignette_accum += delta
	if _vignette_mat != null and GameManager.state == GameManager.GameState.PLAYING and _vignette_accum >= 0.05:
		_vignette_accum = 0.0
		var low_hp_t: float = clampf((50.0 - GameManager.health) / 50.0, 0.0, 1.0)
		var low_stam_t: float = clampf((30.0 - GameManager.stamina) / 30.0, 0.0, 1.0) * 0.24
		var low_hung_t: float = (clampf((25.0 - GameManager.hunger) / 25.0, 0.0, 1.0) * 0.22) if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 else 0.0
		var base_t: float = clampf((GameManager.horror_tension - 0.35) / 0.65, 0.0, 1.0) * 0.44
		var hide_t: float = 0.56 if GameManager.is_hiding else 0.0
		var breath_t: float = (0.30 + (1.0 - GameManager.breath_ratio) * 0.35) if GameManager.is_holding_breath else 0.0
		var beat: float = 0.84 + 0.16 * sin(Time.get_ticks_msec() * (0.0110 if (low_hp_t > 0.35 or (GameManager.is_holding_breath and GameManager.breath_ratio < 0.3)) else 0.0072))
		var danger_t: float = maxf(maxf(maxf(low_hp_t * 0.72, base_t), maxf(low_stam_t, low_hung_t)), maxf(hide_t, breath_t)) * beat + _vignette_pulse * 0.52
		if _vignette_rect != null and GameManager.gfx_low_fx and danger_t < 0.08 and _vignette_pulse < 0.02 and not GameManager.is_hiding and not GameManager.is_holding_breath:
			_vignette_rect.visible = false
		else:
			if _vignette_rect != null and not _vignette_rect.visible:
				_vignette_rect.visible = true
			var final_intensity: float = clampf(0.38 + danger_t * 0.54, 0.34, 0.92)
			var red_mix: float = clampf(low_hp_t * 0.95 + _vignette_pulse * 0.65, 0.0, 1.0)
			var vig_col: Color = Color(0.02, 0.02, 0.03, 1.0).lerp(Color(0.38, 0.02, 0.02, 1.0), red_mix)
			var dyn_inner: float = lerpf(0.32, 0.15 if GameManager.is_hiding else 0.18, clampf(danger_t, 0.0, 1.0))
			_vignette_mat.set_shader_parameter("vignette_color", vig_col)
			_vignette_mat.set_shader_parameter("intensity", final_intensity)
			_vignette_mat.set_shader_parameter("inner_radius", dyn_inner)
	if _ach_toast_timer > 0.0:
		_ach_toast_timer = maxf(0.0, _ach_toast_timer - delta)
		if _ach_toast_timer <= 0.0 and _ach_toast_panel != null:
			_ach_toast_panel.visible = false
			_ach_toast_batch_count = 0
	if _qte_active and _qte_overlay != null and _qte_overlay.visible:
		var qte_rt_dt: float = delta / maxf(0.1, Engine.time_scale)
		_qte_time_left = maxf(0.0, _qte_time_left - qte_rt_dt)
		if _qte_ring_bar != null and _qte_duration > 0.01:
			_qte_ring_bar.value = (_qte_time_left / _qte_duration) * 100.0
		if _qte_btn != null:
			var sc: float = 1.0 + 0.07 * sin(Time.get_ticks_msec() * 0.014)
			_qte_btn.scale = Vector2(sc, sc)
	if _photo3d_overlay != null and _photo3d_overlay.visible and _photo3d_pivot != null:
		var smooth_t: float = 1.0 - exp(-12.0 * delta)
		_photo3d_yaw = lerpf(_photo3d_yaw, _photo3d_target_yaw, smooth_t)
		_photo3d_pitch = lerpf(_photo3d_pitch, _photo3d_target_pitch, smooth_t)
		_photo3d_pivot.rotation = Vector3(_photo3d_pitch, _photo3d_yaw, 0.0)
		var yaw_from_front: float = absf(wrapf(_photo3d_yaw, -PI, PI))
		if not _photo3d_back_discovered and yaw_from_front >= deg_to_rad(118.0):
			_on_photo3d_back_discovered()
		if _photo3d_sub_timer > 0.0:
			_photo3d_sub_timer -= delta
			if _photo3d_sub_timer <= 0.0 and _photo3d_sub_lbl != null:
				_photo3d_sub_lbl.text = Loc.tr_story("Memo Pak Darma: \"Hendra berbohong, aku tidak cuti. Kalau terjadi apa-apa, periksa sobekan catatanku di atas nakas kamar tidur Pos Sektor IV!\"")
	if _qte_feedback_timer > 0.0:
		_qte_feedback_timer -= delta
		if _qte_feedback_timer <= 0.0 and _qte_feedback_lbl != null:
			_qte_feedback_lbl.visible = false
	if GameManager.state == GameManager.GameState.PLAYING:
		if _hotbar_badges.size() > 0:
			var fl_slot: int = _hotbar_item_ids.find("flashlight")
			var phone_emg: bool = _player != null and _player.is_phone_emergency_light_on()
			var fl_state: int = 2 if GameManager.flashlight_on else (1 if phone_emg else 0)
			if fl_slot >= 0 and fl_slot < _hotbar_badges.size() and fl_state != _hud_last_flashlight_on:
				_hud_last_flashlight_on = fl_state
				_hotbar_badges[fl_slot].text = "ON" if fl_state == 2 else ("HP" if fl_state == 1 else "OFF")
				_hotbar_badges[fl_slot].add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if fl_state == 2 else (Color(0.74, 0.88, 1.0) if fl_state == 1 else Color(0.72, 0.76, 0.80)))
				if fl_slot < _hotbar_slot_btns.size():
					if _hotbar_fl_on_style == null:
						_hotbar_fl_on_style = _make_box_style(Color(0.11, 0.13, 0.15, 0.82), Color(1.0, 1.0, 1.0, 0.82), 8, 2)
						_hotbar_fl_off_style = _make_box_style(Color(0.11, 0.13, 0.15, 0.82), Color(1.0, 1.0, 1.0, 0.20), 8, 1)
					_hotbar_slot_btns[fl_slot].add_theme_stylebox_override("normal", _hotbar_fl_on_style if fl_state > 0 else _hotbar_fl_off_style)
		if _center_interact_wrap != null and _center_interact_wrap.visible and _center_interact_btn != null:
			_interact_pulse_time += delta * 3.2
			if do_hud_pulse:
				var pulse: float = 0.94 + 0.06 * sin(_interact_pulse_time)
				_center_interact_btn.modulate = Color(1.0, 1.0, 1.0, pulse)
		if _interact_touch_btn != null and _player != null:
			var melee_cd: float = _player.get_melee_cooldown_ratio()
			if _interact_cooldown_fill != null and _interact_cooldown_mat != null:
				var show_mcd: bool = melee_cd > 0.005
				if _interact_cooldown_fill.visible != show_mcd:
					_interact_cooldown_fill.visible = show_mcd
				if show_mcd and absf(melee_cd - _hud_last_melee_cd) > 0.003:
					_hud_last_melee_cd = melee_cd
					_interact_cooldown_mat.set_shader_parameter("fill_ratio", melee_cd)
					_interact_cooldown_mat.set_shader_parameter("exhausted", 0.0)
				elif not show_mcd and _hud_last_melee_cd != 0.0:
					_hud_last_melee_cd = 0.0
				var mcd_vis_i: int = 1 if show_mcd else 0
				if mcd_vis_i != _hud_last_melee_cd_vis:
					_hud_last_melee_cd_vis = mcd_vis_i
					if _interact_touch_icon != null:
						_interact_touch_icon.modulate = Color(1.0, 1.0, 1.0, 0.52 if show_mcd else 1.0)
			if (_center_interact_wrap == null or not _center_interact_wrap.visible) and not _is_handgun_armed():
				var melee_armed: bool = _player.is_melee_equipped()
				if melee_armed != _hud_last_melee_idle_armed:
					_hud_last_melee_idle_armed = melee_armed
					if _interact_touch_icon != null:
						_interact_touch_icon.texture = _get_interact_icon("chop" if melee_armed else "default")
					_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.92 if melee_armed else 0.58)
		if _sprint_touch_btn != null and _player != null:
			var moving_now: bool = _player.is_moving_input()
			var fatigue_ratio: float = clampf(1.0 - (GameManager.stamina / 100.0), 0.0, 1.0)
			var is_exhausted: bool = _player.is_stamina_exhausted()
			if _sprint_stamina_fill != null and _sprint_stamina_mat != null:
				var show_fill: bool = (fatigue_ratio > 0.005) or is_exhausted
				if _sprint_stamina_fill.visible != show_fill:
					_sprint_stamina_fill.visible = show_fill
				if show_fill and (absf(fatigue_ratio - _hud_last_sprint_fill) > 0.003 or is_exhausted != _hud_last_sprint_exhausted):
					_hud_last_sprint_fill = fatigue_ratio
					_hud_last_sprint_exhausted = is_exhausted
					_sprint_stamina_mat.set_shader_parameter("fill_ratio", fatigue_ratio)
					_sprint_stamina_mat.set_shader_parameter("exhausted", 1.0 if is_exhausted else 0.0)
				elif not show_fill:
					_hud_last_sprint_fill = 0.0
					_hud_last_sprint_exhausted = false
			var sp_state: int = (4 if is_exhausted else (3 if _sprint_btn_holding else 2)) if moving_now else (1 if _player.is_sneaking else 0)
			if sp_state != _hud_last_sprint_state:
				_hud_last_sprint_state = sp_state
				if _sprint_styles.is_empty():
					_sprint_styles = [
						_make_box_style(Color(0.04, 0.045, 0.06, 0.52), Color(1.0, 1.0, 1.0, 0.26), 58, 1),
						_make_glow_circle_style(Color(0.14, 0.30, 0.42, 0.82), Color(0.55, 0.86, 1.0, 0.96), Color(0.35, 0.75, 0.98, 0.48), 58, 2, 12),
						_make_box_style(Color(0.04, 0.045, 0.06, 0.52), Color(1.0, 1.0, 1.0, 0.30), 58, 1),
						_make_glow_circle_style(Color(0.20, 0.36, 0.28, 0.78), Color(0.72, 0.98, 0.80, 0.95), Color(0.45, 0.90, 0.65, 0.45), 58, 2, 12),
						_make_glow_circle_style(Color(0.30, 0.12, 0.12, 0.78), Color(0.96, 0.42, 0.38, 0.95), Color(0.88, 0.26, 0.24, 0.42), 58, 2, 10),
					]
				if moving_now:
					if _sprint_touch_icon != null and _sprint_icon_tex != null:
						_sprint_touch_icon.texture = _sprint_icon_tex
				else:
					if _sprint_touch_icon != null and _sneak_icon_tex != null:
						_sprint_touch_icon.texture = _sneak_icon_tex
				_sprint_touch_btn.add_theme_stylebox_override("normal", _sprint_styles[sp_state])
		if _stone_touch_btn != null and is_instance_valid(_stone_touch_btn) and _player != null:
			var st_vis: bool = _player.is_sneaking
			var st_vis_i: int = 1 if st_vis else 0
			if st_vis_i != _hud_last_stone_vis:
				_hud_last_stone_vis = st_vis_i
				_stone_touch_btn.visible = st_vis
			if st_vis:
				var st_idle: bool = not _player.is_moving_input() and Vector2(_player.velocity.x, _player.velocity.z).length_squared() <= 0.04
				var st_ready_i: int = 1 if (GameManager.stone_throw_cooldown <= 0.05 and st_idle) else 0
				if st_ready_i != _hud_last_stone_ready:
					_hud_last_stone_ready = st_ready_i
					_stone_touch_btn.disabled = (st_ready_i == 0)
					_stone_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.92 if st_ready_i == 1 else 0.36)
		if _breath_touch_btn != null and is_instance_valid(_breath_touch_btn) and _player != null:
			var b_vis: bool = _player.is_sneaking or GameManager.is_hiding
			var b_vis_i: int = 1 if b_vis else 0
			if b_vis_i != _hud_last_breath_vis:
				_hud_last_breath_vis = b_vis_i
				_breath_touch_btn.visible = b_vis
			if b_vis:
				var b_ratio: float = clampf(GameManager.breath_ratio, 0.0, 1.0)
				var b_low: bool = b_ratio < 0.25
				if GameManager.is_holding_breath and b_low:
					_hud_last_breath_mode = 2
					if do_hud_pulse:
						var bp: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.018)
						_breath_touch_btn.modulate = Color(1.0, 0.42 + 0.30 * bp, 0.36 + 0.25 * bp, 0.82 + 0.18 * bp)
				else:
					var b_mode: int = 1 if GameManager.is_holding_breath else 0
					if b_mode != _hud_last_breath_mode:
						_hud_last_breath_mode = b_mode
						_breath_touch_btn.modulate = Color(0.86, 0.96, 1.0, 1.0) if b_mode == 1 else Color(1.0, 1.0, 1.0, 0.90)
				if _breath_fill_mat != null:
					if absf(b_ratio - _hud_last_breath_fill) > 0.005:
						_hud_last_breath_fill = b_ratio
						_breath_fill_mat.set_shader_parameter("fill_ratio", b_ratio)
					var b_exh_i: int = 1 if b_low else 0
					if b_exh_i != _hud_last_breath_exh:
						_hud_last_breath_exh = b_exh_i
						_breath_fill_mat.set_shader_parameter("exhausted", 1.0 if b_low else 0.0)
		if _focus_touch_btn != null and is_instance_valid(_focus_touch_btn):
			var f_vis_i: int = 1 if (GameManager.flashlight_on and GameManager.flashlight_battery > 1.5) else 0
			if f_vis_i != _hud_last_focus_vis:
				_hud_last_focus_vis = f_vis_i
				_focus_touch_btn.visible = (f_vis_i == 1)
		if GameManager.is_hiding and _center_interact_wrap != null and _prompt_label != null:
			if not _hud_last_hiding_prompt or not _center_interact_wrap.visible:
				_hud_last_hiding_prompt = true
				_center_interact_wrap.visible = true
				_prompt_label.text = Loc.tr_story("Keluar Persembunyian")
				if _interact_touch_btn != null and not _is_handgun_armed():
					_interact_touch_btn.modulate = Color(1.0, 0.94, 0.78, 0.98)
		elif _hud_last_hiding_prompt:
			_hud_last_hiding_prompt = false


func _is_point_on_hud_button(pos: Vector2) -> bool:
	for btn: Control in _hud_buttons:
		if is_instance_valid(btn) and btn.is_visible_in_tree():
			if btn.get_global_rect().grow(10.0).has_point(pos):
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return

	if _qte_active and event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc: Key = (event as InputEventKey).keycode
		if kc == KEY_SPACE or kc == KEY_E or kc == KEY_ENTER or kc == KEY_A or kc == KEY_D or kc == KEY_W or kc == KEY_S:
			_on_qte_btn_pressed()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("toggle_quest"):
		toggle_quest_panel()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and GameManager.gamepad_active:
		GameManager.notify_gamepad_activity(false)

	var logbook_open: bool = (_logbook_reader != null and _logbook_reader.visible) or (_keypad_modal != null and _keypad_modal.visible)
	if not GameManager.is_touch_mode() or _phone_panel.visible or _quest_panel.visible or _cutscene_active or logbook_open:
		return

	var view_w: float = get_viewport_rect().size.x
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			# Jangan pernah curi sentuhan yang mendarat di atas tombol HUD!
			if _is_point_on_hud_button(st.position):
				return
			var joy_rect: Rect2 = _joy_base.get_global_rect().grow(44.0)
			if _joy_touch_index == -1 and joy_rect.has_point(st.position):
				_joy_touch_index = st.index
				_joy_center = _joy_base.get_global_rect().get_center()
				_update_joystick(st.position)
				get_viewport().set_input_as_handled()
			elif _look_touch_index == -1 and ((st.position.x < view_w * 0.70) if GameManager.hud_left_handed else (st.position.x > view_w * 0.30)):
				_look_touch_index = st.index
				get_viewport().set_input_as_handled()
		else:
			if st.index == _joy_touch_index:
				_joy_touch_index = -1
				_reset_joystick()
			elif st.index == _look_touch_index:
				_look_touch_index = -1
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if sd.index == _joy_touch_index:
			_update_joystick(sd.position)
			get_viewport().set_input_as_handled()
		elif sd.index == _look_touch_index and _player != null:
			_player.rotate_look(-sd.relative.x * 0.0052, -sd.relative.y * 0.0046)
			get_viewport().set_input_as_handled()


func _update_joystick(touch_pos: Vector2) -> void:
	var offset: Vector2 = (touch_pos - _joy_center).limit_length(_joy_radius)
	var knob_center: Vector2 = Vector2(_joy_base.size.x * 0.5, _joy_base.size.y * 0.5) + offset
	_joy_knob.position = knob_center - _joy_knob.size * 0.5
	if _player != null:
		var norm: Vector2 = offset / _joy_radius
		if norm.length() < 0.12:
			norm = Vector2.ZERO
		_player.set_virtual_move(norm)


func _register_touch_scroll(sc: ScrollContainer) -> void:
	if sc == null:
		return
	sc.follow_focus = false
	sc.scroll_deadzone = 10
	if not _touch_scroll_containers.has(sc):
		_touch_scroll_containers.append(sc)


func _find_visible_scroll_at(pos: Vector2) -> ScrollContainer:
	for i: int in range(_touch_scroll_containers.size() - 1, -1, -1):
		var sc: ScrollContainer = _touch_scroll_containers[i]
		if sc == null or not is_instance_valid(sc):
			continue
		if not sc.is_visible_in_tree():
			continue
		if sc.get_global_rect().has_point(pos):
			return sc
	return null


func _get_top_active_ui_panel() -> Control:
	if _debug_popup_panel != null and _debug_popup_panel.visible:
		return _debug_popup_panel
	if _photo3d_overlay != null and _photo3d_overlay.visible:
		return _photo3d_overlay
	if _photo_evidence_overlay != null and _photo_evidence_overlay.visible:
		return _photo_evidence_overlay
	if _warung_shop_panel != null and _warung_shop_panel.visible:
		return _warung_shop_panel
	if _save_slot_panel != null and _save_slot_panel.visible:
		return _save_slot_panel
	if _difficulty_panel != null and _difficulty_panel.visible:
		return _difficulty_panel
	if _chapter_select_panel != null and _chapter_select_panel.visible:
		return _chapter_select_panel
	if _ach_panel != null and _ach_panel.visible:
		return _ach_panel
	if _settings_panel != null and _settings_panel.visible:
		return _settings_panel
	if _credits_panel != null and _credits_panel.visible:
		return _credits_panel
	if _update_panel != null and _update_panel.visible:
		return _update_panel
	if _game_over_panel != null and _game_over_panel.visible:
		return _game_over_panel
	if _decision_panel != null and _decision_panel.visible:
		return _decision_panel
	if _cutscene_choice_panel != null and _cutscene_choice_panel.visible:
		return _cutscene_choice_panel
	if _phone_panel != null and _phone_panel.visible:
		return _phone_panel
	if _quest_panel != null and _quest_panel.visible:
		return _quest_panel
	if _pause_panel != null and _pause_panel.visible:
		return _pause_panel
	if _ending_panel != null and _ending_panel.visible:
		return _ending_panel
	if _main_menu_panel != null and _main_menu_panel.visible:
		return _main_menu_panel
	return null


func _find_first_focusable_control(root: Node) -> Control:
	if root == null or not is_instance_valid(root):
		return null
	if root is Control:
		var ctrl: Control = root as Control
		if not ctrl.visible:
			return null
		if ctrl.focus_mode != Control.FOCUS_NONE:
			if ctrl is BaseButton:
				if not (ctrl as BaseButton).disabled:
					return ctrl
			elif ctrl is Slider:
				if (ctrl as Slider).editable:
					return ctrl
	for ch: Node in root.get_children():
		var found: Control = _find_first_focusable_control(ch)
		if found != null:
			return found
	return null


func _ensure_gamepad_focus_on_top_panel() -> void:
	var top_panel: Control = _get_top_active_ui_panel()
	if top_panel == null:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var cur_focus: Control = vp.gui_get_focus_owner()
	if cur_focus != null and is_instance_valid(cur_focus) and cur_focus.is_visible_in_tree() and top_panel.is_ancestor_of(cur_focus):
		return
	var target_root: Node = top_panel
	if top_panel == _main_menu_panel:
		if _menu_play_sub_vbox != null and _menu_play_sub_vbox.visible:
			target_root = _menu_play_sub_vbox
		elif _menu_root_vbox != null and _menu_root_vbox.visible:
			target_root = _menu_root_vbox
	var first_ctrl: Control = _find_first_focusable_control(target_root)
	if first_ctrl != null:
		first_ctrl.grab_focus()


func _input(event: InputEvent) -> void:
	# Universal Gamepad UI Controller: QTE, Cutscene Skip, Back/B, Pause/Start, dan Auto-Focus Rescue untuk semua menu & modal
	if event is InputEventJoypadButton:
		var gp_jb: InputEventJoypadButton = event as InputEventJoypadButton
		if gp_jb.pressed:
			GameManager.notify_gamepad_activity(true, gp_jb.device)
			# 1. QTE Combat / Chase: tombol aksi gamepad langsung mengeksekusi QTE
			if _qte_active and GameManager.state == GameManager.GameState.PLAYING:
				if gp_jb.button_index == JOY_BUTTON_A or gp_jb.button_index == JOY_BUTTON_B or gp_jb.button_index == JOY_BUTTON_X or gp_jb.button_index == JOY_BUTTON_Y or gp_jb.button_index == JOY_BUTTON_RIGHT_SHOULDER or gp_jb.button_index == JOY_BUTTON_LEFT_SHOULDER:
					_on_qte_btn_pressed()
					get_viewport().set_input_as_handled()
					return
			# 2. Cutscene Skip via Start atau B (jika tombol lewati tampil & tidak ada panel pilihan)
			if _cutscene_active and (_cutscene_choice_panel == null or not _cutscene_choice_panel.visible):
				if _cutscene_skip_btn != null and _cutscene_skip_btn.visible and (gp_jb.button_index == JOY_BUTTON_START or gp_jb.button_index == JOY_BUTTON_B):
					_cutscene_skip_btn.emit_signal("pressed")
					get_viewport().set_input_as_handled()
					return
			# 3. Tutup overlay foto bukti / zoom 3D dengan B atau A
			if _photo3d_overlay != null and _photo3d_overlay.visible:
				if gp_jb.button_index == JOY_BUTTON_B or gp_jb.button_index == JOY_BUTTON_A:
					_photo3d_overlay.visible = false
					get_viewport().set_input_as_handled()
					return
			if _photo_evidence_overlay != null and _photo_evidence_overlay.visible:
				if gp_jb.button_index == JOY_BUTTON_B:
					_photo_evidence_overlay.visible = false
					get_viewport().set_input_as_handled()
					return
			var active_ui: Control = _get_top_active_ui_panel()
			if active_ui != null:
				# Start di Pause Menu langsung lanjutkan game
				if gp_jb.button_index == JOY_BUTTON_START and active_ui == _pause_panel:
					GameManager.set_paused(false)
					get_viewport().set_input_as_handled()
					return
				# B (Cancel) menutup modal paling atas / kembali dari submenu Main Menu / unpause
				if gp_jb.button_index == JOY_BUTTON_B:
					if active_ui == _main_menu_panel:
						if _menu_play_sub_vbox != null and _menu_play_sub_vbox.visible:
							_menu_play_sub_vbox.visible = false
							if _menu_root_vbox != null:
								_menu_root_vbox.visible = true
							call_deferred("_ensure_gamepad_focus_on_top_panel")
							get_viewport().set_input_as_handled()
						return
					if active_ui != _decision_panel and active_ui != _cutscene_choice_panel and active_ui != _game_over_panel and active_ui != _ending_panel:
						_handle_android_back_request()
						call_deferred("_ensure_gamepad_focus_on_top_panel")
						get_viewport().set_input_as_handled()
						return
				# Auto-Focus Rescue saat menekan D-Pad atau A ketika belum ada tombol fokus di panel aktif
				if gp_jb.button_index == JOY_BUTTON_DPAD_UP or gp_jb.button_index == JOY_BUTTON_DPAD_DOWN or gp_jb.button_index == JOY_BUTTON_DPAD_LEFT or gp_jb.button_index == JOY_BUTTON_DPAD_RIGHT or gp_jb.button_index == JOY_BUTTON_A:
					var cur_f: Control = get_viewport().gui_get_focus_owner()
					if cur_f == null or not is_instance_valid(cur_f) or not cur_f.is_visible_in_tree() or not active_ui.is_ancestor_of(cur_f):
						_ensure_gamepad_focus_on_top_panel()
						get_viewport().set_input_as_handled()
						return
	elif event is InputEventJoypadMotion:
		var gp_jm: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(gp_jm.axis_value) > 0.45:
			GameManager.notify_gamepad_activity(true, gp_jm.device)
			var active_ui_m: Control = _get_top_active_ui_panel()
			if active_ui_m != null and (gp_jm.axis == JOY_AXIS_LEFT_X or gp_jm.axis == JOY_AXIS_LEFT_Y):
				var cur_fm: Control = get_viewport().gui_get_focus_owner()
				if cur_fm == null or not is_instance_valid(cur_fm) or not cur_fm.is_visible_in_tree() or not active_ui_m.is_ancestor_of(cur_fm):
					_ensure_gamepad_focus_on_top_panel()
	# Universal smooth finger-drag scroll untuk semua ScrollContainer (meski menyentuh di atas tombol/panel/slider)
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			if _ts_touch_index == -1:
				var hit_sc: ScrollContainer = _find_visible_scroll_at(st.position)
				if hit_sc != null:
					_ts_active_sc = hit_sc
					_ts_touch_index = st.index
					_ts_start_pos = st.position
					_ts_last_pos = st.position
					_ts_dragging = false
					_ts_vel = 0.0
		else:
			if st.index == _ts_touch_index:
				var was_drag: bool = _ts_dragging
				_ts_touch_index = -1
				_ts_dragging = false
				if was_drag:
					get_viewport().set_input_as_handled()
			# Selalu tangkap pelepasan jari (touch up) meski cutscene/UI sedang aktif agar analog & kamera tidak pernah macet!
			if st.index == _joy_touch_index:
				_joy_touch_index = -1
				_reset_joystick()
			if st.index == _look_touch_index:
				_look_touch_index = -1
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if sd.index == _ts_touch_index and _ts_active_sc != null and is_instance_valid(_ts_active_sc) and _ts_active_sc.is_visible_in_tree():
			var total_d: Vector2 = sd.position - _ts_start_pos
			var step_d: Vector2 = sd.position - _ts_last_pos
			_ts_last_pos = sd.position
			if not _ts_dragging:
				# Mulai scroll vertikal hanya jika gerakan jelas vertikal (agar HSlider horizontal tetap mudah digeser)
				if absf(total_d.y) > 10.0 and absf(total_d.y) > absf(total_d.x) * 1.15:
					_ts_dragging = true
					_ts_active_sc.scroll_vertical = maxi(0, _ts_active_sc.scroll_vertical - int(round(total_d.y)))
					get_viewport().set_input_as_handled()
			else:
				_ts_active_sc.scroll_vertical = maxi(0, _ts_active_sc.scroll_vertical - int(round(step_d.y)))
				_ts_vel = clampf(step_d.y * 55.0, -2400.0, 2400.0)
				get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_reset_all_touch_inputs()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_android_back_request()


func _handle_android_back_request() -> void:
	if _debug_popup_panel != null and _debug_popup_panel.visible:
		_close_debug_popup_panel()
		return
	if _keypad_modal != null and _keypad_modal.visible:
		_keypad_modal.close_modal()
		return
	if _logbook_reader != null and _logbook_reader.visible:
		_logbook_reader.visible = false
		_on_logbook_reader_closed()
		return
	if _warung_shop_panel != null and _warung_shop_panel.visible:
		_warung_shop_panel.visible = false
		return
	if _save_slot_panel != null and _save_slot_panel.visible:
		var was_new_game: bool = (_save_slot_mode == "new_game")
		_close_save_slot_panel()
		if was_new_game and GameManager.state == GameManager.GameState.MAIN_MENU:
			_open_difficulty_panel()
		return
	if _difficulty_panel != null and _difficulty_panel.visible:
		_close_difficulty_panel()
		return
	if _chapter_select_panel != null and _chapter_select_panel.visible:
		_chapter_select_panel.visible = false
		return
	if _ach_panel != null and _ach_panel.visible:
		_ach_panel.visible = false
		return
	if _settings_panel != null and _settings_panel.visible:
		_settings_panel.visible = false
		return
	if _credits_panel != null and _credits_panel.visible:
		_credits_panel.visible = false
		return
	if _update_panel != null and _update_panel.visible:
		_update_panel.visible = false
		return
	if _phone_panel != null and _phone_panel.visible:
		toggle_phone()
		return
	if _quest_panel != null and _quest_panel.visible:
		toggle_quest_panel()
		return
	if _decision_panel != null and _decision_panel.visible:
		return
	if GameManager.state == GameManager.GameState.PLAYING:
		GameManager.set_paused(true)
	elif GameManager.state == GameManager.GameState.PAUSED:
		GameManager.set_paused(false)
	elif GameManager.state == GameManager.GameState.MAIN_MENU:
		var now_ms: int = Time.get_ticks_msec()
		if _last_back_press_msec > 0 and (now_ms - _last_back_press_msec) <= 2000:
			get_tree().quit()
		else:
			_last_back_press_msec = now_ms
			GameManager.push_notification("Keluar Game?", "Tekan tombol Kembali sekali lagi dalam 2 detik untuk keluar.", 2.2)


func _reset_all_touch_inputs() -> void:
	_joy_touch_index = -1
	_look_touch_index = -1
	_reset_joystick()


func _reset_joystick() -> void:
	if _joy_knob != null and _joy_base != null:
		_joy_knob.position = (_joy_base.size - _joy_knob.size) * 0.5
	if _player != null:
		_player.set_virtual_move(Vector2.ZERO)


func _on_state_changed(new_state: GameManager.GameState) -> void:
	_refresh_ch7_handgun_hud()
	_main_menu_panel.visible = (new_state == GameManager.GameState.MAIN_MENU)
	if _credits_panel != null and new_state != GameManager.GameState.MAIN_MENU:
		_credits_panel.visible = false
	_gameplay_hud.visible = (not _cutscene_active) and (new_state == GameManager.GameState.PLAYING or new_state == GameManager.GameState.PAUSED)
	_pause_panel.visible = (new_state == GameManager.GameState.PAUSED)
	_ending_panel.visible = (new_state == GameManager.GameState.ENDING)
	if _ending_panel.visible:
		_refresh_ending_text()
	if _decision_panel != null and new_state != GameManager.GameState.PLAYING:
		_decision_panel.visible = false
	_touch_layer.visible = (not _cutscene_active) and (new_state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()
	if _runner_controls_overlay != null:
		_runner_controls_overlay.visible = _runner_controls_enabled and (new_state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()
	if new_state != GameManager.GameState.PLAYING:
		_quest_panel.visible = false
		_phone_panel.visible = false
		if _player != null:
			_player.set_phone_open(false)
		_reset_joystick()
		_joy_touch_index = -1
		_look_touch_index = -1
	if _difficulty_panel != null and new_state != GameManager.GameState.MAIN_MENU:
		_difficulty_panel.visible = false
	if _save_slot_panel != null and (new_state == GameManager.GameState.PLAYING or new_state == GameManager.GameState.ENDING):
		_save_slot_panel.visible = false
	if is_instance_valid(_debug_popup_panel):
		_debug_popup_panel.visible = false
	_fana_logo_tap_count = 0
	if _pause_save_btn != null:
		_pause_save_btn.text = Loc.tf("pause_save_slot", [GameManager.active_save_slot])
	if _continue_btn != null:
		_continue_btn.disabled = not GameManager.has_save_file()
	if new_state == GameManager.GameState.MAIN_MENU:
		_menu_transition_busy = false
		if _main_menu_panel != null:
			_main_menu_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if _menu_root_vbox != null:
			_menu_root_vbox.visible = true
		if _menu_play_sub_vbox != null:
			_menu_play_sub_vbox.visible = false
		_refresh_main_menu_labels()
	if GameManager.gamepad_active and (new_state == GameManager.GameState.MAIN_MENU or new_state == GameManager.GameState.PAUSED or new_state == GameManager.GameState.ENDING):
		call_deferred("_ensure_gamepad_focus_on_top_panel")


func _on_hud_horror_pulse(intensity: float) -> void:
	_vignette_pulse = maxf(_vignette_pulse, clampf(intensity, 0.0, 1.0))


func _on_stats_changed(hp: float, stam: float, hung: float, batt: float) -> void:
	if absf(hp - _last_stat_hp) >= 1.5:
		_hud_stats_wake_timer = 3.5
		_last_stat_hp = hp
	_last_stat_stam = stam
	_last_stat_hung = hung
	if _hp_bar != null:
		_hp_bar.value = hp
	if _stamina_bar != null:
		_stamina_bar.value = stam
	if _hunger_bar != null:
		_hunger_bar.value = hung
	if _battery_bar != null:
		_battery_bar.value = batt


func _strip_day_prefix(ch_title: String) -> String:
	for day_prefix: String in ["Hari %d" % GameManager.current_day, "Day %d" % GameManager.current_day]:
		if ch_title.begins_with(day_prefix):
			var rest: String = ch_title.substr(day_prefix.length()).strip_edges()
			for sep: String in ["—", "-", "·", "|", ":"]:
				if rest.begins_with(sep):
					rest = rest.substr(sep.length()).strip_edges()
					break
			if not rest.is_empty():
				return rest
	return ch_title


func _format_hud_clock_header() -> String:
	var clock_str: String = GameManager.get_formatted_clock().replace(" | ", "  ·  ")
	var ch_title: String = _strip_day_prefix(QuestManager.get_chapter_title())
	return "%s  ·  %s" % [clock_str, ch_title]


func _format_phone_home_subtitle() -> String:
	var ch_title: String = _strip_day_prefix(QuestManager.get_chapter_title())
	var day_lbl: String = "Day %d" % GameManager.current_day if Loc.get_active_language() == "en" else "Hari %d" % GameManager.current_day
	return "%s · %s" % [day_lbl, ch_title]


func _format_hud_objective(raw_text: String) -> String:
	var s: String = raw_text.strip_edges()
	var tag: String = "(Hari %d)" % GameManager.current_day
	if s.begins_with(tag):
		s = s.substr(tag.length()).strip_edges()
	return s


func _on_ch1_sub_zone_changed(_new_zone: GameManager.Ch1SubZone) -> void:
	if _clock_label != null:
		_clock_label.text = _format_hud_clock_header()
	if _phone_home_sub != null:
		_phone_home_sub.text = _format_phone_home_subtitle()
	_refresh_quest_ui()


func _on_forest_zone_changed(_new_zone: GameManager.ForestZone, _loop_count: int) -> void:
	if _clock_label != null:
		_clock_label.text = _format_hud_clock_header()
	if _phone_home_sub != null:
		_phone_home_sub.text = _format_phone_home_subtitle()
	_refresh_quest_ui()


func _on_time_changed(_day: int, _hour: float) -> void:
	_clock_label.text = _format_hud_clock_header()
	if _phone_clock_label != null:
		var h_val: int = int(floorf(GameManager.hour_of_day)) % 24
		var m_val: int = int(floorf((GameManager.hour_of_day - floorf(GameManager.hour_of_day)) * 60.0)) % 60
		var hm: String = "%02d:%02d" % [h_val, m_val]
		_phone_clock_label.text = "%s   ·   POLHUT-4G" % hm
		if _phone_home_clock != null:
			_phone_home_clock.text = hm
		if _phone_home_sub != null:
			_phone_home_sub.text = _format_phone_home_subtitle()
		if _phone_panel.visible and _phone_active_app == "map":
			_populate_phone_app("map")


func _load_interact_icons() -> void:
	var paths: Dictionary = {
		"default": "res://assets/textures/ui/btn_interact.png",
		"door_open": "res://assets/textures/ui/btn_interact_door_open.png",
		"door_close": "res://assets/textures/ui/btn_interact_door_close.png",
		"read": "res://assets/textures/ui/btn_interact_read.png",
		"radio": "res://assets/textures/ui/btn_interact_radio.png",
		"fuel": "res://assets/textures/ui/btn_interact_fuel.png",
		"power": "res://assets/textures/ui/btn_interact_power.png",
		"box": "res://assets/textures/ui/btn_interact_box.png",
		"inspect": "res://assets/textures/ui/btn_interact_inspect.png",
		"gate": "res://assets/textures/ui/btn_interact_gate.png",
		"chop": "res://assets/textures/ui/btn_interact_chop.png",
		"pickup": "res://assets/textures/ui/btn_interact_pickup.png",
		"coffee": "res://assets/textures/ui/btn_interact_coffee.png",
		"lock": "res://assets/textures/ui/btn_interact_lock.png",
		"bed": "res://assets/textures/ui/btn_interact_bed.png",
		"antenna": "res://assets/textures/ui/btn_interact_antenna.png",
	}
	_interact_icon_textures.clear()
	for ctx_key: String in paths.keys():
		var p: String = str(paths[ctx_key])
		if ResourceLoader.exists(p):
			_interact_icon_textures[ctx_key] = ResourceLoader.load(p) as Texture2D


func _get_interact_icon(ctx: String) -> Texture2D:
	if _interact_icon_textures.has(ctx):
		return _interact_icon_textures[ctx] as Texture2D
	return _interact_icon_textures.get("default", null) as Texture2D


func _get_context_accent(ctx: String) -> Color:
	match ctx:
		"door_open", "door_close", "gate":
			return Color(1.0, 0.82, 0.46, 0.96)
		"read", "inspect":
			return Color(0.96, 0.90, 0.72, 0.96)
		"radio", "power":
			return Color(1.0, 0.74, 0.30, 0.96)
		"chop":
			return Color(1.0, 0.58, 0.36, 0.96)
		"pickup", "fuel", "box":
			return Color(0.68, 0.94, 0.70, 0.96)
		_:
			return Color(0.94, 0.96, 0.98, 0.92)


func _make_glow_circle_style(bg: Color, border: Color, glow: Color, rad: int, border_w: int, shadow_sz: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = _make_box_style(bg, border, rad, border_w)
	sb.shadow_color = glow
	sb.shadow_size = shadow_sz
	sb.shadow_offset = Vector2.ZERO
	return sb


func _on_target_changed(target: Interactable) -> void:
	if target != null and is_instance_valid(target) and target.can_interact():
		var ctx: String = target.get_interact_context()
		var icon_tex: Texture2D = _get_interact_icon(ctx)
		var accent: Color = _get_context_accent(ctx)
		var glow_col: Color = Color(accent.r, accent.g, accent.b, 0.52)

		_active_interact_ctx = ctx
		_crosshair_dot.visible = false
		_center_interact_wrap.visible = true
		_center_interact_btn.mouse_filter = Control.MOUSE_FILTER_STOP if GameManager.is_touch_mode() else Control.MOUSE_FILTER_IGNORE
		_center_interact_icon.texture = icon_tex

		# Gaya lingkaran menyala besar di tengah layar seperti referensi UI
		_center_interact_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.08, 0.07, 0.06, 0.62), Color(1.0, 0.97, 0.90, 0.95), glow_col, 52, 3, 20))
		_center_interact_btn.add_theme_stylebox_override("hover", _make_glow_circle_style(Color(0.14, 0.12, 0.09, 0.74), Color(1.0, 0.98, 0.92, 1.0), Color(accent.r, accent.g, accent.b, 0.72), 52, 3, 26))
		_center_interact_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.24, 0.20, 0.14, 0.86), accent, Color(accent.r, accent.g, accent.b, 0.85), 52, 4, 14))

		# Label pill rapi di bawah tombol tengah
		_prompt_key_badge.visible = not GameManager.is_touch_mode()
		_prompt_key_label.text = "E"
		_prompt_label.text = target.get_prompt()
		_prompt_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.06, 0.07, 0.78), Color(accent.r, accent.g, accent.b, 0.65), 18, 1))

		# Animasi pop-in halus setiap kali target/konteks berubah
		_center_interact_wrap.pivot_offset = _center_interact_wrap.size * 0.5
		if _center_interact_tween != null and _center_interact_tween.is_valid():
			_center_interact_tween.kill()
		_center_interact_wrap.scale = Vector2(0.84, 0.84)
		_center_interact_tween = create_tween()
		_center_interact_tween.tween_property(_center_interact_wrap, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		# Sinkronkan tombol interaksi touch kanan-bawah (kecuali saat sedang memegang pistol -> tetap jadi tombol tembak)
		if not _is_handgun_armed():
			if _interact_touch_icon != null:
				_interact_touch_icon.texture = icon_tex
			_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
			_interact_touch_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.14, 0.12, 0.09, 0.58), accent, Color(accent.r, accent.g, accent.b, 0.42), 54, 2, 12))
	else:
		_active_interact_ctx = "default"
		_crosshair_dot.visible = not _is_handgun_armed()
		_center_interact_wrap.visible = false
		if not _is_handgun_armed():
			var melee_armed_clr: bool = _player != null and _player.is_melee_equipped()
			_hud_last_melee_idle_armed = melee_armed_clr
			if _interact_touch_icon != null:
				_interact_touch_icon.texture = _get_interact_icon("chop" if melee_armed_clr else "default")
			_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.92 if melee_armed_clr else 0.58)
			_interact_touch_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.04, 0.045, 0.06, 0.54), Color(1.0, 1.0, 1.0, 0.34), 54, 1))


func _on_notification(title: String, body: String, duration: float) -> void:
	_notif_title.text = Loc.tr_story(title)
	_notif_body.text = Loc.tr_story(body)
	_notif_panel.visible = true
	_notif_timer = duration
	_flag_phone_app_badge_from_notif(title, body)
	if _phone_panel == null or not _phone_panel.visible:
		_phone_unread_alert = true
	_update_phone_home_badges()


func _refresh_quest_ui() -> void:
	var obj: Dictionary = QuestManager.get_active_objective_data()
	var short_text: String = str(obj.get("short_hud_text", ""))
	var loc_hint: String = str(obj.get("location_hint", ""))
	_clock_label.text = _format_hud_clock_header()
	_objective_label.text = _format_hud_objective(short_text)
	if _quest_btn_label != null:
		_quest_btn_label.text = "Quest (%s)" % QuestManager.get_completed_ratio()
	var ch2_err: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2) and not GameManager.ch2_day_patrol_mode and not QuestManager.ch2_final_log_found
	if _map_btn_label != null:
		_map_btn_label.text = Loc.t("hud.map_no_signal") if ch2_err else Loc.t("hud.map_gps_on")
		_map_btn_label.add_theme_color_override("font_color", Color(1.0, 0.56, 0.48) if ch2_err else Color(0.98, 0.98, 0.98))
	if _map_btn != null and is_instance_valid(_map_btn):
		var map_ic: TextureRect = _map_btn.get_node_or_null("BtnIcon") as TextureRect
		if map_ic != null:
			map_ic.modulate = Color(1.0, 0.48, 0.40) if ch2_err else Color(1.0, 1.0, 1.0)

	for child: Node in _quest_list_vbox.get_children():
		child.queue_free()

	for item: Dictionary in QuestManager.get_visible_quest_checklist():
		var is_active: bool = bool(item.get("active", false))
		if is_active:
			var active_box: PanelContainer = PanelContainer.new()
			active_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.09, 0.86), Color(1.0, 1.0, 1.0, 0.28), 6, 1))
			var active_vb: VBoxContainer = VBoxContainer.new()
			active_vb.add_theme_constant_override("separation", 3)
			active_box.add_child(active_vb)
			var active_lbl: Label = Label.new()
			active_lbl.text = Loc.t("hud.active_task_prefix") + short_text
			active_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
			active_lbl.add_theme_font_size_override("font_size", 17)
			active_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			active_vb.add_child(active_lbl)
			if not loc_hint.is_empty():
				var loc_lbl: Label = Label.new()
				loc_lbl.text = Loc.t("hud.location_prefix") + loc_hint
				loc_lbl.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))
				loc_lbl.add_theme_font_size_override("font_size", 14)
				loc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				active_vb.add_child(loc_lbl)
			_quest_list_vbox.add_child(active_box)
		else:
			var lbl: Label = Label.new()
			lbl.text = "[v] " + str(item["text"])
			lbl.add_theme_color_override("font_color", Color(0.64, 0.92, 0.58))
			lbl.add_theme_font_size_override("font_size", 15)
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_quest_list_vbox.add_child(lbl)

	var log_lines: PackedStringArray = PackedStringArray()
	for entry: String in QuestManager.journal_entries:
		log_lines.append("- " + Loc.tr_story(entry))
	_journal_text.text = "\n".join(log_lines)
	_refresh_phone_messages()
	if _phone_panel != null and _phone_panel.visible and (_phone_active_app == "tasks" or _phone_active_app == "map" or _phone_active_app == "notes"):
		_populate_phone_app(_phone_active_app)


func _flag_phone_app_badge_from_notif(title: String, body: String) -> void:
	var combined: String = (title + " " + body).to_lower()
	var target_app: String = "tasks"
	if combined.contains("pesan") or combined.contains("hendra") or combined.contains("kurir") or combined.contains("chat") or combined.contains("sinyal") or combined.contains("hp bima"):
		target_app = "messages"
	elif combined.contains("peta") or combined.contains("gps") or combined.contains("lokasi") or combined.contains("biome"):
		target_app = "map"
	elif combined.contains("senter") or combined.contains("kapak") or combined.contains("ransel") or combined.contains("suplai") or combined.contains("bensin") or combined.contains("equipment") or combined.contains("kopi") or combined.contains("berry") or combined.contains("madu") or combined.contains("getah"):
		target_app = "equipment"
	elif combined.contains("lapar") or combined.contains("stamina") or combined.contains("darah") or combined.contains("nyawa") or combined.contains("terluka") or combined.contains("stat"):
		target_app = "stats"
	elif combined.contains("catatan") or combined.contains("jurnal") or combined.contains("buku log") or combined.contains("arsip"):
		target_app = "notes"
	if _phone_panel != null and _phone_panel.visible and _phone_active_app == target_app:
		return
	_phone_app_unread[target_app] = int(_phone_app_unread.get(target_app, 0)) + 1


func _get_phone_message_threads() -> Array[Dictionary]:
	# Tambah kontak NPC baru cukup tambahkan 1 entri dictionary thread di sini
	var threads: Array[Dictionary] = []

	# 1. Pak Hendra (Kepala Sektor IV)
	var hendra_msgs: Array[Dictionary] = [
		{"sender": "Pak Hendra", "text": "Bima, sudah turun dari bus di KM 14? Saya menunggu di depan beranda Pos Sektor IV untuk briefing singkat.", "mine": false},
		{"sender": "Pak Hendra", "text": "Pak Darma mendadak cuti tanpa serah terima. Segera temui saya begitu sampai di depan pos.", "mine": false},
	]
	if QuestManager.ch1_day1_unpacked:
		hendra_msgs.append({"sender": "Pak Hendra", "text": "Bima, sebelum patroli pastikan kamu paham fitur HP tugas: buka Peta GPS untuk arah lokasi, Equipment untuk senter/kapak/persediaan, dan Stat Bima untuk pantau tenaga, lapar & baterai senter. Buka minimal 2 aplikasi sekarang biar terbiasa!", "mine": false})
	if QuestManager.ch1_logbook_read:
		hendra_msgs.append({"sender": "Bima", "text": "Buku log sudah saya cek, Pak. Tapi 3 halaman terakhirnya sobek paksa.", "mine": true})
	if QuestManager.ch1_genset_running:
		hendra_msgs.append({"sender": "Bima", "text": "Genset belakang sudah saya nyalakan, lampu pos dan radio aktif.", "mine": true})
	if QuestManager.ch1_day1_radio_done:
		hendra_msgs.append({"sender": "Bima", "text": "Sinyal radio putus-putus. Saya istirahat di kamar dulu malam ini.", "mine": true})
	if QuestManager.ch1_supply_collected:
		hendra_msgs.append({"sender": "Bima", "text": "Pak, kurir suplai kabur katanya lihat petugas tua berdiri di depan gerbang utara! Pak Darma beneran cuti?!", "mine": true})
	if QuestManager.ch1_day5_door_locked:
		hendra_msgs.append({"sender": "Bima", "text": "Ada sosok berseragam Polhut berdiri di tengah hujan depan pos! Pintu sudah saya kunci rapat.", "mine": true})
	threads.append({
		"id": "pak_hendra",
		"name": "Pak Hendra",
		"role": "Kepala Sektor IV · Atasan",
		"initials": "PH",
		"avatar_color": Color(0.76, 0.48, 0.16, 1.0),
		"messages": hendra_msgs,
	})

	# 2. Kurir Logistik Dinas
	if QuestManager.ch1_day2_antenna_checked:
		threads.append({
			"id": "kurir_logistik",
			"name": "Kurir Logistik Dinas",
			"role": "Pengantar Suplai KM 14",
			"initials": "KL",
			"avatar_color": Color(0.22, 0.48, 0.72, 1.0),
			"messages": [
				{"sender": "Kurir Logistik", "text": "Mas Bima, kardus suplai saya tinggal di pinggir jalan aspal selatan KM 14. Saya buru-buru balik, tadi lihat petugas tua berdiri diam di dekat gerbang utara.", "mine": false},
			],
		})

	# 2b. Sari (Peneliti Dukuh Sela — terbuka setelah kenalan di Warung Desa Hari 4)
	if QuestManager.ch1_day4_desa_visited:
		var sari_msgs: Array[Dictionary] = [
			{"sender": "Sari", "text": "Halo Mas Bima! Ini nomorku ya. Makasih tadi sudah sempat ngobrol di Warung Desa Kalirejo.", "mine": false},
			{"sender": "Bima", "text": "Siap Mbak Sari, nomornya sudah saya simpan. Kabari kalau ada info baru soal Pak Darma.", "mine": true},
		]
		if QuestManager.ch1_day5_warned_sari_jaka:
			sari_msgs.append({"sender": "Sari", "text": "Makasih tadi sudah sempat memperingatkan soal Foto 1996 di warung, Bim. Kami akan tinggalkan catatan di halte kalau jadi berangkat ke utara.", "mine": false})
		if QuestManager.ch1_day5_returned_post:
			sari_msgs.append({"sender": "Sari", "text": "Bim, sinyal di desa mulai kacau. Aku sama Jaka mau coba jalan ke jalur pinggiran utara sebelum gelap, ada warga lihat jejak sepatu dinas Pak Darma mengarah ke Dukuh Sela!", "mine": false})
		if QuestManager.ch1_day6_halte_note_found:
			sari_msgs.append({"sender": "Sari", "text": "Bim, kami nemu gapura batu tua di utara tapi kabutnya mendadak pekat banget dan ada suara...", "mine": false})
			sari_msgs.append({"sender": "SISTEM", "text": "[Koneksi terputus — Pesan terakhir Sari gagal dimuat penuh]", "mine": false})
		threads.append({
			"id": "sari_peneliti",
			"name": "Sari",
			"role": "Peneliti · Sejarah Dukuh Sela",
			"initials": "SR",
			"avatar_color": Color(0.62, 0.28, 0.56, 1.0),
			"messages": sari_msgs,
		})

	# 2c. Jaka (Pemuda Desa Kalirejo — terbuka setelah Hari 4)
	if QuestManager.ch1_day4_desa_visited:
		var jaka_msgs: Array[Dictionary] = [
			{"sender": "Jaka", "text": "Mas Bima, ini nomor Jaka yang di warung tadi. Jangan lupa busi gensetnya dicek ya, langit arah Sektor IV udah item banget.", "mine": false},
		]
		if QuestManager.ch1_day5_returned_post:
			jaka_msgs.append({"sender": "Jaka", "text": "Mas, sopir bus bilang besok kemungkinan nggak berani lewat jalur Sektor IV lagi. Aku nemenin Mbak Sari cek jalur utara dulu ya Mas, hati-hati di pos!", "mine": false})
		threads.append({
			"id": "jaka_desa",
			"name": "Jaka",
			"role": "Warga Desa Kalirejo",
			"initials": "JK",
			"avatar_color": Color(0.24, 0.56, 0.42, 1.0),
			"messages": jaka_msgs,
		})

	# 3. Info Jaringan / Sistem Darurat
	if QuestManager.ch1_road_checked:
		threads.append({
			"id": "sistem_jaringan",
			"name": "Info Jaringan",
			"role": "Status Sinyal Sektor IV",
			"initials": "SJ",
			"avatar_color": Color(0.68, 0.22, 0.22, 1.0),
			"messages": [
				{"sender": "SISTEM", "text": "Pesan gagal terkirim (NO SIGNAL). Jalan aspal keluar tertutup pohon tumbang & kabut tebal.", "mine": false},
			],
		})

	# 4. Catatan Pribadi Lapangan Bima (Chapter 2+)
	var bima_notes: Array[Dictionary] = []
	if QuestManager.ch2_clue_pembalak or QuestManager.ch2_clue_jurang or QuestManager.ch2_clue_rawa:
		bima_notes.append({"sender": "Catatan Bima", "text": "Petunjuk Hutan Larangan terkumpul (%d/3). Waspadai langit gelap mendadak!" % QuestManager.get_ch2_clue_count(), "mine": true})
	if QuestManager.ch2_final_log_found:
		bima_notes.append({"sender": "Catatan Bima", "text": "Buku Log Terakhir & Peta Rahasia ditemukan! Semua mengarah ke Dukuh Sela lewat Jembatan Jurang Kabut.", "mine": true})
	if not bima_notes.is_empty():
		threads.append({
			"id": "catatan_bima",
			"name": "Catatan Lapangan Bima",
			"role": "Arsip Pesan Pribadi",
			"initials": "BM",
			"avatar_color": Color(0.18, 0.54, 0.36, 1.0),
			"messages": bima_notes,
		})

	return threads


func _get_contact_unread_count(thread: Dictionary) -> int:
	var cid: String = str(thread.get("id", ""))
	var msgs: Array = thread.get("messages", []) as Array
	var seen: int = int(_phone_read_msg_counts.get(cid, 0))
	var unread: int = maxi(0, msgs.size() - seen)
	if cid == "pak_hendra" and _has_unread_intro_chat and unread == 0:
		unread = 1
	return unread


func _get_total_unread_messages() -> int:
	var total: int = 0
	for th: Dictionary in _get_phone_message_threads():
		total += _get_contact_unread_count(th)
	return total


func _refresh_phone_messages() -> void:
	if _phone_messages_vbox == null or _phone_active_app != "messages":
		return
	for child: Node in _phone_messages_vbox.get_children():
		child.queue_free()

	var threads: Array[Dictionary] = _get_phone_message_threads()
	# Tampilan 1: Daftar Kontak (seperti WhatsApp / SMS)
	if _phone_active_contact_id.is_empty():
		if _phone_app_title != null:
			_phone_app_title.text = Loc.t("hud.phone_messages_title")
		var emerg_btn: Button = Button.new()
		emerg_btn.text = Loc.t("hud.phone_emergency_btn")
		emerg_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		emerg_btn.custom_minimum_size = Vector2(0, 36)
		emerg_btn.add_theme_font_size_override("font_size", 12)
		emerg_btn.add_theme_color_override("font_color", Color(0.84, 0.90, 0.94))
		emerg_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.08, 0.11, 0.15, 0.86), Color(1.0, 1.0, 1.0, 0.14), 10, 1))
		emerg_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.13, 0.17, 0.22, 0.94), Color(1.0, 1.0, 1.0, 0.34), 10, 1))
		emerg_btn.pressed.connect(func() -> void: _show_phone_screen("contacts"))
		_phone_messages_vbox.add_child(emerg_btn)
		for th: Dictionary in threads:
			var cid: String = str(th["id"])
			var cname: String = Loc.tr_story(str(th["name"]))
			var crole: String = Loc.tr_story(str(th["role"]))
			var msgs: Array = th["messages"] as Array
			var unread_c: int = _get_contact_unread_count(th)
			var last_preview: String = ""
			if not msgs.is_empty():
				var lm: Dictionary = msgs[msgs.size() - 1] as Dictionary
				var prefix: String = Loc.t("hud.phone_you_prefix") if bool(lm.get("mine", false)) else ""
				last_preview = prefix + Loc.tr_story(str(lm.get("text", "")))
				if last_preview.length() > 54:
					last_preview = last_preview.substr(0, 52) + "..."

			var row_btn: Button = Button.new()
			row_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row_btn.custom_minimum_size = Vector2(0, 68)
			var border_c: Color = Color(0.95, 0.42, 0.30, 0.85) if unread_c > 0 else Color(1, 1, 1, 0.14)
			row_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.11, 0.14, 0.18, 0.95), border_c, 12, 1))
			row_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.16, 0.19, 0.24, 0.98), Color(1.0, 1.0, 1.0, 0.38), 12, 1))
			row_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(0.20, 0.24, 0.30, 1.0), Color(1.0, 1.0, 1.0, 0.58), 12, 1))
			row_btn.pressed.connect(func() -> void:
				_phone_active_contact_id = cid
				_refresh_phone_messages()
				_update_phone_home_badges()
			)
			_phone_messages_vbox.add_child(row_btn)

			var row_hb: HBoxContainer = HBoxContainer.new()
			row_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
			row_hb.offset_left = 10
			row_hb.offset_right = -10
			row_hb.offset_top = 8
			row_hb.offset_bottom = -8
			row_hb.add_theme_constant_override("separation", 10)
			row_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row_btn.add_child(row_hb)

			var av: PanelContainer = PanelContainer.new()
			av.custom_minimum_size = Vector2(44, 44)
			av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			av.mouse_filter = Control.MOUSE_FILTER_IGNORE
			av.add_theme_stylebox_override("panel", _make_box_style(th["avatar_color"] as Color, Color(1, 1, 1, 0.32), 22, 1))
			row_hb.add_child(av)

			var av_lbl: Label = Label.new()
			av_lbl.text = str(th["initials"])
			av_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			av_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			av_lbl.add_theme_font_size_override("font_size", 14)
			av_lbl.add_theme_color_override("font_color", Color.WHITE)
			av_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			av.add_child(av_lbl)

			var info_vb: VBoxContainer = VBoxContainer.new()
			info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			info_vb.add_theme_constant_override("separation", 2)
			info_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row_hb.add_child(info_vb)

			var name_lbl: Label = Label.new()
			name_lbl.text = "%s (%d)" % [cname, msgs.size()]
			name_lbl.add_theme_font_size_override("font_size", 13)
			name_lbl.add_theme_color_override("font_color", Color(0.98, 0.96, 0.90))
			name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			info_vb.add_child(name_lbl)

			var prev_lbl: Label = Label.new()
			prev_lbl.text = last_preview if not last_preview.is_empty() else crole
			prev_lbl.add_theme_font_size_override("font_size", 11)
			prev_lbl.add_theme_color_override("font_color", Color(0.74, 0.80, 0.84))
			prev_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			prev_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			info_vb.add_child(prev_lbl)

			if unread_c > 0:
				var ub: PanelContainer = PanelContainer.new()
				ub.custom_minimum_size = Vector2(22, 22)
				ub.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ub.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ub.add_theme_stylebox_override("panel", _make_box_style(Color(0.95, 0.20, 0.18, 1.0), Color(1, 1, 1, 0.85), 11, 1))
				row_hb.add_child(ub)
				var ub_lbl: Label = Label.new()
				ub_lbl.text = str(mini(unread_c, 9))
				ub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				ub_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				ub_lbl.add_theme_font_size_override("font_size", 11)
				ub_lbl.add_theme_color_override("font_color", Color.WHITE)
				ub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ub.add_child(ub_lbl)
		return

	# Tampilan 2: Ruang Chat Khusus Kontak Terpilih
	var active_thread: Dictionary = {}
	for th: Dictionary in threads:
		if str(th["id"]) == _phone_active_contact_id:
			active_thread = th
			break
	if active_thread.is_empty():
		_phone_active_contact_id = ""
		_refresh_phone_messages()
		return

	var chat_msgs: Array = active_thread["messages"] as Array
	_phone_read_msg_counts[_phone_active_contact_id] = chat_msgs.size()
	if _phone_active_contact_id == "pak_hendra":
		_has_unread_intro_chat = false
	if _get_total_unread_messages() == 0:
		_phone_app_unread["messages"] = 0

	if _phone_app_title != null:
		_phone_app_title.text = Loc.tr_story(str(active_thread["name"])).to_upper()

	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	_phone_messages_vbox.add_child(top_bar)

	var back_contacts_btn: Button = Button.new()
	back_contacts_btn.text = Loc.t("hud.phone_back_contacts")
	back_contacts_btn.custom_minimum_size = Vector2(126, 30)
	back_contacts_btn.add_theme_font_size_override("font_size", 12)
	back_contacts_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.12, 0.14, 0.18, 0.95), Color(1.0, 1.0, 1.0, 0.24), 8, 1))
	back_contacts_btn.pressed.connect(func() -> void:
		_phone_active_contact_id = ""
		_refresh_phone_messages()
		_update_phone_home_badges()
	)
	top_bar.add_child(back_contacts_btn)

	var role_lbl: Label = Label.new()
	role_lbl.text = Loc.tr_story(str(active_thread["role"]))
	role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	role_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	role_lbl.add_theme_font_size_override("font_size", 11)
	role_lbl.add_theme_color_override("font_color", Color(0.72, 0.80, 0.84))
	top_bar.add_child(role_lbl)

	for msg_var: Variant in chat_msgs:
		var msg: Dictionary = msg_var as Dictionary
		var bubble: PanelContainer = PanelContainer.new()
		var is_mine: bool = bool(msg["mine"])
		var bg: Color = Color(0.14, 0.32, 0.24, 0.95) if is_mine else Color(0.14, 0.16, 0.20, 0.95)
		bubble.add_theme_stylebox_override("panel", _make_box_style(bg, Color(1, 1, 1, 0.12), 12, 1))
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 2)
		bubble.add_child(vb)

		var sender_lbl: Label = Label.new()
		sender_lbl.text = str(msg["sender"])
		sender_lbl.add_theme_font_size_override("font_size", 12)
		sender_lbl.add_theme_color_override("font_color", Color(0.70, 0.92, 0.78) if is_mine else Color(0.86, 0.90, 0.96))
		vb.add_child(sender_lbl)

		var body_lbl: Label = Label.new()
		body_lbl.text = Loc.tr_story(str(msg["text"]))
		body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_lbl.add_theme_font_size_override("font_size", 13)
		body_lbl.add_theme_color_override("font_color", Color(0.94, 0.95, 0.96))
		vb.add_child(body_lbl)

		_phone_messages_vbox.add_child(bubble)

func _refresh_inventory_ui() -> void:
	_refresh_ch7_handgun_hud()
	if _shoulder_fl_hud_btn != null and is_instance_valid(_shoulder_fl_hud_btn):
		var show_sfl: bool = int(GameManager.current_chapter) >= int(GameManager.ChapterId.CHAPTER_2) and not GameManager.ch2_day_patrol_mode
		_shoulder_fl_hud_btn.visible = show_sfl
		if show_sfl:
			var sfl_bd: Color = Color(1.0, 0.92, 0.56, 0.92) if GameManager.flashlight_on else Color(1.0, 1.0, 1.0, 0.28)
			var sfl_bg: Color = Color(0.22, 0.19, 0.10, 0.84) if GameManager.flashlight_on else Color(0.05, 0.06, 0.09, 0.68)
			_shoulder_fl_hud_btn.add_theme_stylebox_override("normal", _make_box_style(sfl_bg, sfl_bd, 27, 2 if GameManager.flashlight_on else 1))
	if _hotbar_icons.size() < 5:
		return

	var icon_map: Dictionary = {
		"flashlight": "res://assets/textures/items/item_flashlight.png",
		"axe": "res://assets/textures/items/item_axe.png",
		"golok": "res://assets/textures/items/item_golok.png",
		"kayu_sakti": "res://assets/textures/items/item_kayu_sakti.png",
		"belati_karat": "res://assets/textures/items/item_belati_karat.png",
		"handgun": "res://assets/textures/items/item_handgun_1996.png",
		"kopi_tubruk": "res://assets/textures/items/item_kopi_tubruk.png",
		"jamu_tolak": "res://assets/textures/items/item_jamu_tolak.png",
		"battery_alkaline": "res://assets/textures/items/item_battery_alkaline.png",
		"p3k_warung": "res://assets/textures/items/item_medkit.png",
		"ransum_kaleng": "res://assets/textures/items/item_ration.png",
		"berry": "res://assets/textures/items/item_berry.png",
		"mushroom": "res://assets/textures/items/item_mushroom.png",
		"herb": "res://assets/textures/items/item_herb.png",
		"honey": "res://assets/textures/items/item_honey.png",
		"bamboo_water": "res://assets/textures/items/item_bamboo_water.png",
		"resin": "res://assets/textures/items/item_resin.png",
		"fuel": "res://assets/textures/items/item_fuel.png",
	}

	QuestManager.cleanup_quick_slots()
	_hud_last_flashlight_on = -1
	for slot: int in range(5):
		var item_id: String = QuestManager.quick_slots[slot] if slot < QuestManager.quick_slots.size() else ""
		_hotbar_item_ids[slot] = item_id
		var is_active_item: bool = false
		var badge_txt: String = ""
		var badge_col: Color = Color(0.84, 0.87, 0.90)
		if item_id == "flashlight":
			var phone_emg_hb: bool = _player != null and _player.is_phone_emergency_light_on()
			is_active_item = GameManager.flashlight_on or phone_emg_hb
			badge_txt = "ON" if GameManager.flashlight_on else ("HP" if phone_emg_hb else "OFF")
			badge_col = Color(0.98, 0.99, 1.0) if GameManager.flashlight_on else (Color(0.74, 0.88, 1.0) if phone_emg_hb else Color(0.72, 0.76, 0.80))
		elif item_id == "axe":
			is_active_item = (_player != null and _player.is_axe_equipped())
			badge_txt = "AKTIF" if is_active_item else "KAPAK"
			badge_col = Color(0.98, 0.99, 1.0) if is_active_item else Color(0.82, 0.84, 0.86)
		elif item_id == "golok":
			is_active_item = (_player != null and _player.is_golok_equipped())
			badge_txt = "AKTIF" if is_active_item else "GOLOK"
			badge_col = Color(0.98, 0.99, 1.0) if is_active_item else Color(0.82, 0.84, 0.86)
		elif item_id == "kayu_sakti":
			is_active_item = (_player != null and _player.is_kayu_sakti_equipped())
			badge_txt = "AKTIF" if is_active_item else "SAKTI"
			badge_col = Color(0.76, 1.0, 0.78) if is_active_item else Color(0.82, 0.84, 0.86)
		elif item_id == "belati_karat":
			is_active_item = (_player != null and _player.is_belati_karat_equipped())
			badge_txt = "RACUN" if is_active_item else "BELATI"
			badge_col = Color(0.62, 0.98, 0.44) if is_active_item else Color(0.82, 0.84, 0.86)
		elif item_id == "handgun":
			is_active_item = (_player != null and _player.is_handgun_equipped())
			badge_txt = "AKTIF" if is_active_item else ("%d PLR" % QuestManager.handgun_ammo)
			badge_col = Color(0.98, 0.99, 1.0) if is_active_item else Color(0.94, 0.82, 0.56)
		elif not item_id.is_empty():
			badge_txt = "x%d" % int(QuestManager.consumables.get(item_id, 0))

		var tex_path: String = str(icon_map.get(item_id, ""))
		if not item_id.is_empty() and not tex_path.is_empty() and ResourceLoader.exists(tex_path):
			_hotbar_icons[slot].texture = ResourceLoader.load(tex_path) as Texture2D
		else:
			_hotbar_icons[slot].texture = null
		_hotbar_badges[slot].text = badge_txt
		_hotbar_badges[slot].add_theme_color_override("font_color", badge_col)
		if slot < _hotbar_slot_btns.size():
			var bd_col: Color = Color(1.0, 1.0, 1.0, 0.82) if is_active_item else (Color(1.0, 1.0, 1.0, 0.22) if not item_id.is_empty() else Color(1.0, 1.0, 1.0, 0.12))
			var bg_col: Color = Color(0.11, 0.13, 0.15, 0.84) if not item_id.is_empty() else Color(0.09, 0.11, 0.13, 0.64)
			_hotbar_slot_btns[slot].add_theme_stylebox_override("normal", _make_box_style(bg_col, bd_col, 8, 2 if is_active_item else 1))

	if _phone_panel != null and _phone_panel.visible and (_phone_active_app == "equipment" or _phone_active_app == "stats"):
		_populate_phone_app(_phone_active_app)
	_update_phone_home_badges()


func _on_hotbar_slot_pressed(slot_idx: int) -> void:
	_hud_hotbar_wake_timer = 4.0
	if slot_idx < 0 or slot_idx >= _hotbar_item_ids.size():
		return
	var item_id: String = _hotbar_item_ids[slot_idx]
	if item_id.is_empty():
		return
	if item_id == "flashlight":
		if _player != null:
			_player.toggle_flashlight()
	elif item_id == "axe":
		if _player != null:
			_player.toggle_axe()
	elif item_id == "golok":
		if _player != null:
			_player.toggle_golok()
	elif item_id == "kayu_sakti":
		if _player != null:
			_player.toggle_kayu_sakti()
	elif item_id == "belati_karat":
		if _player != null:
			_player.toggle_belati_karat()
	elif item_id == "handgun":
		if _player != null:
			_player.toggle_handgun()
			_refresh_ch7_handgun_hud()
	else:
		QuestManager.use_consumable_by_id(item_id)


func _open_logbook_reader(first_time: bool) -> void:
	if _logbook_reader == null:
		return
	if _phone_panel != null and _phone_panel.visible:
		_force_close_phone()
	if _quest_panel != null and _quest_panel.visible:
		_quest_panel.visible = false
	_reset_joystick()
	_joy_touch_index = -1
	_look_touch_index = -1
	_logbook_reader.open_book(first_time)
	if _player != null:
		_player.input_locked = true
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_logbook_torn_page_confirmed() -> void:
	QuestManager.complete_logbook_torn_page()


func _on_logbook_reader_closed() -> void:
	if GameManager.state == GameManager.GameState.PLAYING and (_cutscene_overlay == null or not _cutscene_overlay.visible):
		if _player != null:
			_player.input_locked = false
		if not GameManager.is_touch_mode():
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _open_keypad_puzzle(puzzle_id: String, title: String, clue_text: String, expected_code: String) -> void:
	if _keypad_modal == null:
		return
	if _phone_panel != null and _phone_panel.visible:
		_force_close_phone()
	if _quest_panel != null and _quest_panel.visible:
		_quest_panel.visible = false
	_reset_joystick()
	_joy_touch_index = -1
	_look_touch_index = -1
	_keypad_modal.open_keypad(puzzle_id, title, clue_text, expected_code)
	if _player != null:
		_player.input_locked = true
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_keypad_puzzle_solved(puzzle_id: String, _entered_code: String) -> void:
	_on_logbook_reader_closed()
	QuestManager.complete_keypad_puzzle(puzzle_id)


func _on_keypad_puzzle_closed(_puzzle_id: String) -> void:
	_on_logbook_reader_closed()


# --- Builders UI ---

func _make_box_style(bg: Color, border: Color, radius: int = 10, border_w: int = 1) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _build_gameplay_hud() -> void:
	_gameplay_hud = Control.new()
	_gameplay_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gameplay_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_gameplay_hud)

	# 1. Top-Left Stats Panel — tap bar HP untuk buka/tutup Stamina, Lapar & Baterai Senter
	var stats_panel: PanelContainer = PanelContainer.new()
	_stats_panel = stats_panel
	stats_panel.position = Vector2(16, 16)
	stats_panel.custom_minimum_size = Vector2(164, 0)
	stats_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	stats_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.03, 0.035, 0.048, 0.62), Color(1.0, 1.0, 1.0, 0.14), 9, 1))
	_gameplay_hud.add_child(stats_panel)

	var stats_margin: MarginContainer = MarginContainer.new()
	stats_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_margin.add_theme_constant_override("margin_left", 9)
	stats_margin.add_theme_constant_override("margin_right", 9)
	stats_margin.add_theme_constant_override("margin_top", 7)
	stats_margin.add_theme_constant_override("margin_bottom", 7)
	stats_panel.add_child(stats_margin)

	var stats_vb: VBoxContainer = VBoxContainer.new()
	stats_vb.add_theme_constant_override("separation", 6)
	stats_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_margin.add_child(stats_vb)

	var hp_row_wrap: HBoxContainer = HBoxContainer.new()
	hp_row_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	hp_row_wrap.add_theme_constant_override("separation", 5)
	stats_vb.add_child(hp_row_wrap)

	var hp_bar_holder: VBoxContainer = VBoxContainer.new()
	hp_bar_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row_wrap.add_child(hp_bar_holder)
	_hp_bar = _add_stat_bar(hp_bar_holder, "res://assets/textures/ui/hud_heart.png", Color(0.85, 0.28, 0.28))

	_stats_chevron_lbl = Label.new()
	_stats_chevron_lbl.text = "v"
	_stats_chevron_lbl.custom_minimum_size = Vector2(10, 14)
	_stats_chevron_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_chevron_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stats_chevron_lbl.add_theme_font_size_override("font_size", 10)
	_stats_chevron_lbl.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86, 0.72))
	_stats_chevron_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row_wrap.add_child(_stats_chevron_lbl)

	_stats_extra_vb = VBoxContainer.new()
	_stats_extra_vb.add_theme_constant_override("separation", 6)
	_stats_extra_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stats_extra_vb.visible = false
	stats_vb.add_child(_stats_extra_vb)
	_stamina_bar = _add_stat_bar(_stats_extra_vb, "res://assets/textures/ui/hud_stamina.png", Color(0.32, 0.76, 0.92))
	_hunger_bar = _add_stat_bar(_stats_extra_vb, "res://assets/textures/ui/hud_hunger.png", Color(0.92, 0.66, 0.28))
	_battery_bar = _add_stat_bar_tex(_stats_extra_vb, _get_hud_battery_icon_tex(), Color(0.88, 0.86, 0.36))
	_stamina_bar.value = GameManager.stamina
	_hunger_bar.value = GameManager.hunger
	_battery_bar.value = GameManager.flashlight_battery

	_stats_toggle_btn = Button.new()
	_stats_toggle_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stats_toggle_btn.flat = true
	_stats_toggle_btn.focus_mode = Control.FOCUS_NONE
	_stats_toggle_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	var stats_empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
	_stats_toggle_btn.add_theme_stylebox_override("normal", stats_empty_sb)
	_stats_toggle_btn.add_theme_stylebox_override("hover", _make_box_style(Color(1.0, 1.0, 1.0, 0.05), Color(0, 0, 0, 0), 9, 0))
	_stats_toggle_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1.0, 1.0, 1.0, 0.10), Color(0, 0, 0, 0), 9, 0))
	_stats_toggle_btn.pressed.connect(_on_toggle_stats_drawer)
	stats_panel.add_child(_stats_toggle_btn)
	_hud_buttons.append(_stats_toggle_btn)

	# Ikon lapar ringkas (piring & garpu + tanda minus warna sesuai kondisi, bergaya The Sims)
	_hunger_alert_box = PanelContainer.new()
	_hunger_alert_box.name = "HungerAlertIcon"
	_hunger_alert_box.position = Vector2(16, 54)
	_hunger_alert_box.custom_minimum_size = Vector2(36, 36)
	_hunger_alert_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hunger_alert_box.visible = false
	_hunger_alert_style = _make_box_style(Color(0.03, 0.035, 0.048, 0.68), Color(0.32, 0.88, 0.50, 0.82), 18, 2)
	_hunger_alert_style.content_margin_left = 0
	_hunger_alert_style.content_margin_right = 0
	_hunger_alert_style.content_margin_top = 0
	_hunger_alert_style.content_margin_bottom = 0
	_hunger_alert_box.add_theme_stylebox_override("panel", _hunger_alert_style)
	_gameplay_hud.add_child(_hunger_alert_box)
	_build_debug_hud_controls()

	var h_holder: Control = Control.new()
	h_holder.custom_minimum_size = Vector2(36, 36)
	h_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hunger_alert_box.add_child(h_holder)

	_hunger_alert_icon = TextureRect.new()
	_hunger_alert_icon.position = Vector2(7, 7)
	_hunger_alert_icon.size = Vector2(22, 22)
	_hunger_alert_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hunger_alert_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hunger_alert_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/textures/ui/hud_hunger.png"):
		_hunger_alert_icon.texture = ResourceLoader.load("res://assets/textures/ui/hud_hunger.png") as Texture2D
	_hunger_alert_icon.modulate = Color(0.32, 0.88, 0.50)
	h_holder.add_child(_hunger_alert_icon)

	_hunger_minus_badge = Label.new()
	_hunger_minus_badge.text = "-"
	_hunger_minus_badge.position = Vector2(22, -4)
	_hunger_minus_badge.size = Vector2(16, 20)
	_hunger_minus_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hunger_minus_badge.add_theme_font_size_override("font_size", 20)
	_hunger_minus_badge.add_theme_color_override("font_color", Color(0.98, 0.84, 0.24))
	_hunger_minus_badge.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03, 0.95))
	_hunger_minus_badge.add_theme_constant_override("outline_size", 4)
	_hunger_minus_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hunger_minus_badge.visible = false
	h_holder.add_child(_hunger_minus_badge)

	# True radial soft deep vignette (shader CanvasItem ringan di GLES3 Android — membulat lembut & dalam, bebas sudut kotak)
	_vignette_rect = ColorRect.new()
	_vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette_rect.color = Color.WHITE
	var vig_shader: Shader = Shader.new()
	vig_shader.code = """
shader_type canvas_item;
uniform vec4 vignette_color : source_color = vec4(0.03, 0.02, 0.02, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.42;
uniform float inner_radius : hint_range(0.0, 1.0) = 0.28;
uniform float outer_radius : hint_range(0.3, 1.8) = 1.08;
void fragment() {
	vec2 centered = (UV - vec2(0.5)) * vec2(1.18, 1.06);
	float dist = length(centered) * 1.4142;
	float edge = smoothstep(inner_radius, outer_radius, dist);
	float soft = pow(edge, 1.75);
	COLOR = vec4(vignette_color.rgb, clamp(soft * intensity, 0.0, 0.92));
}
"""
	_vignette_mat = ShaderMaterial.new()
	_vignette_mat.shader = vig_shader
	_vignette_rect.material = _vignette_mat
	_gameplay_hud.add_child(_vignette_rect)

	# 2. Top-Center Clock & Objective Strip
	var top_center: VBoxContainer = VBoxContainer.new()
	_top_center_hud = top_center
	top_center.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_center.offset_left = -240
	top_center.offset_right = 240
	top_center.offset_top = 14
	top_center.offset_bottom = 86
	top_center.alignment = BoxContainer.ALIGNMENT_CENTER
	top_center.add_theme_constant_override("separation", 5)
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(top_center)

	var clock_bg: PanelContainer = PanelContainer.new()
	clock_bg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	clock_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var clock_sb: StyleBoxFlat = _make_box_style(Color(0.03, 0.035, 0.048, 0.56), Color(1.0, 1.0, 1.0, 0.12), 10, 1)
	clock_sb.content_margin_left = 14
	clock_sb.content_margin_right = 14
	clock_sb.content_margin_top = 4
	clock_sb.content_margin_bottom = 4
	clock_bg.add_theme_stylebox_override("panel", clock_sb)
	top_center.add_child(clock_bg)
	_clock_label = Label.new()
	_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_clock_label.add_theme_font_size_override("font_size", 14)
	_clock_label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97, 0.94))
	_clock_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.80))
	_clock_label.add_theme_constant_override("outline_size", 2)
	_clock_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_bg.add_child(_clock_label)

	_objective_label = Label.new()
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.add_theme_font_size_override("font_size", 13)
	_objective_label.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.95))
	_objective_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
	_objective_label.add_theme_constant_override("outline_size", 3)
	_objective_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	_objective_label.add_theme_constant_override("shadow_offset_x", 1)
	_objective_label.add_theme_constant_override("shadow_offset_y", 1)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_center.add_child(_objective_label)

	# 3. Top-Right White Translucent Buttons (HP + Pause di baris atas, Quest di bawah)
	var top_right: VBoxContainer = VBoxContainer.new()
	_top_right_hud = top_right
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	top_right.offset_left = -290
	top_right.offset_right = -18
	top_right.offset_top = 18
	top_right.offset_bottom = 204
	top_right.add_theme_constant_override("separation", 10)
	top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(top_right)

	var top_icons_row: HBoxContainer = HBoxContainer.new()
	top_icons_row.alignment = BoxContainer.ALIGNMENT_END
	top_icons_row.add_theme_constant_override("separation", 10)
	top_icons_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.add_child(top_icons_row)

	var phone_btn: Button = _make_circle_icon_btn("res://assets/textures/ui/btn_phone.png", Vector2(56, 56))
	_phone_btn = phone_btn
	phone_btn.pressed.connect(toggle_phone)
	top_icons_row.add_child(phone_btn)
	_hud_buttons.append(phone_btn)
	_phone_notif_dot = Panel.new()
	_phone_notif_dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_phone_notif_dot.offset_left = -15
	_phone_notif_dot.offset_top = 3
	_phone_notif_dot.offset_right = -3
	_phone_notif_dot.offset_bottom = 15
	_phone_notif_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phone_notif_dot.visible = false
	_phone_notif_dot.add_theme_stylebox_override("panel", _make_box_style(Color(1.0, 0.22, 0.18, 1.0), Color(1.0, 0.94, 0.85, 0.96), 6, 1))
	phone_btn.add_child(_phone_notif_dot)

	if ResourceLoader.exists("res://assets/textures/ui/btn_cam_fps.png"):
		_cam_fps_icon_tex = ResourceLoader.load("res://assets/textures/ui/btn_cam_fps.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/ui/btn_cam_tps.png"):
		_cam_tps_icon_tex = ResourceLoader.load("res://assets/textures/ui/btn_cam_tps.png") as Texture2D
	var init_cam_icon: String = "res://assets/textures/ui/btn_cam_tps.png" if GameManager.third_person_camera else "res://assets/textures/ui/btn_cam_fps.png"
	_cam_mode_hud_btn = _make_circle_icon_btn(init_cam_icon, Vector2(54, 54))
	_cam_mode_hud_btn.text = ""
	_cam_mode_hud_icon = _cam_mode_hud_btn.get_node_or_null("BtnIcon") as TextureRect
	_cam_mode_hud_btn.pressed.connect(func() -> void:
		GameManager.toggle_third_person_camera()
		_update_cam_mode_hud_icon()
	)
	_shoulder_fl_hud_btn = _make_circle_icon_btn("res://assets/textures/items/item_flashlight.png", Vector2(54, 54))
	_shoulder_fl_hud_btn.visible = int(GameManager.current_chapter) >= int(GameManager.ChapterId.CHAPTER_2) and not GameManager.ch2_day_patrol_mode
	_shoulder_fl_hud_btn.pressed.connect(func() -> void:
		if _player != null:
			_player.toggle_flashlight()
	)
	top_icons_row.add_child(_shoulder_fl_hud_btn)
	_hud_buttons.append(_shoulder_fl_hud_btn)

	top_icons_row.add_child(_cam_mode_hud_btn)
	_hud_buttons.append(_cam_mode_hud_btn)

	var pause_btn: Button = _make_circle_icon_btn("res://assets/textures/ui/btn_pause.png", Vector2(56, 56))
	pause_btn.pressed.connect(func() -> void: GameManager.set_paused(true))
	top_icons_row.add_child(pause_btn)
	_hud_buttons.append(pause_btn)

	var second_icons_row: HBoxContainer = HBoxContainer.new()
	second_icons_row.alignment = BoxContainer.ALIGNMENT_END
	second_icons_row.add_theme_constant_override("separation", 10)
	second_icons_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.add_child(second_icons_row)

	var quest_btn: Button = _make_circle_icon_btn("res://assets/textures/ui/btn_quest.png", Vector2(54, 54))
	_quest_btn = quest_btn
	quest_btn.pressed.connect(toggle_quest_panel)
	_quest_btn_label = null
	second_icons_row.add_child(quest_btn)
	_hud_buttons.append(quest_btn)

	var map_icon_path: String = "res://assets/textures/ui/btn_map_pin.png" if ResourceLoader.exists("res://assets/textures/ui/btn_map_pin.png") else "res://assets/textures/ui/btn_phone.png"
	var map_btn: Button = _make_circle_icon_btn(map_icon_path, Vector2(54, 54))
	_map_btn = map_btn
	map_btn.pressed.connect(toggle_map_in_phone)
	_map_btn_label = null
	second_icons_row.add_child(map_btn)
	_hud_buttons.append(map_btn)

	# 4. Center Crosshair + Enlarged Contextual Interact Button & Prompt Pill (tengah layar)
	_crosshair_dot = Panel.new()
	_crosshair_dot.set_anchors_preset(Control.PRESET_CENTER)
	_crosshair_dot.offset_left = -4
	_crosshair_dot.offset_top = -4
	_crosshair_dot.offset_right = 4
	_crosshair_dot.offset_bottom = 4
	_crosshair_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair_dot.add_theme_stylebox_override("panel", _make_box_style(Color(1, 1, 1, 0.88), Color(0, 0, 0, 0.55), 4, 1))
	_gameplay_hud.add_child(_crosshair_dot)

	_center_interact_wrap = Control.new()
	_center_interact_wrap.set_anchors_preset(Control.PRESET_CENTER)
	_center_interact_wrap.offset_left = -190
	_center_interact_wrap.offset_top = -76
	_center_interact_wrap.offset_right = 190
	_center_interact_wrap.offset_bottom = 104
	_center_interact_wrap.visible = false
	_center_interact_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(_center_interact_wrap)

	var center_vb: VBoxContainer = VBoxContainer.new()
	center_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center_vb.add_theme_constant_override("separation", 12)
	center_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_interact_wrap.add_child(center_vb)

	var btn_holder: CenterContainer = CenterContainer.new()
	btn_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_vb.add_child(btn_holder)

	_center_interact_btn = Button.new()
	_center_interact_btn.custom_minimum_size = Vector2(104, 104)
	_center_interact_btn.focus_mode = Control.FOCUS_NONE
	_center_interact_btn.mouse_filter = Control.MOUSE_FILTER_STOP if GameManager.is_touch_mode() else Control.MOUSE_FILTER_IGNORE
	_center_interact_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.05, 0.06, 0.08, 0.60), Color(1.0, 1.0, 1.0, 0.88), Color(1.0, 1.0, 1.0, 0.28), 52, 2, 16))
	_center_interact_btn.button_down.connect(func() -> void:
		if _player != null:
			_player.trigger_interact()
	)
	btn_holder.add_child(_center_interact_btn)
	_hud_buttons.append(_center_interact_btn)

	_center_interact_icon = TextureRect.new()
	_center_interact_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_center_interact_icon.offset_left = 22
	_center_interact_icon.offset_top = 22
	_center_interact_icon.offset_right = -22
	_center_interact_icon.offset_bottom = -22
	_center_interact_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_center_interact_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_center_interact_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_interact_icon.texture = _get_interact_icon("default")
	_center_interact_btn.add_child(_center_interact_icon)

	var pill_holder: CenterContainer = CenterContainer.new()
	pill_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_vb.add_child(pill_holder)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_sb: StyleBoxFlat = _make_box_style(Color(0.05, 0.055, 0.07, 0.76), Color(1.0, 1.0, 1.0, 0.28), 18, 1)
	pill_sb.content_margin_left = 14
	pill_sb.content_margin_right = 16
	pill_sb.content_margin_top = 6
	pill_sb.content_margin_bottom = 6
	_prompt_panel.add_theme_stylebox_override("panel", pill_sb)
	pill_holder.add_child(_prompt_panel)

	var prompt_hb: HBoxContainer = HBoxContainer.new()
	prompt_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_hb.add_theme_constant_override("separation", 10)
	prompt_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.add_child(prompt_hb)

	_prompt_key_badge = PanelContainer.new()
	_prompt_key_badge.custom_minimum_size = Vector2(26, 26)
	_prompt_key_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key_sb: StyleBoxFlat = _make_box_style(Color(0.95, 0.95, 0.94, 0.96), Color(1.0, 1.0, 1.0, 1.0), 6, 1)
	key_sb.content_margin_left = 6
	key_sb.content_margin_right = 6
	key_sb.content_margin_top = 1
	key_sb.content_margin_bottom = 1
	_prompt_key_badge.add_theme_stylebox_override("panel", key_sb)
	prompt_hb.add_child(_prompt_key_badge)

	_prompt_key_label = Label.new()
	_prompt_key_label.text = "E"
	_prompt_key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_key_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_key_label.add_theme_font_size_override("font_size", 14)
	_prompt_key_label.add_theme_color_override("font_color", Color(0.08, 0.09, 0.11, 1.0))
	_prompt_key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_key_badge.add_child(_prompt_key_label)

	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 18)
	_prompt_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
	_prompt_label.add_theme_constant_override("outline_size", 3)
	_prompt_label.add_theme_color_override("font_color", Color(0.98, 0.97, 0.94, 1.0))
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_hb.add_child(_prompt_label)

	# 5. Notification Toast
	_notif_panel = PanelContainer.new()
	_notif_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_notif_panel.offset_left = -240
	_notif_panel.offset_right = 240
	_notif_panel.offset_top = 122
	_notif_panel.offset_bottom = 186
	_notif_panel.visible = false
	_notif_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notif_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.045, 0.06, 0.86), Color(1.0, 1.0, 1.0, 0.22), 8, 1))
	_gameplay_hud.add_child(_notif_panel)

	var notif_vb: VBoxContainer = VBoxContainer.new()
	notif_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notif_panel.add_child(notif_vb)
	_notif_title = Label.new()
	_notif_title.add_theme_font_size_override("font_size", 17)
	_notif_title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	_notif_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notif_vb.add_child(_notif_title)
	_notif_body = Label.new()
	_notif_body.add_theme_font_size_override("font_size", 15)
	_notif_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notif_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notif_vb.add_child(_notif_body)

	# 6. Bottom-Center 5-Slot Hotbar (Ringkas & tidak memakan tempat; Equipment ada di HP)
	var hotbar_bg: PanelContainer = PanelContainer.new()
	hotbar_bg.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hotbar_panel = hotbar_bg
	hotbar_bg.offset_left = -182
	hotbar_bg.offset_right = 182
	hotbar_bg.offset_top = -78
	hotbar_bg.offset_bottom = -12
	hotbar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar_bg.add_theme_stylebox_override("panel", _make_box_style(Color(0.03, 0.035, 0.048, 0.58), Color(1.0, 1.0, 1.0, 0.14), 8, 1))
	_gameplay_hud.add_child(hotbar_bg)

	var hotbar_row: HBoxContainer = HBoxContainer.new()
	hotbar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar_row.add_theme_constant_override("separation", 8)
	hotbar_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar_bg.add_child(hotbar_row)

	_hotbar_slot_btns.clear()
	_hotbar_icons.clear()
	_hotbar_badges.clear()
	for slot_idx: int in range(5):
		var slot_btn: Button = Button.new()
		slot_btn.custom_minimum_size = Vector2(60, 54)
		slot_btn.focus_mode = Control.FOCUS_NONE
		var border_col: Color = Color(1.0, 1.0, 1.0, 0.72) if slot_idx == 0 else Color(1.0, 1.0, 1.0, 0.12)
		slot_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.06, 0.07, 0.09, 0.68), border_col, 6, 1))
		slot_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.18, 0.20, 0.22, 0.88), Color(1, 1, 1, 0.65), 8, 1))
		slot_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(0.28, 0.30, 0.32, 0.92), Color(1, 1, 1, 0.90), 8, 2))
		slot_btn.button_down.connect(_on_hotbar_slot_pressed.bind(slot_idx))
		hotbar_row.add_child(slot_btn)
		_hotbar_slot_btns.append(slot_btn)
		_hud_buttons.append(slot_btn)

		var num_lbl: Label = Label.new()
		num_lbl.text = str(slot_idx + 1)
		num_lbl.position = Vector2(5, 2)
		num_lbl.add_theme_font_size_override("font_size", 11)
		num_lbl.add_theme_color_override("font_color", Color(0.75, 0.78, 0.80, 0.8))
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(num_lbl)

		var icon_tr: TextureRect = TextureRect.new()
		icon_tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon_tr.offset_left = 10
		icon_tr.offset_top = 8
		icon_tr.offset_right = -10
		icon_tr.offset_bottom = -14
		icon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(icon_tr)
		_hotbar_icons.append(icon_tr)

		var badge_lbl: Label = Label.new()
		badge_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		badge_lbl.offset_top = -17
		badge_lbl.offset_bottom = -2
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_size_override("font_size", 11)
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_btn.add_child(badge_lbl)
		_hotbar_badges.append(badge_lbl)

	# 7. Android Multi-Touch Layer (MOUSE_FILTER_IGNORE agar tidak pernah blokir tombol)
	_touch_layer = Control.new()
	_touch_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gameplay_hud.add_child(_touch_layer)

	_joy_base = Panel.new()
	_joy_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_joy_base.offset_left = 78
	_joy_base.offset_top = -186
	_joy_base.offset_right = 234
	_joy_base.offset_bottom = -30
	_joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_base.add_theme_stylebox_override("panel", _make_box_style(Color(0.03, 0.035, 0.048, 0.30), Color(1.0, 1.0, 1.0, 0.28), 78, 1))
	_touch_layer.add_child(_joy_base)

	for dir_pos: Vector2 in [Vector2(74, 8), Vector2(74, 134), Vector2(12, 70), Vector2(138, 70)]:
		var dir_lbl: Label = Label.new()
		dir_lbl.text = "·"
		dir_lbl.position = dir_pos
		dir_lbl.add_theme_font_size_override("font_size", 16)
		dir_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.38))
		dir_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_joy_base.add_child(dir_lbl)

	_joy_knob = Panel.new()
	_joy_knob.size = Vector2(56, 56)
	_joy_knob.position = Vector2(50, 50)
	_joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_knob.add_theme_stylebox_override("panel", _make_box_style(Color(0.92, 0.94, 0.98, 0.54), Color(1.0, 1.0, 1.0, 0.78), 28, 1))
	_joy_base.add_child(_joy_knob)

	if ResourceLoader.exists("res://assets/textures/ui/btn_sprint.png"):
		_sprint_icon_tex = ResourceLoader.load("res://assets/textures/ui/btn_sprint.png") as Texture2D
	if ResourceLoader.exists("res://assets/textures/ui/btn_sneak.png"):
		_sneak_icon_tex = ResourceLoader.load("res://assets/textures/ui/btn_sneak.png") as Texture2D

	# Tombol Dinamis Lari / Sneak DIPERBESAR (116x116): diam -> SNEAK toggle, berjalan/hold analog -> LARI hold
	_sprint_touch_btn = _make_circle_icon_btn("res://assets/textures/ui/btn_sneak.png", Vector2(116, 116))
	_sprint_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_sprint_touch_btn.offset_left = -138
	_sprint_touch_btn.offset_top = -142
	_sprint_touch_btn.offset_right = -22
	_sprint_touch_btn.offset_bottom = -26
	_sprint_touch_icon = _sprint_touch_btn.get_node_or_null("BtnIcon") as TextureRect
	if _sprint_touch_icon != null:
		_sprint_touch_icon.offset_left = 24
		_sprint_touch_icon.offset_top = 24
		_sprint_touch_icon.offset_right = -24
		_sprint_touch_icon.offset_bottom = -24
	_sprint_touch_label = null
	# Indikator kelelahan/stamina bergaya GTA San Andreas Android di dalam bulatan tombol Lari
	_sprint_stamina_fill = ColorRect.new()
	_sprint_stamina_fill.name = "SprintStaminaFill"
	_sprint_stamina_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sprint_stamina_fill.offset_left = 3
	_sprint_stamina_fill.offset_top = 3
	_sprint_stamina_fill.offset_right = -3
	_sprint_stamina_fill.offset_bottom = -3
	_sprint_stamina_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sprint_stamina_fill.visible = false
	var sp_fill_sh: Shader = Shader.new()
	sp_fill_sh.code = """shader_type canvas_item;
uniform float fill_ratio : hint_range(0.0, 1.0) = 0.0;
uniform float exhausted : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float circle = 1.0 - smoothstep(0.95, 1.0, r);
	float level = 1.0 - UV.y;
	float filled = 1.0 - smoothstep(fill_ratio - 0.022, fill_ratio + 0.022, level);
	float edge = smoothstep(0.036, 0.0, abs(level - fill_ratio)) * step(0.02, fill_ratio) * step(fill_ratio, 0.985);
	vec3 col_low = vec3(0.76, 0.96, 0.88);
	vec3 col_mid = vec3(0.98, 0.68, 0.24);
	vec3 col_red = vec3(0.94, 0.26, 0.24);
	vec3 base_col = mix(col_low, col_mid, smoothstep(0.55, 0.90, fill_ratio));
	base_col = mix(base_col, col_red, max(exhausted, smoothstep(0.88, 1.0, fill_ratio)));
	float pulse = (exhausted > 0.5) ? (0.86 + 0.14 * sin(TIME * 7.5)) : 1.0;
	float alpha = circle * (filled * 0.46 * pulse + edge * 0.34);
	COLOR = vec4(base_col + vec3(edge * 0.16), alpha);
}
"""
	_sprint_stamina_mat = ShaderMaterial.new()
	_sprint_stamina_mat.shader = sp_fill_sh
	_sprint_stamina_fill.material = _sprint_stamina_mat
	_sprint_touch_btn.add_child(_sprint_stamina_fill)
	_sprint_touch_btn.move_child(_sprint_stamina_fill, 0)
	_sprint_touch_btn.button_down.connect(func() -> void:
		if _player == null:
			return
		if _player.is_moving_input():
			_sprint_btn_holding = true
			_player.set_virtual_sprint(true)
		else:
			_sprint_btn_holding = false
			_player.toggle_sneak()
	)
	_sprint_touch_btn.button_up.connect(func() -> void:
		_sprint_btn_holding = false
		if _player != null:
			_player.set_virtual_sprint(false)
	)
	_touch_layer.add_child(_sprint_touch_btn)
	_hud_buttons.append(_sprint_touch_btn)

	# Tombol Aksi / Interaksi DIPERBESAR (108x108) di sebelah kiri tombol Lari/Sneak
	_interact_touch_btn = _make_circle_icon_btn("res://assets/textures/ui/btn_interact.png", Vector2(108, 108))
	_interact_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_interact_touch_btn.offset_left = -264
	_interact_touch_btn.offset_top = -138
	_interact_touch_btn.offset_right = -156
	_interact_touch_btn.offset_bottom = -30
	_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.62)
	_interact_touch_icon = _interact_touch_btn.get_node_or_null("BtnIcon") as TextureRect
	if _interact_touch_icon != null:
		_interact_touch_icon.offset_left = 18
		_interact_touch_icon.offset_top = 18
		_interact_touch_icon.offset_right = -18
		_interact_touch_icon.offset_bottom = -18
	# Indikator cooldown tebasan senjata melee (Kapak/Golok) bergaya fill lingkaran seperti tombol Lari
	_interact_cooldown_fill = ColorRect.new()
	_interact_cooldown_fill.name = "InteractCooldownFill"
	_interact_cooldown_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	_interact_cooldown_fill.offset_left = 3
	_interact_cooldown_fill.offset_top = 3
	_interact_cooldown_fill.offset_right = -3
	_interact_cooldown_fill.offset_bottom = -3
	_interact_cooldown_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_cooldown_fill.visible = false
	var act_fill_sh: Shader = Shader.new()
	act_fill_sh.code = """shader_type canvas_item;
uniform float fill_ratio : hint_range(0.0, 1.0) = 0.0;
uniform float exhausted : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float circle = 1.0 - smoothstep(0.95, 1.0, r);
	float level = 1.0 - UV.y;
	float filled = 1.0 - smoothstep(fill_ratio - 0.024, fill_ratio + 0.024, level);
	float edge = smoothstep(0.038, 0.0, abs(level - fill_ratio)) * step(0.02, fill_ratio) * step(fill_ratio, 0.985);
	vec3 col_cool = vec3(0.84, 0.94, 0.98);
	vec3 col_warm = vec3(0.98, 0.72, 0.28);
	vec3 base_col = mix(col_cool, col_warm, smoothstep(0.35, 0.95, fill_ratio));
	float alpha = circle * (filled * 0.44 + edge * 0.36);
	COLOR = vec4(base_col + vec3(edge * 0.16), alpha);
}
"""
	_interact_cooldown_mat = ShaderMaterial.new()
	_interact_cooldown_mat.shader = act_fill_sh
	_interact_cooldown_fill.material = _interact_cooldown_mat
	_interact_touch_btn.add_child(_interact_cooldown_fill)
	_interact_touch_btn.move_child(_interact_cooldown_fill, 0)
	_interact_touch_btn.button_down.connect(func() -> void:
		if _player == null:
			return
		if _is_handgun_armed():
			if _player.has_method("fire_handgun"):
				_player.call("fire_handgun")
				_refresh_ch7_handgun_hud()
		else:
			_player.trigger_interact()
	)
	_touch_layer.add_child(_interact_touch_btn)
	_hud_buttons.append(_interact_touch_btn)

	# Tombol taktis survival: Lempar Batu (hanya saat Sneak diam), Tahan Napas (hanya saat Sneak), Fokus Senter (hanya saat Senter ON)
	_stone_touch_btn = Button.new()
	_stone_touch_btn.text = ""
	_stone_touch_btn.visible = false
	_stone_touch_btn.custom_minimum_size = Vector2(68, 68)
	_stone_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_stone_touch_btn.offset_left = -104
	_stone_touch_btn.offset_top = -224
	_stone_touch_btn.offset_right = -36
	_stone_touch_btn.offset_bottom = -156
	_stone_touch_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.05, 0.055, 0.07, 0.56), Color(0.86, 0.82, 0.72, 0.36), 34, 1))
	_stone_touch_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.18, 0.16, 0.12, 0.80), Color(0.96, 0.86, 0.62, 0.95), Color(0.90, 0.74, 0.42, 0.42), 34, 2, 10))
	_stone_touch_btn.add_theme_stylebox_override("disabled", _make_box_style(Color(0.04, 0.045, 0.055, 0.38), Color(0.60, 0.58, 0.52, 0.22), 34, 1))
	_stone_touch_btn.focus_mode = Control.FOCUS_NONE
	var stone_icon_path: String = "res://assets/textures/ui/btn_stone.png"
	if ResourceLoader.exists(stone_icon_path):
		var stone_icon: TextureRect = TextureRect.new()
		stone_icon.texture = ResourceLoader.load(stone_icon_path) as Texture2D
		stone_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		stone_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		stone_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stone_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		stone_icon.offset_left = 14
		stone_icon.offset_top = 14
		stone_icon.offset_right = -14
		stone_icon.offset_bottom = -14
		_stone_touch_btn.add_child(stone_icon)
	_stone_touch_btn.text = ""
	_stone_touch_btn.pressed.connect(func() -> void:
		if _player != null and _player.has_method("throw_distraction_stone"):
			_player.call("throw_distraction_stone")
	)
	_touch_layer.add_child(_stone_touch_btn)
	_hud_buttons.append(_stone_touch_btn)

	_breath_touch_btn = Button.new()
	_breath_touch_btn.text = ""
	_breath_touch_btn.custom_minimum_size = Vector2(68, 68)
	_breath_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_breath_touch_btn.offset_left = -186
	_breath_touch_btn.offset_top = -224
	_breath_touch_btn.offset_right = -118
	_breath_touch_btn.offset_bottom = -156
	_breath_touch_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.05, 0.08, 0.11, 0.62), Color(0.60, 0.86, 0.98, 0.48), 34, 1))
	_breath_touch_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.08, 0.14, 0.20, 0.72), Color(0.66, 0.90, 1.0, 0.70), 34, 1))
	_breath_touch_btn.add_theme_stylebox_override("disabled", _make_box_style(Color(0.05, 0.08, 0.11, 0.34), Color(0.60, 0.86, 0.98, 0.24), 34, 1))
	_breath_touch_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.12, 0.28, 0.38, 0.85), Color(0.68, 0.92, 1.0, 0.96), Color(0.45, 0.82, 0.98, 0.45), 34, 2, 10))
	_breath_touch_btn.focus_mode = Control.FOCUS_NONE
	_breath_touch_btn.visible = false
	_breath_fill_rect = ColorRect.new()
	_breath_fill_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_breath_fill_rect.offset_left = 2
	_breath_fill_rect.offset_top = 2
	_breath_fill_rect.offset_right = -2
	_breath_fill_rect.offset_bottom = -2
	_breath_fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_breath_fill_mat = ShaderMaterial.new()
	_breath_fill_mat.shader = act_fill_sh
	_breath_fill_mat.set_shader_parameter("fill_ratio", 1.0)
	_breath_fill_rect.material = _breath_fill_mat
	_breath_touch_btn.add_child(_breath_fill_rect)
	_breath_touch_btn.move_child(_breath_fill_rect, 0)
	if ResourceLoader.exists("res://assets/textures/ui/btn_breath.png"):
		var breath_icon: TextureRect = TextureRect.new()
		breath_icon.name = "BtnIcon"
		breath_icon.texture = ResourceLoader.load("res://assets/textures/ui/btn_breath.png") as Texture2D
		breath_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		breath_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		breath_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		breath_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		breath_icon.offset_left = 15
		breath_icon.offset_top = 15
		breath_icon.offset_right = -15
		breath_icon.offset_bottom = -15
		_breath_touch_btn.add_child(breath_icon)
	_breath_touch_btn.button_down.connect(func() -> void:
		if _player != null and _player.has_method("set_virtual_hold_breath"):
			_player.call("set_virtual_hold_breath", true)
	)
	_breath_touch_btn.button_up.connect(func() -> void:
		if _player != null and _player.has_method("set_virtual_hold_breath"):
			_player.call("set_virtual_hold_breath", false)
	)
	_touch_layer.add_child(_breath_touch_btn)
	_hud_buttons.append(_breath_touch_btn)

	_focus_touch_btn = Button.new()
	_focus_touch_btn.text = ""
	_focus_touch_btn.custom_minimum_size = Vector2(68, 68)
	_focus_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_focus_touch_btn.offset_left = -268
	_focus_touch_btn.offset_top = -224
	_focus_touch_btn.offset_right = -200
	_focus_touch_btn.offset_bottom = -156
	_focus_touch_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.08, 0.07, 0.04, 0.62), Color(0.98, 0.86, 0.52, 0.45), 34, 1))
	_focus_touch_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.14, 0.12, 0.06, 0.72), Color(1.0, 0.90, 0.58, 0.70), 34, 1))
	_focus_touch_btn.add_theme_stylebox_override("disabled", _make_box_style(Color(0.08, 0.07, 0.04, 0.34), Color(0.98, 0.86, 0.52, 0.22), 34, 1))
	_focus_touch_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.28, 0.22, 0.08, 0.86), Color(1.0, 0.92, 0.62, 0.96), Color(0.98, 0.82, 0.36, 0.48), 34, 2, 10))
	_focus_touch_btn.focus_mode = Control.FOCUS_NONE
	_focus_touch_btn.visible = false
	if ResourceLoader.exists("res://assets/textures/ui/btn_focus.png"):
		var focus_icon: TextureRect = TextureRect.new()
		focus_icon.name = "BtnIcon"
		focus_icon.texture = ResourceLoader.load("res://assets/textures/ui/btn_focus.png") as Texture2D
		focus_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		focus_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		focus_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		focus_icon.offset_left = 15
		focus_icon.offset_top = 15
		focus_icon.offset_right = -15
		focus_icon.offset_bottom = -15
		_focus_touch_btn.add_child(focus_icon)
	_focus_touch_btn.button_down.connect(func() -> void:
		if _player != null and _player.has_method("set_virtual_focus_flashlight"):
			_player.call("set_virtual_focus_flashlight", true)
	)
	_focus_touch_btn.button_up.connect(func() -> void:
		if _player != null and _player.has_method("set_virtual_focus_flashlight"):
			_player.call("set_virtual_focus_flashlight", false)
	)
	_touch_layer.add_child(_focus_touch_btn)
	_hud_buttons.append(_focus_touch_btn)


func _update_cam_mode_hud_icon() -> void:
	if _cam_mode_hud_btn != null and is_instance_valid(_cam_mode_hud_btn):
		_cam_mode_hud_btn.text = ""
	if _cam_mode_hud_icon != null and is_instance_valid(_cam_mode_hud_icon):
		var tex_use: Texture2D = _cam_tps_icon_tex if GameManager.third_person_camera else _cam_fps_icon_tex
		if tex_use != null:
			_cam_mode_hud_icon.texture = tex_use


func _add_stat_bar(parent: VBoxContainer, icon_path: String, fill_color: Color) -> ProgressBar:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(16, 16)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.modulate = fill_color.lightened(0.12)
	if ResourceLoader.exists(icon_path):
		icon.texture = ResourceLoader.load(icon_path) as Texture2D
	row.add_child(icon)

	var pb: ProgressBar = ProgressBar.new()
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.custom_minimum_size = Vector2(106, 7)
	pb.value = 100.0
	pb.show_percentage = false
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb.add_theme_stylebox_override("background", _make_box_style(Color(0.06, 0.07, 0.09, 0.78), Color(1.0, 1.0, 1.0, 0.10), 4, 1))
	pb.add_theme_stylebox_override("fill", _make_box_style(fill_color, Color(0, 0, 0, 0), 4, 0))
	row.add_child(pb)
	return pb


func _add_stat_bar_tex(parent: VBoxContainer, icon_tex: Texture2D, fill_color: Color) -> ProgressBar:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(16, 16)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.modulate = fill_color.lightened(0.12)
	icon.texture = icon_tex
	row.add_child(icon)

	var pb: ProgressBar = ProgressBar.new()
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.custom_minimum_size = Vector2(106, 7)
	pb.value = 100.0
	pb.show_percentage = false
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb.add_theme_stylebox_override("background", _make_box_style(Color(0.06, 0.07, 0.09, 0.78), Color(1.0, 1.0, 1.0, 0.10), 4, 1))
	pb.add_theme_stylebox_override("fill", _make_box_style(fill_color, Color(0, 0, 0, 0), 4, 0))
	row.add_child(pb)
	return pb


func _get_hud_battery_icon_tex() -> Texture2D:
	if _hud_battery_icon_tex != null:
		return _hud_battery_icon_tex
	var sz: int = 32
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var fg: Color = Color(1.0, 1.0, 1.0, 0.96)
	# Battery terminal top
	for y: int in range(4, 7):
		for x: int in range(12, 20):
			img.set_pixel(x, y, fg)
	# Battery body border
	for y: int in range(7, 28):
		for x: int in range(8, 24):
			var border: bool = (y <= 8 or y >= 26 or x <= 9 or x >= 22)
			if border:
				img.set_pixel(x, y, fg)
	# Inner 3 charge bars
	for bar_y: int in [11, 16, 21]:
		for y: int in range(bar_y, bar_y + 3):
			for x: int in range(12, 20):
				img.set_pixel(x, y, fg)
	_hud_battery_icon_tex = ImageTexture.create_from_image(img)
	return _hud_battery_icon_tex


func _on_toggle_stats_drawer() -> void:
	_stats_expanded = not _stats_expanded
	if _stats_extra_vb != null:
		_stats_extra_vb.visible = _stats_expanded
	if _stats_chevron_lbl != null:
		_stats_chevron_lbl.text = "^" if _stats_expanded else "v"
	_hud_stats_wake_timer = 5.0
	if _stamina_bar != null:
		_stamina_bar.value = GameManager.stamina
	if _hunger_bar != null:
		_hunger_bar.value = GameManager.hunger
	if _battery_bar != null:
		_battery_bar.value = GameManager.flashlight_battery
	_sync_hunger_alert_pos()


func _sync_hunger_alert_pos() -> void:
	if _hunger_alert_box == null or _stats_panel == null:
		return
	var offset_y: float = 104.0 if _stats_expanded else 38.0
	_hunger_alert_box.position = Vector2(_stats_panel.position.x, _stats_panel.position.y + offset_y)


func _apply_touch_scrollbar(scroll: ScrollContainer) -> void:
	_register_touch_scroll(scroll)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var vbar: VScrollBar = scroll.get_v_scroll_bar()
	if vbar != null:
		vbar.custom_minimum_size = Vector2.ZERO
		vbar.visible = false


func _make_translucent_btn(icon_path: String, text_val: String, min_size: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = min_size
	btn.add_theme_stylebox_override("normal", _make_box_style(Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.65), 24, 1))
	btn.add_theme_stylebox_override("hover", _make_box_style(Color(1, 1, 1, 0.34), Color(1, 1, 1, 0.85), 24, 1))
	btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1, 1, 1, 0.48), Color(1, 1, 1, 0.95), 24, 2))

	var hb: HBoxContainer = HBoxContainer.new()
	hb.name = "HBox"
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hb)

	if ResourceLoader.exists(icon_path):
		var tr: TextureRect = TextureRect.new()
		tr.texture = ResourceLoader.load(icon_path) as Texture2D
		tr.custom_minimum_size = Vector2(22, 22)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tr)

	var lbl: Label = Label.new()
	lbl.name = "BtnLabel"
	lbl.text = text_val
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lbl)
	return btn


func _make_circle_icon_btn(icon_path: String, sz: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = sz
	btn.focus_mode = Control.FOCUS_NONE
	var rad: int = int(sz.x * 0.5)
	btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.04, 0.045, 0.06, 0.54), Color(1.0, 1.0, 1.0, 0.28), rad, 1))
	btn.add_theme_stylebox_override("hover", _make_box_style(Color(1.0, 1.0, 1.0, 0.16), Color(1.0, 1.0, 1.0, 0.62), rad, 1))
	btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1.0, 1.0, 1.0, 0.26), Color(1.0, 1.0, 1.0, 0.88), rad, 1))
	if ResourceLoader.exists(icon_path):
		var tr: TextureRect = TextureRect.new()
		tr.name = "BtnIcon"
		tr.texture = ResourceLoader.load(icon_path) as Texture2D
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 12
		tr.offset_top = 12
		tr.offset_right = -12
		tr.offset_bottom = -12
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tr)
	return btn


func _build_phone_panel() -> void:
	_phone_panel = Control.new()
	_phone_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_panel.visible = false
	add_child(_phone_panel)

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.01, 0.015, 0.02, 0.42)
	_phone_panel.add_child(dim)

	# Bezel Smartphone Android Modern
	var frame: PanelContainer = PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.offset_left = -190
	frame.offset_right = 190
	frame.offset_top = -275
	frame.offset_bottom = 275
	frame.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.05, 0.07, 0.98), Color(0.36, 0.42, 0.48, 0.92), 28, 3))
	_phone_panel.add_child(frame)

	# Layar dalam dengan wallpaper hutan berkabut
	var screen_clip: Control = Control.new()
	screen_clip.clip_contents = true
	screen_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(screen_clip)

	var wp: TextureRect = TextureRect.new()
	wp.set_anchors_preset(Control.PRESET_FULL_RECT)
	wp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	wp.texture = _get_clean_phone_wallpaper_tex()
	screen_clip.add_child(wp)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vb.offset_left = 12
	root_vb.offset_right = -12
	root_vb.offset_top = 10
	root_vb.offset_bottom = -10
	root_vb.add_theme_constant_override("separation", 10)
	screen_clip.add_child(root_vb)

	# 1) Status Bar Android Minimalis
	var status_bar: PanelContainer = PanelContainer.new()
	status_bar.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.09, 0.48), Color(1, 1, 1, 0.09), 10, 1))
	root_vb.add_child(status_bar)

	_phone_clock_label = Label.new()
	_phone_clock_label.text = "13:00   ·   POLHUT-4G"
	_phone_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_clock_label.add_theme_font_size_override("font_size", 11)
	_phone_clock_label.add_theme_color_override("font_color", Color(0.82, 0.88, 0.92, 0.92))
	status_bar.add_child(_phone_clock_label)

	# 2) Area Utama (Switch antara Home Screen & App Screen)
	var body_holder: Control = Control.new()
	body_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(body_holder)

	# --- A. HOME SCREEN CLEAN (Jam Minimalis + 5 App Inti) ---
	_phone_home_view = VBoxContainer.new()
	_phone_home_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_home_view.add_theme_constant_override("separation", 18)
	body_holder.add_child(_phone_home_view)

	var clock_spacer: Control = Control.new()
	clock_spacer.custom_minimum_size = Vector2(0, 14)
	_phone_home_view.add_child(clock_spacer)

	var clock_widget: VBoxContainer = VBoxContainer.new()
	clock_widget.add_theme_constant_override("separation", 4)
	_phone_home_view.add_child(clock_widget)

	_phone_home_clock = Label.new()
	_phone_home_clock.text = "13:00"
	_phone_home_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_home_clock.add_theme_font_size_override("font_size", 48)
	_phone_home_clock.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	clock_widget.add_child(_phone_home_clock)

	_phone_home_sub = Label.new()
	_phone_home_sub.text = "Hari 1 · Pos Sektor IV"
	_phone_home_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_home_sub.add_theme_font_size_override("font_size", 12)
	_phone_home_sub.add_theme_color_override("font_color", Color(0.74, 0.84, 0.86, 0.88))
	clock_widget.add_child(_phone_home_sub)

	_phone_torch_status = null

	# Grid 3 kolom bersih untuk 5 aplikasi inti Bima
	var home_scroll: ScrollContainer = ScrollContainer.new()
	home_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_apply_touch_scrollbar(home_scroll)
	_phone_home_view.add_child(home_scroll)

	var app_grid_margin: MarginContainer = MarginContainer.new()
	app_grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	app_grid_margin.add_theme_constant_override("margin_top", 22)
	app_grid_margin.add_theme_constant_override("margin_left", 14)
	app_grid_margin.add_theme_constant_override("margin_right", 14)
	app_grid_margin.add_theme_constant_override("margin_bottom", 12)
	home_scroll.add_child(app_grid_margin)

	var app_grid: GridContainer = GridContainer.new()
	app_grid.columns = 3
	app_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	app_grid.add_theme_constant_override("h_separation", 14)
	app_grid.add_theme_constant_override("v_separation", 20)
	app_grid_margin.add_child(app_grid)

	var apps: Array[Dictionary] = [
		{"id": "messages", "label": "Pesan", "icon": "res://assets/textures/ui/app_messages.png"},
		{"id": "map", "label": "Peta GPS", "icon": "res://assets/textures/ui/app_map.png"},
		{"id": "tasks", "label": "Tugas", "icon": "res://assets/textures/ui/app_tasks.png"},
		{"id": "equipment", "label": "Equipment", "icon": "res://assets/textures/ui/app_equipment.png"},
		{"id": "archives", "label": "Galeri", "icon": "res://assets/textures/ui/app_gallery.png"},
		{"id": "bestiary", "label": Loc.t("phone_app_bestiary"), "icon": "__proc_case_board__"},
	]
	for app_def: Dictionary in apps:
		var tile: VBoxContainer = VBoxContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_theme_constant_override("separation", 6)
		app_grid.add_child(tile)

		var icon_btn: Button = Button.new()
		icon_btn.custom_minimum_size = Vector2(58, 58)
		icon_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.08, 0.11, 0.15, 0.56), Color(1, 1, 1, 0.16), 18, 1))
		icon_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.14, 0.18, 0.24, 0.72), Color(1, 1, 1, 0.38), 18, 1))
		icon_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(0.20, 0.26, 0.34, 0.85), Color(1.0, 1.0, 1.0, 0.68), 18, 1))
		var app_id: String = str(app_def["id"])
		icon_btn.pressed.connect(_on_phone_app_tapped.bind(app_id))
		tile.add_child(icon_btn)

		var icon_path: String = str(app_def["icon"])
		var icon_tex_app: Texture2D = null
		if icon_path == "__proc_case_board__":
			if _case_board_icon_tex == null:
				_case_board_icon_tex = _make_clean_case_board_icon_tex()
			icon_tex_app = _case_board_icon_tex
		elif ResourceLoader.exists(icon_path):
			icon_tex_app = ResourceLoader.load(icon_path) as Texture2D
		if icon_tex_app != null:
			var tr: TextureRect = TextureRect.new()
			tr.texture = icon_tex_app
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			tr.offset_left = 4
			tr.offset_top = 4
			tr.offset_right = -4
			tr.offset_bottom = -4
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_btn.add_child(tr)

		var badge_panel: PanelContainer = PanelContainer.new()
		badge_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		badge_panel.offset_left = -18
		badge_panel.offset_top = -6
		badge_panel.offset_right = 4
		badge_panel.offset_bottom = 16
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.visible = false
		badge_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.96, 0.18, 0.16, 1.0), Color(1.0, 0.96, 0.92, 0.95), 12, 2))
		icon_btn.add_child(badge_panel)

		var badge_lbl: Label = Label.new()
		badge_lbl.text = "!"
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_size_override("font_size", 11)
		badge_lbl.add_theme_color_override("font_color", Color.WHITE)
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.add_child(badge_lbl)

		_phone_app_badges[app_id] = badge_panel
		_phone_app_badge_labels[app_id] = badge_lbl

		var lbl: Label = Label.new()
		lbl.text = str(app_def["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 0.98))
		tile.add_child(lbl)

	# --- B. APP SCREEN (Isi Dinamis untuk Pesan / Peta / Tugas / Kontak / Catatan) ---
	_phone_app_view = PanelContainer.new()
	_phone_app_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_app_view.visible = false
	_phone_app_view.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.075, 0.095, 0.93), Color(1, 1, 1, 0.14), 16, 1))
	body_holder.add_child(_phone_app_view)

	var app_vb: VBoxContainer = VBoxContainer.new()
	app_vb.add_theme_constant_override("separation", 8)
	_phone_app_view.add_child(app_vb)

	_phone_app_title = Label.new()
	_phone_app_title.text = "APLIKASI"
	_phone_app_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phone_app_title.add_theme_font_size_override("font_size", 16)
	_phone_app_title.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))
	app_vb.add_child(_phone_app_title)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_apply_touch_scrollbar(scroll)
	app_vb.add_child(scroll)

	_phone_app_content = VBoxContainer.new()
	_phone_app_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_phone_app_content.add_theme_constant_override("separation", 8)
	scroll.add_child(_phone_app_content)

	# Pertahankan referensi _phone_messages_vbox agar _refresh_quest_ui aman
	_phone_messages_vbox = _phone_app_content

	# 3) Bottom Android Navigation Bar (< Kembali | ● Home | ✕ Tutup)
	var nav_row: HBoxContainer = HBoxContainer.new()
	nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_row.add_theme_constant_override("separation", 8)
	root_vb.add_child(nav_row)

	var back_btn: Button = Button.new()
	back_btn.text = "< Kembali"
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 38)
	back_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.10, 0.13, 0.16, 0.85), Color(1, 1, 1, 0.22), 12, 1))
	back_btn.pressed.connect(func() -> void:
		if _phone_active_app == "messages" and not _phone_active_contact_id.is_empty():
			_phone_active_contact_id = ""
			_refresh_phone_messages()
			_update_phone_home_badges()
		elif _phone_active_app != "home":
			_show_phone_screen("home")
		else:
			toggle_phone()
	)
	nav_row.add_child(back_btn)

	var home_btn: Button = Button.new()
	home_btn.text = "● Home"
	home_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_btn.custom_minimum_size = Vector2(0, 38)
	home_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.10, 0.13, 0.16, 0.85), Color(1, 1, 1, 0.22), 12, 1))
	home_btn.pressed.connect(func() -> void: _show_phone_screen("home"))
	nav_row.add_child(home_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "✕ Tutup"
	close_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_btn.custom_minimum_size = Vector2(0, 38)
	close_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.14, 0.15, 0.18, 0.90), Color(1.0, 1.0, 1.0, 0.24), 12, 1))
	close_btn.pressed.connect(toggle_phone)
	nav_row.add_child(close_btn)


func _on_phone_app_tapped(app_id: String) -> void:
	if app_id == "flashlight":
		if _player != null:
			_player.toggle_flashlight()
		_update_phone_home_badges()
		return
	_show_phone_screen(app_id)


func _update_phone_home_badges() -> void:
	if _phone_torch_status != null:
		var st_txt: String = "NYALA" if GameManager.flashlight_on else "MATI"
		_phone_torch_status.text = "Senter: %s (%d%%) · GPS Aktif" % [st_txt, int(GameManager.flashlight_battery)]
	if _phone_home_clock != null:
		var h_val: int = int(floorf(GameManager.hour_of_day)) % 24
		var m_val: int = int(floorf((GameManager.hour_of_day - floorf(GameManager.hour_of_day)) * 60.0)) % 60
		_phone_home_clock.text = "%02d:%02d" % [h_val, m_val]
	if _phone_home_sub != null:
		_phone_home_sub.text = _format_phone_home_subtitle()

	var phone_tut_on: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.current_day == 1 and QuestManager.ch1_day1_unpacked and not QuestManager.ch1_phone_tutorial_done)
	var total_msg_unread: int = _get_total_unread_messages()
	for aid_var: Variant in _phone_app_badges.keys():
		var aid: String = str(aid_var)
		var bp: Control = _phone_app_badges[aid] as Control
		var bl: Label = _phone_app_badge_labels.get(aid, null) as Label
		if bp == null:
			continue
		var count_n: int = int(_phone_app_unread.get(aid, 0))
		var show_tut: bool = phone_tut_on and (aid in ["map", "equipment", "archives"]) and not QuestManager.ch1_phone_tutorial_apps.has(aid)
		if aid == "messages":
			count_n = maxi(count_n, total_msg_unread)
		if count_n > 0:
			bp.visible = true
			if bl != null:
				bl.text = "9+" if count_n > 9 else str(count_n)
		elif show_tut:
			bp.visible = true
			if bl != null:
				bl.text = "!"
		else:
			bp.visible = false


func _show_phone_screen(screen_id: String) -> void:
	_phone_active_app = screen_id
	if screen_id == "home":
		_phone_active_contact_id = ""
	elif screen_id != "messages":
		_phone_app_unread[screen_id] = 0
	var is_home: bool = (screen_id == "home")
	_phone_home_view.visible = is_home
	_phone_app_view.visible = not is_home
	if not is_home:
		QuestManager.mark_phone_tutorial_app(screen_id)
		_populate_phone_app(screen_id)
	_update_phone_home_badges()


func _populate_phone_app(app_id: String) -> void:
	if _phone_app_content == null:
		return
	for child: Node in _phone_app_content.get_children():
		child.queue_free()

	match app_id:
		"bestiary":
			_phone_app_title.text = Loc.t("bestiary_title")
			var sub_b: Label = Label.new()
			sub_b.text = Loc.tf("bestiary_subtitle_fmt", [AchievementManager.get_unlocked_bestiary_count(), AchievementManager.get_total_bestiary_count()])
			sub_b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sub_b.add_theme_font_size_override("font_size", 12)
			sub_b.add_theme_color_override("font_color", Color(0.86, 0.80, 0.66))
			_phone_app_content.add_child(sub_b)
			for bd: Dictionary in AchievementManager.BESTIARY_DEFINITIONS:
				var bid: String = str(bd.get("id", ""))
				var b_open: bool = AchievementManager.is_bestiary_unlocked(bid)
				var b_title: String = Loc.tr_story(str(bd.get("name", ""))) if b_open else Loc.t("bestiary_locked_title")
				var b_body: String = (Loc.t("bestiary_habitat_prefix") + Loc.tr_story(str(bd.get("habitat", ""))) + "\n" + Loc.t("bestiary_behavior_prefix") + Loc.tr_story(str(bd.get("note", "")))) if b_open else Loc.t("bestiary_locked_desc")
				var b_col: Color = Color(0.20, 0.11, 0.11, 0.94) if b_open else Color(0.09, 0.10, 0.13, 0.88)
				_add_phone_info_card(b_title, b_body, b_col)
		"messages":
			_phone_app_title.text = "PESAN MASUK - POLHUT"
			_refresh_phone_messages()
		"map":
			_phone_app_title.text = "PETA GPS TAKTIS - SEKTOR IV"
			var gps_canvas: GpsMapCanvas = GpsMapCanvas.new()
			gps_canvas.bind_player(_player)
			_phone_app_content.add_child(gps_canvas)

			var p_pos: Vector3 = _player.global_position if _player != null else Vector3.ZERO
			var yaw_deg: float = fposmod(rad_to_deg(_player.rotation.y) if _player != null else 0.0, 360.0)
			var heading: String = "Utara"
			if yaw_deg > 45.0 and yaw_deg <= 135.0:
				heading = "Barat"
			elif yaw_deg > 135.0 and yaw_deg <= 225.0:
				heading = "Selatan"
			elif yaw_deg > 225.0 and yaw_deg <= 315.0:
				heading = "Timur"

			var obj_info: Dictionary = QuestManager.get_active_objective_data()
			var obj_pos: Vector2 = obj_info.get("target_pos", Vector2.ZERO) as Vector2
			var obj_dist: float = Vector2(p_pos.x, p_pos.z).distance_to(obj_pos)
			_add_phone_info_card(
				"◆ OBJEKTIF BERIKUTNYA: %s" % str(obj_info.get("title", "Pos Sektor IV")),
				"Jarak: %.0f m  |  Arah Hadap Bima: %s\n%s" % [obj_dist, heading, str(obj_info.get("short_hud_text", ""))],
				Color(0.32, 0.24, 0.08, 0.94)
			)

			var landmarks: Array[Dictionary] = GpsMapCanvas.get_chapter_landmarks()
			for lm: Dictionary in landmarks:
				var lp: Vector2 = lm["pos"] as Vector2
				var dist: float = Vector2(p_pos.x, p_pos.z).distance_to(lp)
				var d_vec: Vector2 = lp - Vector2(p_pos.x, p_pos.z)
				var dir_str: String = "Utara" if d_vec.y < -4.0 else ("Selatan" if d_vec.y > 4.0 else "")
				if d_vec.x > 4.0:
					dir_str = (dir_str + " Timur").strip_edges()
				elif d_vec.x < -4.0:
					dir_str = (dir_str + " Barat").strip_edges()
				if dir_str.is_empty():
					dir_str = "Di Dekatmu"
				_add_phone_info_card(str(lm["name"]), "Jarak: %.0f m  (%s)" % [dist, dir_str], Color(0.11, 0.15, 0.19, 0.92))
		"tasks":
			_phone_app_title.text = "TUGAS"
			var active_obj: Dictionary = QuestManager.get_active_objective_data()
			var active_short: String = str(active_obj.get("short_hud_text", "")).strip_edges()
			var day_br: String = "[Hari %d]" % GameManager.current_day
			if active_short.begins_with(day_br):
				active_short = active_short.substr(day_br.length()).strip_edges()
			var active_detail: String = str(active_obj.get("phone_detail", "")).strip_edges()
			var active_loc: String = str(active_obj.get("location_hint", "-")).strip_edges()

			var main_card: PanelContainer = PanelContainer.new()
			main_card.add_theme_stylebox_override("panel", _make_box_style(Color(0.11, 0.14, 0.18, 0.94), Color(0.88, 0.72, 0.34, 0.48), 12, 1))
			var m_pad: MarginContainer = MarginContainer.new()
			m_pad.add_theme_constant_override("margin_left", 12)
			m_pad.add_theme_constant_override("margin_right", 12)
			m_pad.add_theme_constant_override("margin_top", 10)
			m_pad.add_theme_constant_override("margin_bottom", 10)
			main_card.add_child(m_pad)
			var m_vb: VBoxContainer = VBoxContainer.new()
			m_vb.add_theme_constant_override("separation", 6)
			m_pad.add_child(m_vb)

			var tag_lbl: Label = Label.new()
			tag_lbl.text = "TUGAS SAAT INI"
			tag_lbl.add_theme_font_size_override("font_size", 10)
			tag_lbl.add_theme_color_override("font_color", Color(0.92, 0.78, 0.42))
			m_vb.add_child(tag_lbl)

			var title_lbl: Label = Label.new()
			title_lbl.text = active_short
			title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			title_lbl.add_theme_font_size_override("font_size", 14)
			title_lbl.add_theme_color_override("font_color", Color(0.97, 0.98, 1.0))
			m_vb.add_child(title_lbl)

			if not active_detail.is_empty():
				var desc_lbl: Label = Label.new()
				desc_lbl.text = active_detail
				desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				desc_lbl.add_theme_font_size_override("font_size", 12)
				desc_lbl.add_theme_color_override("font_color", Color(0.80, 0.85, 0.90))
				m_vb.add_child(desc_lbl)

			if not active_loc.is_empty() and active_loc != "-":
				var loc_lbl: Label = Label.new()
				loc_lbl.text = "Lokasi: " + active_loc
				loc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				loc_lbl.add_theme_font_size_override("font_size", 11)
				loc_lbl.add_theme_color_override("font_color", Color(0.62, 0.82, 0.76))
				m_vb.add_child(loc_lbl)
			_phone_app_content.add_child(main_card)

			# Hanya tampilkan tugas yang sudah selesai secara ringkas (tanpa daftar berikutnya)
			var done_items: Array[String] = []
			for item: Dictionary in QuestManager.get_quest_checklist():
				if bool(item["done"]):
					var txt: String = str(item["text"]).strip_edges()
					var h_pref: String = "[H%d]" % GameManager.current_day
					if txt.begins_with(h_pref):
						txt = txt.substr(h_pref.length()).strip_edges()
					done_items.append(txt)
			if not done_items.is_empty():
				var done_hdr: Label = Label.new()
				done_hdr.text = "SELESAI (%d)" % done_items.size()
				done_hdr.add_theme_font_size_override("font_size", 10)
				done_hdr.add_theme_color_override("font_color", Color(0.56, 0.78, 0.64))
				_phone_app_content.add_child(done_hdr)
				for d_txt: String in done_items:
					var d_card: PanelContainer = PanelContainer.new()
					d_card.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.14, 0.11, 0.78), Color(0.45, 0.76, 0.56, 0.22), 10, 1))
					var d_pad: MarginContainer = MarginContainer.new()
					d_pad.add_theme_constant_override("margin_left", 10)
					d_pad.add_theme_constant_override("margin_right", 10)
					d_pad.add_theme_constant_override("margin_top", 7)
					d_pad.add_theme_constant_override("margin_bottom", 7)
					d_card.add_child(d_pad)
					var d_lbl: Label = Label.new()
					d_lbl.text = "✓  " + d_txt
					d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					d_lbl.add_theme_font_size_override("font_size", 12)
					d_lbl.add_theme_color_override("font_color", Color(0.74, 0.88, 0.78))
					d_pad.add_child(d_lbl)
					_phone_app_content.add_child(d_card)
		"contacts":
			_phone_app_title.text = "KONTAK DARURAT"
			_phone_call_status = Label.new()
			_phone_call_status.text = "Sinyal seluler hutan tidak stabil (1 bar)."
			_phone_call_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_phone_call_status.add_theme_font_size_override("font_size", 12)
			_phone_call_status.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96))
			_phone_app_content.add_child(_phone_call_status)
			var contacts: Array[Dictionary] = [
				{"name": "Kantor Polhut Pusat", "num": "0274-551-044", "reply": "Panggilan terputus... Gunakan Radio HT di Pos Sektor IV."},
				{"name": "Pak Darma (Petugas Senior)", "num": "0812-2901-XXXX", "reply": "Nomor tidak aktif. Terakhir terlacak di Hutan Larangan."},
				{"name": "Tim SAR Kabupaten", "num": "115 (Darurat)", "reply": "Jaringan terblokir kabut. Aktifkan Repeater HT untuk sinyal SOS."},
			]
			for c_info: Dictionary in contacts:
				var card: PanelContainer = PanelContainer.new()
				card.add_theme_stylebox_override("panel", _make_box_style(Color(0.14, 0.16, 0.20, 0.94), Color(1, 1, 1, 0.14), 12, 1))
				var hb: HBoxContainer = HBoxContainer.new()
				card.add_child(hb)
				var cvb: VBoxContainer = VBoxContainer.new()
				cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hb.add_child(cvb)
				var nl: Label = Label.new()
				nl.text = str(c_info["name"])
				nl.add_theme_font_size_override("font_size", 14)
				cvb.add_child(nl)
				var pl: Label = Label.new()
				pl.text = str(c_info["num"])
				pl.add_theme_font_size_override("font_size", 11)
				pl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.80))
				cvb.add_child(pl)
				var call_btn: Button = Button.new()
				call_btn.text = "Panggil"
				call_btn.custom_minimum_size = Vector2(72, 34)
				call_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.16, 0.46, 0.28, 0.95), Color(0.5, 0.9, 0.6, 0.5), 10, 1))
				var reply_txt: String = str(c_info["reply"])
				call_btn.pressed.connect(func() -> void:
					AudioManager.play_sfx("res://assets/audio/sfx/sms_ringtone.ogg", -10.0, 0.05)
					if _phone_call_status != null:
						_phone_call_status.text = reply_txt
				)
				hb.add_child(call_btn)
				_phone_app_content.add_child(card)
		"equipment":
			_phone_app_title.text = "EQUIPMENT"
			_build_phone_equipment_grid()
		"stats":
			_phone_app_title.text = "STAT & KONDISI BIMA"
			_build_phone_bima_stats()
		"notes":
			_phone_app_title.text = "CATATAN INVESTIGASI"
			for entry: String in QuestManager.journal_entries:
				_add_phone_info_card("Log Lapangan", entry, Color(0.14, 0.15, 0.22, 0.94))
		"case_board":
			_phone_app_title.text = "ARSIP KASUS — MISTERI 1996"
			_build_phone_case_board()
		"archives":
			_phone_app_title.text = "GALERI"
			_build_phone_archives_view()
		"achievements":
			_force_close_phone()
			_open_achievements_panel()


func _build_phone_equipment_grid() -> void:
	var all_entries: Array[Dictionary] = []
	# 1) Alat & Senjata (Tools / Combat) — di Bab 2+, senter tangan kanan dihilangkan dari inventory (terpasang otomatis di bahu tas)
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1:
		all_entries.append({
			"id": "flashlight",
			"cat": "tools",
			"name": "Senter Taktis",
			"icon": "res://assets/textures/items/item_flashlight.png",
			"badge": "ON" if GameManager.flashlight_on else "OFF",
			"effect": "Baterai %d%%  |  Penerangan malam" % int(round(GameManager.flashlight_battery)),
			"btn": "Matikan" if GameManager.flashlight_on else "Nyalakan",
			"active": GameManager.flashlight_on,
		})
	var axe_unlocked: bool = (_player != null and _player.has_axe()) or QuestManager.ch1_axe_collected or int(GameManager.current_chapter) >= 2
	if axe_unlocked:
		var axe_on: bool = (_player != null and _player.is_axe_equipped())
		all_entries.append({
			"id": "axe",
			"cat": "tools",
			"name": "Kapak Dinas Hutan",
			"icon": "res://assets/textures/items/item_axe.png",
			"badge": "AKTIF" if axe_on else "SIAP",
			"effect": "Tebang kayu tumbang & pertahanan",
			"btn": "Simpan" if axe_on else "Pegang",
			"active": axe_on,
		})
	var golok_unlocked: bool = (_player != null and _player.has_golok()) or QuestManager.ch2_golok_collected or GameManager.god_mode_enabled
	if golok_unlocked:
		var golok_on: bool = (_player != null and _player.is_golok_equipped())
		all_entries.append({
			"id": "golok",
			"cat": "tools",
			"name": "Golok Pembalak",
			"icon": "res://assets/textures/items/item_golok.png",
			"badge": "AKTIF" if golok_on else "SIAP",
			"effect": "Golok tajam peninggalan pembalak liar. Ringan diayunkan.",
			"btn": "Simpan" if golok_on else "Pegang",
			"active": golok_on,
		})
	var kayu_unlocked: bool = (_player != null and _player.has_kayu_sakti()) or QuestManager.ch2_kayu_sakti_collected or GameManager.god_mode_enabled
	if kayu_unlocked:
		var kayu_on: bool = (_player != null and _player.is_kayu_sakti_equipped())
		all_entries.append({
			"id": "kayu_sakti",
			"cat": "tools",
			"name": "Kayu Sakti",
			"icon": "res://assets/textures/items/item_kayu_sakti.png",
			"badge": "AKTIF" if kayu_on else "SIAP",
			"effect": "Ranting tua dari Jurang Akar. Terasa hangat di genggaman, namun berat dibawa melangkah.",
			"btn": "Simpan" if kayu_on else "Pegang",
			"active": kayu_on,
		})
	var belati_unlocked: bool = (_player != null and _player.has_belati_karat()) or QuestManager.ch2_belati_karat_collected or GameManager.god_mode_enabled
	if belati_unlocked:
		var belati_on: bool = (_player != null and _player.is_belati_karat_equipped())
		all_entries.append({
			"id": "belati_karat",
			"cat": "tools",
			"name": "Belati Karat Rawa",
			"icon": "res://assets/textures/items/item_belati_karat.png",
			"badge": "AKTIF" if belati_on else "SIAP",
			"effect": "Belati tua dari dasar Rawa Kabut. Karatnya berbau amis dan terasa perih di kulit.",
			"btn": "Simpan" if belati_on else "Pegang",
			"active": belati_on,
		})
	if QuestManager.ch5_handgun_found:
		var hg_usable: bool = QuestManager.is_handgun_usable_now()
		var hg_on: bool = (_player != null and _player.has_method("is_handgun_equipped") and bool(_player.call("is_handgun_equipped")))
		var ammo_str: String = "%d" % QuestManager.handgun_ammo if GameManager.god_mode_enabled else "%d/5" % QuestManager.handgun_ammo
		all_entries.append({
			"id": "handgun",
			"cat": "tools",
			"name": "Pistol Dinas 1996 (HK USP)",
			"icon": "res://assets/textures/items/item_handgun_1996.png",
			"badge": ("AKTIF" if hg_on else ("%s PLR" % ammo_str)) if hg_usable else "KOSONG",
			"effect": ("Siap (%s Peluru) | Tekan TEMBAK / klik kiri" % ammo_str) if hg_usable else "Magasin 9mm kosong. Cari magasin Pak Darma di Gerbang Bab 7.",
			"btn": ("Simpan" if hg_on else "Pegang") if hg_usable else "Info",
			"active": hg_on,
		})
	# 2) Item Konsumsi (Consumables)
	var cons_meta: Dictionary = {
		"berry": {"name": "Buah Berry Hutan", "icon": "res://assets/textures/items/item_berry.png", "effect": "Mengganjal lapar ringan & menyegarkan"},
		"mushroom": {"name": "Jamur Liar", "icon": "res://assets/textures/items/item_mushroom.png", "effect": "Mengganjal lapar & meredakan luka ringan"},
		"herb": {"name": "Daun Herbal", "icon": "res://assets/textures/items/item_herb.png", "effect": "Meredakan luka gores & kelelahan"},
		"honey": {"name": "Sarang Madu Liar", "icon": "res://assets/textures/items/item_honey.png", "effect": "Mengembalikan tenaga & mengganjal lapar"},
		"bamboo_water": {"name": "Air Bambu", "icon": "res://assets/textures/items/item_bamboo_water.png", "effect": "Menyegarkan napas & meredakan dahaga"},
		"resin": {"name": "Getah Pinus (Resin)", "icon": "res://assets/textures/items/item_resin.png", "effect": "Mengisi daya darurat senter"},
		"kopi_tubruk": {"name": "Kopi Tubruk Sachet", "icon": "res://assets/textures/items/item_kopi_tubruk.png", "effect": "Menyegarkan tenaga & menenangkan pikiran"},
		"jamu_tolak": {"name": "Jamu Racikan Bu Ratna", "icon": "res://assets/textures/items/item_jamu_tolak.png", "effect": "Memulihkan luka, tenaga & meredakan panik"},
		"battery_alkaline": {"name": "Baterai Alkaline AA", "icon": "res://assets/textures/items/item_battery_alkaline.png", "effect": "Mengisi ulang daya senter"},
		"p3k_warung": {"name": "Kotak P3K Lapangan", "icon": "res://assets/textures/items/item_medkit.png", "effect": "Perawatan darurat untuk luka berat"},
		"ransum_kaleng": {"name": "Ransum Kaleng Dinas", "icon": "res://assets/textures/items/item_ration.png", "effect": "Mengenyangkan & memulihkan tenaga"},
	}
	for cid: String in cons_meta.keys():
		var qty: int = int(QuestManager.consumables.get(cid, 0))
		if qty > 0:
			var m: Dictionary = cons_meta[cid]
			all_entries.append({
				"id": cid,
				"cat": "consumables",
				"name": "%s (x%d)" % [str(m["name"]), qty],
				"icon": str(m["icon"]),
				"badge": "x%d" % qty,
				"effect": str(m["effect"]),
				"btn": "Pakai",
				"active": false,
			})
	# 3) Lainnya (Kunci, Buku Log, & Upgrade)
	if QuestManager.ch1_logbook_read:
		all_entries.append({
			"id": "logbook",
			"cat": "other",
			"name": "Buku Log Pak Darma",
			"icon": "res://assets/textures/phone_icon_notes.png",
			"badge": "SOP",
			"effect": "Panduan tugas Polhut & catatan Sektor IV",
			"btn": "Baca",
			"active": false,
		})
	if QuestManager.ch1_busi_collected and not QuestManager.ch1_busi_installed:
		all_entries.append({
			"id": "busi_genset",
			"cat": "other",
			"name": "Busi Genset Cadangan",
			"icon": "res://assets/textures/items/item_equipment_bag.png",
			"badge": "KUNCI",
			"effect": "Komponen cadangan dari Jaka untuk genset Pos Sektor IV",
			"btn": "Info",
			"active": false,
		})
	for upg: Dictionary in QuestManager.get_warung_upgrade_catalog():
		var uid: String = str(upg["id"])
		if QuestManager.has_upgrade(uid):
			all_entries.append({
				"id": uid,
				"cat": "other",
				"name": str(upg["name"]),
				"icon": str(upg["icon"]),
				"badge": "AKTIF",
				"effect": str(upg["effect"]),
				"btn": "Info",
				"active": true,
			})

	# Sub-menu kategori bersih (Alat, Konsumsi, Lainnya)
	var cat_hb: HBoxContainer = HBoxContainer.new()
	cat_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_hb.add_theme_constant_override("separation", 6)
	_phone_app_content.add_child(cat_hb)

	var cat_defs: Array[Dictionary] = [
		{"id": "tools", "label": "Alat"},
		{"id": "consumables", "label": "Konsumsi"},
		{"id": "other", "label": "Lainnya"},
	]
	for cd: Dictionary in cat_defs:
		var cat_id: String = str(cd["id"])
		var is_act: bool = (_phone_equip_category == cat_id)
		var c_btn: Button = Button.new()
		c_btn.text = str(cd["label"])
		c_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_btn.custom_minimum_size = Vector2(0, 30)
		c_btn.focus_mode = Control.FOCUS_ALL
		c_btn.add_theme_font_size_override("font_size", 11)
		c_btn.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if is_act else Color(0.72, 0.78, 0.84))
		var bg_c: Color = Color(0.18, 0.25, 0.34, 0.96) if is_act else Color(0.08, 0.10, 0.14, 0.84)
		var bd_c: Color = Color(0.76, 0.88, 1.0, 0.65) if is_act else Color(1.0, 1.0, 1.0, 0.12)
		c_btn.add_theme_stylebox_override("normal", _make_box_style(bg_c, bd_c, 9, 1))
		c_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.22, 0.29, 0.38, 0.98), Color(1.0, 1.0, 1.0, 0.42), 9, 1))
		c_btn.pressed.connect(func() -> void:
			_phone_equip_category = cat_id
			_phone_equip_selected_id = ""
			_populate_phone_app("equipment")
		)
		cat_hb.add_child(c_btn)

	var slot_entries: Array[Dictionary] = []
	for e: Dictionary in all_entries:
		if str(e.get("cat", "other")) == _phone_equip_category:
			slot_entries.append(e)

	if not slot_entries.is_empty():
		var sel_found: bool = false
		for e2: Dictionary in slot_entries:
			if str(e2["id"]) == _phone_equip_selected_id:
				sel_found = true
				break
		if not sel_found:
			_phone_equip_selected_id = str(slot_entries[0]["id"])
	else:
		_phone_equip_selected_id = ""

	# Grid 4 kolom dengan baris dinamis (bisa di-scroll ke bawah tanpa batas)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	_phone_app_content.add_child(grid)

	var total_boxes: int = maxi(8, ((slot_entries.size() + 3) / 4) * 4)
	var selected_entry: Dictionary = {}
	for idx: int in range(total_boxes):
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(56, 56)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_ALL
		if idx < slot_entries.size():
			var entry: Dictionary = slot_entries[idx]
			var eid: String = str(entry["id"])
			var is_sel: bool = (eid == _phone_equip_selected_id)
			if is_sel:
				selected_entry = entry
			var b_col: Color = Color(1.0, 1.0, 1.0, 0.86) if is_sel else (Color(0.55, 0.85, 0.56, 0.75) if bool(entry["active"]) else Color(1, 1, 1, 0.18))
			btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.12, 0.14, 0.18, 0.94), b_col, 10, 2 if is_sel else 1))
			btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.16, 0.19, 0.24, 0.98), Color(1.0, 1.0, 1.0, 0.55), 10, 1))
			var icon_p: String = str(entry["icon"])
			if ResourceLoader.exists(icon_p):
				var tr: TextureRect = TextureRect.new()
				tr.texture = ResourceLoader.load(icon_p) as Texture2D
				tr.set_anchors_preset(Control.PRESET_FULL_RECT)
				tr.offset_left = 7
				tr.offset_top = 6
				tr.offset_right = -7
				tr.offset_bottom = -14
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(tr)
			var blbl: Label = Label.new()
			blbl.text = str(entry["badge"])
			blbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
			blbl.offset_top = -15
			blbl.offset_bottom = -1
			blbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			blbl.add_theme_font_size_override("font_size", 10)
			blbl.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if bool(entry["active"]) else Color(0.82, 0.86, 0.90))
			blbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(blbl)
			var q_idx: int = QuestManager.get_quick_slot_index(eid)
			if q_idx >= 0:
				var qlbl: Label = Label.new()
				qlbl.text = str(q_idx + 1)
				qlbl.set_anchors_preset(Control.PRESET_TOP_RIGHT)
				qlbl.offset_left = -16
				qlbl.offset_top = 2
				qlbl.offset_right = -3
				qlbl.offset_bottom = 15
				qlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				qlbl.add_theme_font_size_override("font_size", 10)
				qlbl.add_theme_color_override("font_color", Color(0.55, 0.94, 0.68))
				qlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(qlbl)
			btn.pressed.connect(func() -> void:
				_phone_equip_selected_id = eid
				_populate_phone_app("equipment")
			)
		else:
			btn.disabled = true
			btn.add_theme_stylebox_override("disabled", _make_box_style(Color(0.08, 0.09, 0.12, 0.55), Color(1, 1, 1, 0.08), 10, 1))
		grid.add_child(btn)

	if selected_entry.is_empty() and not slot_entries.is_empty():
		selected_entry = slot_entries[0]

	if not selected_entry.is_empty():
		var det: PanelContainer = PanelContainer.new()
		det.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.09, 0.12, 0.94), Color(1.0, 1.0, 1.0, 0.18), 8, 1))
		_phone_app_content.add_child(det)
		var det_vb: VBoxContainer = VBoxContainer.new()
		det_vb.add_theme_constant_override("separation", 7)
		det.add_child(det_vb)
		var dhb: HBoxContainer = HBoxContainer.new()
		dhb.add_theme_constant_override("separation", 8)
		det_vb.add_child(dhb)
		var dvb: VBoxContainer = VBoxContainer.new()
		dvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dvb.add_theme_constant_override("separation", 2)
		dhb.add_child(dvb)
		var nl: Label = Label.new()
		nl.text = str(selected_entry["name"])
		nl.add_theme_font_size_override("font_size", 13)
		nl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
		dvb.add_child(nl)
		var el: Label = Label.new()
		el.text = str(selected_entry["effect"])
		el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		el.add_theme_font_size_override("font_size", 11)
		el.add_theme_color_override("font_color", Color(0.62, 0.88, 0.68))
		dvb.add_child(el)
		var act_btn: Button = Button.new()
		act_btn.text = str(selected_entry["btn"])
		act_btn.custom_minimum_size = Vector2(76, 36)
		act_btn.focus_mode = Control.FOCUS_ALL
		act_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.22, 0.36, 0.22, 0.96), Color(0.55, 0.88, 0.58, 0.85), 8, 1))
		act_btn.add_theme_color_override("font_color", Color(0.96, 1.0, 0.96))
		var sel_id: String = str(selected_entry["id"])
		act_btn.pressed.connect(func() -> void:
			if sel_id == "flashlight":
				if _player != null:
					_player.toggle_flashlight()
			elif sel_id == "axe":
				if _player != null:
					_player.toggle_axe()
			elif sel_id == "golok":
				if _player != null:
					_player.toggle_golok()
			elif sel_id == "kayu_sakti":
				if _player != null:
					_player.toggle_kayu_sakti()
			elif sel_id == "belati_karat":
				if _player != null:
					_player.toggle_belati_karat()
			elif sel_id == "handgun":
				if _player != null and _player.has_method("toggle_handgun"):
					_player.call("toggle_handgun")
					_refresh_ch7_handgun_hud()
			elif sel_id.begins_with("upg_"):
				GameManager.push_notification(str(selected_entry["name"]), str(selected_entry["effect"]), 3.0)
				return
			elif sel_id == "logbook":
				_open_logbook_reader(false)
				return
			elif sel_id == "busi_genset":
				GameManager.push_notification("Busi Genset Cadangan", "Simpan untuk cadangan genset Pos Sektor IV.", 3.4)
				return
			else:
				QuestManager.use_consumable_by_id(sel_id)
			_populate_phone_app("equipment")
		)
		dhb.add_child(act_btn)
		var sel_cat: String = str(selected_entry.get("cat", "other"))
		if sel_cat == "tools" or sel_cat == "consumables":
			var cur_q_slot: int = QuestManager.get_quick_slot_index(sel_id)
			var qs_row: HBoxContainer = HBoxContainer.new()
			qs_row.add_theme_constant_override("separation", 5)
			det_vb.add_child(qs_row)
			var qs_lbl: Label = Label.new()
			qs_lbl.text = "Slot Cepat:"
			qs_lbl.add_theme_font_size_override("font_size", 11)
			qs_lbl.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))
			qs_row.add_child(qs_lbl)
			for si: int in range(5):
				var s_btn: Button = Button.new()
				s_btn.text = str(si + 1)
				s_btn.custom_minimum_size = Vector2(28, 26)
				s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				s_btn.focus_mode = Control.FOCUS_ALL
				s_btn.add_theme_font_size_override("font_size", 11)
				var is_here: bool = (cur_q_slot == si)
				s_btn.add_theme_color_override("font_color", Color(0.98, 1.0, 0.98) if is_here else Color(0.78, 0.82, 0.88))
				var s_bg: Color = Color(0.20, 0.38, 0.24, 0.96) if is_here else Color(0.11, 0.13, 0.17, 0.90)
				var s_bd: Color = Color(0.56, 0.92, 0.64, 0.88) if is_here else Color(1.0, 1.0, 1.0, 0.16)
				s_btn.add_theme_stylebox_override("normal", _make_box_style(s_bg, s_bd, 7, 1))
				s_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.24, 0.42, 0.28, 0.98), Color(0.75, 0.96, 0.80, 0.90), 7, 1))
				var target_slot: int = si
				s_btn.pressed.connect(func() -> void:
					if QuestManager.get_quick_slot_index(sel_id) == target_slot:
						QuestManager.clear_quick_slot(target_slot)
					else:
						QuestManager.set_quick_slot(target_slot, sel_id)
					_populate_phone_app("equipment")
				)
				qs_row.add_child(s_btn)


func _build_phone_bima_stats() -> void:
	_add_phone_info_card(
		"PETUGAS POLHUT — BIMA",
		"Chapter %d  |  %s" % [int(GameManager.current_chapter), GameManager.get_formatted_clock()],
		Color(0.16, 0.14, 0.10, 0.95)
	)
	var stat_rows: Array[Dictionary] = [
		{"label": "Kesehatan (HP)", "val": GameManager.health, "txt": "%d / 100" % int(round(GameManager.health)), "col": Color(0.86, 0.26, 0.26)},
		{"label": "Stamina", "val": GameManager.stamina, "txt": "%d%%" % int(round(GameManager.stamina)), "col": Color(0.24, 0.70, 0.88)},
		{"label": "Energi / Lapar", "val": GameManager.hunger, "txt": ("%d%%" % int(round(GameManager.hunger))) if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 else "Stabil", "col": Color(0.88, 0.58, 0.22)},
		{"label": "Baterai Senter", "val": GameManager.flashlight_battery, "txt": "%d%%" % int(round(GameManager.flashlight_battery)), "col": Color(0.95, 0.82, 0.28)},
	]
	for sr: Dictionary in stat_rows:
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box_style(Color(0.10, 0.12, 0.16, 0.94), Color(1, 1, 1, 0.12), 10, 1))
		_phone_app_content.add_child(card)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		card.add_child(vb)
		var hb: HBoxContainer = HBoxContainer.new()
		vb.add_child(hb)
		var ll: Label = Label.new()
		ll.text = str(sr["label"])
		ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ll.add_theme_font_size_override("font_size", 12)
		ll.add_theme_color_override("font_color", Color(0.88, 0.90, 0.92))
		hb.add_child(ll)
		var vl: Label = Label.new()
		vl.text = str(sr["txt"])
		vl.add_theme_font_size_override("font_size", 12)
		vl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
		hb.add_child(vl)
		var bar: ProgressBar = ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = float(sr["val"])
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 10)
		var bg_sb: StyleBoxFlat = StyleBoxFlat.new()
		bg_sb.bg_color = Color(0.16, 0.18, 0.22, 0.95)
		bg_sb.set_corner_radius_all(4)
		var fl_sb: StyleBoxFlat = StyleBoxFlat.new()
		fl_sb.bg_color = sr["col"] as Color
		fl_sb.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("background", bg_sb)
		bar.add_theme_stylebox_override("fill", fl_sb)
		vb.add_child(bar)

	var t: float = GameManager.horror_tension
	var mental_str: String = "Tenang — Detak jantung normal."
	var mental_bg: Color = Color(0.12, 0.22, 0.16, 0.94)
	if t >= 0.78:
		mental_str = "Sangat Tegang — Detak jantung cepat & napas berat!"
		mental_bg = Color(0.30, 0.11, 0.11, 0.94)
	elif t >= 0.52:
		mental_str = "Waspada Tinggi — Terasa ada yang mengawasi dari kabut."
		mental_bg = Color(0.28, 0.20, 0.09, 0.94)
	elif t >= 0.32:
		mental_str = "Siaga — Lingkungan sekitar mulai terasa janggal."
		mental_bg = Color(0.18, 0.18, 0.12, 0.94)
	_add_phone_info_card("KONDISI MENTAL BIMA", mental_str, mental_bg)

	var clues: Array[String] = []
	if QuestManager.ch1_logbook_read:
		clues.append("• Buku Log Pak Darma (3 halaman terakhir sobek)")
	if QuestManager.ch1_torn_pages_found:
		clues.append("• Sobekan Nakas: Segel Dukuh Sela melemah")
	if GameManager.ch2_returned_to_post:
		clues.append("• Buku Log Terakhir Pak Darma (Gua Petilasan)")
	if GameManager.ch5_archive_1966_found:
		clues.append("• Berkas Asli Perjanjian 1966")
	_add_phone_info_card(
		"ARSIP & BARANG BUKTI",
		"\n".join(clues) if not clues.is_empty() else "Belum ada arsip khusus yang terkumpul.",
		Color(0.13, 0.14, 0.20, 0.94)
	)


func _add_phone_info_card(title_txt: String, body_txt: String, bg_col: Color) -> void:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _make_box_style(bg_col, Color(1, 1, 1, 0.12), 12, 1))
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 10)
	pad.add_theme_constant_override("margin_right", 10)
	pad.add_theme_constant_override("margin_top", 8)
	pad.add_theme_constant_override("margin_bottom", 8)
	card.add_child(pad)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	pad.add_child(vb)
	var t_lbl: Label = Label.new()
	t_lbl.text = title_txt
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_lbl.add_theme_font_size_override("font_size", 12)
	t_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	vb.add_child(t_lbl)
	var b_lbl: Label = Label.new()
	b_lbl.text = body_txt
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_lbl.add_theme_font_size_override("font_size", 13)
	b_lbl.add_theme_color_override("font_color", Color(0.94, 0.95, 0.97))
	vb.add_child(b_lbl)
	_phone_app_content.add_child(card)


func _make_clean_case_board_icon_tex() -> ImageTexture:
	# Ikon folder berkas investigasi + kaca pembesar minimalis 128x128 anti-aliased
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		for x: int in range(sz):
			var p: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5)
			# Tab folder kiri atas
			var d_tab: float = _sdf_box(p, Vector2(44.0, 34.0), Vector2(20.0, 8.0), 4.0)
			# Badan folder utama
			var d_body_out: float = _sdf_box(p, Vector2(64.0, 66.0), Vector2(40.0, 30.0), 8.0)
			var d_body_in: float = _sdf_box(p, Vector2(64.0, 68.0), Vector2(33.5, 23.0), 4.5)
			var d_folder: float = minf(d_tab, maxf(d_body_out, -d_body_in))
			# Garis berkas di dalam folder (2 baris singkat di sisi kiri)
			var d_l1: float = _sdf_segment(p, Vector2(40.0, 58.0), Vector2(62.0, 58.0), 2.4)
			var d_l2: float = _sdf_segment(p, Vector2(40.0, 70.0), Vector2(56.0, 70.0), 2.4)
			# Kaca pembesar investigasi di kanan bawah
			var mc: Vector2 = Vector2(82.0, 74.0)
			var d_ring: float = absf((p - mc).length() - 13.0) - 2.6
			var d_handle: float = _sdf_segment(p, Vector2(91.5, 83.5), Vector2(104.0, 96.0), 3.2)
			var d_glass: float = minf(d_ring, d_handle)
			# Warna: folder krem-emas hangat, kaca pembesar putih terang
			var a_f: float = clampf(0.5 - minf(d_folder, minf(d_l1, d_l2)), 0.0, 1.0)
			var a_g: float = clampf(0.5 - d_glass, 0.0, 1.0)
			if a_g > 0.004 or a_f > 0.004:
				var col: Color = Color(0.95, 0.80, 0.44, a_f)
				if a_g > 0.004:
					col = col.lerp(Color(1.0, 0.98, 0.94, 1.0), a_g)
					col.a = maxf(a_f, a_g)
				img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _build_phone_case_board() -> void:
	var darma_clues: Array[Dictionary] = [
		{
			"found": QuestManager.ch1_logbook_read,
			"title": "Buku Log Pos Sektor IV",
			"detail": "Tiga halaman terakhir log patroli Pak Darma disobek paksa sebelum ia menghilang.",
			"hint": "Periksa buku log patroli di dalam Pos Sektor IV (Bab 1)."
		},
		{
			"found": QuestManager.ch1_torn_pages_found,
			"title": "Sobekan Halaman Nakas",
			"detail": "Catatan rahasia: segel lama di Dukuh Sela melemah tepat di siklus 15 tahunan (2026).",
			"hint": "Telusuri ruang tidur dan perabotan Pos Sektor IV."
		},
		{
			"found": QuestManager.ch1_day5_darma_desk_checked or QuestManager.ch5_note_darma_photo_read,
			"title": "Foto & Catatan Meja Pak Darma",
			"detail": "Di balik foto lama tertera pesan pribadi Darma: ia tidak cuti, melainkan turun menyelidiki kejanggalan Sektor IV.",
			"hint": "Periksa meja kerja lama Pak Darma dan balik bingkai fotonya."
		},
		{
			"found": QuestManager.ch2_final_log_found or GameManager.ch2_returned_to_post,
			"title": "Log Terakhir Gua Petilasan",
			"detail": "Pak Darma menemukan jalur lama menuju situs perjanjian di pedalaman hutan terlarang.",
			"hint": "Cari jejak terakhir Pak Darma saat penelusuran hutan (Bab 2)."
		},
	]
	var pact_clues: Array[Dictionary] = [
		{
			"found": QuestManager.ch3_clue_daftar or QuestManager.ch3_clue_sesajen,
			"title": "Catatan & Sesajen Desa",
			"detail": "Warga lama menjaga pantangan batas hutan dan ritus penolak bala setiap pergantian siklus 15 tahun.",
			"hint": "Periksa arsip dan petunjuk warga di wilayah desa (Bab 3)."
		},
		{
			"found": QuestManager.ch4_clue_depot_log or QuestManager.ch4_clue_carriage_note,
			"title": "Log Stasiun Loko Tua",
			"detail": "Jalur rel kayu tua pernah dipakai mengevakuasi pekerja kehutanan saat insiden besar 1996.",
			"hint": "Telusuri catatan depo di jalur Stasiun Loko Tua (Bab 4)."
		},
		{
			"found": GameManager.ch5_archive_1966_found,
			"title": "Berkas Asli Perjanjian 1966",
			"detail": "Dokumen resmi membuka fakta pembukaan lahan 1966 yang memicu siklus 1966, 1981, 1996, 2011, hingga 2026.",
			"hint": "Temukan berkas terkunci di Pos Induk Kehutanan (Bab 5)."
		},
		{
			"found": QuestManager.ch7_clue_prasasti_1966 or QuestManager.ch7_clue_darma_diary,
			"title": "Prasasti 1966 Jantung Hutan",
			"detail": "Ukiran di sekitar Pendopo menegaskan syarat pelemahan segel sebelum altar utama dapat diputus.",
			"hint": "Amati prasasti dan catatan di sekitar Pendopo (Bab 7)."
		},
	]
	var secret_clues: Array[Dictionary] = [
		{
			"found": QuestManager.ch1_notice_board_inspected,
			"title": "Tahap 1: Jejak Regu 1996",
			"detail": "Papan pengumuman lama menyinggung inventaris senjata dinas Polhut 1996 yang tidak pernah dikembalikan.",
			"hint": "Periksa papan pengumuman lama di Pos Sektor IV (Bab 1)."
		},
		{
			"found": QuestManager.ch2_armory_key_found,
			"title": "Tahap 2: Kunci Lemari Senjata 1996",
			"detail": "Kunci besi berlabel 'LM-96' ditemukan di area tersembunyi hutan.",
			"hint": "Ada petunjuk logam tersembunyi di sekitar jalur jurang (Bab 2)."
		},
		{
			"found": QuestManager.ch5_handgun_found,
			"title": "Tahap 3: Pistol Dinas Polhut 1996",
			"detail": "HK USP 9mm dinas lama berhasil diamankan dari brankas gelap saat pemadaman listrik.",
			"hint": "Gunakan kunci lama di Pos Induk saat situasi darurat gelap (Bab 5)."
		},
		{
			"found": QuestManager.ch7_handgun_ammo_found,
			"title": "Tahap 4: Magasin 9mm (5 Peluru)",
			"detail": "Magasin 9mm terisi penuh. Pistol Dinas siap digunakan melawan Penunggu di Bab 7.",
			"hint": "Telusuri area dekat gerbang masuk situs terakhir (Bab 7)."
		},
	]

	var total_all: int = darma_clues.size() + pact_clues.size() + secret_clues.size()
	var total_found: int = 0
	for grp: Array in [darma_clues, pact_clues, secret_clues]:
		for item_v: Variant in grp:
			if bool((item_v as Dictionary).get("found", false)):
				total_found += 1

	# Ringkasan progres investigasi + bar
	var sum_card: PanelContainer = PanelContainer.new()
	sum_card.add_theme_stylebox_override("panel", _make_box_style(Color(0.14, 0.12, 0.09, 0.96), Color(0.92, 0.76, 0.40, 0.45), 12, 1))
	_phone_app_content.add_child(sum_card)
	var svb: VBoxContainer = VBoxContainer.new()
	svb.add_theme_constant_override("separation", 5)
	sum_card.add_child(svb)

	var phase_txt: String = "Investigasi Awal Sektor IV"
	if total_found >= 9:
		phase_txt = "Kebenaran 1966 & 1996 Hampir Terungkap"
	elif total_found >= 5:
		phase_txt = "Membongkar Siklus 15 Tahunan"
	elif total_found >= 2:
		phase_txt = "Menelusuri Jejak Pak Darma"

	var shb: HBoxContainer = HBoxContainer.new()
	svb.add_child(shb)
	var st_lbl: Label = Label.new()
	st_lbl.text = phase_txt
	st_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_lbl.add_theme_font_size_override("font_size", 12)
	st_lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.62))
	shb.add_child(st_lbl)
	var sc_lbl: Label = Label.new()
	sc_lbl.text = "%d / %d Bukti" % [total_found, total_all]
	sc_lbl.add_theme_font_size_override("font_size", 12)
	sc_lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))
	shb.add_child(sc_lbl)

	var pbar: ProgressBar = ProgressBar.new()
	pbar.min_value = 0.0
	pbar.max_value = float(total_all)
	pbar.value = float(total_found)
	pbar.show_percentage = false
	pbar.custom_minimum_size = Vector2(0, 8)
	var pbg: StyleBoxFlat = StyleBoxFlat.new()
	pbg.bg_color = Color(0.18, 0.18, 0.22, 0.95)
	pbg.set_corner_radius_all(4)
	var pfl: StyleBoxFlat = StyleBoxFlat.new()
	pfl.bg_color = Color(0.92, 0.72, 0.32)
	pfl.set_corner_radius_all(4)
	pbar.add_theme_stylebox_override("background", pbg)
	pbar.add_theme_stylebox_override("fill", pfl)
	svb.add_child(pbar)

	# Status Patok Paku Bumi & Segel
	var broken_cnt: int = 0
	var reinf_cnt: int = 0
	for ps: String in QuestManager.ch6_patok_states:
		if ps == "broken":
			broken_cnt += 1
		elif ps == "reinforced":
			reinf_cnt += 1
	var seal_ready: bool = GameManager.is_ch7_true_ending_unlocked()
	var seal_desc: String = "Patok Dipatahkan: %d/3  |  Diperkuat: %d/3  |  Arsip 1966: %s
Status Segel: %s" % [
		broken_cnt,
		reinf_cnt,
		"Ditemukan" if GameManager.ch5_archive_1966_found else "Belum",
		"Melemah (siap diputus di Altar)" if seal_ready else "Masih kuat (butuh Arsip 1966 & min. 2 Patok dipatahkan)"
	]
	_add_phone_info_card(
		"STATUS SEGEL & PATOK BUMI",
		seal_desc,
		Color(0.10, 0.20, 0.16, 0.94) if seal_ready else Color(0.12, 0.13, 0.18, 0.94)
	)

	_add_case_board_section("JEJAK PAK DARMA (2026)", darma_clues, Color(0.94, 0.78, 0.44))
	_add_case_board_section("PERJANJIAN 1966 & DESA", pact_clues, Color(0.62, 0.84, 0.96))
	_add_case_board_section("BERKAS RAHASIA: WARISAN 1996", secret_clues, Color(0.96, 0.56, 0.46))


func _add_case_board_section(header_txt: String, items: Array[Dictionary], accent: Color) -> void:
	var hdr: Label = Label.new()
	hdr.text = header_txt
	hdr.add_theme_font_size_override("font_size", 11)
	hdr.add_theme_color_override("font_color", accent)
	_phone_app_content.add_child(hdr)

	for item: Dictionary in items:
		var is_found: bool = bool(item.get("found", false))
		var card: PanelContainer = PanelContainer.new()
		var bg_c: Color = Color(0.10, 0.12, 0.16, 0.94) if is_found else Color(0.07, 0.08, 0.11, 0.78)
		var bd_c: Color = Color(accent.r, accent.g, accent.b, 0.42) if is_found else Color(1.0, 1.0, 1.0, 0.10)
		card.add_theme_stylebox_override("panel", _make_box_style(bg_c, bd_c, 10, 1))
		_phone_app_content.add_child(card)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)
		card.add_child(vb)

		var t_lbl: Label = Label.new()
		t_lbl.text = ("[TERUNGKAP] " + str(item.get("title", ""))) if is_found else ("[TERKUNCI] " + str(item.get("title", "")))
		t_lbl.add_theme_font_size_override("font_size", 12)
		t_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94) if is_found else Color(0.58, 0.62, 0.68))
		vb.add_child(t_lbl)

		var d_lbl: Label = Label.new()
		d_lbl.text = str(item.get("detail", "")) if is_found else str(item.get("hint", ""))
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.add_theme_font_size_override("font_size", 11)
		d_lbl.add_theme_color_override("font_color", Color(0.84, 0.87, 0.90) if is_found else Color(0.50, 0.54, 0.60))
		vb.add_child(d_lbl)


func _build_quest_panel() -> void:
	_quest_panel = Control.new()
	_quest_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_quest_panel.visible = false
	add_child(_quest_panel)

	_quest_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.60), 5.5))

	# Responsif untuk semua rasio layar Android agar tidak pernah keluar layar!
	var card: Control = Control.new()
	card.anchor_left = 0.10
	card.anchor_right = 0.90
	card.anchor_top = 0.07
	card.anchor_bottom = 0.93
	card.clip_contents = true
	_quest_panel.add_child(card)

	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	if ResourceLoader.exists("res://assets/textures/ui/quest_paper_bg.png"):
		bg.texture = ResourceLoader.load("res://assets/textures/ui/quest_paper_bg.png") as Texture2D
	else:
		bg.modulate = Color(0.86, 0.80, 0.68)
	card.add_child(bg)

	var scrim: ColorRect = ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.035, 0.02, 0.56)
	card.add_child(scrim)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 18)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	# Header tetap di atas (pinned) dengan tombol X Tutup yang selalu bisa diklik di Android!
	var hdr_row: HBoxContainer = HBoxContainer.new()
	hdr_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(hdr_row)

	var title: Label = Label.new()
	_bind_loc(title, "quest_book_title")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	hdr_row.add_child(title)

	var top_close_btn: Button = Button.new()
	_bind_loc(top_close_btn, "quest_close_btn")
	top_close_btn.custom_minimum_size = Vector2(104, 38)
	top_close_btn.add_theme_font_size_override("font_size", 15)
	top_close_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.14, 0.15, 0.18, 0.92), Color(1.0, 1.0, 1.0, 0.24), 8, 1))
	top_close_btn.pressed.connect(toggle_quest_panel)
	hdr_row.add_child(top_close_btn)

	# Daftar misi di dalam ScrollContainer agar belasan/puluhan misi bisa di-scroll mulus tanpa overlap!
	var quest_scroll: ScrollContainer = ScrollContainer.new()
	quest_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	quest_scroll.size_flags_stretch_ratio = 1.45
	quest_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	quest_scroll.clip_contents = true
	_apply_touch_scrollbar(quest_scroll)
	vb.add_child(quest_scroll)

	_quest_list_vbox = VBoxContainer.new()
	_quest_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quest_list_vbox.add_theme_constant_override("separation", 6)
	quest_scroll.add_child(_quest_list_vbox)

	var log_hdr: Label = Label.new()
	log_hdr.text = "Catatan Lapangan:"
	log_hdr.add_theme_font_size_override("font_size", 15)
	log_hdr.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	vb.add_child(log_hdr)

	_journal_text = RichTextLabel.new()
	_journal_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_journal_text.size_flags_stretch_ratio = 0.85
	_journal_text.scroll_active = true
	_journal_text.add_theme_color_override("default_color", Color(0.94, 0.89, 0.80))
	vb.add_child(_journal_text)

	var close_btn: Button = Button.new()
	close_btn.text = "Tutup Catatan"
	close_btn.custom_minimum_size = Vector2(0, 40)
	close_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.24, 0.16, 0.10, 0.92), Color(0.45, 0.30, 0.16), 8))
	close_btn.pressed.connect(toggle_quest_panel)
	vb.add_child(close_btn)


func _load_menu_fonts() -> void:
	if _menu_font_title == null and ResourceLoader.exists("res://assets/fonts/Cinzel-Bold.ttf"):
		_menu_font_title = ResourceLoader.load("res://assets/fonts/Cinzel-Bold.ttf") as Font
	if _menu_font_body == null and ResourceLoader.exists("res://assets/fonts/IMFellEnglish-Regular.ttf"):
		_menu_font_body = ResourceLoader.load("res://assets/fonts/IMFellEnglish-Regular.ttf") as Font


func _make_clean_text_menu_button(label_text: String, font_sz: int = 19, accent: bool = false) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.flat = true
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.custom_minimum_size = Vector2(210, 27)
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.focus_mode = Control.FOCUS_ALL
	if _menu_font_body != null:
		btn.add_theme_font_override("font", _menu_font_body)
	elif _menu_font_title != null:
		btn.add_theme_font_override("font", _menu_font_title)
	btn.add_theme_font_size_override("font_size", font_sz)
	var base_col: Color = Color(0.96, 0.97, 0.99, 0.98) if accent else Color(0.82, 0.85, 0.89, 0.86)
	btn.add_theme_color_override("font_color", base_col)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.88, 0.91, 0.96, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.47, 0.50, 0.48))
	btn.add_theme_color_override("font_outline_color", Color(0.02, 0.025, 0.03, 0.92))
	btn.add_theme_constant_override("outline_size", 5)
	var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
	var hover_sb: StyleBoxFlat = StyleBoxFlat.new()
	hover_sb.bg_color = Color(1.0, 1.0, 1.0, 0.07)
	hover_sb.border_width_bottom = 1
	hover_sb.border_color = Color(1.0, 1.0, 1.0, 0.68)
	hover_sb.content_margin_left = 18
	hover_sb.content_margin_right = 18
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)
	btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_stylebox_override("disabled", empty_sb)
	return btn


func _make_frosted_backdrop(tint: Color = Color(0.014, 0.018, 0.026, 0.62), blur_r: float = 6.0) -> ColorRect:
	var blur_bg: ColorRect = ColorRect.new()
	blur_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur_bg.color = Color(tint.r, tint.g, tint.b, maxf(tint.a, 0.78))
	if ResourceLoader.exists("res://shaders/pause_blur.gdshader"):
		var b_sh: Shader = ResourceLoader.load("res://shaders/pause_blur.gdshader") as Shader
		if b_sh != null:
			var b_mat: ShaderMaterial = ShaderMaterial.new()
			b_mat.shader = b_sh
			b_mat.set_shader_parameter("blur_radius", blur_r)
			b_mat.set_shader_parameter("tint_color", tint)
			blur_bg.material = b_mat
	return blur_bg


func _make_pc_glass_panel(accent_border: Color = Color(1.0, 1.0, 1.0, 0.14)) -> StyleBoxFlat:
	return _make_box_style(Color(0.024, 0.029, 0.038, 0.80), accent_border, 6, 1)


func _style_pc_clean_scroll(sc: ScrollContainer) -> void:
	_register_touch_scroll(sc)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO


func _style_pc_title(lbl: Label, sz: int = 24) -> void:
	_load_menu_fonts()
	if _menu_font_title != null:
		lbl.add_theme_font_override("font", _menu_font_title)
	lbl.add_theme_font_size_override("font_size", sz)
	lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.98))
	lbl.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.02, 0.94))
	lbl.add_theme_constant_override("outline_size", 5)


func _make_pc_hairline(w: float = 180.0) -> ColorRect:
	var line: ColorRect = ColorRect.new()
	line.custom_minimum_size = Vector2(w, 1)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	line.color = Color(1.0, 1.0, 1.0, 0.24)
	return line


func _bind_loc(ctrl: Control, key: String, args: Array = []) -> void:
	if ctrl == null:
		return
	_loc_bindings.append({"node": ctrl, "key": key, "args": args})
	_apply_loc_to_control(ctrl, key, args)


func _apply_loc_to_control(ctrl: Control, key: String, args: Array) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	var txt: String = Loc.tf(key, args) if not args.is_empty() else Loc.t(key)
	if ctrl is BaseButton:
		(ctrl as BaseButton).text = txt
	elif ctrl is Label:
		(ctrl as Label).text = txt


func _on_language_changed(_lang_code: String) -> void:
	_apply_all_localization()


func _apply_all_localization() -> void:
	for b: Dictionary in _loc_bindings:
		var ctrl: Control = b.get("node", null) as Control
		if ctrl != null and is_instance_valid(ctrl):
			_apply_loc_to_control(ctrl, str(b.get("key", "")), b.get("args", []) as Array)
	_refresh_main_menu_labels()
	_refresh_settings_ui()
	if _pause_save_btn != null:
		_pause_save_btn.text = Loc.tf("pause_save_slot", [GameManager.active_save_slot])
	if _update_menu_btn != null:
		_update_menu_btn.text = _format_menu_version_text()
	if _update_ver_lbl != null:
		_update_ver_lbl.text = Loc.tf("update_active_ver", [PatchLoader.get_display_version()])
	_refresh_difficulty_cards()
	if _save_slot_panel != null and _save_slot_panel.visible:
		_open_save_slot_panel(_save_slot_mode)
	if _chapter_select_panel != null and _chapter_select_panel.visible:
		_refresh_chapter_select_ui()
	if _warung_shop_panel != null and _warung_shop_panel.visible:
		_refresh_warung_shop()
	_refresh_achievements_ui()
	if _ending_panel != null and _ending_panel.visible:
		_refresh_ending_text()
	_refresh_quest_ui()
	if _logbook_reader != null:
		_logbook_reader.refresh_language()


func _refresh_language_selector_ui() -> void:
	var mode: String = Loc.get_language_mode()
	var active: String = Loc.get_active_language()
	for code_key: String in _lang_btns.keys():
		var lbtn: Button = _lang_btns[code_key] as Button
		if lbtn == null or not is_instance_valid(lbtn):
			continue
		if code_key == "auto":
			lbtn.text = Loc.t("lang_auto")
		var is_sel: bool = (mode == code_key)
		var bg: Color = Color(1.0, 1.0, 1.0, 0.18) if is_sel else Color(0.05, 0.06, 0.08, 0.72)
		var bd: Color = Color(1.0, 1.0, 1.0, 0.78) if is_sel else Color(1.0, 1.0, 1.0, 0.14)
		lbtn.add_theme_stylebox_override("normal", _make_box_style(bg, bd, 6, 1))
	if _lang_hint_lbl != null and is_instance_valid(_lang_hint_lbl):
		var active_name: String = Loc.get_native_name(active)
		_lang_hint_lbl.text = Loc.tf("lang_auto_hint" if mode == "auto" else "lang_manual_hint", [active_name])


func _refresh_main_menu_labels() -> void:
	var has_save: bool = GameManager.has_save_file()
	if _menu_start_continue_btn != null:
		_menu_start_continue_btn.text = Loc.t("menu_start_continue") if has_save else Loc.t("menu_start")
	if _continue_btn != null:
		_continue_btn.disabled = not has_save
		_continue_btn.visible = has_save
	if _menu_sub_load_slot_btn != null:
		_menu_sub_load_slot_btn.visible = has_save
	if _chapter_select_btn != null:
		_chapter_select_btn.visible = AchievementManager.has_completed_any_ending()
		_chapter_select_btn.text = Loc.tf("menu_chapter_select", [AchievementManager.get_unlocked_chapters_count(), AchievementManager.get_total_chapters_count()])


func set_menu_fade_alpha(alpha: float) -> void:
	if _menu_fade_curtain == null:
		return
	var a: float = clampf(alpha, 0.0, 1.0)
	_menu_fade_curtain.color = Color(0.0, 0.0, 0.0, a)
	_menu_fade_curtain.visible = a > 0.004
	_menu_fade_curtain.mouse_filter = Control.MOUSE_FILTER_STOP if a > 0.02 else Control.MOUSE_FILTER_IGNORE


func fade_out_menu_curtain() -> void:
	_menu_transition_busy = false
	if _menu_fade_curtain == null or not _menu_fade_curtain.visible:
		return
	var tw: Tween = create_tween()
	tw.tween_method(Callable(self, "set_menu_fade_alpha"), _menu_fade_curtain.color.a, 0.0, 0.55)


func _trigger_menu_game_launch(on_done: Callable) -> void:
	if GameManager.state == GameManager.GameState.MAIN_MENU:
		if _menu_transition_busy:
			return
		_menu_transition_busy = true
		if _settings_panel != null:
			_settings_panel.visible = false
		if _difficulty_panel != null:
			_difficulty_panel.visible = false
		if _save_slot_panel != null:
			_save_slot_panel.visible = false
		if _chapter_select_panel != null:
			_chapter_select_panel.visible = false
		if is_instance_valid(_debug_popup_panel):
			_debug_popup_panel.visible = false
		if _main_menu_panel != null:
			var tw: Tween = create_tween()
			tw.tween_property(_main_menu_panel, "modulate:a", 0.0, 0.35)
		menu_start_transition_requested.emit(func() -> void:
			_preload_and_run(on_done)
		)
	else:
		_preload_and_run(on_done)


func _on_menu_scroll_gui_input(event: InputEvent) -> void:
	if _menu_scroll == null:
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_menu_swipe_active = true
			_menu_swipe_moved = false
			_menu_swipe_start_y = st.position.y
			_menu_swipe_start_scroll = _menu_scroll.scroll_vertical
		else:
			_menu_swipe_active = false
	elif event is InputEventScreenDrag and _menu_swipe_active:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		var dy: float = _menu_swipe_start_y - sd.position.y
		if absf(dy) > 8.0:
			_menu_swipe_moved = true
		_menu_scroll.scroll_vertical = maxi(0, _menu_swipe_start_scroll + int(roundf(dy)))
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_menu_swipe_active = true
				_menu_swipe_moved = false
				_menu_swipe_start_y = mb.position.y
				_menu_swipe_start_scroll = _menu_scroll.scroll_vertical
			else:
				_menu_swipe_active = false
	elif event is InputEventMouseMotion and _menu_swipe_active:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var dy_m: float = _menu_swipe_start_y - mm.position.y
		if absf(dy_m) > 8.0:
			_menu_swipe_moved = true
		_menu_scroll.scroll_vertical = maxi(0, _menu_swipe_start_scroll + int(roundf(dy_m)))


func _build_main_menu() -> void:
	_load_menu_fonts()
	_main_menu_panel = Control.new()
	_main_menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_main_menu_panel)

	# Subtle atmospheric bottom gradient scrim so 3D rainy forest gate shines clearly above
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.60, 0.82, 1.0])
	grad.colors = PackedColorArray([
		Color(0.01, 0.015, 0.02, 0.0),
		Color(0.01, 0.015, 0.02, 0.06),
		Color(0.01, 0.015, 0.02, 0.60),
		Color(0.008, 0.012, 0.018, 0.88),
	])
	var grad_tex: GradientTexture2D = GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0.5, 0.0)
	grad_tex.fill_to = Vector2(0.5, 1.0)
	grad_tex.width = 64
	grad_tex.height = 256
	var scrim: TextureRect = TextureRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.texture = grad_tex
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_menu_panel.add_child(scrim)

	# Centered PC-style lower stack with proportional anchors (never overflows!) + invisible swipe-to-scroll
	var center_wrap: VBoxContainer = VBoxContainer.new()
	center_wrap.anchor_left = 0.24
	center_wrap.anchor_right = 0.76
	center_wrap.anchor_top = 0.63
	center_wrap.anchor_bottom = 0.945
	center_wrap.offset_left = 0
	center_wrap.offset_right = 0
	center_wrap.offset_top = 0
	center_wrap.offset_bottom = 0
	center_wrap.alignment = BoxContainer.ALIGNMENT_END
	center_wrap.add_theme_constant_override("separation", 2)
	center_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_menu_panel.add_child(center_wrap)

	var title: Label = Label.new()
	title.text = "WONO PETENG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_title != null:
		title.add_theme_font_override("font", _menu_font_title)
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.96))
	title.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03, 0.92))
	title.add_theme_constant_override("outline_size", 6)
	center_wrap.add_child(title)

	var rule_box: CenterContainer = CenterContainer.new()
	rule_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_wrap.add_child(rule_box)
	var rule_line: ColorRect = ColorRect.new()
	rule_line.custom_minimum_size = Vector2(150, 1)
	rule_line.color = Color(1.0, 1.0, 1.0, 0.24)
	rule_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(rule_line)

	# Clean ScrollContainer: swipe-to-scroll on touch/mouse with ZERO visible scrollbar on left/right!
	_menu_scroll = ScrollContainer.new()
	_menu_scroll.name = "MainMenuInvisibleScroll"
	_menu_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_menu_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_menu_scroll.clip_contents = true
	_menu_scroll.gui_input.connect(_on_menu_scroll_gui_input)
	center_wrap.add_child(_menu_scroll)

	var scroll_content: VBoxContainer = VBoxContainer.new()
	scroll_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_content.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_content.add_theme_constant_override("separation", 2)
	scroll_content.mouse_filter = Control.MOUSE_FILTER_PASS
	_menu_scroll.add_child(scroll_content)

	# --- Primary 3-Item Menu (Start / Continue, Options, Exit) ---
	_menu_root_vbox = VBoxContainer.new()
	_menu_root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu_root_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu_root_vbox.add_theme_constant_override("separation", 3)
	scroll_content.add_child(_menu_root_vbox)

	_menu_start_continue_btn = _make_clean_text_menu_button("Start / Continue", 20, true)
	_menu_start_continue_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		_refresh_main_menu_labels()
		if GameManager.has_save_file() or AchievementManager.get_unlocked_chapters_count() > 1:
			_menu_root_vbox.visible = false
			_menu_play_sub_vbox.visible = true
			_menu_scroll.scroll_vertical = 0
		else:
			_open_difficulty_panel()
	)
	_menu_root_vbox.add_child(_menu_start_continue_btn)

	var opt_btn: Button = _make_clean_text_menu_button(Loc.t("menu_options"), 18, false)
	_bind_loc(opt_btn, "menu_options")
	opt_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		_open_settings_panel()
	)
	_menu_root_vbox.add_child(opt_btn)

	var exit_btn: Button = _make_clean_text_menu_button(Loc.t("menu_exit"), 17, false)
	_bind_loc(exit_btn, "menu_exit")
	exit_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		get_tree().quit()
	)
	_menu_root_vbox.add_child(exit_btn)

	# --- Inline Clean Sub-Menu under Start / Continue (swipeable, zero scrollbar!) ---
	_menu_play_sub_vbox = VBoxContainer.new()
	_menu_play_sub_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu_play_sub_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu_play_sub_vbox.add_theme_constant_override("separation", 2)
	_menu_play_sub_vbox.visible = false
	scroll_content.add_child(_menu_play_sub_vbox)

	_continue_btn = _make_clean_text_menu_button(Loc.t("menu_continue"), 19, true)
	_bind_loc(_continue_btn, "menu_continue")
	_continue_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		var recent_slot: int = SaveSystemHelper.get_most_recent_slot()
		if recent_slot > 0:
			_trigger_menu_game_launch(func() -> void: GameManager.load_game_from_slot(recent_slot))
		else:
			_open_save_slot_panel("load_game")
	)
	_menu_play_sub_vbox.add_child(_continue_btn)

	_menu_sub_load_slot_btn = _make_clean_text_menu_button(Loc.t("menu_load_slot"), 17, false)
	_bind_loc(_menu_sub_load_slot_btn, "menu_load_slot")
	_menu_sub_load_slot_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		_open_save_slot_panel("load_game")
	)
	_menu_play_sub_vbox.add_child(_menu_sub_load_slot_btn)

	var new_game_sub_btn: Button = _make_clean_text_menu_button(Loc.t("menu_new_game"), 17, false)
	_bind_loc(new_game_sub_btn, "menu_new_game")
	new_game_sub_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		_open_difficulty_panel()
	)
	_menu_play_sub_vbox.add_child(new_game_sub_btn)

	_chapter_select_btn = _make_clean_text_menu_button("Pilih Bab (%d/%d)" % [AchievementManager.get_unlocked_chapters_count(), AchievementManager.get_total_chapters_count()], 17, false)
	_chapter_select_btn.visible = AchievementManager.has_completed_any_ending()
	_chapter_select_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		_open_chapter_select_panel()
	)
	_menu_play_sub_vbox.add_child(_chapter_select_btn)

	var back_sub_btn: Button = _make_clean_text_menu_button(Loc.t("menu_back"), 18, false)
	_bind_loc(back_sub_btn, "menu_back")
	back_sub_btn.custom_minimum_size = Vector2(180, 44)
	back_sub_btn.add_theme_color_override("font_color", Color(0.88, 0.91, 0.95, 0.96))
	back_sub_btn.pressed.connect(func() -> void:
		if _menu_swipe_moved:
			return
		_menu_play_sub_vbox.visible = false
		_menu_root_vbox.visible = true
		_menu_scroll.scroll_vertical = 0
	)
	_menu_play_sub_vbox.add_child(back_sub_btn)

	# Minimal bottom-left version, active renderer & patch update trigger (discreet, PC-style)
	_update_menu_btn = Button.new()
	_update_menu_btn.name = "MainMenuUpdateBtn"
	_update_menu_btn.text = _format_menu_version_text()
	_update_menu_btn.flat = true
	_update_menu_btn.focus_mode = Control.FOCUS_NONE
	_update_menu_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_update_menu_btn.offset_left = 18
	_update_menu_btn.offset_right = 460
	_update_menu_btn.offset_top = -36
	_update_menu_btn.offset_bottom = -10
	_update_menu_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_update_menu_btn.add_theme_font_size_override("font_size", 12)
	_update_menu_btn.add_theme_color_override("font_color", Color(0.76, 0.78, 0.80, 0.60))
	_update_menu_btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 0.95))
	var ver_empty: StyleBoxEmpty = StyleBoxEmpty.new()
	_update_menu_btn.add_theme_stylebox_override("normal", ver_empty)
	_update_menu_btn.add_theme_stylebox_override("hover", ver_empty)
	_update_menu_btn.add_theme_stylebox_override("pressed", ver_empty)
	_update_menu_btn.add_theme_stylebox_override("focus", ver_empty)
	_update_menu_btn.pressed.connect(func() -> void: _open_update_panel())
	_main_menu_panel.add_child(_update_menu_btn)

	# Subtle translucent FaNa logo in bottom-right corner
	if ResourceLoader.exists("res://assets/textures/ui/fana_logo.png"):
		var logo_btn: Button = Button.new()
		logo_btn.name = "FaNaMenuLogoBtn"
		logo_btn.flat = true
		logo_btn.focus_mode = Control.FOCUS_NONE
		logo_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		logo_btn.offset_left = -126
		logo_btn.offset_right = -16
		logo_btn.offset_top = -68
		logo_btn.offset_bottom = -12
		logo_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		logo_btn.z_index = 10
		var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
		logo_btn.add_theme_stylebox_override("normal", empty_sb)
		logo_btn.add_theme_stylebox_override("hover", empty_sb)
		logo_btn.add_theme_stylebox_override("pressed", empty_sb)
		logo_btn.add_theme_stylebox_override("focus", empty_sb)
		_main_menu_panel.add_child(logo_btn)

		var menu_logo: TextureRect = TextureRect.new()
		menu_logo.name = "FaNaMenuLogo"
		menu_logo.texture = ResourceLoader.load("res://assets/textures/ui/fana_logo.png") as Texture2D
		menu_logo.set_anchors_preset(Control.PRESET_FULL_RECT)
		menu_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		menu_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		menu_logo.modulate = Color(1.0, 1.0, 1.0, 0.50)
		menu_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		logo_btn.add_child(menu_logo)

		logo_btn.pressed.connect(func() -> void: _on_fana_logo_tapped(menu_logo))

	# Fullscreen black fade curtain for the camera fly-through into the forest gate
	_menu_fade_curtain = ColorRect.new()
	_menu_fade_curtain.name = "MenuGateFadeCurtain"
	_menu_fade_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_fade_curtain.color = Color(0.0, 0.0, 0.0, 0.0)
	_menu_fade_curtain.visible = false
	_menu_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_fade_curtain.z_index = 95
	add_child(_menu_fade_curtain)

	_refresh_main_menu_labels()


func _make_debug_chapter_button(label_text: String) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 40)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", Color(0.92, 0.94, 0.97))
	btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.06, 0.07, 0.09, 0.82), Color(1.0, 1.0, 1.0, 0.16), 5, 1))
	btn.add_theme_stylebox_override("hover", _make_box_style(Color(1.0, 1.0, 1.0, 0.14), Color(1.0, 1.0, 1.0, 0.48), 5, 1))
	btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1.0, 1.0, 1.0, 0.22), Color(1.0, 1.0, 1.0, 0.75), 5, 1))
	return btn


func _make_menu_button(label_text: String, primary: bool) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(0, 50)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 17)
	_load_menu_fonts()
	if _menu_font_body != null:
		btn.add_theme_font_override("font", _menu_font_body)
	var bg: Color = Color(1.0, 1.0, 1.0, 0.13) if primary else Color(0.04, 0.048, 0.064, 0.64)
	var border: Color = Color(1.0, 1.0, 1.0, 0.48) if primary else Color(1.0, 1.0, 1.0, 0.15)
	btn.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if primary else Color(0.84, 0.86, 0.90))
	btn.add_theme_stylebox_override("normal", _make_box_style(bg, border, 6, 1))
	var m_hover_sb: StyleBoxFlat = _make_box_style(Color(1.0, 1.0, 1.0, 0.20), Color(1.0, 1.0, 1.0, 0.82), 6, 1)
	btn.add_theme_stylebox_override("hover", m_hover_sb)
	btn.add_theme_stylebox_override("focus", m_hover_sb)
	btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.focus_mode = Control.FOCUS_ALL
	return btn


func _build_pause_panel() -> void:
	_load_menu_fonts()
	_pause_panel = Control.new()
	_pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_panel.visible = false
	add_child(_pause_panel)

	# Full-screen frosted blur backdrop (blurs gameplay behind the clean centered menu)
	var blur_bg: ColorRect = ColorRect.new()
	blur_bg.name = "PauseBlurBackdrop"
	blur_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur_bg.color = Color(0.015, 0.020, 0.028, 0.72)
	if ResourceLoader.exists("res://shaders/pause_blur.gdshader"):
		var b_sh: Shader = ResourceLoader.load("res://shaders/pause_blur.gdshader") as Shader
		if b_sh != null:
			var b_mat: ShaderMaterial = ShaderMaterial.new()
			b_mat.shader = b_sh
			b_mat.set_shader_parameter("blur_radius", 5.8)
			b_mat.set_shader_parameter("tint_color", Color(0.015, 0.020, 0.028, 0.54))
			blur_bg.material = b_mat
	_pause_panel.add_child(blur_bg)

	# Clean PC-style centered text stack (matches Main Menu typography, no boxy card)
	var center_wrap: VBoxContainer = VBoxContainer.new()
	center_wrap.anchor_left = 0.22
	center_wrap.anchor_right = 0.78
	center_wrap.anchor_top = 0.12
	center_wrap.anchor_bottom = 0.88
	center_wrap.offset_left = 0
	center_wrap.offset_right = 0
	center_wrap.offset_top = 0
	center_wrap.offset_bottom = 0
	center_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	center_wrap.add_theme_constant_override("separation", 7)
	_pause_panel.add_child(center_wrap)

	var title: Label = Label.new()
	_bind_loc(title, "pause_title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_title != null:
		title.add_theme_font_override("font", _menu_font_title)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.98))
	title.add_theme_color_override("font_outline_color", Color(0.02, 0.025, 0.03, 0.95))
	title.add_theme_constant_override("outline_size", 6)
	center_wrap.add_child(title)

	var divider: ColorRect = ColorRect.new()
	divider.custom_minimum_size = Vector2(150, 1)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	divider.color = Color(1.0, 1.0, 1.0, 0.26)
	center_wrap.add_child(divider)

	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	center_wrap.add_child(spacer)

	var resume_btn: Button = _make_clean_text_menu_button(Loc.t("pause_resume"), 21, true)
	_bind_loc(resume_btn, "pause_resume")
	resume_btn.custom_minimum_size = Vector2(240, 32)
	resume_btn.pressed.connect(func() -> void: GameManager.set_paused(false))
	center_wrap.add_child(resume_btn)

	_pause_save_btn = _make_clean_text_menu_button(Loc.tf("pause_save_slot", [GameManager.active_save_slot]), 19, false)
	_pause_save_btn.custom_minimum_size = Vector2(260, 31)
	_pause_save_btn.pressed.connect(func() -> void:
		var ok: bool = GameManager.save_game_to_slot(GameManager.active_save_slot)
		GameManager.set_paused(false)
		if ok:
			GameManager.push_notification(Loc.t("notif_save_ok_title"), Loc.tf("notif_save_ok_body", [GameManager.active_save_slot, int(GameManager.current_chapter)]), 3.2)
		else:
			GameManager.push_notification(Loc.t("notif_save_fail_title"), Loc.tf("notif_save_fail_body", [GameManager.active_save_slot]), 3.5)
	)
	center_wrap.add_child(_pause_save_btn)

	var save_slot_btn: Button = _make_clean_text_menu_button(Loc.t("pause_save_other"), 19, false)
	_bind_loc(save_slot_btn, "pause_save_other")
	save_slot_btn.custom_minimum_size = Vector2(240, 31)
	save_slot_btn.pressed.connect(func() -> void: _open_save_slot_panel("save_game"))
	center_wrap.add_child(save_slot_btn)

	var ach_btn_pm: Button = _make_clean_text_menu_button(Loc.t("pause_achievements"), 19, false)
	_bind_loc(ach_btn_pm, "pause_achievements")
	ach_btn_pm.custom_minimum_size = Vector2(240, 31)
	ach_btn_pm.pressed.connect(func() -> void: _open_achievements_panel())
	center_wrap.add_child(ach_btn_pm)

	var gfx_btn_pm: Button = _make_clean_text_menu_button(Loc.t("pause_options"), 19, false)
	_bind_loc(gfx_btn_pm, "pause_options")
	gfx_btn_pm.custom_minimum_size = Vector2(240, 31)
	gfx_btn_pm.pressed.connect(func() -> void: _open_settings_panel())
	center_wrap.add_child(gfx_btn_pm)

	var menu_btn: Button = _make_clean_text_menu_button(Loc.t("pause_main_menu"), 19, false)
	_bind_loc(menu_btn, "pause_main_menu")
	menu_btn.custom_minimum_size = Vector2(240, 31)
	menu_btn.pressed.connect(func() -> void: GameManager.return_to_main_menu())
	center_wrap.add_child(menu_btn)


func _build_ending_panel() -> void:
	_load_menu_fonts()
	_ending_panel = Control.new()
	_ending_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ending_panel.visible = false
	add_child(_ending_panel)

	# Full-screen midnight frosted-glass blur backdrop (unified with Main Menu & Pause Menu)
	var blur_bg: ColorRect = ColorRect.new()
	blur_bg.name = "EndingBlurBackdrop"
	blur_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur_bg.color = Color(0.015, 0.020, 0.028, 0.86)
	if ResourceLoader.exists("res://shaders/pause_blur.gdshader"):
		var b_sh: Shader = ResourceLoader.load("res://shaders/pause_blur.gdshader") as Shader
		if b_sh != null:
			var b_mat: ShaderMaterial = ShaderMaterial.new()
			b_mat.shader = b_sh
			b_mat.set_shader_parameter("blur_radius", 7.0)
			b_mat.set_shader_parameter("tint_color", Color(0.014, 0.018, 0.026, 0.72))
			blur_bg.material = b_mat
	_ending_panel.add_child(blur_bg)

	var wrap: VBoxContainer = VBoxContainer.new()
	wrap.anchor_left = 0.14
	wrap.anchor_right = 0.86
	wrap.anchor_top = 0.08
	wrap.anchor_bottom = 0.92
	wrap.offset_left = 0
	wrap.offset_right = 0
	wrap.offset_top = 0
	wrap.offset_bottom = 0
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_theme_constant_override("separation", 10)
	_ending_panel.add_child(wrap)

	_ending_title_lbl = Label.new()
	_ending_title_lbl.text = "WONO PETENG : AKHIR CERITA"
	_ending_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ending_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _menu_font_title != null:
		_ending_title_lbl.add_theme_font_override("font", _menu_font_title)
	_ending_title_lbl.add_theme_font_size_override("font_size", 28)
	_ending_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.98))
	_ending_title_lbl.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.02, 0.95))
	_ending_title_lbl.add_theme_constant_override("outline_size", 6)
	wrap.add_child(_ending_title_lbl)

	var divider: ColorRect = ColorRect.new()
	divider.custom_minimum_size = Vector2(200, 1)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	divider.color = Color(1.0, 1.0, 1.0, 0.26)
	wrap.add_child(divider)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	wrap.add_child(sc)

	var content_vb: VBoxContainer = VBoxContainer.new()
	content_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	content_vb.add_theme_constant_override("separation", 14)
	sc.add_child(content_vb)

	_ending_body_lbl = Label.new()
	_ending_body_lbl.text = ""
	_ending_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ending_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_body != null:
		_ending_body_lbl.add_theme_font_override("font", _menu_font_body)
	_ending_body_lbl.add_theme_font_size_override("font_size", 17)
	_ending_body_lbl.add_theme_color_override("font_color", Color(0.92, 0.89, 0.83, 0.95))
	_ending_body_lbl.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.02, 0.92))
	_ending_body_lbl.add_theme_constant_override("outline_size", 4)
	content_vb.add_child(_ending_body_lbl)

	var sum_rule: ColorRect = ColorRect.new()
	sum_rule.custom_minimum_size = Vector2(120, 1)
	sum_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sum_rule.color = Color(0.64, 0.56, 0.42, 0.42)
	content_vb.add_child(sum_rule)

	_ending_summary_lbl = Label.new()
	_ending_summary_lbl.text = ""
	_ending_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ending_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_body != null:
		_ending_summary_lbl.add_theme_font_override("font", _menu_font_body)
	_ending_summary_lbl.add_theme_font_size_override("font_size", 14)
	_ending_summary_lbl.add_theme_color_override("font_color", Color(0.78, 0.82, 0.86, 0.88))
	content_vb.add_child(_ending_summary_lbl)

	var btn_row: VBoxContainer = VBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 6)
	wrap.add_child(btn_row)

	var again_btn: Button = _make_clean_text_menu_button("Main Ulang dari Bab 1", 20, true)
	again_btn.custom_minimum_size = Vector2(260, 32)
	again_btn.pressed.connect(func() -> void: GameManager.start_new_game())
	btn_row.add_child(again_btn)

	var menu_btn: Button = _make_clean_text_menu_button("Kembali ke Main Menu", 19, false)
	menu_btn.custom_minimum_size = Vector2(240, 30)
	menu_btn.pressed.connect(func() -> void: GameManager.return_to_main_menu())
	btn_row.add_child(menu_btn)


func _build_decision_recap_text() -> String:
	var ch3_str: String = Loc.t("ending_ch3_save") if GameManager.ch3_choice == "save_villagers" else (Loc.t("ending_ch3_chase") if GameManager.ch3_choice == "chase_hendra" else Loc.t("ending_ch3_unset"))
	var ch4_str: String = Loc.t("ending_ch4_saved") if GameManager.ch4_ally_saved else Loc.t("ending_ch4_incomplete")
	var ch5_arch: String = Loc.t("ending_ch5_found") if GameManager.ch5_archive_1966_found else Loc.t("ending_ch5_missing")
	var ch5_hendra: String = Loc.t("ending_ch5_redeemed") if GameManager.ch5_hendra_fate == "redeemed" else (Loc.t("ending_ch5_abandoned") if GameManager.ch5_hendra_fate == "abandoned" else Loc.t("ending_ch5_unknown"))
	return Loc.tf("ending_recap_body", [
		Loc.t("ending_recap_header"), ch3_str, ch4_str, ch5_arch, ch5_hendra, GameManager.ch6_patok_broken, GameManager.ch6_patok_reinforced
	])


func _refresh_ending_text() -> void:
	if _ending_title_lbl == null or _ending_body_lbl == null:
		return
	match GameManager.ending_type:
		"break_pact":
			_ending_title_lbl.text = Loc.tr_story("TRUE ENDING — MEMUTUS PERJANJIAN")
			_ending_title_lbl.add_theme_color_override("font_color", Color(0.46, 0.94, 0.62))
			var hendra_ep_true: String = Loc.tr_story(" Pak Hendra turut menyerahkan diri dan bersaksi membuka seluruh arsip 1966.") if GameManager.ch5_hendra_fate == "redeemed" else Loc.tr_story(" Di Ruang Radio Pos Induk, tim evakuasi hanya menemukan HT yang pecah dan lencana Pak Hendra.")
			_ending_body_lbl.text = Loc.tr_story("Dengan Paku Bumi yang sudah patah dan Berkas Perjanjian 1966 di tangan, Bima menebas pusat segel di Pendopo Inti bersama Pak Darma yang sadar di detik terakhir. Sinar fajar perlahan menyibak kabut Wono Peteng. Dukuh Sela terbebas dari kutukan 15 tahun — kini Bima dan para penyintas membawa bukti 18 nama warga yang dicoret ke dunia nyata.") + hendra_ep_true
		"replace_keeper":
			_ending_title_lbl.text = Loc.tr_story("SACRIFICE ENDING — PENJAGA BARU 15 TAHUN")
			_ending_title_lbl.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
			var hendra_ep_sac: String = Loc.tr_story(" Pak Hendra membantu menuntun mereka keluar menuju jalan raya.") if GameManager.ch5_hendra_fate == "redeemed" else Loc.tr_story(" Sementara itu, Pos Induk di belakang mereka membisu tanpa kabar dari Pak Hendra.")
			_ending_body_lbl.text = Loc.tr_story("Bima mengambil alih sumpah Pak Darma di depan Altar Segel agar kabut tidak tumpah ke desa-desa di luar hutan. Pak Darma, Sari, dan Jaka berhasil keluar melihat matahari terbit.") + hendra_ep_sac + Loc.tr_story(" Lima belas tahun kemudian, di meja Radio HT Pos Sektor IV, Bima duduk sendirian menatap jalan aspal... menunggu petugas Polhut baru turun dari bus.")
		"cover_up":
			_ending_title_lbl.text = Loc.tr_story("DARK ENDING — BUNGKAM & TUTUP ARSIP")
			_ending_title_lbl.add_theme_color_override("font_color", Color(0.84, 0.87, 0.92))
			_ending_body_lbl.text = Loc.tr_story("Bima memilih menguatkan kembali segel lama dan mengubur Berkas 1966 serta nasib 18 warga Dukuh Sela. Hutan Larangan kembali tenang untuk sementara. Beberapa bulan kemudian, Bima diangkat menjadi Kepala Sektor baru — dan mulai menandatangani surat penugasan untuk petugas muda berikutnya.")
		"wono_peteng_rises":
			_ending_title_lbl.text = Loc.tr_story("BAD ENDING — WONO PETENG BANGKIT")
			_ending_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.28, 0.26))
			if GameManager.health <= 0.0:
				_ending_body_lbl.text = Loc.tr_story("Bima tumbang oleh serangan Wujud Asli Sang Penunggu di bawah beringin raksasa Pendopo Inti. Tanpa ada yang menahan Altar Segel, kabut hitam meluap keluar melewati Rawa Paku Bumi, Pos Sektor IV, hingga menelan Halte Desa di pinggir jalan raya...")
			else:
				_ending_body_lbl.text = Loc.tr_story("Tanpa persiapan dan bukti lengkap, upaya memaksa menghancurkan Altar Segel justru memecah kurungan Sang Penunggu. Bima tumbang di bawah beringin raksasa saat kabut hitam meluap keluar melewati Rawa Paku Bumi, Pos Sektor IV, hingga menelan Halte Desa di pinggir jalan raya...")
		"bad_report":
			_ending_title_lbl.text = Loc.tr_story("BAD ENDING — LINGKARAN TERULANG")
			_ending_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.34, 0.28))
			_ending_body_lbl.text = Loc.tr_story("Bima menandatangani laporan palsu Pak Hendra. Kasus Hutan Larangan & Dukuh Sela ditutup rapat oleh dinas, sementara Sari, Jaka, dan Pak Darma tertinggal selamanya di balik kabut...")
		_:
			_ending_title_lbl.text = Loc.tr_story("WONO PETENG — SELESAI")
			_ending_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
			_ending_body_lbl.text = Loc.tr_story("Perjalanan Bima menembus kabut Wono Peteng telah mencapai akhirnya.")
	if _ending_summary_lbl != null:
		_ending_summary_lbl.text = _build_decision_recap_text()


func _build_decision_panel() -> void:
	_decision_panel = Control.new()
	_decision_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_decision_panel.visible = false
	add_child(_decision_panel)

	_decision_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.68), 6.5))

	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -310
	card.offset_right = 310
	card.offset_top = -220
	card.offset_bottom = 220
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	_decision_panel.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	margin.add_child(vb)

	var ttl: Label = Label.new()
	ttl.name = "DecisionTitle"
	ttl.text = "KEPUTUSAN AKHIR : POS SEKTOR IV"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_pc_title(ttl, 22)
	vb.add_child(ttl)
	vb.add_child(_make_pc_hairline(180.0))

	var desc: Label = Label.new()
	desc.name = "DecisionDesc"
	desc.text = "Semua bukti dari Hutan Larangan ada di tanganmu. Apa yang akan Bima lakukan sekarang?"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 14)
	vb.add_child(desc)

	var btn_help: Button = _make_menu_button("Lanjut ke Desa Kosong Dukuh Sela (Chapter 3)", true)
	btn_help.name = "BtnPrimaryDecision"
	btn_help.pressed.connect(func() -> void:
		_close_decision_panel()
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
			QuestManager.handle_story_action("ch3_choose_save_villagers")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
			QuestManager.handle_story_action("ch5_choose_redeem_hendra")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
			QuestManager.handle_story_action("ch6_choose_break_patok")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
			if GameManager.is_ch7_true_ending_unlocked():
				GameManager.trigger_ending_with_type("break_pact")
			else:
				GameManager.trigger_ending_with_type("wono_peteng_rises")
		else:
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_3)
	)
	vb.add_child(btn_help)

	var btn_keeper: Button = _make_menu_button("Ambil Alih Sumpah Penjaga 15 Tahun (Sacrifice Ending)", false)
	btn_keeper.pressed.connect(func() -> void:
		_close_decision_panel()
		GameManager.trigger_ending_with_type("replace_keeper")
	)
	btn_keeper.name = "BtnReplaceKeeper"
	vb.add_child(btn_keeper)

	var btn_report: Button = _make_menu_button("Lapor Dulu ke Pak Hendra lewat Radio HT", false)
	btn_report.name = "BtnSecondaryDecision"
	btn_report.pressed.connect(func() -> void:
		_close_decision_panel()
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3:
			QuestManager.handle_story_action("ch3_choose_chase_hendra")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
			QuestManager.handle_story_action("ch5_choose_abandon_hendra")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6:
			QuestManager.handle_story_action("ch6_choose_reinforce_patok")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.ch2_returned_to_post:
			QuestManager.handle_story_action("ch2_post_report_hendra")
		elif GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7:
			GameManager.trigger_ending_with_type("cover_up")
		else:
			GameManager.transition_to_chapter(GameManager.ChapterId.CHAPTER_3)
	)
	vb.add_child(btn_report)


func _show_decision_panel() -> void:
	if _decision_panel == null:
		return
	var is_ch3: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_3)
	var is_ch5: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5)
	var is_ch6: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_6)
	var is_ch7: bool = (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_7)
	var ttl: Label = _decision_panel.find_child("DecisionTitle", true, false) as Label
	if ttl != null:
		if is_ch3:
			ttl.text = "KONSEKUENSI — GERBANG SEGEL RETAK"
		elif is_ch5:
			ttl.text = "NASIB PAK HENDRA — POS INDUK"
		elif is_ch6:
			ttl.text = "DILEMA PATOK PAKU BUMI — RAWA"
		elif is_ch7:
			ttl.text = "ALTAR SEGEL — KEPUTUSAN FINAL"
		else:
			ttl.text = "RADIO HT — POS SEKTOR IV"
	var desc: Label = _decision_panel.find_child("DecisionDesc", true, false) as Label
	if desc != null:
		if is_ch3:
			desc.text = "Gerbang Segel Utara retak, Pak Darma terdesak kabut hitam di depan gerbang, dan Gerbang Selatan ambruk! Tidak ada waktu untuk keduanya — pilih langkah Bima:"
		elif is_ch5:
			desc.text = "Listrik padam dan entitas menembus halaman parkir! Pak Hendra menyerahkan Kunci Pendopo Petilasan — tentukan nasibnya:"
		elif is_ch6:
			desc.text = "Bisikan ingatan Pak Darma menggema dari balik patok. Tentukan tindakan Bima pada Patok Paku Bumi ini:"
		elif is_ch7:
			var status_true: String = "Segel sudah cukup melemah untuk diputus" if GameManager.is_ch7_true_ending_unlocked() else "Segel masih terlalu kuat (butuh Arsip 1966 & minimal 2 Patok dipatahkan)"
			desc.text = "Ketiga Lentera Penanda Arah telah selaras. %s.\nTentukan nasib Wono Peteng di depan Altar Segel:" % status_true
		else:
			desc.text = "Semua bukti dari Hutan Larangan ada di tanganmu. Pilih langkah Bima sebelum menuju Dukuh Sela:"
	var keeper_btn: Button = _decision_panel.find_child("BtnReplaceKeeper", true, false) as Button
	if keeper_btn != null:
		keeper_btn.visible = is_ch7
		if is_ch7:
			keeper_btn.text = "Ambil Alih Sumpah Penjaga 15 Tahun"
	var primary_btn: Button = _decision_panel.find_child("BtnPrimaryDecision", true, false) as Button
	if primary_btn != null:
		if is_ch3:
			primary_btn.text = "Bantu Sari & Jaka kabur lewat jalur belakang"
		elif is_ch5:
			primary_btn.text = "Bawa Pak Hendra ikut menebus kesalahannya"
		elif is_ch6:
			primary_btn.text = "Patahkan Patok dengan Kapak (Entitas Makin Agresif)"
		elif is_ch7:
			if GameManager.is_ch7_true_ending_unlocked():
				primary_btn.text = "Tebas & Putus Perjanjian 1966"
			else:
				primary_btn.text = "Paksa Hancurkan Altar Segel (Risiko Fatal!)"
		else:
			primary_btn.text = "Langsung Berangkat ke Desa Kosong Dukuh Sela (Chapter 3)"
	var secondary_btn: Button = _decision_panel.find_child("BtnSecondaryDecision", true, false) as Button
	if secondary_btn != null:
		secondary_btn.disabled = false
		if is_ch3:
			secondary_btn.visible = true
			secondary_btn.text = "Kejar Pak Hendra untuk merebut berkas arsip"
		elif is_ch5:
			secondary_btn.visible = true
			secondary_btn.text = "Tinggalkan Pak Hendra di ruang radio untuk memancing entitas"
		elif is_ch6:
			secondary_btn.visible = true
			secondary_btn.text = "Perkuat Patok dengan Sesajen (Redakan Kabut Sesaat)"
		elif is_ch7:
			var coverup_ok: bool = GameManager.is_ch7_coverup_ending_unlocked()
			secondary_btn.visible = true
			secondary_btn.disabled = not coverup_ok
			secondary_btn.text = "Perkuat Segel & Bungkam Arsip 18 Warga" if coverup_ok else "Perkuat Segel & Bungkam Arsip (Terkunci: Perkuat >=2 Patok Bab 6 / Kejar Hendra Bab 3)"
		else:
			secondary_btn.visible = true
			secondary_btn.text = "Lapor Dulu ke Pak Hendra lewat Radio HT"
	_decision_panel.visible = true
	_reset_joystick()
	if _player != null:
		_player.input_locked = true
		_player.set_virtual_move(Vector2.ZERO)
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close_decision_panel() -> void:
	if _decision_panel != null:
		_decision_panel.visible = false
	if _player != null and GameManager.state == GameManager.GameState.PLAYING:
		_player.input_locked = false
	if not GameManager.is_touch_mode() and GameManager.state == GameManager.GameState.PLAYING:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func set_cutscene_fade(alpha: float) -> void:
	if _cutscene_fade != null:
		_cutscene_fade.color = Color(0.0, 0.0, 0.0, clampf(alpha, 0.0, 1.0))


func _build_cutscene_overlay() -> void:
	_cutscene_overlay = Control.new()
	_cutscene_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cutscene_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.visible = false
	add_child(_cutscene_overlay)

	_cutscene_fade = ColorRect.new()
	_cutscene_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cutscene_fade.color = Color(0.0, 0.0, 0.0, 0.0)
	_cutscene_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.add_child(_cutscene_fade)

	# Cinematic letterbox bar atas & bawah
	var bar_top: ColorRect = ColorRect.new()
	bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar_top.offset_bottom = 64
	bar_top.color = Color(0.02, 0.02, 0.025, 0.92)
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.add_child(bar_top)

	var bar_bot: ColorRect = ColorRect.new()
	_cutscene_bar_bot = bar_bot
	bar_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_bot.offset_top = -108
	bar_bot.color = Color(0.02, 0.02, 0.025, 0.94)
	bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_overlay.add_child(bar_bot)

	_cutscene_sub_bg = PanelContainer.new()
	_cutscene_sub_bg.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_cutscene_sub_bg.offset_left = 48
	_cutscene_sub_bg.offset_right = -48
	_cutscene_sub_bg.offset_top = -98
	_cutscene_sub_bg.offset_bottom = -12
	_cutscene_sub_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_sub_bg.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_cutscene_sub_bg.visible = false
	_cutscene_overlay.add_child(_cutscene_sub_bg)

	_cutscene_sub_label = Label.new()
	_cutscene_sub_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cutscene_sub_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cutscene_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cutscene_sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cutscene_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cutscene_sub_label.add_theme_font_size_override("font_size", 20)
	_cutscene_sub_label.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	_cutscene_sub_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_cutscene_sub_label.add_theme_constant_override("outline_size", 4)
	_cutscene_sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutscene_sub_bg.add_child(_cutscene_sub_label)

	# Kartu Chat Masuk Pak Hendra di tengah-kanan layar saat Bima mengangkat HP
	_cutscene_chat_panel = PanelContainer.new()
	_cutscene_chat_panel.set_anchors_preset(Control.PRESET_CENTER)
	_cutscene_chat_panel.offset_left = -210
	_cutscene_chat_panel.offset_right = 210
	_cutscene_chat_panel.offset_top = -135
	_cutscene_chat_panel.offset_bottom = 115
	_cutscene_chat_panel.visible = false
	_cutscene_chat_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.08, 0.10, 0.94), Color(0.25, 0.78, 0.56, 0.90), 16, 2))
	_cutscene_overlay.add_child(_cutscene_chat_panel)

	var cm: MarginContainer = MarginContainer.new()
	cm.add_theme_constant_override("margin_left", 18)
	cm.add_theme_constant_override("margin_right", 18)
	cm.add_theme_constant_override("margin_top", 14)
	cm.add_theme_constant_override("margin_bottom", 14)
	_cutscene_chat_panel.add_child(cm)

	var cvb: VBoxContainer = VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	cm.add_child(cvb)

	_cutscene_chat_sender = Label.new()
	_cutscene_chat_sender.text = "PESAN MASUK - PAK HENDRA"
	_cutscene_chat_sender.add_theme_font_size_override("font_size", 15)
	_cutscene_chat_sender.add_theme_color_override("font_color", Color(0.36, 0.92, 0.68))
	cvb.add_child(_cutscene_chat_sender)

	_cutscene_chat_vbox = VBoxContainer.new()
	_cutscene_chat_vbox.add_theme_constant_override("separation", 8)
	cvb.add_child(_cutscene_chat_vbox)

	_load_menu_fonts()
	var skip_btn: Button = Button.new()
	_cutscene_skip_btn = skip_btn
	skip_btn.text = "Lewati Cutscene"
	skip_btn.flat = true
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	skip_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip_btn.offset_left = -210
	skip_btn.offset_right = -24
	skip_btn.offset_top = 12
	skip_btn.offset_bottom = 52
	if _menu_font_body != null:
		skip_btn.add_theme_font_override("font", _menu_font_body)
	skip_btn.add_theme_font_size_override("font_size", 15)
	skip_btn.add_theme_color_override("font_color", Color(0.84, 0.86, 0.90, 0.78))
	skip_btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	skip_btn.add_theme_color_override("font_pressed_color", Color(0.92, 0.94, 0.98, 1.0))
	var skip_empty: StyleBoxEmpty = StyleBoxEmpty.new()
	var skip_hover: StyleBoxFlat = StyleBoxFlat.new()
	skip_hover.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	skip_hover.border_width_bottom = 1
	skip_hover.border_color = Color(1.0, 1.0, 1.0, 0.50)
	skip_hover.content_margin_left = 12
	skip_hover.content_margin_right = 12
	skip_btn.add_theme_stylebox_override("normal", skip_empty)
	skip_btn.add_theme_stylebox_override("hover", skip_hover)
	skip_btn.add_theme_stylebox_override("pressed", skip_hover)
	skip_btn.add_theme_stylebox_override("focus", skip_empty)
	skip_btn.pressed.connect(func() -> void: cutscene_skip_requested.emit())
	_cutscene_overlay.add_child(skip_btn)

	# Panel Pilihan Dialog Cutscene (estetika sinematik minimalis selaras Main Menu & Pause Menu)
	_cutscene_choice_panel = PanelContainer.new()
	_cutscene_choice_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_cutscene_choice_panel.offset_left = -260
	_cutscene_choice_panel.offset_right = 260
	_cutscene_choice_panel.offset_top = -278
	_cutscene_choice_panel.offset_bottom = -118
	_cutscene_choice_panel.visible = false
	var ch_panel_sb: StyleBoxFlat = StyleBoxFlat.new()
	ch_panel_sb.bg_color = Color(0.014, 0.018, 0.024, 0.78)
	ch_panel_sb.border_width_top = 1
	ch_panel_sb.border_width_bottom = 1
	ch_panel_sb.border_color = Color(1.0, 1.0, 1.0, 0.16)
	_cutscene_choice_panel.add_theme_stylebox_override("panel", ch_panel_sb)
	_cutscene_overlay.add_child(_cutscene_choice_panel)

	var ch_m: MarginContainer = MarginContainer.new()
	ch_m.add_theme_constant_override("margin_left", 22)
	ch_m.add_theme_constant_override("margin_right", 22)
	ch_m.add_theme_constant_override("margin_top", 14)
	ch_m.add_theme_constant_override("margin_bottom", 14)
	_cutscene_choice_panel.add_child(ch_m)

	var ch_vb: VBoxContainer = VBoxContainer.new()
	ch_vb.add_theme_constant_override("separation", 10)
	ch_m.add_child(ch_vb)

	_cutscene_choice_title = Label.new()
	_cutscene_choice_title.text = "Pilih Jawaban"
	_cutscene_choice_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_body != null:
		_cutscene_choice_title.add_theme_font_override("font", _menu_font_body)
	_cutscene_choice_title.add_theme_font_size_override("font_size", 15)
	_cutscene_choice_title.add_theme_color_override("font_color", Color(0.84, 0.87, 0.91, 0.90))
	ch_vb.add_child(_cutscene_choice_title)

	var ch_rule_wrap: CenterContainer = CenterContainer.new()
	ch_rule_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_vb.add_child(ch_rule_wrap)
	var ch_rule: ColorRect = ColorRect.new()
	ch_rule.custom_minimum_size = Vector2(110, 1)
	ch_rule.color = Color(1.0, 1.0, 1.0, 0.18)
	ch_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch_rule_wrap.add_child(ch_rule)

	_cutscene_choice_vbox = VBoxContainer.new()
	_cutscene_choice_vbox.add_theme_constant_override("separation", 6)
	ch_vb.add_child(_cutscene_choice_vbox)


func set_cutscene_active(active: bool, subtitle_text: String = "", allow_skip: bool = true) -> void:
	_cutscene_active = active
	_reset_all_touch_inputs()
	if _cutscene_overlay != null:
		_cutscene_overlay.visible = active
	if _cutscene_skip_btn != null:
		_cutscene_skip_btn.visible = active and allow_skip
	if active:
		if not subtitle_text.is_empty():
			set_cutscene_subtitle(subtitle_text)
	else:
		set_cutscene_subtitle("")
	if not active:
		set_runner_controls_visible(false)
		if _cutscene_chat_panel != null:
			_cutscene_chat_panel.visible = false
		if _cutscene_choice_panel != null:
			_cutscene_choice_panel.visible = false
	if _gameplay_hud != null:
		_gameplay_hud.visible = (not active) and (GameManager.state == GameManager.GameState.PLAYING)
	if _touch_layer != null:
		_touch_layer.visible = (not active) and (GameManager.state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()


var _photo_evidence_overlay: PanelContainer = null
var _photo3d_overlay: ColorRect = null
var _photo3d_pivot: Node3D = null
var _photo3d_title_lbl: Label = null
var _photo3d_hint_lbl: Label = null
var _photo3d_sub_lbl: Label = null
var _photo3d_close_btn: Button = null
var _photo3d_yaw: float = 0.0
var _photo3d_pitch: float = 0.0
var _photo3d_target_yaw: float = 0.0
var _photo3d_target_pitch: float = 0.0
var _photo3d_dragging: bool = false
var _photo3d_back_discovered: bool = false
var _photo3d_sub_timer: float = 0.0
var _photo_evidence_tex: TextureRect = null
var _photo_evidence_scroll: ScrollContainer = null
var _photo_evidence_cap: Label = null
var _photo_evidence_close_btn: Button = null
var _photo_evidence_zoom_bar: HBoxContainer = null
var _photo_evidence_zoom_lbl: Label = null
var _photo_evidence_zoom: float = 1.0
var _photo_evidence_base_size: Vector2 = Vector2(680.0, 420.0)
var _ach_panel: Control = null
var _ach_grid: GridContainer = null
var _ach_stats_lbl: Label = null
var _ach_menu_btn: Button = null
var _ach_toast_panel: PanelContainer = null
var _ach_toast_icon: TextureRect = null
var _ach_toast_title: Label = null
var _ach_toast_desc: Label = null
var _ach_toast_timer: float = 0.0
var _ach_toast_batch_count: int = 0


func _apply_photo_evidence_zoom(new_zoom: float) -> void:
	_photo_evidence_zoom = clampf(new_zoom, 1.0, 3.0)
	if _photo_evidence_tex != null:
		_photo_evidence_tex.custom_minimum_size = _photo_evidence_base_size * _photo_evidence_zoom
	if _photo_evidence_zoom_lbl != null:
		_photo_evidence_zoom_lbl.text = "%d%%" % int(round(_photo_evidence_zoom * 100.0))


func _style_photo_popup_btn(btn: Button, primary: bool) -> void:
	var bg_n: Color = Color(0.24, 0.17, 0.11, 1.0) if primary else Color(0.32, 0.25, 0.18, 1.0)
	var bg_h: Color = Color(0.32, 0.23, 0.15, 1.0) if primary else Color(0.42, 0.33, 0.24, 1.0)
	var bg_p: Color = Color(0.18, 0.12, 0.08, 1.0)
	var bd: Color = Color(0.14, 0.09, 0.05, 1.0)
	btn.add_theme_stylebox_override("normal", _make_box_style(bg_n, bd, 6, 1))
	btn.add_theme_stylebox_override("hover", _make_box_style(bg_h, bd, 6, 1))
	btn.add_theme_stylebox_override("pressed", _make_box_style(bg_p, bd, 6, 1))
	btn.add_theme_color_override("font_color", Color(0.98, 0.96, 0.90))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.99, 0.95))
	btn.add_theme_color_override("font_pressed_color", Color(0.92, 0.88, 0.78))
	btn.add_theme_font_size_override("font_size", 13)
	btn.focus_mode = Control.FOCUS_ALL


func show_photo_evidence(tex_path: String, caption: String, closable: bool = false) -> void:
	if _photo_evidence_overlay == null:
		_photo_evidence_overlay = PanelContainer.new()
		_photo_evidence_overlay.anchor_left = 0.06
		_photo_evidence_overlay.anchor_right = 0.94
		_photo_evidence_overlay.anchor_top = 0.05
		_photo_evidence_overlay.anchor_bottom = 0.95
		_photo_evidence_overlay.offset_left = 0.0
		_photo_evidence_overlay.offset_right = 0.0
		_photo_evidence_overlay.offset_top = 0.0
		_photo_evidence_overlay.offset_bottom = 0.0
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color(0.92, 0.88, 0.78, 0.98)
		sb.border_color = Color(0.28, 0.20, 0.12, 1.0)
		sb.set_border_width_all(4)
		sb.set_corner_radius_all(10)
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.76)
		sb.shadow_size = 20
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 10
		sb.content_margin_bottom = 10
		_photo_evidence_overlay.add_theme_stylebox_override("panel", sb)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 8)
		_photo_evidence_overlay.add_child(vb)

		_photo_evidence_scroll = ScrollContainer.new()
		_photo_evidence_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_photo_evidence_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_photo_evidence_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		_photo_evidence_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		vb.add_child(_photo_evidence_scroll)

		var center_wrap: CenterContainer = CenterContainer.new()
		center_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_photo_evidence_scroll.add_child(center_wrap)

		_photo_evidence_tex = TextureRect.new()
		_photo_evidence_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_photo_evidence_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_photo_evidence_tex.custom_minimum_size = _photo_evidence_base_size
		center_wrap.add_child(_photo_evidence_tex)

		_photo_evidence_cap = Label.new()
		_photo_evidence_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_photo_evidence_cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_photo_evidence_cap.add_theme_font_size_override("font_size", 12)
		_photo_evidence_cap.add_theme_color_override("font_color", Color(0.16, 0.11, 0.06))
		vb.add_child(_photo_evidence_cap)

		_photo_evidence_zoom_bar = HBoxContainer.new()
		_photo_evidence_zoom_bar.alignment = BoxContainer.ALIGNMENT_CENTER
		_photo_evidence_zoom_bar.add_theme_constant_override("separation", 8)
		vb.add_child(_photo_evidence_zoom_bar)

		var zoom_out_btn: Button = Button.new()
		zoom_out_btn.text = "Zoom -"
		zoom_out_btn.custom_minimum_size = Vector2(88, 38)
		_style_photo_popup_btn(zoom_out_btn, false)
		zoom_out_btn.pressed.connect(func() -> void: _apply_photo_evidence_zoom(_photo_evidence_zoom - 0.5))
		_photo_evidence_zoom_bar.add_child(zoom_out_btn)

		_photo_evidence_zoom_lbl = Label.new()
		_photo_evidence_zoom_lbl.text = "100%"
		_photo_evidence_zoom_lbl.custom_minimum_size = Vector2(54, 38)
		_photo_evidence_zoom_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_photo_evidence_zoom_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_photo_evidence_zoom_lbl.add_theme_font_size_override("font_size", 13)
		_photo_evidence_zoom_lbl.add_theme_color_override("font_color", Color(0.16, 0.11, 0.06))
		_photo_evidence_zoom_bar.add_child(_photo_evidence_zoom_lbl)

		var zoom_in_btn: Button = Button.new()
		zoom_in_btn.text = "Zoom +"
		zoom_in_btn.custom_minimum_size = Vector2(88, 38)
		_style_photo_popup_btn(zoom_in_btn, false)
		zoom_in_btn.pressed.connect(func() -> void: _apply_photo_evidence_zoom(_photo_evidence_zoom + 0.5))
		_photo_evidence_zoom_bar.add_child(zoom_in_btn)

		_photo_evidence_close_btn = Button.new()
		_photo_evidence_close_btn.text = "Tutup"
		_photo_evidence_close_btn.custom_minimum_size = Vector2(130, 38)
		_style_photo_popup_btn(_photo_evidence_close_btn, true)
		_photo_evidence_close_btn.pressed.connect(hide_photo_evidence)
		_photo_evidence_zoom_bar.add_child(_photo_evidence_close_btn)

		add_child(_photo_evidence_overlay)
	_photo_evidence_overlay.mouse_filter = Control.MOUSE_FILTER_STOP if closable else Control.MOUSE_FILTER_IGNORE
	if _photo_evidence_zoom_bar != null:
		_photo_evidence_zoom_bar.visible = closable
	if _photo_evidence_close_btn != null:
		_photo_evidence_close_btn.visible = closable
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	_photo_evidence_base_size = Vector2(maxf(460.0, vp_sz.x * 0.80), maxf(280.0, vp_sz.y * 0.66))
	_apply_photo_evidence_zoom(1.0)
	if _photo_evidence_scroll != null:
		_photo_evidence_scroll.scroll_horizontal = 0
		_photo_evidence_scroll.scroll_vertical = 0
	if ResourceLoader.exists(tex_path):
		_photo_evidence_tex.texture = ResourceLoader.load(tex_path) as Texture2D
	_photo_evidence_cap.text = caption
	_photo_evidence_overlay.visible = true


func hide_photo_evidence() -> void:
	if _photo_evidence_overlay != null:
		_photo_evidence_overlay.visible = false


func _on_notice_board_opened() -> void:
	show_photo_evidence(
		"res://assets/textures/pos_sektor4_notice_board.png",
		Loc.t("notice_board_caption"),
		true
	)


func _on_darma_photo_inspect_requested() -> void:
	if _photo3d_overlay == null:
		_build_photo3d_inspector()
	_photo3d_yaw = 0.0
	_photo3d_pitch = 0.0
	_photo3d_target_yaw = 0.0
	_photo3d_target_pitch = 0.0
	_photo3d_dragging = false
	_photo3d_back_discovered = QuestManager.ch1_day5_darma_desk_checked
	_photo3d_sub_timer = 0.0
	if _photo3d_pivot != null:
		_photo3d_pivot.rotation = Vector3.ZERO
	if _photo3d_title_lbl != null:
		_photo3d_title_lbl.text = Loc.t("photo3d_title")
	if _photo3d_hint_lbl != null:
		_photo3d_hint_lbl.text = Loc.t("photo3d_hint")
	if _photo3d_sub_lbl != null:
		_photo3d_sub_lbl.text = ""
		_photo3d_sub_lbl.visible = false
	if _photo3d_close_btn != null:
		_photo3d_close_btn.text = Loc.t("photo3d_close")
	_photo3d_overlay.visible = true
	if _player != null:
		_player.input_locked = true
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _build_photo3d_inspector() -> void:
	_photo3d_overlay = ColorRect.new()
	_photo3d_overlay.name = "Photo3DInspectorOverlay"
	_photo3d_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_photo3d_overlay.color = Color(0.03, 0.04, 0.05, 0.86)
	_photo3d_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_photo3d_overlay.visible = false
	add_child(_photo3d_overlay)

	var center_vb: VBoxContainer = VBoxContainer.new()
	center_vb.set_anchors_preset(Control.PRESET_CENTER)
	center_vb.offset_left = -310.0
	center_vb.offset_right = 310.0
	center_vb.offset_top = -255.0
	center_vb.offset_bottom = 255.0
	center_vb.add_theme_constant_override("separation", 8)
	_photo3d_overlay.add_child(center_vb)

	_photo3d_title_lbl = Label.new()
	_photo3d_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_photo3d_title_lbl.add_theme_font_size_override("font_size", 16)
	_photo3d_title_lbl.add_theme_color_override("font_color", Color(0.95, 0.89, 0.74))
	center_vb.add_child(_photo3d_title_lbl)

	_photo3d_hint_lbl = Label.new()
	_photo3d_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_photo3d_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_photo3d_hint_lbl.add_theme_font_size_override("font_size", 12)
	_photo3d_hint_lbl.add_theme_color_override("font_color", Color(0.76, 0.82, 0.86))
	center_vb.add_child(_photo3d_hint_lbl)

	var vp_wrap: PanelContainer = PanelContainer.new()
	vp_wrap.custom_minimum_size = Vector2(560, 330)
	var vp_sb: StyleBoxFlat = StyleBoxFlat.new()
	vp_sb.bg_color = Color(0.05, 0.06, 0.07, 0.72)
	vp_sb.border_color = Color(0.45, 0.38, 0.28, 0.65)
	vp_sb.set_border_width_all(1)
	vp_sb.set_corner_radius_all(10)
	vp_wrap.add_theme_stylebox_override("panel", vp_sb)
	center_vb.add_child(vp_wrap)

	var svc: SubViewportContainer = SubViewportContainer.new()
	svc.stretch = true
	svc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	svc.mouse_filter = Control.MOUSE_FILTER_STOP
	svc.gui_input.connect(_on_photo3d_gui_input)
	vp_wrap.add_child(svc)

	var svp: SubViewport = SubViewport.new()
	svp.own_world_3d = true
	svp.transparent_bg = true
	svp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	svp.msaa_3d = Viewport.MSAA_2X
	svc.add_child(svp)

	var env_node: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.65, 0.60)
	env.ambient_light_energy = 0.85
	env_node.environment = env
	svp.add_child(env_node)

	var cam: Camera3D = Camera3D.new()
	cam.position = Vector3(0.0, 0.0, 2.25)
	cam.fov = 38.0
	svp.add_child(cam)

	var key_light: DirectionalLight3D = DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-24.0, 22.0, 0.0)
	key_light.light_color = Color(1.0, 0.95, 0.86)
	key_light.light_energy = 1.15
	key_light.shadow_enabled = false
	svp.add_child(key_light)

	var fill_light: DirectionalLight3D = DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(18.0, -145.0, 0.0)
	fill_light.light_color = Color(0.75, 0.82, 0.92)
	fill_light.light_energy = 0.55
	fill_light.shadow_enabled = false
	svp.add_child(fill_light)

	_photo3d_pivot = Node3D.new()
	_photo3d_pivot.name = "PhotoFramePivot"
	svp.add_child(_photo3d_pivot)

	var frame_mi: MeshInstance3D = MeshInstance3D.new()
	var frame_box: BoxMesh = BoxMesh.new()
	frame_box.size = Vector3(1.48, 1.12, 0.055)
	frame_mi.mesh = frame_box
	var wood_mat: StandardMaterial3D = StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.24, 0.16, 0.10)
	wood_mat.roughness = 0.84
	frame_mi.material_override = wood_mat
	_photo3d_pivot.add_child(frame_mi)

	var front_mi: MeshInstance3D = MeshInstance3D.new()
	var front_quad: QuadMesh = QuadMesh.new()
	front_quad.size = Vector2(1.32, 0.98)
	front_mi.mesh = front_quad
	front_mi.position = Vector3(0.0, 0.0, 0.029)
	var front_mat: StandardMaterial3D = StandardMaterial3D.new()
	front_mat.roughness = 0.42
	if ResourceLoader.exists("res://assets/textures/photo_1996_polhut.png"):
		front_mat.albedo_texture = ResourceLoader.load("res://assets/textures/photo_1996_polhut.png") as Texture2D
	front_mi.material_override = front_mat
	_photo3d_pivot.add_child(front_mi)

	var back_mi: MeshInstance3D = MeshInstance3D.new()
	var back_quad: QuadMesh = QuadMesh.new()
	back_quad.size = Vector2(1.46, 1.10)
	back_mi.mesh = back_quad
	back_mi.position = Vector3(0.0, 0.0, -0.029)
	back_mi.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	var back_mat: StandardMaterial3D = StandardMaterial3D.new()
	back_mat.roughness = 0.86
	if ResourceLoader.exists("res://assets/textures/photo_1996_polhut_back.png"):
		back_mat.albedo_texture = ResourceLoader.load("res://assets/textures/photo_1996_polhut_back.png") as Texture2D
	back_mi.material_override = back_mat
	_photo3d_pivot.add_child(back_mi)

	_photo3d_sub_lbl = Label.new()
	_photo3d_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_photo3d_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_photo3d_sub_lbl.add_theme_font_size_override("font_size", 13)
	_photo3d_sub_lbl.add_theme_color_override("font_color", Color(0.98, 0.93, 0.78))
	_photo3d_sub_lbl.visible = false
	center_vb.add_child(_photo3d_sub_lbl)

	var btn_hb: HBoxContainer = HBoxContainer.new()
	btn_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hb.add_theme_constant_override("separation", 14)
	center_vb.add_child(btn_hb)

	var flip_btn: Button = _make_menu_button("Putar Balik", false)
	flip_btn.custom_minimum_size = Vector2(150, 38)
	flip_btn.pressed.connect(_flip_photo3d)
	btn_hb.add_child(flip_btn)

	_photo3d_close_btn = _make_menu_button("Tutup", true)
	_photo3d_close_btn.custom_minimum_size = Vector2(180, 38)
	_photo3d_close_btn.pressed.connect(_close_photo3d_inspector)
	btn_hb.add_child(_photo3d_close_btn)


func _on_photo3d_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_photo3d_dragging = mb.pressed
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _photo3d_dragging or (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_photo3d_target_yaw += mm.relative.x * 0.012
			_photo3d_target_pitch = clampf(_photo3d_target_pitch + mm.relative.y * 0.008, deg_to_rad(-34.0), deg_to_rad(34.0))
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_photo3d_target_yaw += sd.relative.x * 0.013
		_photo3d_target_pitch = clampf(_photo3d_target_pitch + sd.relative.y * 0.009, deg_to_rad(-34.0), deg_to_rad(34.0))


func _flip_photo3d() -> void:
	var cur_mod: float = absf(wrapf(_photo3d_target_yaw, -PI, PI))
	if cur_mod < PI * 0.5:
		_photo3d_target_yaw += PI
	else:
		_photo3d_target_yaw -= PI
	_photo3d_target_pitch = 0.0
	AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -13.0, 0.08)


func _on_photo3d_back_discovered() -> void:
	_photo3d_back_discovered = true
	AudioManager.play_sfx("res://assets/audio/sfx/paper_tear.ogg", -9.0, 0.05)
	GameManager.trigger_haptic(38, 0.45)
	QuestManager.complete_day5_darma_photo_inspection()
	AudioManager.play_voice_sequence([
		"res://assets/audio/voices/voice_ch1_day5_darma_desk.ogg",
		"res://assets/audio/voices/voice_ch1_day5_darma_memo.ogg"
	], -1.0)
	_photo3d_sub_timer = 13.8
	if _photo3d_title_lbl != null:
		_photo3d_title_lbl.text = "MEMO RAHASIA PAK DARMA DITEMUKAN!"
	if _photo3d_hint_lbl != null:
		_photo3d_hint_lbl.text = "Tertempel di balik figura foto 1996. Bukti tersimpan di Arsip HP Bima."
	if _photo3d_sub_lbl != null:
		_photo3d_sub_lbl.text = "Bima: \"Tunggu... di berkas ini nama Pak Darma nggak ada di daftar cuti. Terus ini tulisan tangannya: cek laci nakas pos. Eh, ada langkah kaki! Cepat balik ke halte!\""
		_photo3d_sub_lbl.visible = true
	if _photo3d_close_btn != null:
		_photo3d_close_btn.text = "Selesai & Simpan"


func _close_photo3d_inspector() -> void:
	if _photo3d_overlay != null:
		_photo3d_overlay.visible = false
	_photo3d_dragging = false
	if _player != null:
		_player.input_locked = false
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if _photo3d_back_discovered:
		GameManager.push_notification("Bukti Ditemukan!", "Memo di balik foto 1996 mengarah ke nakas kamar Pos Sektor IV. Sempatkan titip pesan lewat Pak Slamet di Warung seberang, atau langsung naik bus pulang!", 6.2)


func _get_clean_phone_wallpaper_tex() -> Texture2D:
	if _phone_clean_wallpaper_tex != null:
		return _phone_clean_wallpaper_tex
	var w: int = 180
	var h: int = 260
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var top_c: Color = Color(0.043, 0.066, 0.094, 1.0)
	var mid_c: Color = Color(0.068, 0.105, 0.128, 1.0)
	var bot_c: Color = Color(0.028, 0.040, 0.056, 1.0)
	var glow_cx: float = float(w) * 0.50
	var glow_cy: float = float(h) * 0.24
	for y: int in range(h):
		var fy: float = float(y) / float(h - 1)
		var base_c: Color = top_c.lerp(mid_c, clampf(fy * 1.9, 0.0, 1.0)) if fy < 0.52 else mid_c.lerp(bot_c, clampf((fy - 0.52) / 0.48, 0.0, 1.0))
		for x: int in range(w):
			var dx: float = (float(x) - glow_cx) / float(w)
			var dy: float = (float(y) - glow_cy) / float(h)
			var dist_g: float = sqrt(dx * dx * 1.4 + dy * dy * 1.6)
			var halo: float = clampf(1.0 - dist_g * 2.1, 0.0, 1.0)
			var c: Color = base_c.lerp(Color(0.11, 0.18, 0.22, 1.0), halo * halo * 0.36)
			# Subtle dark vignette near frame edges
			var ex: float = (float(x) / float(w - 1) - 0.5) * 2.0
			var ey: float = (fy - 0.5) * 2.0
			var vig: float = clampf(1.0 - (ex * ex * 0.22 + ey * ey * 0.28), 0.72, 1.0)
			c = Color(c.r * vig, c.g * vig, c.b * vig, 1.0)
			# Minimalist topographic contour lines (very faint)
			var topo_v: float = sin(float(x) * 0.036 + float(y) * 0.022) + 0.55 * cos(float(x) * 0.018 - float(y) * 0.032)
			if absf(topo_v - 0.75) < 0.022 or absf(topo_v + 0.65) < 0.020:
				c = c.lerp(Color(0.58, 0.74, 0.78, 1.0), 0.07)
			img.set_pixel(x, y, c)
	_phone_clean_wallpaper_tex = ImageTexture.create_from_image(img)
	return _phone_clean_wallpaper_tex


func _get_archive_thumb_tex(kind: String) -> Texture2D:
	if _archive_thumb_cache.has(kind):
		return _archive_thumb_cache[kind] as Texture2D
	var asset_map: Dictionary = {
		"logbook": "res://assets/textures/ui/gallery_logbook.png",
		"note": "res://assets/textures/ui/gallery_note.png",
		"key": "res://assets/textures/ui/gallery_key.png",
		"handgun": "res://assets/textures/ui/gallery_handgun.png",
		"ammo": "res://assets/textures/ui/gallery_ammo.png",
		"weapon": "res://assets/textures/ui/gallery_handgun.png",
		"cassette": "res://assets/textures/ui/gallery_cassette.png",
		"dossier": "res://assets/textures/ui/gallery_dossier.png",
		"stone": "res://assets/textures/ui/gallery_stone.png",
	}
	var res_path: String = str(asset_map.get(kind, "res://assets/textures/ui/gallery_note.png"))
	if ResourceLoader.exists(res_path):
		var loaded_tex: Texture2D = ResourceLoader.load(res_path) as Texture2D
		if loaded_tex != null:
			_archive_thumb_cache[kind] = loaded_tex
			return loaded_tex
	var sz: int = 96
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var bg_top: Color = Color(0.08, 0.11, 0.15, 1.0)
	var bg_bot: Color = Color(0.05, 0.07, 0.10, 1.0)
	var accent: Color = Color(0.76, 0.84, 0.90, 0.92)
	match kind:
		"logbook":
			bg_top = Color(0.14, 0.11, 0.08, 1.0)
			bg_bot = Color(0.08, 0.06, 0.05, 1.0)
			accent = Color(0.88, 0.74, 0.44, 0.95)
		"dossier":
			bg_top = Color(0.16, 0.10, 0.09, 1.0)
			bg_bot = Color(0.09, 0.05, 0.05, 1.0)
			accent = Color(0.90, 0.48, 0.36, 0.95)
		"cassette":
			bg_top = Color(0.10, 0.12, 0.16, 1.0)
			bg_bot = Color(0.05, 0.07, 0.10, 1.0)
			accent = Color(0.52, 0.80, 0.92, 0.95)
		"key":
			bg_top = Color(0.14, 0.12, 0.07, 1.0)
			bg_bot = Color(0.08, 0.07, 0.04, 1.0)
			accent = Color(0.94, 0.80, 0.38, 0.96)
		"weapon":
			bg_top = Color(0.13, 0.13, 0.15, 1.0)
			bg_bot = Color(0.06, 0.07, 0.08, 1.0)
			accent = Color(0.88, 0.88, 0.92, 0.95)
		"stone":
			bg_top = Color(0.10, 0.13, 0.12, 1.0)
			bg_bot = Color(0.05, 0.07, 0.07, 1.0)
			accent = Color(0.64, 0.86, 0.74, 0.94)
	for y: int in range(sz):
		var c: Color = bg_top.lerp(bg_bot, float(y) / float(sz - 1))
		for x: int in range(sz):
			img.set_pixel(x, y, c)
	var fill_rect := func(x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
		for yy: int in range(maxi(0, y0), mini(sz, y1)):
			for xx: int in range(maxi(0, x0), mini(sz, x1)):
				img.set_pixel(xx, yy, col)
	var fill_ring := func(cx: int, cy: int, r_in: float, r_out: float, col: Color) -> void:
		for yy: int in range(maxi(0, cy - int(r_out) - 1), mini(sz, cy + int(r_out) + 2)):
			for xx: int in range(maxi(0, cx - int(r_out) - 1), mini(sz, cx + int(r_out) + 2)):
				var d: float = Vector2(float(xx - cx), float(yy - cy)).length()
				if d >= r_in and d <= r_out:
					img.set_pixel(xx, yy, col)
	match kind:
		"logbook":
			fill_rect.call(26, 20, 70, 76, Color(accent.r, accent.g, accent.b, 0.22))
			fill_rect.call(26, 20, 33, 76, accent)
			fill_rect.call(38, 32, 62, 35, accent)
			fill_rect.call(38, 42, 58, 45, Color(accent.r, accent.g, accent.b, 0.72))
			fill_rect.call(38, 52, 60, 55, Color(accent.r, accent.g, accent.b, 0.55))
		"cassette":
			fill_rect.call(18, 28, 78, 68, Color(accent.r, accent.g, accent.b, 0.20))
			fill_rect.call(18, 28, 78, 31, accent)
			fill_rect.call(18, 65, 78, 68, accent)
			fill_rect.call(18, 28, 21, 68, accent)
			fill_rect.call(75, 28, 78, 68, accent)
			fill_ring.call(36, 48, 5.0, 9.0, accent)
			fill_ring.call(60, 48, 5.0, 9.0, accent)
			fill_rect.call(36, 56, 60, 59, Color(accent.r, accent.g, accent.b, 0.65))
		"dossier":
			fill_rect.call(20, 26, 44, 34, accent)
			fill_rect.call(20, 32, 76, 72, Color(accent.r, accent.g, accent.b, 0.24))
			fill_rect.call(20, 32, 76, 35, accent)
			fill_rect.call(20, 69, 76, 72, accent)
			fill_ring.call(58, 52, 0.0, 8.5, accent)
		"key":
			fill_ring.call(34, 48, 7.0, 12.0, accent)
			fill_rect.call(45, 45, 74, 51, accent)
			fill_rect.call(62, 51, 66, 60, accent)
			fill_rect.call(70, 51, 74, 58, accent)
		"weapon":
			fill_rect.call(22, 34, 72, 46, accent)
			fill_rect.call(26, 46, 38, 66, accent)
			fill_rect.call(38, 46, 52, 50, Color(accent.r, accent.g, accent.b, 0.72))
		"stone":
			fill_rect.call(28, 20, 68, 76, Color(accent.r, accent.g, accent.b, 0.22))
			fill_rect.call(28, 20, 68, 23, accent)
			fill_rect.call(36, 34, 60, 37, accent)
			fill_rect.call(40, 44, 56, 47, accent)
			fill_rect.call(36, 54, 60, 57, accent)
			fill_rect.call(45, 28, 51, 66, Color(accent.r, accent.g, accent.b, 0.45))
		_:
			fill_rect.call(26, 20, 70, 76, Color(accent.r, accent.g, accent.b, 0.20))
			fill_rect.call(26, 20, 70, 23, accent)
			fill_rect.call(34, 34, 62, 37, accent)
			fill_rect.call(34, 44, 58, 47, Color(accent.r, accent.g, accent.b, 0.78))
			fill_rect.call(34, 54, 62, 57, Color(accent.r, accent.g, accent.b, 0.62))
			fill_rect.call(34, 64, 50, 67, Color(accent.r, accent.g, accent.b, 0.48))
	var tex: Texture2D = ImageTexture.create_from_image(img)
	_archive_thumb_cache[kind] = tex
	return tex


func _collect_unified_archive_items() -> Array[Dictionary]:
	GameManager.sync_profile_evidence_from_run()
	var items: Array[Dictionary] = []
	if QuestManager.ch1_day5_darma_desk_checked or GameManager.has_profile_evidence("photo_1996"):
		items.append({"title": "Foto Polhut 1996", "desc": "Foto kenangan 14-08-1996: Pak Hendra, Pak Darma & 3 petugas Sektor IV di depan Pos Polisi Hutan.", "photo": "res://assets/textures/photo_1996_polhut.png", "kind": "photo"})
	if QuestManager.ch2_final_log_found or GameManager.has_profile_evidence("map_sela"):
		items.append({"title": "Peta Jalur Rahasia Dukuh Sela", "desc": "Peta lusuh dari balik Buku Log Terakhir Pak Darma: Gua Labirin, Perbukitan Pinus, Jembatan Jurang Kabut, hingga Dukuh Sela.", "photo": "res://assets/textures/map_dukuh_sela.png", "kind": "photo"})
	if QuestManager.ch1_notice_board_inspected or GameManager.has_profile_evidence("notice_board"):
		items.append({"title": "Papan Info Pos Sektor IV", "desc": "Peta Patroli Sektor IV, Jadwal Piket Polhut, Frekuensi Darurat Radio HT CH-04, serta catatan inventaris senjata dinas Polhut 1996.", "photo": "res://assets/textures/pos_sektor4_notice_board.png", "kind": "photo"})
	if QuestManager.ch1_logbook_read or GameManager.has_profile_evidence("logbook"):
		items.append({"title": "Buku Log Pak Darma", "desc": "Panduan tugas Polhut & catatan lapangan Hari ke-14 dan Hari ke-17 sebelum 3 halaman terakhir sobek paksa.", "photo": "", "kind": "logbook", "action": "logbook"})
	if QuestManager.ch1_torn_pages_found or GameManager.has_profile_evidence("torn_pages"):
		items.append({"title": "Sobekan Catatan Nakas", "desc": "\"Aku tidak cuti! Jangan percaya laporan kantor. Segel Dukuh Sela melemah tepat di siklus 15 tahunan (2026) - jangan keluar jalur malam!\"", "photo": "", "kind": "note"})
	if QuestManager.ch1_day6_halte_note_found or GameManager.has_profile_evidence("halte_note"):
		items.append({"title": "Catatan Halte Jaka", "desc": "\"Mas Bima, aku dan Mbak Sari nekat masuk lewat jalan setapak utara mencari jejak Pak Darma sebelum jalan tertutup total...\"", "photo": "", "kind": "note"})
	if QuestManager.ch2_final_log_found or GameManager.has_profile_evidence("ch2_final_log"):
		items.append({"title": "Buku Log Terakhir (Gua Labirin)", "desc": "Jejak akhir Pak Darma menuju Desa Kosong Dukuh Sela dan rahasia siklus penjaga 15 tahun.", "photo": "", "kind": "logbook"})
	if QuestManager.ch2_armory_key_found:
		items.append({"title": "Kunci Lemari Senjata 1996", "desc": "Kunci besi berlabel 'LM-96' ditemukan di jalur tersembunyi hutan untuk brankas Pos Induk.", "photo": "", "kind": "key"})
	if QuestManager.ch3_clue_daftar or QuestManager.ch3_clue_sesajen:
		items.append({"title": "Catatan & Sesajen Desa", "desc": "Warga lama menjaga pantangan batas hutan dan ritus penolak bala setiap pergantian siklus 15 tahun.", "photo": "", "kind": "note"})
	if QuestManager.ch4_car_inspected or GameManager.has_profile_evidence("ch4_tape_1996"):
		items.append({"title": "Kaset Rekaman Tim 1996", "desc": "\"Catatan tim 96. Kalau lori didorong ke terowongan, jangan bunyikan apa-apa. Makhluk itu nggak lihat cahaya, dia ngejar suara.\"", "photo": "", "kind": "cassette"})
	if QuestManager.ch4_clue_depot_log or QuestManager.ch4_clue_carriage_note:
		items.append({"title": "Log Stasiun Loko Tua", "desc": "Jalur rel kayu tua pernah dipakai mengevakuasi pekerja kehutanan saat insiden besar 1996.", "photo": "", "kind": "note"})
	if GameManager.ch5_archive_1966_found or GameManager.has_profile_evidence("archive_1966"):
		items.append({"title": "Berkas Asli Perjanjian 1966", "desc": "Dokumen rahasia 3 Patok Paku Bumi, 18 nama warga Dukuh Sela yang dicoret, dan siklus 1966, 1981, 1996, 2011, hingga 2026.", "photo": "", "kind": "dossier"})
	if QuestManager.ch5_handgun_found:
		items.append({"title": "Pistol Dinas Polhut 1996", "desc": "HK USP 9mm dinas lama berhasil diamankan dari brankas gelap saat pemadaman listrik di Pos Induk.", "photo": "", "kind": "handgun"})
	if QuestManager.ch7_handgun_ammo_found:
		items.append({"title": "Magasin 9mm (5 Peluru)", "desc": "Magasin 9mm terisi penuh. Pistol Dinas siap digunakan menghadapi Penunggu di Bab 7.", "photo": "", "kind": "ammo"})
	if QuestManager.ch7_clue_prasasti_1966 or QuestManager.ch7_clue_darma_diary:
		items.append({"title": "Prasasti 1966 Jantung Hutan", "desc": "Ukiran di sekitar Pendopo menegaskan syarat pelemahan segel sebelum altar utama dapat diputus.", "photo": "", "kind": "stone"})
	for j_idx: int in range(QuestManager.journal_entries.size()):
		var entry: String = str(QuestManager.journal_entries[j_idx]).strip_edges()
		if not entry.is_empty():
			items.append({"title": "Catatan Lapangan #%d" % (j_idx + 1), "desc": entry, "photo": "", "kind": "note"})
	return items


func _build_phone_archives_view() -> void:
	var items: Array[Dictionary] = _collect_unified_archive_items()
	if items.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Belum ada arsip tersimpan."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.custom_minimum_size = Vector2(0, 120)
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_font_size_override("font_size", 13)
		empty_lbl.add_theme_color_override("font_color", Color(0.68, 0.74, 0.80, 0.86))
		_phone_app_content.add_child(empty_lbl)
		return

	# Galeri Android murni: grid 3 kolom thumbnail saja tanpa tab dan tanpa teks penjelasan
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_phone_app_content.add_child(grid)

	for item: Dictionary in items:
		var thumb_btn: Button = Button.new()
		thumb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		thumb_btn.custom_minimum_size = Vector2(94, 94)
		thumb_btn.clip_contents = true
		thumb_btn.focus_mode = Control.FOCUS_ALL
		thumb_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.06, 0.08, 0.11, 0.92), Color(1.0, 1.0, 1.0, 0.12), 10, 1))
		thumb_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.10, 0.14, 0.19, 0.98), Color(1.0, 1.0, 1.0, 0.42), 10, 1))
		thumb_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(0.14, 0.20, 0.26, 1.0), Color(1.0, 1.0, 1.0, 0.70), 10, 1))
		var photo_path: String = str(item.get("photo", ""))
		var tr: TextureRect = TextureRect.new()
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 2
		tr.offset_top = 2
		tr.offset_right = -2
		tr.offset_bottom = -2
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not photo_path.is_empty() and ResourceLoader.exists(photo_path):
			tr.texture = ResourceLoader.load(photo_path) as Texture2D
		else:
			tr.texture = _get_archive_thumb_tex(str(item.get("kind", "note")))
		thumb_btn.add_child(tr)
		thumb_btn.pressed.connect(_on_archive_thumb_tapped.bind(item))
		grid.add_child(thumb_btn)


func _on_archive_thumb_tapped(item: Dictionary) -> void:
	var photo_path: String = str(item.get("photo", ""))
	var title_str: String = str(item.get("title", "Arsip"))
	var desc_str: String = str(item.get("desc", ""))
	var action_id: String = str(item.get("action", ""))
	if not photo_path.is_empty():
		show_photo_evidence(photo_path, "%s - %s" % [title_str, desc_str], true)
		return
	if action_id == "logbook":
		_force_close_phone()
		QuestManager.logbook_reader_requested.emit(false)
		return
	_show_archive_detail_in_phone(item)


func _show_archive_detail_in_phone(item: Dictionary) -> void:
	if _phone_app_content == null:
		return
	for child: Node in _phone_app_content.get_children():
		child.queue_free()
	if _phone_app_title != null:
		_phone_app_title.text = "GALERI"
	var back_btn: Button = Button.new()
	back_btn.text = "< Kembali ke Galeri"
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back_btn.custom_minimum_size = Vector2(146, 32)
	back_btn.add_theme_font_size_override("font_size", 12)
	back_btn.add_theme_color_override("font_color", Color(0.86, 0.92, 0.96))
	back_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.08, 0.11, 0.15, 0.90), Color(1.0, 1.0, 1.0, 0.16), 8, 1))
	back_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.14, 0.18, 0.24, 0.96), Color(1.0, 1.0, 1.0, 0.36), 8, 1))
	back_btn.pressed.connect(func() -> void: _populate_phone_app("archives"))
	_phone_app_content.add_child(back_btn)

	var preview_wrap: PanelContainer = PanelContainer.new()
	preview_wrap.custom_minimum_size = Vector2(0, 196)
	preview_wrap.clip_contents = true
	preview_wrap.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.07, 0.10, 0.94), Color(1.0, 1.0, 1.0, 0.14), 12, 1))
	_phone_app_content.add_child(preview_wrap)

	var prev_tr: TextureRect = TextureRect.new()
	prev_tr.custom_minimum_size = Vector2(180, 180)
	prev_tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	prev_tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prev_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prev_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	prev_tr.texture = _get_archive_thumb_tex(str(item.get("kind", "note")))
	preview_wrap.add_child(prev_tr)

	_add_phone_info_card(
		str(item.get("title", "Arsip")),
		str(item.get("desc", "")),
		Color(0.07, 0.09, 0.12, 0.94)
	)


func _open_achievements_panel() -> void:
	if _ach_panel == null:
		_build_achievements_panel()
	_refresh_achievements_ui()
	_ach_panel.visible = true


func _build_achievements_panel() -> void:
	_ach_panel = Control.new()
	_ach_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ach_panel.visible = false
	add_child(_ach_panel)

	_ach_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.64), 6.2))

	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.07
	card.anchor_right = 0.93
	card.anchor_top = 0.05
	card.anchor_bottom = 0.95
	card.offset_left = 0
	card.offset_right = 0
	card.offset_top = 0
	card.offset_bottom = 0
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	_ach_panel.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)

	var crest: TextureRect = TextureRect.new()
	crest.custom_minimum_size = Vector2(54, 54)
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(AchievementManager.CREST_LOGO_PATH):
		crest.texture = ResourceLoader.load(AchievementManager.CREST_LOGO_PATH) as Texture2D
	hdr.add_child(crest)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_vb)

	var title_lbl: Label = Label.new()
	_bind_loc(title_lbl, "ach_title")
	_style_pc_title(title_lbl, 21)
	title_vb.add_child(title_lbl)

	_ach_stats_lbl = Label.new()
	_ach_stats_lbl.add_theme_font_size_override("font_size", 13)
	_ach_stats_lbl.add_theme_color_override("font_color", Color(0.82, 0.86, 0.92))
	title_vb.add_child(_ach_stats_lbl)

	var close_btn: Button = _make_menu_button("Tutup", false)
	close_btn.custom_minimum_size = Vector2(96, 40)
	close_btn.pressed.connect(func() -> void: _ach_panel.visible = false)
	hdr.add_child(close_btn)

	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 10)
	vb.add_child(tab_row)

	_ach_tab_badges_btn = _make_menu_button("Lencana Achievement", true)
	_ach_tab_badges_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_tab_badges_btn.custom_minimum_size = Vector2(0, 40)
	_ach_tab_badges_btn.pressed.connect(func() -> void:
		_ach_tab_mode = "badges"
		_refresh_achievements_ui()
	)
	tab_row.add_child(_ach_tab_badges_btn)

	_ach_tab_endings_btn = _make_menu_button("Galeri Ending (4 Cabang)", false)
	_ach_tab_endings_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_tab_endings_btn.custom_minimum_size = Vector2(0, 40)
	_ach_tab_endings_btn.pressed.connect(func() -> void:
		_ach_tab_mode = "endings"
		_refresh_achievements_ui()
	)
	tab_row.add_child(_ach_tab_endings_btn)

	_ach_badges_scroll = ScrollContainer.new()
	_ach_badges_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_pc_clean_scroll(_ach_badges_scroll)
	vb.add_child(_ach_badges_scroll)

	_ach_grid = GridContainer.new()
	_ach_grid.columns = 2
	_ach_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_grid.add_theme_constant_override("h_separation", 10)
	_ach_grid.add_theme_constant_override("v_separation", 10)
	_ach_badges_scroll.add_child(_ach_grid)

	_ach_endings_scroll = ScrollContainer.new()
	_ach_endings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_pc_clean_scroll(_ach_endings_scroll)
	_ach_endings_scroll.visible = false
	vb.add_child(_ach_endings_scroll)

	_ach_endings_list = VBoxContainer.new()
	_ach_endings_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_endings_list.add_theme_constant_override("separation", 10)
	_ach_endings_scroll.add_child(_ach_endings_list)


func _refresh_achievements_ui() -> void:
	if _ach_menu_btn != null:
		_ach_menu_btn.text = Loc.tf("ach_menu_btn_fmt", [
			AchievementManager.get_unlocked_count(),
			AchievementManager.get_total_count(),
			AchievementManager.get_unlocked_endings_count(),
			AchievementManager.get_total_endings_count(),
		])
	if _chapter_select_btn != null:
		_chapter_select_btn.visible = AchievementManager.has_completed_any_ending()
		_chapter_select_btn.text = Loc.tf("ach_chapter_btn_fmt", [
			AchievementManager.get_unlocked_chapters_count(),
			AchievementManager.get_total_chapters_count(),
		])
	if _ach_panel == null or _ach_grid == null:
		return
	var show_endings: bool = (_ach_tab_mode == "endings")
	if _ach_badges_scroll != null:
		_ach_badges_scroll.visible = not show_endings
	if _ach_endings_scroll != null:
		_ach_endings_scroll.visible = show_endings
	if _ach_tab_badges_btn != null:
		_ach_tab_badges_btn.text = Loc.tf("ach_tab_badges_fmt", [AchievementManager.get_unlocked_count(), AchievementManager.get_total_count()])
		_ach_tab_badges_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if not show_endings else Color(0.68, 0.72, 0.78, 0.88)
	if _ach_tab_endings_btn != null:
		_ach_tab_endings_btn.text = Loc.tf("ach_tab_endings_fmt", [AchievementManager.get_unlocked_endings_count(), AchievementManager.get_total_endings_count()])
		_ach_tab_endings_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if show_endings else Color(0.68, 0.72, 0.78, 0.88)
	_ach_stats_lbl.text = Loc.t("ach_stats_fmt") % [
		AchievementManager.get_unlocked_count(),
		AchievementManager.get_total_count(),
		AchievementManager.get_unlocked_endings_count(),
		AchievementManager.get_total_endings_count(),
		AchievementManager.format_play_time(),
		AchievementManager.run_mushrooms_collected,
	]
	if _ach_endings_list != null:
		for ec: Node in _ach_endings_list.get_children():
			ec.queue_free()
		for ed: Dictionary in AchievementManager.ENDING_DEFINITIONS:
			var eid: String = str(ed.get("id", ""))
			var e_done: bool = AchievementManager.is_ending_unlocked(eid)
			var accent: Color = ed.get("color", Color(0.92, 0.72, 0.28)) as Color
			var e_card: PanelContainer = PanelContainer.new()
			e_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var e_bg: Color = Color(0.11, 0.13, 0.12, 0.96) if e_done else Color(0.08, 0.09, 0.11, 0.90)
			var e_bd: Color = accent if e_done else Color(0.32, 0.35, 0.42, 0.65)
			e_card.add_theme_stylebox_override("panel", _make_box_style(e_bg, e_bd, 12, 2 if e_done else 1))
			_ach_endings_list.add_child(e_card)
			var em: MarginContainer = MarginContainer.new()
			em.add_theme_constant_override("margin_left", 14)
			em.add_theme_constant_override("margin_right", 14)
			em.add_theme_constant_override("margin_top", 10)
			em.add_theme_constant_override("margin_bottom", 10)
			e_card.add_child(em)
			var evb: VBoxContainer = VBoxContainer.new()
			evb.add_theme_constant_override("separation", 4)
			em.add_child(evb)
			var ehb: HBoxContainer = HBoxContainer.new()
			evb.add_child(ehb)
			var etag: Label = Label.new()
			etag.text = "%s  -  %s" % [str(ed.get("tag", "")), Loc.tr_story(str(ed.get("title", ""))) if e_done else Loc.t("ach_locked_ending_title")]
			etag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			etag.add_theme_font_size_override("font_size", 15)
			etag.add_theme_color_override("font_color", accent if e_done else Color(0.62, 0.66, 0.74))
			ehb.add_child(etag)
			var estat: Label = Label.new()
			estat.text = Loc.t("ach_status_unlocked") if e_done else Loc.t("ach_status_locked")
			estat.add_theme_font_size_override("font_size", 12)
			estat.add_theme_color_override("font_color", accent if e_done else Color(0.50, 0.54, 0.62))
			ehb.add_child(estat)
			var edesc: Label = Label.new()
			var can_show_hint: bool = AchievementManager.get_unlocked_endings_count() > 0
			edesc.text = Loc.tr_story(str(ed.get("desc", ""))) if e_done else (Loc.tf("ach_ending_hint_fmt", [Loc.tr_story(str(ed.get("hint", "")))]) if can_show_hint else Loc.t("ach_ending_hint_locked"))
			edesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			edesc.add_theme_font_size_override("font_size", 13)
			edesc.add_theme_color_override("font_color", Color(0.90, 0.92, 0.94) if e_done else Color(0.66, 0.70, 0.76))
			evb.add_child(edesc)
	for ch: Node in _ach_grid.get_children():
		ch.queue_free()
	for d: Dictionary in AchievementManager.DEFINITIONS:
		var aid: String = str(d.get("id", ""))
		var done: bool = AchievementManager.is_unlocked(aid)
		var item_card: PanelContainer = PanelContainer.new()
		item_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg_c: Color = Color(1.0, 1.0, 1.0, 0.08) if done else Color(0.05, 0.06, 0.08, 0.76)
		var bd_c: Color = Color(1.0, 1.0, 1.0, 0.40) if done else Color(1.0, 1.0, 1.0, 0.12)
		item_card.add_theme_stylebox_override("panel", _make_box_style(bg_c, bd_c, 10, 1))
		_ach_grid.add_child(item_card)
		var im: MarginContainer = MarginContainer.new()
		im.add_theme_constant_override("margin_left", 8)
		im.add_theme_constant_override("margin_right", 8)
		im.add_theme_constant_override("margin_top", 8)
		im.add_theme_constant_override("margin_bottom", 8)
		item_card.add_child(im)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		im.add_child(hb)
		var badge: TextureRect = TextureRect.new()
		badge.custom_minimum_size = Vector2(56, 56)
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.texture = AchievementManager.get_badge_atlas(int(d.get("col", 0)), int(d.get("row", 0)))
		badge.modulate = Color.WHITE if done else Color(0.35, 0.35, 0.38, 0.55)
		hb.add_child(badge)
		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(tvb)
		var is_secret_locked: bool = (not done) and bool(d.get("secret", false))
		var nm: Label = Label.new()
		nm.text = Loc.t("ach_secret_name") if is_secret_locked else (str(d.get("name", d.get("title", ""))) + (Loc.t("ach_badge_unlocked_suffix") if done else ""))
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if done else Color(0.66, 0.70, 0.75))
		tvb.add_child(nm)
		var ds: Label = Label.new()
		ds.text = Loc.t("ach_secret_desc") if is_secret_locked else Loc.tr_story(str(d.get("desc", "")))
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.add_theme_font_size_override("font_size", 11)
		ds.add_theme_color_override("font_color", Color(0.88, 0.88, 0.90) if done else Color(0.55, 0.58, 0.64))
		tvb.add_child(ds)


func _on_achievement_unlocked(ach_data: Dictionary) -> void:
	var already_visible: bool = (_ach_toast_panel != null and _ach_toast_panel.visible and _ach_toast_timer > 0.0)
	if not already_visible:
		AudioManager.play_sfx("res://assets/audio/sfx/seal_ritual_drone.ogg", -6.0, 0.08)
	if _ach_toast_panel == null:
		_ach_toast_panel = PanelContainer.new()
		_ach_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
		_ach_toast_panel.offset_left = -205.0
		_ach_toast_panel.offset_right = 205.0
		_ach_toast_panel.offset_top = 64.0
		_ach_toast_panel.offset_bottom = 136.0
		_ach_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ach_toast_panel.add_theme_stylebox_override("panel", _make_pc_glass_panel(Color(1.0, 1.0, 1.0, 0.34)))
		add_child(_ach_toast_panel)
		var tm: MarginContainer = MarginContainer.new()
		tm.add_theme_constant_override("margin_left", 10)
		tm.add_theme_constant_override("margin_right", 10)
		tm.add_theme_constant_override("margin_top", 8)
		tm.add_theme_constant_override("margin_bottom", 8)
		tm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ach_toast_panel.add_child(tm)
		var thb: HBoxContainer = HBoxContainer.new()
		thb.add_theme_constant_override("separation", 10)
		thb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tm.add_child(thb)
		_ach_toast_icon = TextureRect.new()
		_ach_toast_icon.custom_minimum_size = Vector2(52, 52)
		_ach_toast_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_ach_toast_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_ach_toast_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		thb.add_child(_ach_toast_icon)
		var tvb2: VBoxContainer = VBoxContainer.new()
		tvb2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		thb.add_child(tvb2)
		_ach_toast_title = Label.new()
		_ach_toast_title.add_theme_font_size_override("font_size", 14)
		_ach_toast_title.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
		_ach_toast_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tvb2.add_child(_ach_toast_title)
		_ach_toast_desc = Label.new()
		_ach_toast_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_ach_toast_desc.add_theme_font_size_override("font_size", 11)
		_ach_toast_desc.add_theme_color_override("font_color", Color(0.92, 0.92, 0.94))
		_ach_toast_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tvb2.add_child(_ach_toast_desc)
	_ach_toast_batch_count += 1
	_ach_toast_icon.texture = AchievementManager.get_badge_atlas(int(ach_data.get("col", 0)), int(ach_data.get("row", 0)))
	if _ach_toast_batch_count <= 1:
		_ach_toast_title.text = "ACHIEVEMENT UNLOCKED — %s" % str(ach_data.get("name", ""))
		_ach_toast_desc.text = str(ach_data.get("desc", ""))
	else:
		_ach_toast_title.text = "ACHIEVEMENT UNLOCKED (+%d)" % _ach_toast_batch_count
		_ach_toast_desc.text = "%s — cek menu Lencana untuk detail." % str(ach_data.get("name", ""))
	_ach_toast_panel.visible = true
	_ach_toast_timer = 4.6
	_refresh_achievements_ui()


func set_cutscene_subtitle(text: String) -> void:
	if _cutscene_sub_label == null:
		return
	var localized: String = Loc.tr_story(text)
	if _cutscene_sub_label.text == localized:
		return
	_cutscene_sub_label.text = localized
	if _cutscene_sub_tween != null and _cutscene_sub_tween.is_valid():
		_cutscene_sub_tween.kill()
	if text.is_empty():
		_cutscene_sub_label.modulate.a = 0.0
		if _cutscene_sub_bg != null:
			_cutscene_sub_bg.visible = false
			_cutscene_sub_bg.modulate.a = 0.0
		return
	_cutscene_sub_label.modulate.a = 1.0
	var target_node: Control = _cutscene_sub_bg if _cutscene_sub_bg != null else _cutscene_sub_label
	if _cutscene_sub_bg != null:
		_cutscene_sub_bg.visible = true
	target_node.modulate.a = 0.0
	_cutscene_sub_tween = create_tween()
	_cutscene_sub_tween.tween_property(target_node, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func show_cutscene_chat(sender: String, messages: Array) -> void:
	if _cutscene_chat_panel == null or _cutscene_chat_vbox == null:
		return
	_cutscene_chat_panel.visible = true
	_cutscene_chat_sender.text = "💬 " + sender
	for ch: Node in _cutscene_chat_vbox.get_children():
		ch.queue_free()
	for msg_item: Variant in messages:
		var bubble: PanelContainer = PanelContainer.new()
		bubble.add_theme_stylebox_override("panel", _make_box_style(Color(0.10, 0.20, 0.18, 0.95), Color(0.28, 0.62, 0.50, 0.65), 10, 1))
		var lbl: Label = Label.new()
		lbl.text = Loc.tr_story(str(msg_item))
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 0.96))
		bubble.add_child(lbl)
		_cutscene_chat_vbox.add_child(bubble)


func show_cutscene_choices(prompt_title: String, choices: Array) -> void:
	if _cutscene_choice_panel == null or _cutscene_choice_vbox == null:
		return
	_load_menu_fonts()
	_cutscene_choice_title.text = Loc.tr_story(prompt_title)
	for ch: Node in _cutscene_choice_vbox.get_children():
		ch.queue_free()
	var first_btn: Button = null
	for idx: int in range(choices.size()):
		var item: Dictionary = choices[idx] as Dictionary
		var c_id: String = str(item.get("id", ""))
		var c_label: String = Loc.tr_story(str(item.get("label", "")))
		var btn: Button = Button.new()
		btn.text = c_label
		btn.custom_minimum_size = Vector2(0, 48)
		btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.focus_mode = Control.FOCUS_ALL
		if _menu_font_body != null:
			btn.add_theme_font_override("font", _menu_font_body)
		btn.add_theme_font_size_override("font_size", 16)
		btn.add_theme_color_override("font_color", Color(0.90, 0.92, 0.95, 0.92))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
		btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
		btn.add_theme_color_override("font_pressed_color", Color(0.96, 0.97, 0.99, 1.0))
		var norm_sb: StyleBoxFlat = StyleBoxFlat.new()
		norm_sb.bg_color = Color(0.03, 0.038, 0.05, 0.62)
		norm_sb.border_width_left = 2
		norm_sb.border_width_bottom = 1
		norm_sb.border_color = Color(1.0, 1.0, 1.0, 0.22)
		norm_sb.content_margin_left = 18
		norm_sb.content_margin_right = 18
		var hov_sb: StyleBoxFlat = StyleBoxFlat.new()
		hov_sb.bg_color = Color(1.0, 1.0, 1.0, 0.10)
		hov_sb.border_width_left = 3
		hov_sb.border_width_bottom = 1
		hov_sb.border_color = Color(0.96, 0.97, 0.99, 0.88)
		hov_sb.content_margin_left = 18
		hov_sb.content_margin_right = 18
		var prs_sb: StyleBoxFlat = StyleBoxFlat.new()
		prs_sb.bg_color = Color(1.0, 1.0, 1.0, 0.18)
		prs_sb.border_width_left = 3
		prs_sb.border_width_bottom = 1
		prs_sb.border_color = Color(1.0, 1.0, 1.0, 0.98)
		prs_sb.content_margin_left = 18
		prs_sb.content_margin_right = 18
		btn.add_theme_stylebox_override("normal", norm_sb)
		btn.add_theme_stylebox_override("hover", hov_sb)
		btn.add_theme_stylebox_override("focus", hov_sb)
		btn.add_theme_stylebox_override("pressed", prs_sb)
		btn.pressed.connect(func() -> void:
			hide_cutscene_choices()
			cutscene_choice_selected.emit(c_id)
		)
		_cutscene_choice_vbox.add_child(btn)
		if first_btn == null:
			first_btn = btn
	_cutscene_choice_panel.visible = true
	if first_btn != null:
		first_btn.grab_focus()


func hide_cutscene_choices() -> void:
	if _cutscene_choice_panel != null:
		_cutscene_choice_panel.visible = false


func mark_intro_chat_unread() -> void:
	_has_unread_intro_chat = true


func _build_perf_overlay() -> void:
	_perf_label = Label.new()
	_perf_label.name = "PerfHUDLabel"
	_perf_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_perf_label.offset_left = 18
	_perf_label.offset_top = 128
	_perf_label.add_theme_font_size_override("font_size", 13)
	_perf_label.add_theme_color_override("font_color", Color(0.55, 0.96, 0.68, 0.92))
	_perf_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_perf_label.add_theme_constant_override("shadow_offset_x", 1)
	_perf_label.add_theme_constant_override("shadow_offset_y", 1)
	_perf_label.visible = false
	_perf_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_perf_label)


func _open_settings_panel() -> void:
	if _settings_panel == null:
		return
	_refresh_settings_ui()
	_settings_panel.visible = true


func _refresh_settings_ui() -> void:
	if _gfx_scale_slider != null:
		_gfx_scale_slider.set_value_no_signal(GameManager.gfx_render_scale)
	if _gfx_scale_lbl != null:
		_gfx_scale_lbl.text = "%d%%" % int(round(GameManager.gfx_render_scale * 100.0))
	if _gfx_grass_slider != null:
		_gfx_grass_slider.set_value_no_signal(GameManager.gfx_grass_distance)
	if _gfx_grass_lbl != null:
		_gfx_grass_lbl.text = "%.0f m" % GameManager.gfx_grass_distance
	if _gfx_shadow_chk != null:
		_gfx_shadow_chk.set_pressed_no_signal(GameManager.gfx_shadows_enabled)
	if _gfx_lowfx_chk != null:
		_gfx_lowfx_chk.set_pressed_no_signal(GameManager.gfx_low_fx)
	if _gfx_fps_chk != null:
		_gfx_fps_chk.set_pressed_no_signal(GameManager.gfx_show_fps)
	if _gfx_diegetic_chk != null:
		_gfx_diegetic_chk.set_pressed_no_signal(GameManager.diegetic_hud_enabled)
	if _sub_bg_chk != null:
		_sub_bg_chk.set_pressed_no_signal(GameManager.gfx_subtitle_bg)
	if _haptic_chk != null:
		_haptic_chk.set_pressed_no_signal(GameManager.haptic_enabled)
	if _qte_hc_chk != null:
		_qte_hc_chk.set_pressed_no_signal(GameManager.qte_high_contrast)
	if _sens_slider != null:
		_sens_slider.set_value_no_signal(GameManager.look_sensitivity)
	if _sens_val_lbl != null:
		_sens_val_lbl.text = "%d%%" % int(round((GameManager.look_sensitivity / 0.0032) * 100.0))
	if _touch_opacity_slider != null:
		_touch_opacity_slider.set_value_no_signal(GameManager.hud_touch_opacity)
	if _touch_opacity_lbl != null:
		_touch_opacity_lbl.text = "%d%%" % int(roundf(GameManager.hud_touch_opacity * 100.0))
	if _touch_left_chk != null:
		_touch_left_chk.set_pressed_no_signal(GameManager.hud_left_handed)
	_refresh_touch_scale_buttons()
	_refresh_shake_scale_buttons()
	_refresh_language_selector_ui()
	for pid: String in _gfx_preset_btns.keys():
		var btn: Button = _gfx_preset_btns[pid] as Button
		var active: bool = (GameManager.gfx_preset == pid)
		var bg: Color = Color(1.0, 1.0, 1.0, 0.16) if active else Color(0.05, 0.06, 0.08, 0.72)
		var bd: Color = Color(1.0, 1.0, 1.0, 0.68) if active else Color(1.0, 1.0, 1.0, 0.14)
		btn.add_theme_stylebox_override("normal", _make_box_style(bg, bd, 6, 1))
	for fps_val: int in _gfx_fps_btns.keys():
		var fbtn: Button = _gfx_fps_btns[fps_val] as Button
		var factive: bool = (GameManager.gfx_max_fps == fps_val)
		var fbg: Color = Color(1.0, 1.0, 1.0, 0.16) if factive else Color(0.05, 0.06, 0.08, 0.72)
		var fbd: Color = Color(1.0, 1.0, 1.0, 0.68) if factive else Color(1.0, 1.0, 1.0, 0.14)
		fbtn.add_theme_stylebox_override("normal", _make_box_style(fbg, fbd, 6, 1))
	if _aud_bgm_slider != null:
		_aud_bgm_slider.set_value_no_signal(GameManager.audio_bgm_vol)
	if _aud_bgm_lbl != null:
		_aud_bgm_lbl.text = "%d%%" % int(round(GameManager.audio_bgm_vol * 100.0))
	if _aud_sfx_slider != null:
		_aud_sfx_slider.set_value_no_signal(GameManager.audio_sfx_vol)
	if _aud_sfx_lbl != null:
		_aud_sfx_lbl.text = "%d%%" % int(round(GameManager.audio_sfx_vol * 100.0))
	if _aud_voice_slider != null:
		_aud_voice_slider.set_value_no_signal(GameManager.audio_voice_vol)
	if _aud_voice_lbl != null:
		_aud_voice_lbl.text = "%d%%" % int(round(GameManager.audio_voice_vol * 100.0))
	if _aud_footstep_slider != null:
		_aud_footstep_slider.set_value_no_signal(GameManager.audio_footstep_vol)
	if _aud_footstep_lbl != null:
		_aud_footstep_lbl.text = "%d%%" % int(round(GameManager.audio_footstep_vol * 100.0))
	var is_gfx_tab: bool = (_settings_tab_active == "grafis")
	var is_aud_tab: bool = (_settings_tab_active == "audio")
	if _gfx_tab_box != null:
		_gfx_tab_box.visible = is_gfx_tab
	if _audio_tab_box != null:
		_audio_tab_box.visible = is_aud_tab
	if _opt_touch_toggle_btn != null:
		var ctrl_name: String = Loc.t("opt_ctrl_touch") if GameManager.is_touch_mode() else (Loc.t("opt_ctrl_gamepad") if GameManager.gamepad_active else Loc.t("opt_ctrl_kbm"))
		_opt_touch_toggle_btn.text = Loc.tf("opt_control_mode", [ctrl_name])
	for pair: Array in [
		[_tab_gfx_btn, is_gfx_tab],
		[_tab_audio_btn, is_aud_tab],
		[_tab_ach_btn, false],
		[_tab_credits_btn, false],
	]:
		var tb: Button = pair[0] as Button
		var on_t: bool = bool(pair[1])
		if tb != null:
			if _menu_font_body != null:
				tb.add_theme_font_override("font", _menu_font_body)
			tb.add_theme_font_size_override("font_size", 16)
			var sb: StyleBoxFlat = StyleBoxFlat.new()
			sb.bg_color = Color(1.0, 1.0, 1.0, 0.07) if on_t else Color(0.0, 0.0, 0.0, 0.0)
			sb.border_width_bottom = 2 if on_t else 1
			sb.border_color = Color(1.0, 1.0, 1.0, 0.88) if on_t else Color(1.0, 1.0, 1.0, 0.14)
			tb.add_theme_stylebox_override("normal", sb)
			tb.add_theme_stylebox_override("hover", sb)
			tb.add_theme_stylebox_override("pressed", sb)
			tb.add_theme_stylebox_override("focus", sb)
			tb.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0) if on_t else Color(0.74, 0.77, 0.82, 0.82))


func _build_settings_panel() -> void:
	_settings_panel = Control.new()
	_settings_panel.name = "GraphicsSettingsPanel"
	_settings_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_panel.visible = false
	add_child(_settings_panel)

	_load_menu_fonts()
	_settings_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.62), 6.2))

	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.08
	card.anchor_right = 0.92
	card.anchor_top = 0.05
	card.anchor_bottom = 0.95
	card.offset_left = 0
	card.offset_right = 0
	card.offset_top = 0
	card.offset_bottom = 0
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	_settings_panel.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 12)
	margin.add_child(root_vb)

	# Clean PC-Style Header & 5 Sub-Menu Tabs (Grafis, Audio, Achievement, Credits, Debug)
	var title: Label = Label.new()
	_bind_loc(title, "opt_title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_title != null:
		title.add_theme_font_override("font", _menu_font_title)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80))
	root_vb.add_child(title)

	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.add_theme_constant_override("separation", 6)
	root_vb.add_child(tab_hb)

	_tab_gfx_btn = Button.new()
	_bind_loc(_tab_gfx_btn, "opt_tab_graphics")
	_tab_gfx_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_gfx_btn.custom_minimum_size = Vector2(0, 38)
	_tab_gfx_btn.add_theme_font_size_override("font_size", 13)
	_tab_gfx_btn.pressed.connect(func() -> void:
		_settings_tab_active = "grafis"
		_refresh_settings_ui()
	)
	tab_hb.add_child(_tab_gfx_btn)

	_tab_audio_btn = Button.new()
	_bind_loc(_tab_audio_btn, "opt_tab_audio")
	_tab_audio_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_audio_btn.custom_minimum_size = Vector2(0, 38)
	_tab_audio_btn.add_theme_font_size_override("font_size", 13)
	_tab_audio_btn.pressed.connect(func() -> void:
		_settings_tab_active = "audio"
		_refresh_settings_ui()
	)
	tab_hb.add_child(_tab_audio_btn)

	_tab_ach_btn = Button.new()
	_bind_loc(_tab_ach_btn, "opt_tab_achievements")
	_tab_ach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_ach_btn.custom_minimum_size = Vector2(0, 38)
	_tab_ach_btn.add_theme_font_size_override("font_size", 13)
	_tab_ach_btn.pressed.connect(func() -> void:
		_open_achievements_panel()
		if _ach_panel != null:
			_ach_panel.move_to_front()
	)
	tab_hb.add_child(_tab_ach_btn)

	_tab_credits_btn = Button.new()
	_bind_loc(_tab_credits_btn, "opt_tab_credits")
	_tab_credits_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_credits_btn.custom_minimum_size = Vector2(0, 38)
	_tab_credits_btn.add_theme_font_size_override("font_size", 13)
	_tab_credits_btn.pressed.connect(func() -> void:
		_open_credits_panel()
		if _credits_panel != null:
			_credits_panel.move_to_front()
	)
	tab_hb.add_child(_tab_credits_btn)

	# ScrollContainer aman untuk layar HP kecil
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_pc_clean_scroll(scroll)
	_apply_touch_scrollbar(scroll)
	root_vb.add_child(scroll)

	var scroll_wrap: VBoxContainer = VBoxContainer.new()
	scroll_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(scroll_wrap)

	# Sub-Menu 1: Grafis & Performa
	_gfx_tab_box = VBoxContainer.new()
	_gfx_tab_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gfx_tab_box.add_theme_constant_override("separation", 12)
	scroll_wrap.add_child(_gfx_tab_box)
	var content: VBoxContainer = _gfx_tab_box

	# 0) Pilihan Bahasa (Default: Otomatis mengikuti bahasa sistem, bisa diganti manual)
	var lang_lbl: Label = Label.new()
	_bind_loc(lang_lbl, "lang_section_title")
	lang_lbl.add_theme_font_size_override("font_size", 14)
	lang_lbl.add_theme_color_override("font_color", Color(0.96, 0.88, 0.68))
	content.add_child(lang_lbl)

	var lang_hb: HBoxContainer = HBoxContainer.new()
	lang_hb.add_theme_constant_override("separation", 8)
	content.add_child(lang_hb)
	_lang_btns.clear()
	var lang_choices: Array[Array] = [["auto", Loc.t("lang_auto")]]
	for l_item: Dictionary in Loc.SUPPORTED_LANGUAGES:
		lang_choices.append([str(l_item.get("code", "")), str(l_item.get("native_name", ""))])
	for lc: Array in lang_choices:
		var lcode: String = str(lc[0])
		var lbtn: Button = Button.new()
		lbtn.text = str(lc[1])
		lbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbtn.custom_minimum_size = Vector2(0, 40)
		lbtn.add_theme_font_size_override("font_size", 13)
		lbtn.pressed.connect(func() -> void:
			GameManager.set_language_mode(lcode, true)
		)
		_lang_btns[lcode] = lbtn
		lang_hb.add_child(lbtn)

	_lang_hint_lbl = Label.new()
	_lang_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lang_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lang_hint_lbl.add_theme_font_size_override("font_size", 11)
	_lang_hint_lbl.add_theme_color_override("font_color", Color(0.76, 0.80, 0.84))
	content.add_child(_lang_hint_lbl)

	var subtitle: Label = Label.new()
	_bind_loc(subtitle, "opt_gfx_subtitle")
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color(0.76, 0.80, 0.82))
	content.add_child(subtitle)

	# 1) Preset Cepat
	var p_lbl: Label = Label.new()
	_bind_loc(p_lbl, "opt_preset_title")
	p_lbl.add_theme_font_size_override("font_size", 14)
	content.add_child(p_lbl)

	var p_hb: HBoxContainer = HBoxContainer.new()
	p_hb.add_theme_constant_override("separation", 8)
	content.add_child(p_hb)
	for item: Array in [["hemat", "opt_preset_eco"], ["seimbang", "opt_preset_balanced"], ["tinggi", "opt_preset_high"]]:
		var pid: String = str(item[0])
		var pbtn: Button = Button.new()
		_bind_loc(pbtn, str(item[1]))
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(0, 42)
		pbtn.add_theme_font_size_override("font_size", 14)
		pbtn.pressed.connect(func() -> void:
			GameManager.apply_graphics_preset(pid, true)
			_refresh_settings_ui()
		)
		_gfx_preset_btns[pid] = pbtn
		p_hb.add_child(pbtn)

	# 2) Batas FPS (paling ampuh mencegah thermal throttling!)
	var f_lbl: Label = Label.new()
	_bind_loc(f_lbl, "opt_fps_title")
	f_lbl.add_theme_font_size_override("font_size", 14)
	content.add_child(f_lbl)

	var f_hb: HBoxContainer = HBoxContainer.new()
	f_hb.add_theme_constant_override("separation", 8)
	content.add_child(f_hb)
	for fv: int in [30, 45, 60]:
		var fbtn: Button = Button.new()
		fbtn.text = "%d FPS" % fv
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fbtn.custom_minimum_size = Vector2(0, 38)
		fbtn.add_theme_font_size_override("font_size", 14)
		fbtn.pressed.connect(func() -> void:
			GameManager.gfx_preset = "kustom"
			GameManager.gfx_max_fps = fv
			GameManager.quality_low = GameManager.gfx_low_fx or fv <= 45
			GameManager.apply_runtime_graphics()
			GameManager.save_graphics_settings()
			GameManager.graphics_settings_changed.emit()
			_refresh_settings_ui()
		)
		_gfx_fps_btns[fv] = fbtn
		f_hb.add_child(fbtn)

	# 3) Slider Skala Resolusi 3D
	var sc_hb: HBoxContainer = HBoxContainer.new()
	content.add_child(sc_hb)
	var sc_title: Label = Label.new()
	_bind_loc(sc_title, "opt_res_scale")
	sc_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_title.add_theme_font_size_override("font_size", 14)
	sc_hb.add_child(sc_title)
	_gfx_scale_lbl = Label.new()
	_gfx_scale_lbl.add_theme_font_size_override("font_size", 14)
	_gfx_scale_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	sc_hb.add_child(_gfx_scale_lbl)

	_gfx_scale_slider = HSlider.new()
	_gfx_scale_slider.min_value = 0.50
	_gfx_scale_slider.max_value = 1.00
	_gfx_scale_slider.step = 0.05
	_gfx_scale_slider.value_changed.connect(func(v: float) -> void:
		GameManager.gfx_preset = "kustom"
		GameManager.gfx_render_scale = v
		GameManager.apply_runtime_graphics()
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
		_refresh_settings_ui()
	)
	content.add_child(_gfx_scale_slider)

	# 4) Slider Jarak Rumput & Vegetasi Hutan
	var gr_hb: HBoxContainer = HBoxContainer.new()
	content.add_child(gr_hb)
	var gr_title: Label = Label.new()
	_bind_loc(gr_title, "opt_grass_dist")
	gr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gr_title.add_theme_font_size_override("font_size", 14)
	gr_hb.add_child(gr_title)
	_gfx_grass_lbl = Label.new()
	_gfx_grass_lbl.add_theme_font_size_override("font_size", 14)
	_gfx_grass_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	gr_hb.add_child(_gfx_grass_lbl)

	_gfx_grass_slider = HSlider.new()
	_gfx_grass_slider.min_value = 8.0
	_gfx_grass_slider.max_value = 22.0
	_gfx_grass_slider.step = 1.0
	_gfx_grass_slider.value_changed.connect(func(v: float) -> void:
		GameManager.gfx_preset = "kustom"
		GameManager.gfx_grass_distance = v
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
		_refresh_settings_ui()
	)
	content.add_child(_gfx_grass_slider)

	# 5) Toggle Bayangan Real-Time
	_gfx_shadow_chk = CheckButton.new()
	_bind_loc(_gfx_shadow_chk, "opt_shadows")
	_gfx_shadow_chk.add_theme_font_size_override("font_size", 13)
	_gfx_shadow_chk.toggled.connect(func(on: bool) -> void:
		GameManager.gfx_preset = "kustom"
		GameManager.gfx_shadows_enabled = on
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
		_refresh_settings_ui()
	)
	content.add_child(_gfx_shadow_chk)

	# 6) Toggle Mode Hemat Efek / Anti-Panas
	_gfx_lowfx_chk = CheckButton.new()
	_bind_loc(_gfx_lowfx_chk, "opt_low_fx")
	_gfx_lowfx_chk.add_theme_font_size_override("font_size", 13)
	_gfx_lowfx_chk.toggled.connect(func(on: bool) -> void:
		GameManager.gfx_preset = "kustom"
		GameManager.gfx_low_fx = on
		GameManager.quality_low = on or GameManager.gfx_max_fps <= 45
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
		_refresh_settings_ui()
	)
	content.add_child(_gfx_lowfx_chk)

	# 7) Toggle Monitor FPS & Memori
	_gfx_fps_chk = CheckButton.new()
	_bind_loc(_gfx_fps_chk, "opt_show_fps")
	_gfx_fps_chk.add_theme_font_size_override("font_size", 13)
	_gfx_fps_chk.toggled.connect(func(on: bool) -> void:
		GameManager.gfx_show_fps = on
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
	)
	content.add_child(_gfx_fps_chk)

	# 8) Toggle HUD Diegetic (Minimalis & Auto-Fade)
	_gfx_diegetic_chk = CheckButton.new()
	_bind_loc(_gfx_diegetic_chk, "opt_diegetic_hud")
	_gfx_diegetic_chk.add_theme_font_size_override("font_size", 13)
	_gfx_diegetic_chk.toggled.connect(func(on: bool) -> void:
		GameManager.diegetic_hud_enabled = on
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
	)
	content.add_child(_gfx_diegetic_chk)

	# 8b) Ukuran Subtitle Cutscene (Kecil / Normal / Besar)
	var sub_hdr: Label = Label.new()
	_bind_loc(sub_hdr, "opt_sub_size_title")
	sub_hdr.add_theme_font_size_override("font_size", 14)
	sub_hdr.add_theme_color_override("font_color", Color(0.92, 0.90, 0.84))
	content.add_child(sub_hdr)

	var sub_row: HBoxContainer = HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 8)
	content.add_child(sub_row)
	_sub_size_btns.clear()
	var sub_keys: Array[String] = ["opt_size_small", "opt_size_normal", "opt_size_large"]
	for s_idx: int in range(sub_keys.size()):
		var sbtn: Button = Button.new()
		_bind_loc(sbtn, sub_keys[s_idx])
		sbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sbtn.custom_minimum_size = Vector2(0, 38)
		sbtn.add_theme_font_size_override("font_size", 14)
		var chosen_sz: int = s_idx
		sbtn.pressed.connect(func() -> void:
			GameManager.gfx_subtitle_size = chosen_sz
			GameManager.save_graphics_settings()
			GameManager.graphics_settings_changed.emit()
			_apply_subtitle_size_style()
		)
		sub_row.add_child(sbtn)
		_sub_size_btns.append(sbtn)

	_sub_bg_chk = CheckButton.new()
	_bind_loc(_sub_bg_chk, "opt_sub_bg")
	_sub_bg_chk.add_theme_font_size_override("font_size", 13)
	_sub_bg_chk.toggled.connect(func(on: bool) -> void:
		GameManager.gfx_subtitle_bg = on
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
		_apply_subtitle_size_style()
	)
	content.add_child(_sub_bg_chk)

	# 8b) Getar Haptik & Guncangan Kamera (Aksesibilitas & Game Feel Mobile)
	_haptic_chk = CheckButton.new()
	_bind_loc(_haptic_chk, "opt_haptic")
	_haptic_chk.add_theme_font_size_override("font_size", 13)
	_haptic_chk.toggled.connect(func(on: bool) -> void:
		GameManager.haptic_enabled = on
		GameManager.save_graphics_settings()
		if on:
			GameManager.trigger_haptic(35, 0.6)
	)
	content.add_child(_haptic_chk)

	_qte_hc_chk = CheckButton.new()
	_bind_loc(_qte_hc_chk, "opt_qte_hc")
	_qte_hc_chk.add_theme_font_size_override("font_size", 13)
	_qte_hc_chk.toggled.connect(func(on: bool) -> void:
		GameManager.qte_high_contrast = on
		GameManager.save_graphics_settings()
		_apply_qte_contrast_style()
	)
	content.add_child(_qte_hc_chk)

	var sens_row: HBoxContainer = HBoxContainer.new()
	sens_row.add_theme_constant_override("separation", 10)
	content.add_child(sens_row)
	var sens_lbl: Label = Label.new()
	_bind_loc(sens_lbl, "opt_cam_sens")
	sens_lbl.custom_minimum_size = Vector2(150, 0)
	sens_lbl.add_theme_font_size_override("font_size", 13)
	sens_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.84))
	sens_row.add_child(sens_lbl)
	_sens_slider = HSlider.new()
	_sens_slider.min_value = 0.0014
	_sens_slider.max_value = 0.0064
	_sens_slider.step = 0.0002
	_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sens_slider.value = GameManager.look_sensitivity
	_sens_slider.value_changed.connect(func(val: float) -> void:
		GameManager.look_sensitivity = val
		GameManager.save_graphics_settings()
		if _sens_val_lbl != null:
			_sens_val_lbl.text = "%d%%" % int(round((val / 0.0032) * 100.0))
	)
	sens_row.add_child(_sens_slider)
	_sens_val_lbl = Label.new()
	_sens_val_lbl.custom_minimum_size = Vector2(52, 0)
	_sens_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_sens_val_lbl.add_theme_font_size_override("font_size", 13)
	_sens_val_lbl.add_theme_color_override("font_color", Color(0.96, 0.88, 0.68))
	_sens_val_lbl.text = "%d%%" % int(round((GameManager.look_sensitivity / 0.0032) * 100.0))
	sens_row.add_child(_sens_val_lbl)

	var shake_hdr: Label = Label.new()
	_bind_loc(shake_hdr, "opt_shake_title")
	shake_hdr.add_theme_font_size_override("font_size", 14)
	shake_hdr.add_theme_color_override("font_color", Color(0.92, 0.90, 0.84))
	content.add_child(shake_hdr)

	var shake_row: HBoxContainer = HBoxContainer.new()
	shake_row.add_theme_constant_override("separation", 8)
	content.add_child(shake_row)
	_shake_scale_btns.clear()
	var shake_keys: Array[String] = ["opt_shake_off", "opt_shake_med", "opt_shake_full"]
	var shake_vals: Array[float] = [0.0, 0.5, 1.0]
	for sk_idx: int in range(shake_keys.size()):
		var skbtn: Button = Button.new()
		_bind_loc(skbtn, shake_keys[sk_idx])
		skbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		skbtn.custom_minimum_size = Vector2(0, 38)
		skbtn.add_theme_font_size_override("font_size", 14)
		var chosen_scale: float = shake_vals[sk_idx]
		skbtn.pressed.connect(func() -> void:
			GameManager.camera_shake_scale = chosen_scale
			GameManager.save_graphics_settings()
			_refresh_shake_scale_buttons()
		)
		shake_row.add_child(skbtn)
		_shake_scale_btns.append(skbtn)

	# 8c) Mode Kontrol (Sentuh Android / Keyboard & Mouse / Gamepad Bluetooth)
	_opt_touch_toggle_btn = _make_menu_button("Mode Kontrol: %s" % ("Sentuh Android" if GameManager.is_touch_mode() else ("Gamepad Bluetooth" if GameManager.gamepad_active else "Keyboard & Mouse")), false)
	_opt_touch_toggle_btn.custom_minimum_size = Vector2(0, 42)
	_opt_touch_toggle_btn.pressed.connect(func() -> void:
		GameManager.gamepad_active = false
		GameManager.force_touch_controls = not GameManager.force_touch_controls
		_refresh_settings_ui()
	)
	content.add_child(_opt_touch_toggle_btn)

	# 8d) Mode Kamera (First Person / Third Person RE4 Remake)
	_opt_camera_mode_btn = _make_menu_button("Mode Kamera: %s" % ("Third Person (RE4)" if GameManager.third_person_camera else "First Person"), false)
	_opt_camera_mode_btn.custom_minimum_size = Vector2(0, 42)
	_opt_camera_mode_btn.pressed.connect(func() -> void:
		GameManager.toggle_third_person_camera()
		_refresh_settings_ui()
	)
	content.add_child(_opt_camera_mode_btn)

	# 8e) Renderer Android (GLES3 Stabil / Vulkan Eksperimental) + Konfirmasi & Auto-Rollback
	var cur_ren_label: String = "Vulkan" if GameManager.is_active_vulkan_renderer() else "GLES3 (Stabil)"
	_opt_renderer_btn = _make_menu_button("Renderer Android: %s" % cur_ren_label, false)
	_opt_renderer_btn.custom_minimum_size = Vector2(0, 42)
	_opt_renderer_btn.pressed.connect(func() -> void:
		var next_id: String = "gl_compatibility" if GameManager.is_active_vulkan_renderer() else "mobile"
		_show_renderer_confirm_modal(next_id)
	)
	content.add_child(_opt_renderer_btn)
	if GameManager.vulkan_rollback_notice:
		call_deferred("_show_vulkan_rollback_notice")

	# 8d) Kustomisasi HUD Sentuh (Ukuran, Transparansi, & Mode Kidal)
	var touch_hdr: Label = Label.new()
	_bind_loc(touch_hdr, "opt_touch_size_title")
	touch_hdr.add_theme_font_size_override("font_size", 14)
	touch_hdr.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
	content.add_child(touch_hdr)

	var touch_sz_row: HBoxContainer = HBoxContainer.new()
	touch_sz_row.add_theme_constant_override("separation", 8)
	content.add_child(touch_sz_row)
	_touch_scale_btns.clear()
	var t_scales: Array[float] = [0.85, 1.0, 1.20]
	var t_keys: Array[String] = ["opt_touch_small", "opt_touch_normal", "opt_touch_large"]
	for t_idx: int in range(t_scales.size()):
		var tbtn: Button = Button.new()
		_bind_loc(tbtn, t_keys[t_idx])
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(0, 38)
		tbtn.add_theme_font_size_override("font_size", 13)
		var chosen_ts: float = t_scales[t_idx]
		tbtn.pressed.connect(func() -> void:
			GameManager.hud_touch_scale = chosen_ts
			GameManager.save_graphics_settings()
			GameManager.graphics_settings_changed.emit()
			_refresh_touch_scale_buttons()
		)
		touch_sz_row.add_child(tbtn)
		_touch_scale_btns.append(tbtn)

	var op_row: HBoxContainer = HBoxContainer.new()
	op_row.add_theme_constant_override("separation", 10)
	content.add_child(op_row)
	var op_lbl_title: Label = Label.new()
	_bind_loc(op_lbl_title, "opt_touch_opacity")
	op_lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	op_lbl_title.add_theme_font_size_override("font_size", 13)
	op_lbl_title.add_theme_color_override("font_color", Color(0.88, 0.90, 0.94))
	op_row.add_child(op_lbl_title)
	_touch_opacity_lbl = Label.new()
	_touch_opacity_lbl.text = "%d%%" % int(roundf(GameManager.hud_touch_opacity * 100.0))
	_touch_opacity_lbl.add_theme_font_size_override("font_size", 13)
	_touch_opacity_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	op_row.add_child(_touch_opacity_lbl)

	_touch_opacity_slider = HSlider.new()
	_touch_opacity_slider.min_value = 0.40
	_touch_opacity_slider.max_value = 1.00
	_touch_opacity_slider.step = 0.05
	_touch_opacity_slider.value = GameManager.hud_touch_opacity
	_touch_opacity_slider.value_changed.connect(func(v: float) -> void:
		GameManager.hud_touch_opacity = clampf(v, 0.40, 1.00)
		if _touch_opacity_lbl != null:
			_touch_opacity_lbl.text = "%d%%" % int(roundf(GameManager.hud_touch_opacity * 100.0))
		GameManager.save_graphics_settings()
		_apply_touch_hud_customization()
	)
	content.add_child(_touch_opacity_slider)

	_touch_left_chk = CheckButton.new()
	_bind_loc(_touch_left_chk, "opt_left_handed")
	_touch_left_chk.add_theme_font_size_override("font_size", 13)
	_touch_left_chk.toggled.connect(func(on: bool) -> void:
		GameManager.hud_left_handed = on
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
	)
	content.add_child(_touch_left_chk)

	var reset_hud_btn: Button = _make_menu_button(Loc.t("opt_reset_hud"), false)
	_bind_loc(reset_hud_btn, "opt_reset_hud")
	reset_hud_btn.custom_minimum_size = Vector2(0, 36)
	reset_hud_btn.pressed.connect(func() -> void:
		GameManager.hud_touch_scale = 1.0
		GameManager.hud_touch_opacity = 0.85
		GameManager.hud_left_handed = false
		GameManager.save_graphics_settings()
		GameManager.graphics_settings_changed.emit()
		_refresh_settings_ui()
	)
	content.add_child(reset_hud_btn)

	# 9) Tombol Benchmark Performa Otomatis (selalu paling bawah di tab Grafis)
	var bench_btn: Button = Button.new()
	_bind_loc(bench_btn, "opt_benchmark")
	bench_btn.custom_minimum_size = Vector2(0, 44)
	bench_btn.add_theme_font_size_override("font_size", 14)
	bench_btn.add_theme_stylebox_override("normal", _make_box_style(Color(1.0, 1.0, 1.0, 0.10), Color(1.0, 1.0, 1.0, 0.32), 6, 1))
	bench_btn.add_theme_stylebox_override("hover", _make_box_style(Color(1.0, 1.0, 1.0, 0.18), Color(1.0, 1.0, 1.0, 0.68), 6, 1))
	bench_btn.add_theme_color_override("font_color", Color(0.92, 0.98, 1.0))
	bench_btn.pressed.connect(func() -> void:
		if _settings_panel != null:
			_settings_panel.visible = false
		benchmark_requested.emit()
	)
	content.add_child(bench_btn)

	# Sub-Menu 2: Audio & Volume (BGM, SFX, Dialog)
	_audio_tab_box = VBoxContainer.new()
	_audio_tab_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_audio_tab_box.add_theme_constant_override("separation", 14)
	_audio_tab_box.visible = false
	scroll_wrap.add_child(_audio_tab_box)

	var aud_note: Label = Label.new()
	_bind_loc(aud_note, "opt_audio_note")
	aud_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aud_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aud_note.add_theme_font_size_override("font_size", 12)
	aud_note.add_theme_color_override("font_color", Color(0.76, 0.80, 0.82))
	_audio_tab_box.add_child(aud_note)

	# Slider BGM / Musik & Ambience
	var bgm_hb: HBoxContainer = HBoxContainer.new()
	_audio_tab_box.add_child(bgm_hb)
	var bgm_t: Label = Label.new()
	_bind_loc(bgm_t, "opt_audio_bgm")
	bgm_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bgm_t.add_theme_font_size_override("font_size", 14)
	bgm_hb.add_child(bgm_t)
	_aud_bgm_lbl = Label.new()
	_aud_bgm_lbl.add_theme_font_size_override("font_size", 14)
	_aud_bgm_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	bgm_hb.add_child(_aud_bgm_lbl)

	_aud_bgm_slider = HSlider.new()
	_aud_bgm_slider.min_value = 0.0
	_aud_bgm_slider.max_value = 1.0
	_aud_bgm_slider.step = 0.05
	_aud_bgm_slider.value_changed.connect(func(v: float) -> void:
		GameManager.audio_bgm_vol = v
		AudioManager.apply_audio_volumes()
		GameManager.save_graphics_settings()
		_refresh_settings_ui()
	)
	_audio_tab_box.add_child(_aud_bgm_slider)

	# Slider SFX / Efek Suara
	var sfx_hb: HBoxContainer = HBoxContainer.new()
	_audio_tab_box.add_child(sfx_hb)
	var sfx_t: Label = Label.new()
	_bind_loc(sfx_t, "opt_audio_sfx")
	sfx_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sfx_t.add_theme_font_size_override("font_size", 14)
	sfx_hb.add_child(sfx_t)
	_aud_sfx_lbl = Label.new()
	_aud_sfx_lbl.add_theme_font_size_override("font_size", 14)
	_aud_sfx_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	sfx_hb.add_child(_aud_sfx_lbl)

	_aud_sfx_slider = HSlider.new()
	_aud_sfx_slider.min_value = 0.0
	_aud_sfx_slider.max_value = 1.0
	_aud_sfx_slider.step = 0.05
	_aud_sfx_slider.value_changed.connect(func(v: float) -> void:
		GameManager.audio_sfx_vol = v
		GameManager.save_graphics_settings()
		_refresh_settings_ui()
	)
	_audio_tab_box.add_child(_aud_sfx_slider)

	# Slider Dialog / Voice Line
	var voc_hb: HBoxContainer = HBoxContainer.new()
	_audio_tab_box.add_child(voc_hb)
	var voc_t: Label = Label.new()
	_bind_loc(voc_t, "opt_audio_voice")
	voc_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	voc_t.add_theme_font_size_override("font_size", 14)
	voc_hb.add_child(voc_t)
	_aud_voice_lbl = Label.new()
	_aud_voice_lbl.add_theme_font_size_override("font_size", 14)
	_aud_voice_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	voc_hb.add_child(_aud_voice_lbl)

	_aud_voice_slider = HSlider.new()
	_aud_voice_slider.min_value = 0.0
	_aud_voice_slider.max_value = 1.0
	_aud_voice_slider.step = 0.05
	_aud_voice_slider.value_changed.connect(func(v: float) -> void:
		GameManager.audio_voice_vol = v
		AudioManager.apply_audio_volumes()
		GameManager.save_graphics_settings()
		_refresh_settings_ui()
	)
	_audio_tab_box.add_child(_aud_voice_slider)

	# Slider Suara Langkah (default sangat pelan agar tidak mengganggu)
	var step_hb: HBoxContainer = HBoxContainer.new()
	_audio_tab_box.add_child(step_hb)
	var step_t: Label = Label.new()
	_bind_loc(step_t, "opt_audio_footstep")
	step_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	step_t.add_theme_font_size_override("font_size", 14)
	step_hb.add_child(step_t)
	_aud_footstep_lbl = Label.new()
	_aud_footstep_lbl.add_theme_font_size_override("font_size", 14)
	_aud_footstep_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	step_hb.add_child(_aud_footstep_lbl)

	_aud_footstep_slider = HSlider.new()
	_aud_footstep_slider.min_value = 0.0
	_aud_footstep_slider.max_value = 1.0
	_aud_footstep_slider.step = 0.05
	_aud_footstep_slider.value_changed.connect(func(v: float) -> void:
		GameManager.audio_footstep_vol = v
		GameManager.save_graphics_settings()
		_refresh_settings_ui()
	)
	_audio_tab_box.add_child(_aud_footstep_slider)

	var reset_aud_btn: Button = _make_menu_button(Loc.t("opt_audio_reset"), false)
	_bind_loc(reset_aud_btn, "opt_audio_reset")
	reset_aud_btn.pressed.connect(func() -> void:
		GameManager.audio_bgm_vol = 0.65
		GameManager.audio_sfx_vol = 0.75
		GameManager.audio_voice_vol = 1.00
		GameManager.audio_footstep_vol = 0.15
		AudioManager.apply_audio_volumes()
		GameManager.save_graphics_settings()
		_refresh_settings_ui()
	)
	_audio_tab_box.add_child(reset_aud_btn)

	var close_btn: Button = _make_menu_button(Loc.t("opt_save_close"), true)
	_bind_loc(close_btn, "opt_save_close")
	close_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_btn.pressed.connect(func() -> void:
		GameManager.save_graphics_settings()
		_settings_panel.visible = false
	)
	root_vb.add_child(close_btn)
	_refresh_settings_ui()


func _open_credits_panel() -> void:
	if _credits_panel == null:
		return
	if _credits_scroll != null:
		_credits_scroll.scroll_vertical = 0
	_credits_panel.visible = true
	_credits_panel.move_to_front()


func _add_credits_section_header(parent: VBoxContainer, text_str: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = text_str
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.88, 0.91, 0.95))
	parent.add_child(lbl)


func _add_credits_entry(parent: VBoxContainer, creator: String, detail: String) -> void:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _make_box_style(Color(0.085, 0.092, 0.105, 0.90), Color(0.45, 0.38, 0.30, 0.42), 8, 1))
	parent.add_child(card)

	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 12)
	pad.add_theme_constant_override("margin_right", 12)
	pad.add_theme_constant_override("margin_top", 8)
	pad.add_theme_constant_override("margin_bottom", 8)
	card.add_child(pad)

	var vb_e: VBoxContainer = VBoxContainer.new()
	vb_e.add_theme_constant_override("separation", 2)
	pad.add_child(vb_e)

	var name_lbl: Label = Label.new()
	name_lbl.text = creator
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.add_theme_color_override("font_color", Color(0.96, 0.93, 0.87))
	vb_e.add_child(name_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = detail
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.78, 0.80))
	vb_e.add_child(desc_lbl)


func _build_credits_panel() -> void:
	_credits_panel = Control.new()
	_credits_panel.name = "CreditsPanel"
	_credits_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_panel.visible = false
	add_child(_credits_panel)

	_credits_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.64), 6.2))

	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.12
	card.anchor_right = 0.88
	card.anchor_top = 0.05
	card.anchor_bottom = 0.895
	card.offset_left = 0
	card.offset_right = 0
	card.offset_top = 0
	card.offset_bottom = 0
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	_credits_panel.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	margin.add_child(root_vb)

	var title: Label = Label.new()
	_bind_loc(title, "credits_title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	root_vb.add_child(title)

	_credits_scroll = ScrollContainer.new()
	_credits_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_pc_clean_scroll(_credits_scroll)
	_apply_touch_scrollbar(_credits_scroll)
	root_vb.add_child(_credits_scroll)

	var content: VBoxContainer = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	_credits_scroll.add_child(content)

	# 1. Paling Atas: Kreator & Pengembang Utama (Fazri & Nabila)
	var hero_card: PanelContainer = PanelContainer.new()
	hero_card.add_theme_stylebox_override("panel", _make_box_style(Color(1.0, 1.0, 1.0, 0.06), Color(1.0, 1.0, 1.0, 0.24), 8, 1))
	content.add_child(hero_card)

	var hero_pad: MarginContainer = MarginContainer.new()
	hero_pad.add_theme_constant_override("margin_left", 14)
	hero_pad.add_theme_constant_override("margin_right", 14)
	hero_pad.add_theme_constant_override("margin_top", 12)
	hero_pad.add_theme_constant_override("margin_bottom", 12)
	hero_card.add_child(hero_pad)

	var hero_vb: VBoxContainer = VBoxContainer.new()
	hero_vb.add_theme_constant_override("separation", 4)
	hero_pad.add_child(hero_vb)

	var hero_tag: Label = Label.new()
	_bind_loc(hero_tag, "credits_creator_tag")
	hero_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_tag.add_theme_font_size_override("font_size", 11)
	hero_tag.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88))
	hero_vb.add_child(hero_tag)

	var hero_names: Label = Label.new()
	hero_names.text = "Fazri & Nabila"
	hero_names.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_names.add_theme_font_size_override("font_size", 22)
	hero_names.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	hero_vb.add_child(hero_names)

	var hero_sub: Label = Label.new()
	hero_sub.text = "FaNa Interactive — Game Design, Programming, Story & Direction"
	hero_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_sub.add_theme_font_size_override("font_size", 12)
	hero_sub.add_theme_color_override("font_color", Color(0.86, 0.82, 0.74))
	hero_vb.add_child(hero_sub)

	# 2. Pemilik Aset 3D (.GLB) & Animasi
	var _cred_hdr_3d: Label = Label.new()
	_bind_loc(_cred_hdr_3d, "credits_sec_3d")
	_cred_hdr_3d.add_theme_font_size_override("font_size", 12)
	_cred_hdr_3d.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))
	content.add_child(_cred_hdr_3d)
	_add_credits_entry(content, "zhuoyi0904", "Standing Man (standing_man.glb — karakter utama Bima) · Sketchfab (CC-BY-4.0)")
	_add_credits_entry(content, "MaX3Dd", "Lumberjack Axe Low-poly (axe.glb — kapak) · Sketchfab Standard")
	_add_credits_entry(content, "Brandon Baldwin (Fecalmancer)", "Flashlight (flashlight.glb — senter) · Sketchfab (CC-BY-4.0)")
	_add_credits_entry(content, "fawnswing", "Handphone Xiaomi Redmi Note 11 (handphone.glb — ponsel) · Sketchfab (CC-BY-4.0)")
	_add_credits_entry(content, "Hamza Sajid (00amza)", "Citizen NPC Pack (npc_pak_hendra.glb, npc_sari.glb, npc_jaka.glb, npc_pak_darma.glb) · Sketchfab")
	_add_credits_entry(content, "Regulator (@A2555)", "Creepy Monster (creepy_monster.glb — Penunggu Wono Peteng) · Sketchfab")
	_add_credits_entry(content, "Adobe Mixamo", "Character Rigging & Animations (animasi Bima cutscene, NPC, & Monster)")
	_add_credits_entry(content, "FaNa Interactive (Fazri & Nabila)", "Custom 3D Environment & Props (.glb) — genset, fuel_jerrycan, bima_backpack, radio_ht, darma_logbook, archive_bookshelf, serta aset Stasiun Loko Ch 4 & Kantor Pusat Ch 5 (Blender)")

	# 3. Aset Audio Gratis (CC0 / Open-Licensed)
	var _cred_hdr_aud: Label = Label.new()
	_bind_loc(_cred_hdr_aud, "credits_sec_audio")
	_cred_hdr_aud.add_theme_font_size_override("font_size", 12)
	_cred_hdr_aud.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))
	content.add_child(_cred_hdr_aud)
	_add_credits_entry(content, "Ted Kerr (Wolfgang_)", "Crickets Ambient Noise - loopable (suara jangkrik malam) · CC0")
	_add_credits_entry(content, "LokiF", "Swamp Environment Audio (suasana malam rawa & hutan) · CC0")
	_add_credits_entry(content, "rubberduck", "80 CC0 Creature SFX (clicking, shriek, growl monster) · CC0")
	_add_credits_entry(content, "trazzz123", "CC0 Deep Monster Roar (raungan sub-bass monster) · CC0")
	_add_credits_entry(content, "Ogrebane", "Monster Sound Effects 2 (eraman & geraman buas) · CC0")
	_add_credits_entry(content, "psychhead_", "Horror Hit Soundpack 1 (impact & stinger jumpscare) · CC0")
	_add_credits_entry(content, "Bidgee (Wikimedia Commons)", "Thunder.ogg (suara petir realistis — Darwin, Australia) · CC-BY-3.0")
	_add_credits_entry(content, "Mysid (Wikimedia Commons)", "Tonitrus.ogg (suara guntur menggelegar) · Public Domain")

	# 4. Engine & Teknologi
	var _cred_hdr_eng: Label = Label.new()
	_bind_loc(_cred_hdr_eng, "credits_sec_engine")
	_cred_hdr_eng.add_theme_font_size_override("font_size", 12)
	_cred_hdr_eng.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))
	content.add_child(_cred_hdr_eng)
	_add_credits_entry(content, "Godot Engine 4.8", "GL Compatibility / OpenGL ES 3.0 Renderer")

	var close_btn: Button = _make_menu_button(Loc.t("credits_close"), true)
	_bind_loc(close_btn, "credits_close")
	close_btn.name = "CreditsCloseBtn"
	close_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_btn.custom_minimum_size = Vector2(0, 44)
	close_btn.pressed.connect(func() -> void: _credits_panel.visible = false)
	root_vb.add_child(close_btn)


func _build_qte_overlay() -> void:
	_qte_overlay = Control.new()
	_qte_overlay.name = "TouchQTEOverlay"
	_qte_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_qte_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_qte_overlay.visible = false
	add_child(_qte_overlay)

	_qte_btn = Button.new()
	_qte_btn.custom_minimum_size = Vector2(142, 142)
	_qte_btn.size = Vector2(142, 142)
	_qte_btn.pivot_offset = Vector2(71, 71)
	_qte_btn.text = "EVADE!"
	_qte_btn.add_theme_font_size_override("font_size", 18)
	_qte_btn.add_theme_color_override("font_color", Color(1.0, 0.97, 0.85))
	_qte_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.55, 0.14, 0.08, 0.92), Color(1.0, 0.82, 0.28, 1.0), Color(1.0, 0.45, 0.12, 0.65), 71, 4, 18))
	_qte_btn.add_theme_stylebox_override("hover", _make_glow_circle_style(Color(0.70, 0.22, 0.10, 0.96), Color(1.0, 0.92, 0.42, 1.0), Color(1.0, 0.60, 0.20, 0.80), 71, 4, 22))
	_qte_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.20, 0.58, 0.24, 0.96), Color(0.65, 1.0, 0.65, 1.0), Color(0.35, 1.0, 0.45, 0.70), 71, 4, 16))
	_qte_btn.pressed.connect(_on_qte_btn_pressed)
	_qte_overlay.add_child(_qte_btn)
	_apply_qte_contrast_style()

	_qte_prompt_lbl = Label.new()
	_qte_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_qte_prompt_lbl.add_theme_font_size_override("font_size", 18)
	_qte_prompt_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56))
	_qte_prompt_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	_qte_prompt_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_qte_prompt_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_qte_prompt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_qte_overlay.add_child(_qte_prompt_lbl)

	_qte_ring_bar = ProgressBar.new()
	_qte_ring_bar.min_value = 0.0
	_qte_ring_bar.max_value = 100.0
	_qte_ring_bar.value = 100.0
	_qte_ring_bar.show_percentage = false
	_qte_ring_bar.custom_minimum_size = Vector2(160, 12)
	_qte_ring_bar.size = Vector2(160, 12)
	_qte_ring_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_qte_overlay.add_child(_qte_ring_bar)

	_qte_feedback_lbl = Label.new()
	_qte_feedback_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_qte_feedback_lbl.offset_left = -260
	_qte_feedback_lbl.offset_right = 260
	_qte_feedback_lbl.offset_top = 128
	_qte_feedback_lbl.offset_bottom = 176
	_qte_feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_qte_feedback_lbl.add_theme_font_size_override("font_size", 22)
	_qte_feedback_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	_qte_feedback_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_qte_feedback_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_qte_feedback_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_qte_feedback_lbl.visible = false
	add_child(_qte_feedback_lbl)


func _on_bestiary_unlocked(_entry_id: String) -> void:
	_phone_app_unread["bestiary"] = int(_phone_app_unread.get("bestiary", 0)) + 1
	_phone_unread_alert = true
	_update_phone_home_badges()
	if _phone_panel != null and _phone_panel.visible and _phone_active_app == "bestiary":
		_populate_phone_app("bestiary")


func _apply_qte_contrast_style() -> void:
	if _qte_btn == null:
		return
	if GameManager.qte_high_contrast:
		_qte_btn.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05))
		_qte_btn.add_theme_font_size_override("font_size", 20)
		_qte_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(1.0, 0.92, 0.14, 0.98), Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 0.96, 0.35, 0.90), 71, 6, 24))
		_qte_btn.add_theme_stylebox_override("hover", _make_glow_circle_style(Color(1.0, 0.97, 0.38, 1.0), Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 0.55, 0.95), 71, 6, 26))
		_qte_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.22, 0.92, 0.44, 0.98), Color(1.0, 1.0, 1.0, 1.0), Color(0.35, 1.0, 0.55, 0.85), 71, 6, 18))
	else:
		_qte_btn.add_theme_color_override("font_color", Color(1.0, 0.97, 0.85))
		_qte_btn.add_theme_font_size_override("font_size", 18)
		_qte_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.55, 0.14, 0.08, 0.92), Color(1.0, 0.82, 0.28, 1.0), Color(1.0, 0.45, 0.12, 0.65), 71, 4, 18))
		_qte_btn.add_theme_stylebox_override("hover", _make_glow_circle_style(Color(0.70, 0.22, 0.10, 0.96), Color(1.0, 0.92, 0.42, 1.0), Color(1.0, 0.60, 0.20, 0.80), 71, 4, 22))
		_qte_btn.add_theme_stylebox_override("pressed", _make_glow_circle_style(Color(0.20, 0.58, 0.24, 0.96), Color(0.65, 1.0, 0.65, 1.0), Color(0.35, 1.0, 0.45, 0.70), 71, 4, 16))


func show_qte_prompt(prompt_text: String, norm_pos: Vector2, duration: float, btn_label: String = "SENTUH!\nEVADE") -> void:
	if _qte_overlay == null:
		return
	_apply_qte_contrast_style()
	var vp: Vector2 = get_viewport_rect().size
	var cx: float = clampf(norm_pos.x * vp.x, 96.0, maxf(96.0, vp.x - 96.0))
	var cy: float = clampf(norm_pos.y * vp.y, 110.0, maxf(110.0, vp.y - 130.0))
	_qte_btn.position = Vector2(cx - 71.0, cy - 71.0)
	_qte_btn.text = btn_label
	_qte_prompt_lbl.text = prompt_text
	_qte_prompt_lbl.size = Vector2(300.0, 32.0)
	_qte_prompt_lbl.position = Vector2(cx - 150.0, cy - 110.0)
	_qte_ring_bar.position = Vector2(cx - 80.0, cy + 80.0)
	_qte_ring_bar.value = 100.0
	_qte_duration = maxf(0.5, duration)
	_qte_time_left = _qte_duration
	_qte_active = true
	_qte_overlay.visible = true
	if not GameManager.is_touch_mode():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func hide_qte_prompt() -> void:
	_qte_active = false
	if _qte_overlay != null:
		_qte_overlay.visible = false


func show_qte_feedback(success: bool, msg: String) -> void:
	hide_qte_prompt()
	if _qte_feedback_lbl == null:
		return
	_qte_feedback_lbl.text = msg
	_qte_feedback_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.55) if success else Color(1.0, 0.35, 0.30))
	_qte_feedback_lbl.visible = true
	_qte_feedback_timer = 1.65


func _on_qte_btn_pressed() -> void:
	if not _qte_active:
		return
	hide_qte_prompt()
	qte_tapped.emit()


func _build_loading_overlay() -> void:
	_loading_overlay = Control.new()
	_loading_overlay.name = "AssetPreloadOverlay"
	_loading_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_loading_overlay.visible = false
	add_child(_loading_overlay)

	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.024, 0.03, 0.98)
	_loading_overlay.add_child(bg)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.add_child(center)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.custom_minimum_size = Vector2(280, 0)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	center.add_child(vb)

	var title: Label = Label.new()
	title.text = "WONO PETENG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_pc_title(title, 26)
	vb.add_child(title)
	vb.add_child(_make_pc_hairline(160.0))

	_loading_bar = ProgressBar.new()
	_loading_bar.min_value = 0.0
	_loading_bar.max_value = 100.0
	_loading_bar.value = 0.0
	_loading_bar.show_percentage = false
	_loading_bar.custom_minimum_size = Vector2(260, 3)
	_loading_bar.add_theme_stylebox_override("background", _make_box_style(Color(0.12, 0.13, 0.15, 0.78), Color(0, 0, 0, 0), 2, 0))
	_loading_bar.add_theme_stylebox_override("fill", _make_box_style(Color(0.94, 0.96, 1.0, 0.95), Color(0, 0, 0, 0), 2, 0))
	vb.add_child(_loading_bar)

	_loading_status_lbl = Label.new()
	_bind_loc(_loading_status_lbl, "common_loading")
	_loading_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_body != null:
		_loading_status_lbl.add_theme_font_override("font", _menu_font_body)
	_loading_status_lbl.add_theme_font_size_override("font_size", 14)
	_loading_status_lbl.add_theme_color_override("font_color", Color(0.76, 0.74, 0.70, 0.88))
	vb.add_child(_loading_status_lbl)


func _preload_and_run(on_done: Callable) -> void:
	if _is_preloading:
		return
	if not _preloaded_assets.is_empty():
		on_done.call()
		return
	_is_preloading = true
	if _loading_overlay != null:
		_loading_overlay.visible = true
		_loading_bar.value = 0.0
		_loading_status_lbl.text = Loc.t("common_loading")

	var paths: Array[String] = [
		"res://assets/models/standing_man.glb",
		"res://assets/models/standing_man_0.jpg",
		"res://assets/models/standing_man_1.png",
		"res://assets/models/standing_man_2.jpg",
		"res://assets/models/standing_man_3.png",
		"res://assets/models/standing_man_4.jpg",
		"res://assets/models/standing_man_5.png",
		"res://assets/models/standing_man_6.jpg",
		"res://assets/models/standing_man_7.jpg",
		"res://assets/models/standing_man_8.jpg",
		"res://assets/models/standing_man_9.png",
		"res://assets/models/standing_man_10.jpg",
		"res://assets/models/standing_man_cutscene.glb",
		"res://assets/models/equipment/flashlight.glb",
		"res://assets/models/equipment/axe.glb",
		"res://assets/models/equipment/handphone.glb",
		"res://assets/models/npcs/npc_pak_hendra.glb",
		"res://assets/models/npcs/npc_sari.glb",
		"res://assets/models/npcs/npc_jaka.glb",
		"res://assets/models/npcs/npc_pak_darma.glb",
		"res://assets/models/creepy_monster.glb",
	]
	var total: int = paths.size()
	for i: int in range(total):
		var p: String = paths[i]
		if _loading_status_lbl != null:
			_loading_status_lbl.text = "Memuat..."
		if _loading_bar != null:
			_loading_bar.value = (float(i) / float(total)) * 88.0
		await get_tree().process_frame
		if ResourceLoader.exists(p):
			var res: Resource = ResourceLoader.load(p)
			if res != null:
				_preloaded_assets.append(res)

	# GPU VRAM & Shader Prewarm nyata di depan kamera aktif (tertutup layar loading hitam)
	# Memaksa GLES3 mengunggah seluruh tekstur & mengompilasi shader senter/kapak/tangan/HP + SpotLight sebelum gameplay!
	if _loading_status_lbl != null:
		_loading_status_lbl.text = "Menyiapkan..."
	if _loading_bar != null:
		_loading_bar.value = 92.0
	await _gpu_prewarm_equipment_in_frustum()

	if _loading_bar != null:
		_loading_bar.value = 100.0
	if _loading_status_lbl != null:
		_loading_status_lbl.text = "Memasuki Wono Peteng..."
	await get_tree().process_frame
	if _loading_overlay != null:
		_loading_overlay.visible = false
	_is_preloading = false
	on_done.call()


func _force_visible_all_layers(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.layers = 3
		mi.extra_cull_margin = 16.0
		mi.visible = true
	for ch: Node in node.get_children():
		_force_visible_all_layers(ch)


func _gpu_prewarm_equipment_in_frustum() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null or not is_instance_valid(cam):
		return
	var stage: Node3D = Node3D.new()
	stage.name = "GpuEquipmentPrewarmStage"
	stage.position = Vector3(0.0, 0.0, -2.4)
	cam.add_child(stage)

	# SpotLight + OmniLight mini agar GLES3 juga mengompilasi varian shader cahaya senter
	var spot: SpotLight3D = SpotLight3D.new()
	spot.position = Vector3(0.0, 0.2, 1.4)
	spot.light_energy = 0.05
	spot.spot_range = 8.0
	spot.spot_angle = 40.0
	spot.shadow_enabled = GameManager.gfx_shadows_enabled and not GameManager.quality_low
	stage.add_child(spot)

	var omni: OmniLight3D = OmniLight3D.new()
	omni.position = Vector3(0.3, 0.15, 0.6)
	omni.light_energy = 0.04
	omni.omni_range = 6.0
	omni.shadow_enabled = false
	stage.add_child(omni)

	var prewarm_glbs: Array[String] = [
		"res://assets/models/equipment/flashlight.glb",
		"res://assets/models/equipment/axe.glb",
		"res://assets/models/equipment/handphone.glb",
		"res://assets/models/standing_man.glb",
	]
	var x_offsets: Array[float] = [-0.6, -0.2, 0.2, 0.6]
	for idx: int in range(prewarm_glbs.size()):
		var glb_p: String = prewarm_glbs[idx]
		if ResourceLoader.exists(glb_p):
			var ps: PackedScene = ResourceLoader.load(glb_p) as PackedScene
			if ps != null:
				var inst: Node = ps.instantiate()
				if inst is Node3D:
					var n3: Node3D = inst as Node3D
					n3.position = Vector3(x_offsets[idx], -0.2, 0.0)
					n3.scale = Vector3(0.008, 0.008, 0.008) if glb_p.contains("flashlight") else Vector3(0.28, 0.28, 0.28)
					_force_visible_all_layers(n3)
					stage.add_child(n3)
				else:
					inst.queue_free()

	# Render 4 frame penuh di balik layar hitam loading agar GPU selesai upload VRAM & compile shader
	for _f: int in range(4):
		if not is_inside_tree():
			break
		await get_tree().process_frame

	if is_instance_valid(stage):
		stage.queue_free()


func _build_runner_controls_overlay() -> void:
	_runner_controls_overlay = Control.new()
	_runner_controls_overlay.name = "Ch4RunnerControlsOverlay"
	_runner_controls_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_runner_controls_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_runner_controls_overlay.visible = false
	add_child(_runner_controls_overlay)

	# Panel indikator jalur aman & progres pelarian di atas-tengah (non-blocking)
	var hud_card: PanelContainer = PanelContainer.new()
	hud_card.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hud_card.offset_left = -220
	hud_card.offset_right = 220
	hud_card.offset_top = 72
	hud_card.offset_bottom = 178
	hud_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_card.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.04, 0.05, 0.78), Color(0.36, 0.34, 0.32, 0.65), 8, 1))
	_runner_controls_overlay.add_child(hud_card)

	var hud_vb: VBoxContainer = VBoxContainer.new()
	hud_vb.add_theme_constant_override("separation", 5)
	hud_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_card.add_child(hud_vb)

	var lanes_row: HBoxContainer = HBoxContainer.new()
	lanes_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lanes_row.add_theme_constant_override("separation", 10)
	lanes_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_vb.add_child(lanes_row)

	_runner_lane_pills.clear()
	_runner_lane_lbls.clear()
	var lane_names: Array[String] = ["KIRI", "TENGAH", "KANAN"]
	for i: int in range(3):
		var pill: PanelContainer = PanelContainer.new()
		pill.custom_minimum_size = Vector2(124, 30)
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.08, 0.09, 0.80), Color(0.34, 0.34, 0.36, 0.65), 6, 1))
		var plbl: Label = Label.new()
		plbl.text = lane_names[i]
		plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		plbl.add_theme_font_size_override("font_size", 13)
		plbl.add_theme_color_override("font_color", Color(0.92, 0.98, 0.92))
		plbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(plbl)
		lanes_row.add_child(pill)
		_runner_lane_pills.append(pill)
		_runner_lane_lbls.append(plbl)

	_runner_hint_lbl = Label.new()
	_runner_hint_lbl.text = "TETAP LARI KE STASIUN LORI!"
	_runner_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_runner_hint_lbl.add_theme_font_size_override("font_size", 14)
	_runner_hint_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58))
	_runner_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_vb.add_child(_runner_hint_lbl)

	_runner_progress_bar = ProgressBar.new()
	_runner_progress_bar.min_value = 0.0
	_runner_progress_bar.max_value = 100.0
	_runner_progress_bar.value = 0.0
	_runner_progress_bar.show_percentage = false
	_runner_progress_bar.custom_minimum_size = Vector2(0, 8)
	_runner_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_vb.add_child(_runner_progress_bar)

	var ctrl_hint_lbl: Label = Label.new()
	ctrl_hint_lbl.text = "Swipe Layar · Tombol · WASD / Panah / Space"
	ctrl_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctrl_hint_lbl.add_theme_font_size_override("font_size", 11)
	ctrl_hint_lbl.add_theme_color_override("font_color", Color(0.80, 0.84, 0.88, 0.88))
	ctrl_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_vb.add_child(ctrl_hint_lbl)

	# Kiri-bawah: Tombol GESER KIRI & GESER KANAN (button_down agar responsif seketika)
	var left_box: HBoxContainer = HBoxContainer.new()
	left_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_box.offset_left = 28
	left_box.offset_right = 282
	left_box.offset_top = -114
	left_box.offset_bottom = -20
	left_box.add_theme_constant_override("separation", 18)
	left_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_runner_controls_overlay.add_child(left_box)

	var btn_l: Button = _make_runner_btn("◀ KIRI")
	btn_l.button_down.connect(func() -> void: runner_action.emit("left"))
	left_box.add_child(btn_l)

	var btn_r: Button = _make_runner_btn("KANAN ▶")
	btn_r.button_down.connect(func() -> void: runner_action.emit("right"))
	left_box.add_child(btn_r)

	# Kanan-bawah: Tombol LOMPAT & MERUNDUK/SLIDE
	var right_box: VBoxContainer = VBoxContainer.new()
	right_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_box.offset_left = -162
	right_box.offset_right = -24
	right_box.offset_top = -206
	right_box.offset_bottom = -20
	right_box.add_theme_constant_override("separation", 14)
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_runner_controls_overlay.add_child(right_box)

	var btn_up: Button = _make_runner_btn("▲ LOMPAT")
	btn_up.button_down.connect(func() -> void: runner_action.emit("jump"))
	right_box.add_child(btn_up)

	var btn_dn: Button = _make_runner_btn("▼ SLIDE")
	btn_dn.button_down.connect(func() -> void: runner_action.emit("duck"))
	right_box.add_child(btn_dn)


func _make_runner_btn(lbl: String) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(118, 84)
	b.focus_mode = Control.FOCUS_NONE
	b.text = lbl
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color(0.90, 0.88, 0.84))
	b.add_theme_stylebox_override("normal", _make_box_style(Color(0.06, 0.06, 0.07, 0.76), Color(0.44, 0.42, 0.38, 0.72), 10, 1))
	b.add_theme_stylebox_override("hover", _make_box_style(Color(0.14, 0.13, 0.12, 0.86), Color(0.72, 0.66, 0.56, 0.88), 10, 2))
	b.add_theme_stylebox_override("pressed", _make_box_style(Color(0.24, 0.12, 0.10, 0.92), Color(0.86, 0.34, 0.28, 0.95), 10, 2))
	return b


func update_runner_hud(current_lane: int, progress: float, safe_lanes: Array, action_hint: String) -> void:
	if _runner_lane_pills.size() < 3:
		return
	var lane_names: Array[String] = ["KIRI", "TENGAH", "KANAN"]
	for i: int in range(3):
		var is_safe: bool = safe_lanes.has(i)
		var is_cur: bool = (i == current_lane)
		var bg: Color = Color(0.12, 0.12, 0.13, 0.86) if is_safe else Color(0.22, 0.07, 0.07, 0.86)
		var border: Color = Color(0.88, 0.82, 0.70, 0.95) if is_cur else (Color(0.38, 0.38, 0.40, 0.70) if is_safe else Color(0.68, 0.20, 0.18, 0.82))
		var bw: int = 2 if is_cur else 1
		_runner_lane_pills[i].add_theme_stylebox_override("panel", _make_box_style(bg, border, 6, bw))
		_runner_lane_lbls[i].text = ("▸ " + lane_names[i]) if is_cur else lane_names[i]
		_runner_lane_lbls[i].add_theme_color_override("font_color", Color(0.96, 0.94, 0.88) if is_cur else (Color(0.76, 0.76, 0.74) if is_safe else Color(0.88, 0.54, 0.50)))
	if _runner_hint_lbl != null:
		_runner_hint_lbl.text = action_hint
		if action_hint.contains("QTE") or action_hint.contains("SENTUH") or action_hint.contains("DOBRAK"):
			_runner_hint_lbl.add_theme_color_override("font_color", Color(0.94, 0.36, 0.30))
		else:
			_runner_hint_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	if _runner_progress_bar != null:
		_runner_progress_bar.value = clampf(progress * 100.0, 0.0, 100.0)


func _build_game_over_panel() -> void:
	_load_menu_fonts()
	_game_over_panel = Control.new()
	_game_over_panel.name = "GameOverOverlay"
	_game_over_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over_panel.visible = false
	add_child(_game_over_panel)

	# Full-screen crimson frosted-glass blur backdrop (matches Main Menu & Pause Menu)
	var blur_bg: ColorRect = ColorRect.new()
	blur_bg.name = "GameOverBlurBackdrop"
	blur_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur_bg.color = Color(0.055, 0.012, 0.014, 0.84)
	if ResourceLoader.exists("res://shaders/pause_blur.gdshader"):
		var b_sh: Shader = ResourceLoader.load("res://shaders/pause_blur.gdshader") as Shader
		if b_sh != null:
			var b_mat: ShaderMaterial = ShaderMaterial.new()
			b_mat.shader = b_sh
			b_mat.set_shader_parameter("blur_radius", 6.5)
			b_mat.set_shader_parameter("tint_color", Color(0.06, 0.010, 0.012, 0.70))
			blur_bg.material = b_mat
	_game_over_panel.add_child(blur_bg)

	var center_wrap: VBoxContainer = VBoxContainer.new()
	center_wrap.anchor_left = 0.16
	center_wrap.anchor_right = 0.84
	center_wrap.anchor_top = 0.16
	center_wrap.anchor_bottom = 0.84
	center_wrap.offset_left = 0
	center_wrap.offset_right = 0
	center_wrap.offset_top = 0
	center_wrap.offset_bottom = 0
	center_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	center_wrap.add_theme_constant_override("separation", 10)
	_game_over_panel.add_child(center_wrap)

	_game_over_title_lbl = Label.new()
	_bind_loc(_game_over_title_lbl, "gameover_title")
	_game_over_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_over_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _menu_font_title != null:
		_game_over_title_lbl.add_theme_font_override("font", _menu_font_title)
	_game_over_title_lbl.add_theme_font_size_override("font_size", 34)
	_game_over_title_lbl.add_theme_color_override("font_color", Color(0.92, 0.24, 0.20, 0.98))
	_game_over_title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.005, 0.005, 0.96))
	_game_over_title_lbl.add_theme_constant_override("outline_size", 7)
	center_wrap.add_child(_game_over_title_lbl)

	var divider: ColorRect = ColorRect.new()
	divider.custom_minimum_size = Vector2(180, 1)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	divider.color = Color(0.84, 0.24, 0.20, 0.72)
	center_wrap.add_child(divider)

	_game_over_reason_lbl = Label.new()
	_bind_loc(_game_over_reason_lbl, "gameover_default_reason")
	_game_over_reason_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_over_reason_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_game_over_reason_lbl.custom_minimum_size = Vector2(460, 0)
	if _menu_font_body != null:
		_game_over_reason_lbl.add_theme_font_override("font", _menu_font_body)
	_game_over_reason_lbl.add_theme_font_size_override("font_size", 17)
	_game_over_reason_lbl.add_theme_color_override("font_color", Color(0.88, 0.84, 0.80, 0.94))
	_game_over_reason_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.01, 0.01, 0.92))
	_game_over_reason_lbl.add_theme_constant_override("outline_size", 4)
	center_wrap.add_child(_game_over_reason_lbl)

	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	center_wrap.add_child(spacer)

	var retry_btn: Button = _make_clean_text_menu_button(Loc.t("gameover_retry"), 21, true)
	_bind_loc(retry_btn, "gameover_retry")
	retry_btn.custom_minimum_size = Vector2(240, 34)
	retry_btn.pressed.connect(func() -> void:
		hide_game_over()
		game_over_retry_requested.emit()
	)
	center_wrap.add_child(retry_btn)

	var menu_btn: Button = _make_clean_text_menu_button(Loc.t("pause_main_menu"), 19, false)
	_bind_loc(menu_btn, "pause_main_menu")
	menu_btn.custom_minimum_size = Vector2(240, 32)
	menu_btn.pressed.connect(func() -> void:
		hide_game_over()
		GameManager.return_to_main_menu()
	)
	center_wrap.add_child(menu_btn)


func show_game_over(title_text: String, reason_text: String) -> void:
	if _game_over_panel == null:
		return
	set_runner_controls_visible(false)
	hide_qte_prompt()
	set_cutscene_active(false)
	_game_over_title_lbl.text = title_text
	_game_over_reason_lbl.text = reason_text
	_game_over_panel.modulate.a = 0.0
	_game_over_panel.visible = true
	var tw: Tween = create_tween()
	tw.tween_property(_game_over_panel, "modulate:a", 1.0, 0.45)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func hide_game_over() -> void:
	if _game_over_panel != null:
		_game_over_panel.visible = false


func set_runner_controls_visible(vis: bool) -> void:
	_runner_controls_enabled = vis
	if _runner_controls_overlay != null:
		_runner_controls_overlay.visible = vis and (GameManager.state == GameManager.GameState.PLAYING)
	if _cutscene_sub_bg != null:
		_cutscene_sub_bg.offset_left = 290 if vis else 42
		_cutscene_sub_bg.offset_right = -196 if vis else -42


func _build_update_panel() -> void:
	_update_panel = Control.new()
	_update_panel.name = "UpdatePatchPanel"
	_update_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_update_panel.visible = false
	add_child(_update_panel)

	_update_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.64), 6.0))

	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -265
	card.offset_right = 265
	card.offset_top = -175
	card.offset_bottom = 175
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	_update_panel.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var title: Label = Label.new()
	_bind_loc(title, "update_title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.62, 0.95, 0.72))
	vb.add_child(title)

	_update_ver_lbl = Label.new()
	_update_ver_lbl.text = Loc.tf("update_active_ver", [PatchLoader.get_display_version()])
	_update_ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_update_ver_lbl.add_theme_font_size_override("font_size", 13)
	_update_ver_lbl.add_theme_color_override("font_color", Color(0.84, 0.88, 0.90))
	vb.add_child(_update_ver_lbl)

	_update_status_lbl = Label.new()
	_bind_loc(_update_status_lbl, "update_idle_status")
	_update_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_update_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_update_status_lbl.add_theme_font_size_override("font_size", 14)
	_update_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	vb.add_child(_update_status_lbl)

	_update_notes_lbl = Label.new()
	_update_notes_lbl.text = ""
	_update_notes_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_update_notes_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_update_notes_lbl.add_theme_font_size_override("font_size", 12)
	_update_notes_lbl.add_theme_color_override("font_color", Color(0.74, 0.80, 0.84))
	_update_notes_lbl.visible = false
	vb.add_child(_update_notes_lbl)

	_update_progress_bar = ProgressBar.new()
	_update_progress_bar.min_value = 0.0
	_update_progress_bar.max_value = 100.0
	_update_progress_bar.value = 0.0
	_update_progress_bar.custom_minimum_size = Vector2(0, 20)
	_update_progress_bar.visible = false
	vb.add_child(_update_progress_bar)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vb.add_child(btn_row)

	_update_action_btn = _make_menu_button(Loc.t("update_btn_check"), true)
	_bind_loc(_update_action_btn, "update_btn_check")
	_update_action_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_update_action_btn.pressed.connect(_on_update_action_pressed)
	btn_row.add_child(_update_action_btn)

	_update_recheck_btn = _make_menu_button(Loc.t("update_btn_recheck"), false)
	_bind_loc(_update_recheck_btn, "update_btn_recheck")
	_update_recheck_btn.custom_minimum_size = Vector2(115, 44)
	_update_recheck_btn.visible = false
	_update_recheck_btn.pressed.connect(func() -> void:
		if not PatchLoader.is_busy():
			_update_progress_bar.visible = false
			PatchLoader.check_for_updates()
	)
	btn_row.add_child(_update_recheck_btn)

	var close_btn: Button = _make_menu_button("Tutup", false)
	close_btn.pressed.connect(func() -> void:
		if not PatchLoader.is_busy():
			_update_panel.visible = false
	)
	vb.add_child(close_btn)


func _start_auto_update_check_after_splash() -> void:
	if _auto_update_checked:
		return
	_auto_update_checked = true
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree() or GameManager.state != GameManager.GameState.MAIN_MENU:
		return
	if PatchLoader.is_busy():
		return
	_auto_update_in_progress = true
	if _update_menu_btn != null:
		_update_menu_btn.text = "%s · %s · Mengecek Update..." % [PatchLoader.get_display_version(), GameManager.get_renderer_short_label()]
	PatchLoader.check_for_updates()


func _open_update_panel() -> void:
	if _update_panel == null:
		return
	_auto_update_in_progress = false
	_update_ver_lbl.text = "Versi aktif: %s" % PatchLoader.get_display_version()
	_update_notes_lbl.visible = false
	_update_progress_bar.visible = false
	_update_action_mode = "check"
	_update_action_btn.text = "Memeriksa..."
	_update_action_btn.disabled = true
	_update_recheck_btn.visible = false
	_update_panel.visible = true
	_update_panel.move_to_front()
	if not PatchLoader.is_busy():
		PatchLoader.check_for_updates()


func _on_update_action_pressed() -> void:
	if PatchLoader.is_busy():
		return
	match _update_action_mode:
		"download_pck":
			_update_action_btn.disabled = true
			_update_action_btn.text = "Mengunduh..."
			_update_progress_bar.value = 0.0
			_update_progress_bar.visible = true
			PatchLoader.download_latest_patch()
		"download_apk":
			PatchLoader.open_apk_download()
		"restart":
			get_tree().quit()
		_:
			_update_action_btn.disabled = true
			_update_action_btn.text = "Memeriksa..."
			PatchLoader.check_for_updates()


func _on_patch_status_changed(state: String, message: String) -> void:
	if _update_status_lbl == null:
		return
	_update_status_lbl.text = message
	if state == "error":
		if _auto_update_in_progress:
			_auto_update_in_progress = false
			if _update_menu_btn != null:
				_update_menu_btn.text = _format_menu_version_text()
		_update_action_mode = "check"
		_update_action_btn.disabled = false
		_update_action_btn.text = "Coba Cek Lagi"
		_update_recheck_btn.visible = false
		_update_progress_bar.visible = false


func _on_patch_check_finished(has_update: bool, apk_required: bool, remote_ver: String, notes: String) -> void:
	if _update_action_btn == null:
		return
	var was_auto: bool = _auto_update_in_progress
	_auto_update_in_progress = false
	if _update_ver_lbl != null:
		_update_ver_lbl.text = "Versi aktif: %s" % PatchLoader.get_display_version()
	if not notes.is_empty():
		_update_notes_lbl.text = "Catatan: %s" % notes
		_update_notes_lbl.visible = true
	else:
		_update_notes_lbl.visible = false
	if not has_update:
		_update_action_mode = "check"
		_update_action_btn.disabled = false
		_update_action_btn.text = "Cek Ulang"
		_update_recheck_btn.visible = false
		if _update_menu_btn != null:
			_update_menu_btn.text = _format_menu_version_text()
	elif apk_required:
		_update_action_mode = "download_apk"
		_update_action_btn.disabled = false
		_update_action_btn.text = "Unduh APK v%s" % remote_ver
		_update_recheck_btn.visible = true
		if _update_menu_btn != null:
			_update_menu_btn.text = "Update APK Tersedia (v%s)" % remote_ver
	else:
		_update_action_mode = "download_pck"
		_update_action_btn.disabled = false
		_update_action_btn.text = "Unduh Patch v%s (.pck)" % remote_ver
		_update_recheck_btn.visible = true
		if _update_menu_btn != null:
			_update_menu_btn.text = "Update Patch Tersedia (v%s)" % remote_ver
	if was_auto and has_update and GameManager.state == GameManager.GameState.MAIN_MENU and not _is_preloading:
		var other_modal_open: bool = (is_instance_valid(_difficulty_panel) and _difficulty_panel.visible) or (is_instance_valid(_save_slot_panel) and _save_slot_panel.visible) or (is_instance_valid(_debug_popup_panel) and _debug_popup_panel.visible)
		if not other_modal_open and _update_panel != null:
			_update_progress_bar.visible = false
			_update_panel.visible = true
			_update_panel.move_to_front()


func _on_patch_download_progress(downloaded_bytes: int, total_bytes: int) -> void:
	if _update_progress_bar == null:
		return
	var eff_total: int = total_bytes if total_bytes > 0 else PatchLoader.remote_pck_size
	if eff_total > 0:
		var pct: float = clampf(float(downloaded_bytes) * 100.0 / float(eff_total), 0.0, 100.0)
		_update_progress_bar.value = pct
		_update_status_lbl.text = "Mengunduh patch... %d%% (%d / %d KB)" % [int(pct), int(downloaded_bytes / 1024), int(eff_total / 1024)]
	else:
		_update_status_lbl.text = "Mengunduh patch... %d KB" % int(downloaded_bytes / 1024)


func _on_patch_ready(new_version: String) -> void:
	if _update_action_btn == null:
		return
	_update_progress_bar.value = 100.0
	_update_action_mode = "restart"
	_update_action_btn.disabled = false
	_update_action_btn.text = "Tutup Game (Lalu Buka Ulang)"
	_update_recheck_btn.visible = false
	if _update_menu_btn != null:
		_update_menu_btn.text = "Patch v%s Siap (Restart Game)" % new_version


func _build_difficulty_panel() -> void:
	_load_menu_fonts()
	_difficulty_panel = Control.new()
	_difficulty_panel.name = "DifficultySelectPanel"
	_difficulty_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_difficulty_panel.visible = false
	add_child(_difficulty_panel)

	_difficulty_panel.add_child(_make_frosted_backdrop(Color(0.012, 0.016, 0.022, 0.72), 6.5))

	# Tata letak bersih selaras Main Menu & Pause Menu (tanpa kotak kartu besar)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.anchor_left = 0.20
	vb.anchor_right = 0.80
	vb.anchor_top = 0.09
	vb.anchor_bottom = 0.91
	vb.offset_left = 0
	vb.offset_right = 0
	vb.offset_top = 0
	vb.offset_bottom = 0
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	_difficulty_panel.add_child(vb)

	var title_lbl: Label = Label.new()
	_bind_loc(title_lbl, "diff_title")
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_title != null:
		title_lbl.add_theme_font_override("font", _menu_font_title)
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.96))
	title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03, 0.90))
	title_lbl.add_theme_constant_override("outline_size", 5)
	vb.add_child(title_lbl)

	var rule_wrap: CenterContainer = CenterContainer.new()
	rule_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(rule_wrap)
	var rule_line: ColorRect = ColorRect.new()
	rule_line.custom_minimum_size = Vector2(180, 1)
	rule_line.color = Color(1.0, 1.0, 1.0, 0.22)
	rule_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_wrap.add_child(rule_line)

	var sub_lbl: Label = Label.new()
	_bind_loc(sub_lbl, "diff_subtitle")
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.82, 0.88))
	vb.add_child(sub_lbl)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_pc_clean_scroll(scroll)
	vb.add_child(scroll)

	var list_vb: VBoxContainer = VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 8)
	scroll.add_child(list_vb)

	_difficulty_card_btns.clear()
	_difficulty_title_lbls.clear()
	_difficulty_badge_lbls.clear()

	var options: Array[Dictionary] = [
		{
			"diff": int(GameManager.Difficulty.STORY),
			"title_key": "diff_story_title",
			"desc_key": "diff_story_desc",
		},
		{
			"diff": int(GameManager.Difficulty.NORMAL),
			"title_key": "diff_normal_title",
			"desc_key": "diff_normal_desc",
		},
		{
			"diff": int(GameManager.Difficulty.NIGHTMARE),
			"title_key": "diff_nightmare_title",
			"desc_key": "diff_nightmare_desc",
		},
	]

	for opt: Dictionary in options:
		var diff_id: int = int(opt["diff"])

		var opt_btn: Button = Button.new()
		opt_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		opt_btn.custom_minimum_size = Vector2(0, 82)
		opt_btn.focus_mode = Control.FOCUS_ALL
		opt_btn.pressed.connect(_select_difficulty_option.bind(diff_id))
		list_vb.add_child(opt_btn)
		_difficulty_card_btns.append(opt_btn)

		var cm: MarginContainer = MarginContainer.new()
		cm.set_anchors_preset(Control.PRESET_FULL_RECT)
		cm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cm.add_theme_constant_override("margin_left", 18)
		cm.add_theme_constant_override("margin_right", 18)
		cm.add_theme_constant_override("margin_top", 12)
		cm.add_theme_constant_override("margin_bottom", 12)
		opt_btn.add_child(cm)

		var cvb: VBoxContainer = VBoxContainer.new()
		cvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvb.add_theme_constant_override("separation", 5)
		cm.add_child(cvb)

		var head_row: HBoxContainer = HBoxContainer.new()
		head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head_row.add_theme_constant_override("separation", 8)
		cvb.add_child(head_row)

		var ot_lbl: Label = Label.new()
		_bind_loc(ot_lbl, str(opt["title_key"]))
		ot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ot_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _menu_font_title != null:
			ot_lbl.add_theme_font_override("font", _menu_font_title)
		ot_lbl.add_theme_font_size_override("font_size", 15)
		head_row.add_child(ot_lbl)
		_difficulty_title_lbls.append(ot_lbl)

		var badge_lbl: Label = Label.new()
		badge_lbl.text = ""
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _menu_font_body != null:
			badge_lbl.add_theme_font_override("font", _menu_font_body)
		badge_lbl.add_theme_font_size_override("font_size", 13)
		badge_lbl.add_theme_color_override("font_color", Color(0.86, 0.83, 0.74, 0.90))
		head_row.add_child(badge_lbl)
		_difficulty_badge_lbls.append(badge_lbl)

		var od_lbl: Label = Label.new()
		_bind_loc(od_lbl, str(opt["desc_key"]))
		od_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		od_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		od_lbl.add_theme_font_size_override("font_size", 12)
		od_lbl.add_theme_color_override("font_color", Color(0.74, 0.78, 0.82, 0.86))
		cvb.add_child(od_lbl)

	var action_row: HBoxContainer = HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_row.add_theme_constant_override("separation", 44)
	vb.add_child(action_row)

	var back_btn: Button = _make_clean_text_menu_button(Loc.t("common_back"), 18, false)
	_bind_loc(back_btn, "common_back")
	back_btn.custom_minimum_size = Vector2(180, 48)
	back_btn.focus_mode = Control.FOCUS_ALL
	back_btn.pressed.connect(func() -> void: _close_difficulty_panel())
	action_row.add_child(back_btn)

	var next_btn: Button = _make_clean_text_menu_button(Loc.t("diff_next_slot"), 19, true)
	_bind_loc(next_btn, "diff_next_slot")
	next_btn.custom_minimum_size = Vector2(210, 48)
	next_btn.focus_mode = Control.FOCUS_ALL
	next_btn.pressed.connect(func() -> void:
		_close_difficulty_panel()
		_open_save_slot_panel("new_game")
	)
	action_row.add_child(next_btn)

	_refresh_difficulty_cards()


func _open_difficulty_panel() -> void:
	if _difficulty_panel == null:
		_open_save_slot_panel("new_game")
		return
	_refresh_difficulty_cards()
	_difficulty_panel.visible = true
	if _difficulty_card_btns.size() > _pending_new_game_difficulty:
		_difficulty_card_btns[_pending_new_game_difficulty].grab_focus()


func _close_difficulty_panel() -> void:
	if _difficulty_panel != null:
		_difficulty_panel.visible = false


func _select_difficulty_option(diff_id: int) -> void:
	_pending_new_game_difficulty = clampi(diff_id, 0, 2)
	GameManager.trigger_haptic(18)
	_refresh_difficulty_cards()


func _make_minimal_row_style(bg: Color, left_accent: Color, left_w: int, bottom_col: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = left_w
	sb.border_width_bottom = 1
	sb.border_color = left_accent if left_w > 0 else bottom_col
	sb.corner_radius_top_left = 0
	sb.corner_radius_top_right = 0
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	return sb


func _refresh_difficulty_cards() -> void:
	var title_keys: Array[String] = [
		"diff_story_title",
		"diff_normal_title",
		"diff_nightmare_title",
	]
	var sel_accents: Array[Color] = [
		Color(0.84, 0.87, 0.90, 0.90),
		Color(0.96, 0.97, 0.99, 0.96),
		Color(0.76, 0.26, 0.24, 0.96),
	]
	var active_tag: String = "Selected" if Loc.get_active_language() == "en" else "Dipilih"
	for i: int in range(_difficulty_card_btns.size()):
		var selected: bool = (i == _pending_new_game_difficulty)
		var btn: Button = _difficulty_card_btns[i]
		var ac: Color = sel_accents[i]
		var bg_norm: Color = Color(1.0, 1.0, 1.0, 0.08) if selected else Color(0.02, 0.025, 0.035, 0.36)
		var bd_norm: Color = ac if selected else Color(1.0, 1.0, 1.0, 0.14)
		var lw: int = 3 if selected else 2
		btn.add_theme_stylebox_override("normal", _make_minimal_row_style(bg_norm, bd_norm, lw, Color(1.0, 1.0, 1.0, 0.10)))
		btn.add_theme_stylebox_override("hover", _make_minimal_row_style(Color(1.0, 1.0, 1.0, 0.11), ac, 3, Color(1.0, 1.0, 1.0, 0.18)))
		btn.add_theme_stylebox_override("pressed", _make_minimal_row_style(Color(1.0, 1.0, 1.0, 0.15), ac, 3, Color(1.0, 1.0, 1.0, 0.24)))
		btn.add_theme_stylebox_override("focus", _make_minimal_row_style(Color(1.0, 1.0, 1.0, 0.10), ac, 3, Color(1.0, 1.0, 1.0, 0.18)))
		if i < _difficulty_title_lbls.size():
			_difficulty_title_lbls[i].text = Loc.t(title_keys[i])
			var t_col: Color = Color(0.98, 0.99, 1.0) if selected else Color(0.78, 0.81, 0.86, 0.88)
			if selected and i == 2:
				t_col = Color(0.94, 0.72, 0.70)
			_difficulty_title_lbls[i].add_theme_color_override("font_color", t_col)
		if i < _difficulty_badge_lbls.size():
			_difficulty_badge_lbls[i].text = active_tag if selected else ""


func _build_save_slot_panel() -> void:
	_load_menu_fonts()
	_save_slot_panel = Control.new()
	_save_slot_panel.name = "SaveSlotPanel"
	_save_slot_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_save_slot_panel.visible = false
	add_child(_save_slot_panel)

	_save_slot_panel.add_child(_make_frosted_backdrop(Color(0.012, 0.016, 0.022, 0.72), 6.5))

	# Tata letak bersih selaras Main Menu & Pause Menu (tanpa kotak kartu besar)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.anchor_left = 0.18
	vb.anchor_right = 0.82
	vb.anchor_top = 0.08
	vb.anchor_bottom = 0.92
	vb.offset_left = 0
	vb.offset_right = 0
	vb.offset_top = 0
	vb.offset_bottom = 0
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	_save_slot_panel.add_child(vb)

	_save_slot_title_lbl = Label.new()
	_bind_loc(_save_slot_title_lbl, "save_title_default")
	_save_slot_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _menu_font_title != null:
		_save_slot_title_lbl.add_theme_font_override("font", _menu_font_title)
	_save_slot_title_lbl.add_theme_font_size_override("font_size", 23)
	_save_slot_title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.96))
	_save_slot_title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03, 0.90))
	_save_slot_title_lbl.add_theme_constant_override("outline_size", 5)
	vb.add_child(_save_slot_title_lbl)

	var rule_wrap: CenterContainer = CenterContainer.new()
	rule_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(rule_wrap)
	var rule_line: ColorRect = ColorRect.new()
	rule_line.custom_minimum_size = Vector2(180, 1)
	rule_line.color = Color(1.0, 1.0, 1.0, 0.22)
	rule_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_wrap.add_child(rule_line)

	_save_slot_sub_lbl = Label.new()
	_bind_loc(_save_slot_sub_lbl, "save_sub_default")
	_save_slot_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_slot_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_save_slot_sub_lbl.add_theme_font_size_override("font_size", 13)
	_save_slot_sub_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.82, 0.88))
	vb.add_child(_save_slot_sub_lbl)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_pc_clean_scroll(scroll)
	vb.add_child(scroll)

	_save_slot_list_vb = VBoxContainer.new()
	_save_slot_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_save_slot_list_vb.add_theme_constant_override("separation", 8)
	scroll.add_child(_save_slot_list_vb)

	_save_slot_close_btn = _make_clean_text_menu_button("Kembali", 18, false)
	_save_slot_close_btn.custom_minimum_size = Vector2(220, 48)
	_save_slot_close_btn.focus_mode = Control.FOCUS_ALL
	_save_slot_close_btn.pressed.connect(func() -> void:
		var back_to_diff: bool = (_save_slot_mode == "new_game" and GameManager.state == GameManager.GameState.MAIN_MENU)
		_close_save_slot_panel()
		if back_to_diff:
			_open_difficulty_panel()
	)
	vb.add_child(_save_slot_close_btn)


func _open_save_slot_panel(mode: String) -> void:
	if _save_slot_panel == null:
		return
	_save_slot_mode = mode
	_save_slot_confirm_slot = -1
	_save_slot_confirm_action = ""
	match mode:
		"new_game":
			var diff_lbl: String = GameManager.get_difficulty_label(_pending_new_game_difficulty)
			_save_slot_title_lbl.text = Loc.t("save_title_new")
			_save_slot_sub_lbl.text = Loc.tf("save_sub_new", [diff_lbl])
		"save_game":
			_save_slot_title_lbl.text = Loc.t("save_title_save")
			_save_slot_sub_lbl.text = Loc.t("save_sub_save")
		_:
			_save_slot_title_lbl.text = Loc.t("save_title_load")
			_save_slot_sub_lbl.text = Loc.t("save_sub_load")
	if _save_slot_close_btn != null:
		_save_slot_close_btn.text = Loc.t("save_back_diff") if mode == "new_game" else Loc.t("common_close")
	_refresh_save_slot_list()
	_save_slot_panel.visible = true


func _close_save_slot_panel() -> void:
	if _save_slot_panel != null:
		_save_slot_panel.visible = false
	_save_slot_confirm_slot = -1
	_save_slot_confirm_action = ""
	if _continue_btn != null:
		_continue_btn.disabled = not GameManager.has_save_file()
	if _pause_save_btn != null:
		_pause_save_btn.text = "Simpan Progres (Slot %d)" % GameManager.active_save_slot


func _refresh_save_slot_list() -> void:
	if _save_slot_list_vb == null:
		return
	_load_menu_fonts()
	for child: Node in _save_slot_list_vb.get_children():
		child.queue_free()

	var slots: Array[Dictionary] = GameManager.get_save_slots()
	var recent_slot: int = SaveSystemHelper.get_most_recent_slot()

	for slot_info: Dictionary in slots:
		var s_num: int = int(slot_info.get("slot", 1))
		var occupied: bool = bool(slot_info.get("occupied", false))
		var corrupted: bool = bool(slot_info.get("corrupted", false))
		var is_active: bool = (s_num == GameManager.active_save_slot)
		var is_recent: bool = (occupied and s_num == recent_slot)

		var item_panel: PanelContainer = PanelContainer.new()
		item_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var left_col: Color = Color(0.95, 0.96, 0.99, 0.78) if (occupied and (is_active or is_recent)) else Color(1.0, 1.0, 1.0, 0.14)
		var bg_col: Color = Color(1.0, 1.0, 1.0, 0.055) if occupied else Color(0.02, 0.025, 0.035, 0.34)
		var lw: int = 3 if (occupied and (is_active or is_recent)) else 2
		item_panel.add_theme_stylebox_override("panel", _make_minimal_row_style(bg_col, left_col, lw, Color(1.0, 1.0, 1.0, 0.10)))
		_save_slot_list_vb.add_child(item_panel)

		var im: MarginContainer = MarginContainer.new()
		im.add_theme_constant_override("margin_left", 18)
		im.add_theme_constant_override("margin_right", 16)
		im.add_theme_constant_override("margin_top", 12)
		im.add_theme_constant_override("margin_bottom", 12)
		item_panel.add_child(im)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		im.add_child(row)

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 4)
		row.add_child(info_vb)

		var header_lbl: Label = Label.new()
		var tag_txt: String = ""
		if _save_slot_mode == "save_game" and is_active:
			tag_txt = "  ·  Aktif"
		elif is_recent:
			tag_txt = "  ·  Terakhir"
		header_lbl.text = "SLOT %d%s" % [s_num, tag_txt]
		if _menu_font_title != null:
			header_lbl.add_theme_font_override("font", _menu_font_title)
		header_lbl.add_theme_font_size_override("font_size", 15)
		header_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0) if occupied else Color(0.64, 0.68, 0.74))
		info_vb.add_child(header_lbl)

		var detail_lbl: Label = Label.new()
		detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail_lbl.add_theme_font_size_override("font_size", 12)
		if not occupied:
			detail_lbl.text = "Kosong · Belum ada data tersimpan."
			detail_lbl.add_theme_color_override("font_color", Color(0.56, 0.60, 0.66))
		elif corrupted:
			detail_lbl.text = "Data rusak · Tidak dapat dimuat. Kamu bisa menimpa atau menghapus slot ini."
			detail_lbl.add_theme_color_override("font_color", Color(0.86, 0.44, 0.40))
		else:
			var ch_t: String = str(slot_info.get("chapter_title", "Bab 1"))
			var clk_s: String = str(slot_info.get("clock_str", "Hari 1"))
			var loc_s: String = str(slot_info.get("location_label", ""))
			var saved_s: String = str(slot_info.get("saved_at", ""))
			var diff_s: String = str(slot_info.get("difficulty_label", "Bertahan"))
			if loc_s != "":
				detail_lbl.text = "%s · %s · Mode %s\n%s · %s" % [ch_t, clk_s, diff_s, loc_s, saved_s]
			else:
				detail_lbl.text = "%s · %s · Mode %s\n%s" % [ch_t, clk_s, diff_s, saved_s]
			detail_lbl.add_theme_color_override("font_color", Color(0.78, 0.81, 0.85, 0.90))
		info_vb.add_child(detail_lbl)

		var btn_vb: VBoxContainer = VBoxContainer.new()
		btn_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		btn_vb.add_theme_constant_override("separation", 6)
		row.add_child(btn_vb)

		var is_confirming_this: bool = (_save_slot_confirm_slot == s_num)
		if is_confirming_this:
			var confirm_lbl: Label = Label.new()
			if _save_slot_confirm_action == "delete":
				confirm_lbl.text = "Hapus Slot %d?" % s_num
			else:
				confirm_lbl.text = "Timpa Slot %d?" % s_num
			confirm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			confirm_lbl.add_theme_font_size_override("font_size", 12)
			confirm_lbl.add_theme_color_override("font_color", Color(0.90, 0.62, 0.50))
			btn_vb.add_child(confirm_lbl)

			var c_row: HBoxContainer = HBoxContainer.new()
			c_row.add_theme_constant_override("separation", 6)
			btn_vb.add_child(c_row)

			var yes_btn: Button = _make_slot_action_button("Ya", true)
			yes_btn.custom_minimum_size = Vector2(68, 36)
			yes_btn.pressed.connect(_on_save_slot_confirmed.bind(s_num, _save_slot_confirm_action))
			c_row.add_child(yes_btn)

			var no_btn: Button = _make_slot_action_button("Batal", false)
			no_btn.custom_minimum_size = Vector2(68, 36)
			no_btn.pressed.connect(func() -> void:
				_save_slot_confirm_slot = -1
				_save_slot_confirm_action = ""
				_refresh_save_slot_list()
			)
			c_row.add_child(no_btn)
		else:
			if _save_slot_mode == "new_game":
				var pick_txt: String = "Timpa & Mulai" if occupied else "Mulai di Sini"
				var pick_btn: Button = _make_slot_action_button(pick_txt, not occupied)
				pick_btn.pressed.connect(_on_save_slot_primary.bind(s_num, occupied))
				btn_vb.add_child(pick_btn)
			elif _save_slot_mode == "save_game":
				var save_txt: String = "Timpa Slot" if occupied else "Simpan di Sini"
				var sv_btn: Button = _make_slot_action_button(save_txt, not occupied)
				sv_btn.pressed.connect(_on_save_slot_primary.bind(s_num, occupied))
				btn_vb.add_child(sv_btn)
			else:
				var load_btn: Button = _make_slot_action_button("Muat", true)
				load_btn.disabled = (not occupied) or corrupted
				load_btn.pressed.connect(_on_save_slot_primary.bind(s_num, occupied))
				btn_vb.add_child(load_btn)

			if occupied:
				var del_btn: Button = _make_slot_action_button("Hapus", false)
				del_btn.add_theme_color_override("font_color", Color(0.84, 0.44, 0.40, 0.90))
				del_btn.add_theme_color_override("font_hover_color", Color(0.96, 0.56, 0.52, 1.0))
				del_btn.pressed.connect(func() -> void:
					_save_slot_confirm_slot = s_num
					_save_slot_confirm_action = "delete"
					_refresh_save_slot_list()
				)
				btn_vb.add_child(del_btn)


func _make_slot_action_button(label_text: String, primary: bool) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(124, 38)
	btn.focus_mode = Control.FOCUS_ALL
	if _menu_font_body != null:
		btn.add_theme_font_override("font", _menu_font_body)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99, 0.96) if primary else Color(0.80, 0.84, 0.88, 0.88))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.47, 0.50, 0.45))
	var bg: Color = Color(1.0, 1.0, 1.0, 0.09) if primary else Color(0.02, 0.025, 0.035, 0.40)
	var border: Color = Color(1.0, 1.0, 1.0, 0.38) if primary else Color(1.0, 1.0, 1.0, 0.14)
	var norm_sb: StyleBoxFlat = _make_box_style(bg, border, 2, 1)
	var hov_sb: StyleBoxFlat = _make_box_style(Color(1.0, 1.0, 1.0, 0.16), Color(1.0, 1.0, 1.0, 0.78), 2, 1)
	var prs_sb: StyleBoxFlat = _make_box_style(Color(1.0, 1.0, 1.0, 0.24), Color(1.0, 1.0, 1.0, 0.94), 2, 1)
	btn.add_theme_stylebox_override("normal", norm_sb)
	btn.add_theme_stylebox_override("hover", hov_sb)
	btn.add_theme_stylebox_override("focus", hov_sb)
	btn.add_theme_stylebox_override("pressed", prs_sb)
	return btn


func _on_save_slot_primary(slot: int, occupied: bool) -> void:
	if _save_slot_mode == "new_game":
		if occupied:
			_save_slot_confirm_slot = slot
			_save_slot_confirm_action = "overwrite_new"
			_refresh_save_slot_list()
			return
		_close_save_slot_panel()
		var chosen_diff: int = _pending_new_game_difficulty
		_trigger_menu_game_launch(func() -> void: GameManager.start_new_game(true, GameManager.ChapterId.CHAPTER_1, slot, chosen_diff))
	elif _save_slot_mode == "save_game":
		if occupied and slot != GameManager.active_save_slot:
			_save_slot_confirm_slot = slot
			_save_slot_confirm_action = "overwrite_save"
			_refresh_save_slot_list()
			return
		var ok: bool = GameManager.save_game_to_slot(slot)
		_close_save_slot_panel()
		GameManager.set_paused(false)
		if ok:
			var disp_ch_new: int = 1 if (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and GameManager.ch2_day_patrol_mode) else int(GameManager.current_chapter)
			GameManager.push_notification("Progres Tersimpan", "Slot %d · Bab %d tersimpan tepat di posisimu sekarang." % [slot, disp_ch_new], 3.2)
	else:
		if not occupied:
			return
		_close_save_slot_panel()
		_trigger_menu_game_launch(func() -> void: GameManager.load_game_from_slot(slot))


func _on_save_slot_confirmed(slot: int, action: String) -> void:
	_save_slot_confirm_slot = -1
	_save_slot_confirm_action = ""
	if action == "delete":
		GameManager.delete_save_slot(slot)
		if _continue_btn != null:
			_continue_btn.disabled = not GameManager.has_save_file()
		_refresh_save_slot_list()
	elif action == "overwrite_new":
		GameManager.delete_save_slot(slot)
		_close_save_slot_panel()
		var chosen_diff: int = _pending_new_game_difficulty
		_trigger_menu_game_launch(func() -> void: GameManager.start_new_game(true, GameManager.ChapterId.CHAPTER_1, slot, chosen_diff))
	elif action == "overwrite_save":
		var ok: bool = GameManager.save_game_to_slot(slot)
		_close_save_slot_panel()
		GameManager.set_paused(false)
		if ok:
			var disp_ch_ovr: int = 1 if (GameManager.current_chapter == GameManager.ChapterId.CHAPTER_2 and GameManager.ch2_day_patrol_mode) else int(GameManager.current_chapter)
			GameManager.push_notification("Progres Tersimpan", "Slot %d · Bab %d berhasil ditimpa di posisimu sekarang." % [slot, disp_ch_ovr], 3.2)


func _on_fana_logo_tapped(logo_rect: TextureRect) -> void:
	if GameManager.state != GameManager.GameState.MAIN_MENU:
		return
	var now_ms: int = Time.get_ticks_msec()
	if _fana_logo_last_tap_ms > 0 and (now_ms - _fana_logo_last_tap_ms) > 4000:
		_fana_logo_tap_count = 0
	_fana_logo_last_tap_ms = now_ms
	_fana_logo_tap_count += 1
	if is_instance_valid(logo_rect):
		var tw: Tween = create_tween()
		tw.tween_property(logo_rect, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.06)
		tw.tween_property(logo_rect, "modulate", Color(1.0, 1.0, 1.0, 0.90), 0.12)
	if _fana_logo_tap_count >= 11:
		_fana_logo_tap_count = 0
		_open_debug_popup_panel()


func _build_debug_popup_panel() -> void:
	_debug_popup_panel = Control.new()
	_debug_popup_panel.name = "DebugModePopupPanel"
	_debug_popup_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_debug_popup_panel.visible = false
	_debug_popup_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_debug_popup_panel)

	var backdrop: ColorRect = _make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.64), 6.0)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close_debug_popup_panel()
	)
	_debug_popup_panel.add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_debug_popup_panel.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	center.add_child(card)

	var m: MarginContainer = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 20)
	m.add_theme_constant_override("margin_right", 20)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 16)
	card.add_child(m)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	m.add_child(vb)

	var title_lbl: Label = Label.new()
	title_lbl.text = "DEBUG MODE: PILIH MAP & SUB-ZONE (29 LOKASI)"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 17)
	title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	vb.add_child(title_lbl)

	var sub_lbl: Label = Label.new()
	sub_lbl.text = "Gulir untuk memilih semua bab dan sub-zone langsung dari main menu."
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.76, 0.72))
	vb.add_child(sub_lbl)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 310)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vb.add_child(scroll)

	var list_vb: VBoxContainer = VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 8)
	scroll.add_child(list_vb)

	var debug_groups: Array = [
		["BAB 1: POS SEKTOR IV & SEKITAR", [
			["Pos Sektor IV", GameManager.ChapterId.CHAPTER_1, int(GameManager.Ch1SubZone.POS_SEKTOR_IV)],
			["H4: Desa Kalirejo", GameManager.ChapterId.CHAPTER_1, int(GameManager.Ch1SubZone.DESA_PENYANGGA)],
			["H5: Kantor Dinas", GameManager.ChapterId.CHAPTER_1, int(GameManager.Ch1SubZone.KANTOR_DINAS)],
			["H6: Kaki Gunung", GameManager.ChapterId.CHAPTER_1, int(GameManager.Ch1SubZone.JALUR_SETAPAK_KALIREJO)],
		]],
		["BAB 2 & 2B: HUTAN LARANGAN", [
			["Hutan Loop (Hub)", GameManager.ChapterId.CHAPTER_2, int(GameManager.ForestZone.LOOP_FOREST)],
			["Jurang Akar", GameManager.ChapterId.CHAPTER_2, int(GameManager.ForestZone.JURANG_AKAR)],
			["Rawa Kabut", GameManager.ChapterId.CHAPTER_2, int(GameManager.ForestZone.RAWA_KABUT)],
			["Rimba Pembalak", GameManager.ChapterId.CHAPTER_2, int(GameManager.ForestZone.RIMBA_PEMBALAK)],
			["Bab 2B: Jembatan & Gua", GameManager.ChapterId.CHAPTER_2B, 0],
		]],
		["BAB 3: DUKUH SELA", [
			["Dukuh Sela (Hub)", GameManager.ChapterId.CHAPTER_3, int(GameManager.Ch3SubZone.DUKUH_SELA_HUB)],
			["Ladang Tembakau", GameManager.ChapterId.CHAPTER_3, int(GameManager.Ch3SubZone.LADANG_TEMBAKAU)],
			["Pemakaman Sendang", GameManager.ChapterId.CHAPTER_3, int(GameManager.Ch3SubZone.PEMAKAMAN_SENDANG)],
			["Pos Lereng Selatan", GameManager.ChapterId.CHAPTER_3, int(GameManager.Ch3SubZone.POS_LERENG_SELATAN)],
		]],
		["BAB 4: STASIUN LOKO TUA", [
			["Stasiun Depo (Hub)", GameManager.ChapterId.CHAPTER_4, int(GameManager.Ch4SubZone.STASIUN_HUB)],
			["Jalur Gerbong", GameManager.ChapterId.CHAPTER_4, int(GameManager.Ch4SubZone.JALUR_GERBONG)],
			["Menara Sinyal", GameManager.ChapterId.CHAPTER_4, int(GameManager.Ch4SubZone.MENARA_SINYAL)],
			["Bengkel Loko", GameManager.ChapterId.CHAPTER_4, int(GameManager.Ch4SubZone.BENGKEL_LOKO)],
		]],
		["BAB 5: POS INDUK KEHUTANAN", [
			["Pos Induk (Hub)", GameManager.ChapterId.CHAPTER_5, int(GameManager.Ch5SubZone.POS_INDUK_HUB)],
			["Rumah Genset", GameManager.ChapterId.CHAPTER_5, int(GameManager.Ch5SubZone.RUMAH_GENSET)],
			["Menara Radio", GameManager.ChapterId.CHAPTER_5, int(GameManager.Ch5SubZone.MENARA_RADIO)],
			["Garasi Insinerator", GameManager.ChapterId.CHAPTER_5, int(GameManager.Ch5SubZone.GARASI_INSINERATOR)],
		]],
		["BAB 6: RAWA PAKU BUMI", [
			["Rawa Keramat (Hub)", GameManager.ChapterId.CHAPTER_6, int(GameManager.Ch6SubZone.RAWA_HUB)],
			["Perkemahan 1996", GameManager.ChapterId.CHAPTER_6, int(GameManager.Ch6SubZone.PERKEMAHAN_1996)],
			["Dermaga Tenggelam", GameManager.ChapterId.CHAPTER_6, int(GameManager.Ch6SubZone.DERMAGA_TENGGELAM)],
			["Sumur Tua", GameManager.ChapterId.CHAPTER_6, int(GameManager.Ch6SubZone.SUMUR_TUA)],
		]],
		["BAB 7: INTI WONO PETENG", [
			["Inti Hutan (Hub)", GameManager.ChapterId.CHAPTER_7, int(GameManager.Ch7SubZone.INTI_HUB)],
			["Akar Beringin", GameManager.ChapterId.CHAPTER_7, int(GameManager.Ch7SubZone.AKAR_BERINGIN)],
			["Bale Gamelan", GameManager.ChapterId.CHAPTER_7, int(GameManager.Ch7SubZone.BALE_GAMELAN)],
			["Petilasan Sesepuh", GameManager.ChapterId.CHAPTER_7, int(GameManager.Ch7SubZone.PETILASAN_SESEPUH)],
		]],
	]

	for grp: Array in debug_groups:
		var sec_lbl: Label = Label.new()
		sec_lbl.text = str(grp[0])
		sec_lbl.add_theme_font_size_override("font_size", 11)
		sec_lbl.add_theme_color_override("font_color", Color(0.86, 0.78, 0.56))
		list_vb.add_child(sec_lbl)

		var grid: GridContainer = GridContainer.new()
		grid.columns = 4
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		list_vb.add_child(grid)

		for entry: Array in (grp[1] as Array):
			var map_lbl: String = str(entry[0])
			var ch_enum: GameManager.ChapterId = entry[1] as GameManager.ChapterId
			var sub_idx: int = int(entry[2])
			var map_btn: Button = _make_debug_chapter_button(map_lbl)
			map_btn.custom_minimum_size = Vector2(0, 38)
			map_btn.add_theme_font_size_override("font_size", 12)
			map_btn.pressed.connect(func() -> void:
				_close_debug_popup_panel()
				_trigger_menu_game_launch(func() -> void:
					GameManager.start_debug_map(ch_enum, sub_idx, map_lbl)
				)
			)
			grid.add_child(map_btn)

	var row_god: HBoxContainer = HBoxContainer.new()
	row_god.add_theme_constant_override("separation", 8)
	vb.add_child(row_god)

	var god_ng_btn: Button = _make_debug_chapter_button("GOD MODE (New Game + Semua Item)")
	god_ng_btn.custom_minimum_size = Vector2(0, 42)
	god_ng_btn.add_theme_stylebox_override("normal", _make_warung_box(Color(0.28, 0.20, 0.05, 0.94), Color(0.95, 0.78, 0.32, 0.88), 8, 1, 10, 6))
	god_ng_btn.add_theme_stylebox_override("hover", _make_warung_box(Color(0.38, 0.28, 0.08, 0.98), Color(1.0, 0.86, 0.44, 0.95), 8, 1, 10, 6))
	god_ng_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.74))
	god_ng_btn.pressed.connect(func() -> void:
		_close_debug_popup_panel()
		_trigger_menu_game_launch(func() -> void:
			GameManager.start_new_game(true, GameManager.ChapterId.CHAPTER_1)
			GameManager.enable_god_mode()
			QuestManager.apply_god_mode_unlocks()
		)
	)
	row_god.add_child(god_ng_btn)

	var god_ch7_btn: Button = _make_debug_chapter_button("GOD MODE: Bab 7 (Test Pistol)")
	god_ch7_btn.custom_minimum_size = Vector2(0, 42)
	god_ch7_btn.add_theme_stylebox_override("normal", _make_warung_box(Color(0.36, 0.12, 0.12, 0.94), Color(0.96, 0.44, 0.36, 0.88), 8, 1, 10, 6))
	god_ch7_btn.add_theme_stylebox_override("hover", _make_warung_box(Color(0.46, 0.16, 0.16, 0.98), Color(1.0, 0.56, 0.46, 0.95), 8, 1, 10, 6))
	god_ch7_btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.86))
	god_ch7_btn.pressed.connect(func() -> void:
		_close_debug_popup_panel()
		_trigger_menu_game_launch(func() -> void:
			GameManager.start_new_game(false, GameManager.ChapterId.CHAPTER_7)
			GameManager.enable_god_mode()
			QuestManager.apply_god_mode_unlocks()
		)
	)
	row_god.add_child(god_ch7_btn)

	var close_btn: Button = _make_menu_button("Tutup", false)
	close_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_btn.custom_minimum_size = Vector2(0, 40)
	close_btn.pressed.connect(func() -> void: _close_debug_popup_panel())
	vb.add_child(close_btn)

func _open_debug_popup_panel() -> void:
	GameManager.debug_hud_unlocked = true
	if is_instance_valid(_debug_popup_panel):
		_debug_popup_panel.visible = true
		_debug_popup_panel.move_to_front()


func _build_debug_hud_controls() -> void:
	if _gameplay_hud == null or is_instance_valid(_debug_hud_btn):
		return
	_debug_hud_btn = Button.new()
	_debug_hud_btn.name = "DebugQuickCircleBtn"
	_debug_hud_btn.text = "Debug"
	_debug_hud_btn.position = Vector2(16, 56)
	_debug_hud_btn.custom_minimum_size = Vector2(50, 50)
	_debug_hud_btn.size = Vector2(50, 50)
	_debug_hud_btn.focus_mode = Control.FOCUS_NONE
	_debug_hud_btn.visible = false
	_debug_hud_btn.add_theme_font_size_override("font_size", 11)
	_debug_hud_btn.add_theme_color_override("font_color", Color(0.96, 0.92, 0.72))
	var sb_n: StyleBoxFlat = _make_box_style(Color(0.06, 0.08, 0.11, 0.76), Color(0.92, 0.76, 0.34, 0.85), 25, 2)
	var sb_h: StyleBoxFlat = _make_box_style(Color(0.12, 0.15, 0.20, 0.86), Color(0.98, 0.84, 0.42, 0.95), 25, 2)
	var sb_p: StyleBoxFlat = _make_box_style(Color(0.18, 0.22, 0.28, 0.92), Color(1.0, 0.90, 0.52, 1.0), 25, 2)
	for sb: StyleBoxFlat in [sb_n, sb_h, sb_p]:
		sb.content_margin_left = 0
		sb.content_margin_right = 0
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
	_debug_hud_btn.add_theme_stylebox_override("normal", sb_n)
	_debug_hud_btn.add_theme_stylebox_override("hover", sb_h)
	_debug_hud_btn.add_theme_stylebox_override("pressed", sb_p)
	_debug_hud_btn.pressed.connect(func() -> void:
		if is_instance_valid(_debug_quick_panel):
			_debug_quick_panel.visible = not _debug_quick_panel.visible
			if _debug_quick_panel.visible:
				_debug_quick_panel.move_to_front()
	)
	_gameplay_hud.add_child(_debug_hud_btn)

	_debug_quick_panel = PanelContainer.new()
	_debug_quick_panel.name = "DebugQuickEnvPanel"
	_debug_quick_panel.position = Vector2(16, 112)
	_debug_quick_panel.custom_minimum_size = Vector2(236, 0)
	_debug_quick_panel.visible = false
	_debug_quick_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_debug_quick_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.03, 0.04, 0.06, 0.86), Color(0.92, 0.76, 0.34, 0.55), 10, 1))
	_gameplay_hud.add_child(_debug_quick_panel)

	var qm: MarginContainer = MarginContainer.new()
	qm.add_theme_constant_override("margin_left", 10)
	qm.add_theme_constant_override("margin_right", 10)
	qm.add_theme_constant_override("margin_top", 8)
	qm.add_theme_constant_override("margin_bottom", 8)
	_debug_quick_panel.add_child(qm)

	var qvb: VBoxContainer = VBoxContainer.new()
	qvb.add_theme_constant_override("separation", 6)
	qm.add_child(qvb)

	var lbl_t: Label = Label.new()
	lbl_t.text = "DEBUG WAKTU"
	lbl_t.add_theme_font_size_override("font_size", 11)
	lbl_t.add_theme_color_override("font_color", Color(0.94, 0.86, 0.58))
	qvb.add_child(lbl_t)

	var time_row: HBoxContainer = HBoxContainer.new()
	time_row.add_theme_constant_override("separation", 5)
	qvb.add_child(time_row)
	for te: Array in [["Pagi", 7.5], ["Siang", 12.5], ["Sore", 17.25], ["Malam", 22.5]]:
		var t_lbl: String = str(te[0])
		var t_hr: float = float(te[1])
		var tb: Button = _make_debug_chapter_button(t_lbl)
		tb.custom_minimum_size = Vector2(0, 32)
		tb.add_theme_font_size_override("font_size", 11)
		tb.pressed.connect(func() -> void:
			GameManager.set_debug_hour(t_hr)
		)
		time_row.add_child(tb)

	var lbl_w: Label = Label.new()
	lbl_w.text = "DEBUG CUACA"
	lbl_w.add_theme_font_size_override("font_size", 11)
	lbl_w.add_theme_color_override("font_color", Color(0.76, 0.88, 0.96))
	qvb.add_child(lbl_w)

	var weather_row: HBoxContainer = HBoxContainer.new()
	weather_row.add_theme_constant_override("separation", 5)
	qvb.add_child(weather_row)
	for we: Array in [["Cerah", 0], ["Hujan", 1], ["Auto", -1]]:
		var w_lbl: String = str(we[0])
		var w_mode: int = int(we[1])
		var wb: Button = _make_debug_chapter_button(w_lbl)
		wb.custom_minimum_size = Vector2(0, 32)
		wb.add_theme_font_size_override("font_size", 11)
		wb.pressed.connect(func() -> void:
			GameManager.debug_rain_override = w_mode
		)
		weather_row.add_child(wb)


func _sync_debug_hud_button() -> void:
	if not is_instance_valid(_debug_hud_btn):
		return
	var show_btn: bool = GameManager.debug_hud_unlocked and GameManager.state == GameManager.GameState.PLAYING
	if _debug_hud_btn.visible != show_btn:
		_debug_hud_btn.visible = show_btn
		if not show_btn and is_instance_valid(_debug_quick_panel):
			_debug_quick_panel.visible = false
	if show_btn:
		var base_y: float = (_stats_panel.position.y + _stats_panel.size.y + 8.0) if is_instance_valid(_stats_panel) else 56.0
		var base_x: float = 58.0 if (is_instance_valid(_hunger_alert_box) and _hunger_alert_box.visible) else 16.0
		_debug_hud_btn.position = Vector2(base_x, base_y)
		if is_instance_valid(_debug_quick_panel):
			_debug_quick_panel.position = Vector2(16.0, base_y + 56.0)


func _close_debug_popup_panel() -> void:
	if is_instance_valid(_debug_popup_panel):
		_debug_popup_panel.visible = false


func _make_warung_box(bg: Color, border: Color, radius: int = 10, border_w: int = 1, pad_h: int = 12, pad_v: int = 10) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


func _build_warung_shop_panel() -> void:
	_warung_shop_panel = Control.new()
	_warung_shop_panel.name = "WarungShopPanel"
	_warung_shop_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_warung_shop_panel.visible = false
	_warung_shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_warung_shop_panel)

	var backdrop: ColorRect = _make_frosted_backdrop(Color(0.012, 0.016, 0.022, 0.72), 6.2)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close_warung_shop()
	)
	_warung_shop_panel.add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warung_shop_panel.add_child(center)

	_warung_card = PanelContainer.new()
	_warung_card.custom_minimum_size = Vector2(760, 490)
	_warung_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_warung_card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	center.add_child(_warung_card)

	var m: MarginContainer = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 22)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 18)
	_warung_card.add_child(m)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	m.add_child(vb)

	# Header bar
	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	_warung_title_label = Label.new()
	_bind_loc(_warung_title_label, "warung_title")
	_warung_title_label.add_theme_font_size_override("font_size", 18)
	_warung_title_label.add_theme_color_override("font_color", Color(0.97, 0.96, 0.93))
	title_vb.add_child(_warung_title_label)

	_warung_sub_label = Label.new()
	_warung_sub_label.text = "Desa Kalirejo • Hari 4 • Stok Normal"
	_warung_sub_label.add_theme_font_size_override("font_size", 11)
	_warung_sub_label.add_theme_color_override("font_color", Color(0.68, 0.72, 0.78))
	title_vb.add_child(_warung_sub_label)

	# Discount pill (visible when Pak Slamet's Titipan is completed)
	_warung_discount_badge = PanelContainer.new()
	_warung_discount_badge.visible = false
	_warung_discount_badge.add_theme_stylebox_override("panel", _make_warung_box(Color(0.32, 0.22, 0.06, 0.92), Color(0.92, 0.70, 0.28, 0.78), 16, 1, 10, 5))
	hdr.add_child(_warung_discount_badge)
	var disc_lbl: Label = Label.new()
	_bind_loc(disc_lbl, "warung_discount")
	disc_lbl.add_theme_font_size_override("font_size", 11)
	disc_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.48))
	_warung_discount_badge.add_child(disc_lbl)

	# Saldo pill
	_warung_saldo_pill = PanelContainer.new()
	_warung_saldo_pill.add_theme_stylebox_override("panel", _make_warung_box(Color(0.08, 0.18, 0.12, 0.92), Color(0.38, 0.78, 0.52, 0.65), 16, 1, 14, 6))
	hdr.add_child(_warung_saldo_pill)
	_warung_saldo_label = Label.new()
	_warung_saldo_label.text = QuestManager.format_rupiah(QuestManager.rupiah)
	_warung_saldo_label.add_theme_font_size_override("font_size", 14)
	_warung_saldo_label.add_theme_color_override("font_color", Color(0.72, 0.96, 0.78))
	_warung_saldo_pill.add_child(_warung_saldo_label)

	# Clean close button
	var close_x: Button = Button.new()
	close_x.text = "✕"
	close_x.custom_minimum_size = Vector2(36, 36)
	close_x.focus_mode = Control.FOCUS_ALL
	close_x.add_theme_font_size_override("font_size", 14)
	close_x.add_theme_color_override("font_color", Color(0.86, 0.88, 0.92))
	close_x.add_theme_stylebox_override("normal", _make_warung_box(Color(1.0, 1.0, 1.0, 0.08), Color(1.0, 1.0, 1.0, 0.22), 18, 1, 0, 0))
	close_x.add_theme_stylebox_override("hover", _make_warung_box(Color(1.0, 1.0, 1.0, 0.16), Color(1.0, 1.0, 1.0, 0.38), 18, 1, 0, 0))
	close_x.add_theme_stylebox_override("pressed", _make_warung_box(Color(0.85, 0.28, 0.28, 0.35), Color(0.95, 0.45, 0.45, 0.65), 18, 1, 0, 0))
	close_x.pressed.connect(_close_warung_shop)
	hdr.add_child(close_x)

	# Segmented Tab Bar
	var tab_bar: HBoxContainer = HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 8)
	vb.add_child(tab_bar)

	_warung_tab_buttons.clear()
	var tab_defs: Array[Array] = [
		["buy", "warung_tab_buy"],
		["upgrade", "warung_tab_upgrade"],
		["sell", "warung_tab_sell"],
		["titipan", "warung_tab_titipan"],
	]
	for tdef: Array in tab_defs:
		var tid: String = str(tdef[0])
		var tkey: String = str(tdef[1])
		var tbtn: Button = Button.new()
		_bind_loc(tbtn, tkey)
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(0, 36)
		tbtn.focus_mode = Control.FOCUS_ALL
		tbtn.add_theme_font_size_override("font_size", 12)
		tbtn.pressed.connect(func() -> void:
			_warung_active_tab = tid
			AudioManager.play_sfx("res://assets/audio/sfx/ht_button_beep.ogg", -14.0, 0.05)
			_refresh_warung_shop()
		)
		tab_bar.add_child(tbtn)
		_warung_tab_buttons[tid] = tbtn

	# Scrollable content area
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_warung_content_vb = VBoxContainer.new()
	_warung_content_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warung_content_vb.add_theme_constant_override("separation", 10)
	scroll.add_child(_warung_content_vb)


func _open_warung_shop() -> void:
	if _warung_shop_panel == null:
		return
	_refresh_warung_shop()
	_warung_shop_panel.visible = true
	if _warung_card != null:
		_warung_card.modulate.a = 0.0
		_warung_card.scale = Vector2(0.96, 0.96)
		_warung_card.pivot_offset = _warung_card.size * 0.5
		var tw: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_warung_card, "modulate:a", 1.0, 0.16)
		tw.tween_property(_warung_card, "scale", Vector2.ONE, 0.18)


func _close_warung_shop() -> void:
	if _warung_shop_panel != null:
		_warung_shop_panel.visible = false


func _is_handgun_armed() -> bool:
	if GameManager.state != GameManager.GameState.PLAYING:
		return false
	if not QuestManager.is_handgun_usable_now():
		return false
	return _player != null and _player.has_method("is_handgun_equipped") and bool(_player.call("is_handgun_equipped"))


func _sdf_box(p: Vector2, c: Vector2, half_sz: Vector2, rad: float = 0.0) -> float:
	var q: Vector2 = (p - c).abs() - (half_sz - Vector2(rad, rad))
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - rad


func _sdf_segment(p: Vector2, a: Vector2, b: Vector2, r: float) -> float:
	var pa: Vector2 = p - a
	var ba: Vector2 = b - a
	var h: float = clampf(pa.dot(ba) / maxf(ba.dot(ba), 0.0001), 0.0, 1.0)
	return (pa - ba * h).length() - r


func _make_clean_shoot_icon_tex() -> ImageTexture:
	# Ikon reticle bidik putih minimalis 128x128 anti-aliased selaras dengan btn_interact & btn_sneak
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(64.0, 64.0)
	for y: int in range(sz):
		for x: int in range(sz):
			var p: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5)
			var r_dist: float = (p - center).length()
			# Ring tipis (radius 30, tebal 5.2)
			var d_ring: float = absf(r_dist - 30.0) - 2.6
			# 4 garis crosshair luar-dalam yang tegas & bersih
			var d_top: float = _sdf_segment(p, Vector2(64.0, 16.0), Vector2(64.0, 42.0), 2.7)
			var d_bot: float = _sdf_segment(p, Vector2(64.0, 86.0), Vector2(64.0, 112.0), 2.7)
			var d_lft: float = _sdf_segment(p, Vector2(16.0, 64.0), Vector2(42.0, 64.0), 2.7)
			var d_rgt: float = _sdf_segment(p, Vector2(86.0, 64.0), Vector2(112.0, 64.0), 2.7)
			# Titik tengah
			var d_dot: float = r_dist - 5.2
			var d: float = minf(d_ring, minf(d_dot, minf(minf(d_top, d_bot), minf(d_lft, d_rgt))))
			var a: float = clampf(0.5 - d, 0.0, 1.0)
			if a > 0.004:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


func _make_clean_handgun_icon_tex() -> ImageTexture:
	# Siluet pistol dinas HK USP putih minimalis 128x128 anti-aliased selaras dengan ikon HUD lingkaran
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		for x: int in range(sz):
			var p: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5)
			# Slide atas & laras
			var d_slide: float = _sdf_box(p, Vector2(66.0, 44.0), Vector2(40.0, 9.0), 2.2)
			# Pisir depan & belakang
			var d_fsight: float = _sdf_box(p, Vector2(101.0, 33.0), Vector2(3.0, 3.0), 0.8)
			var d_rsight: float = _sdf_box(p, Vector2(31.0, 33.5), Vector2(4.0, 2.5), 0.8)
			# Frame bawah & under-rail
			var d_frame: float = _sdf_box(p, Vector2(66.0, 56.0), Vector2(36.0, 4.5), 1.5)
			# Gagang miring ergonomis
			var d_grip: float = _sdf_segment(p, Vector2(40.0, 58.0), Vector2(30.0, 94.0), 9.2)
			# Pelat dasar magazin
			var d_mag: float = _sdf_box(p, Vector2(31.0, 100.0), Vector2(10.5, 2.8), 1.2)
			# Trigger guard (bingkai kotak berlubang) + pelatuk
			var d_tg_out: float = _sdf_box(p, Vector2(62.0, 68.0), Vector2(13.0, 10.0), 3.0)
			var d_tg_in: float = _sdf_box(p, Vector2(62.0, 67.5), Vector2(9.2, 6.4), 2.0)
			var d_tg: float = maxf(d_tg_out, -d_tg_in)
			var d_trig: float = _sdf_segment(p, Vector2(59.0, 61.0), Vector2(62.5, 70.5), 1.9)
			var d: float = minf(minf(d_slide, minf(d_fsight, d_rsight)), minf(minf(d_frame, d_grip), minf(d_mag, minf(d_tg, d_trig))))
			# Lubang kecil ejection port agar siluet tajam terbaca
			var d_port: float = _sdf_box(p, Vector2(64.0, 41.0), Vector2(7.5, 2.2), 0.8)
			d = maxf(d, -d_port)
			var a: float = clampf(0.5 - d, 0.0, 1.0)
			if a > 0.004:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


func _build_ch7_handgun_hud() -> void:
	_shoot_icon_tex = _make_clean_shoot_icon_tex()
	_handgun_icon_tex = _make_clean_handgun_icon_tex()

	# Tombol lingkaran bersih untuk cabut/simpan Pistol HK USP (di atas tombol Sneak/Sprint, di dalam _gameplay_hud)
	_ch7_handgun_toggle_btn = Button.new()
	_ch7_handgun_toggle_btn.name = "Ch7HandgunToggleBtn"
	_ch7_handgun_toggle_btn.visible = false
	_ch7_handgun_toggle_btn.custom_minimum_size = Vector2(76, 76)
	_ch7_handgun_toggle_btn.focus_mode = Control.FOCUS_NONE
	_ch7_handgun_toggle_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_ch7_handgun_toggle_btn.offset_left = -118.0
	_ch7_handgun_toggle_btn.offset_top = -232.0
	_ch7_handgun_toggle_btn.offset_right = -42.0
	_ch7_handgun_toggle_btn.offset_bottom = -156.0
	_ch7_handgun_toggle_btn.pivot_offset = Vector2(76.0, 76.0)
	_ch7_handgun_toggle_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.04, 0.045, 0.06, 0.56), Color(1.0, 1.0, 1.0, 0.36), 38, 1))
	_ch7_handgun_toggle_btn.add_theme_stylebox_override("hover", _make_box_style(Color(1.0, 1.0, 1.0, 0.16), Color(1.0, 1.0, 1.0, 0.68), 38, 1))
	_ch7_handgun_toggle_btn.add_theme_stylebox_override("pressed", _make_box_style(Color(1.0, 1.0, 1.0, 0.24), Color(1.0, 1.0, 1.0, 0.90), 38, 2))
	_ch7_handgun_toggle_btn.pressed.connect(func() -> void:
		if _player != null and _player.has_method("toggle_handgun"):
			_player.call("toggle_handgun")
			_refresh_ch7_handgun_hud()
	)
	_gameplay_hud.add_child(_ch7_handgun_toggle_btn)
	_hud_buttons.append(_ch7_handgun_toggle_btn)

	var hg_icon: TextureRect = TextureRect.new()
	hg_icon.name = "BtnIcon"
	hg_icon.texture = _handgun_icon_tex
	hg_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	hg_icon.offset_left = 12
	hg_icon.offset_top = 8
	hg_icon.offset_right = -12
	hg_icon.offset_bottom = -20
	hg_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hg_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hg_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ch7_handgun_toggle_btn.add_child(hg_icon)

	_ch7_handgun_ammo_lbl = Label.new()
	_ch7_handgun_ammo_lbl.text = "5/5"
	_ch7_handgun_ammo_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_ch7_handgun_ammo_lbl.offset_top = -22
	_ch7_handgun_ammo_lbl.offset_bottom = -5
	_ch7_handgun_ammo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ch7_handgun_ammo_lbl.add_theme_font_size_override("font_size", 11)
	_ch7_handgun_ammo_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94))
	_ch7_handgun_ammo_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ch7_handgun_toggle_btn.add_child(_ch7_handgun_ammo_lbl)

	# Dynamic tactical crosshair (di dalam _gameplay_hud agar otomatis hilang saat Main Menu / Pause / Cutscene)
	_ch7_crosshair_root = Control.new()
	_ch7_crosshair_root.name = "Ch7HandgunCrosshair"
	_ch7_crosshair_root.visible = false
	_ch7_crosshair_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ch7_crosshair_root.set_anchors_preset(Control.PRESET_CENTER)
	_gameplay_hud.add_child(_ch7_crosshair_root)

	_ch7_crosshair_dot = ColorRect.new()
	_ch7_crosshair_dot.color = Color(0.98, 0.94, 0.84, 0.92)
	_ch7_crosshair_dot.size = Vector2(3, 3)
	_ch7_crosshair_dot.position = Vector2(-1.5, -1.5)
	_ch7_crosshair_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ch7_crosshair_root.add_child(_ch7_crosshair_dot)

	_ch7_crosshair_ticks.clear()
	for ti: int in range(4):
		var tick: ColorRect = ColorRect.new()
		tick.color = Color(0.96, 0.92, 0.82, 0.80)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ti < 2:
			tick.size = Vector2(2, 8)
		else:
			tick.size = Vector2(8, 2)
		_ch7_crosshair_root.add_child(tick)
		_ch7_crosshair_ticks.append(tick)
	_update_ch7_crosshair_layout(0.0)

	# Hit-marker diagonal (X) di sekitar crosshair saat peluru mengenai Boss/Stalker
	_ch7_hitmarker_root = Control.new()
	_ch7_hitmarker_root.name = "Ch7HitmarkerRoot"
	_ch7_hitmarker_root.visible = false
	_ch7_hitmarker_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ch7_crosshair_root.add_child(_ch7_hitmarker_root)
	_ch7_hitmarker_bars.clear()
	var hm_specs: Array[Array] = [
		[Vector2(-12, -12), 45.0],
		[Vector2(12, -12), -45.0],
		[Vector2(-12, 12), -45.0],
		[Vector2(12, 12), 45.0],
	]
	for spec: Array in hm_specs:
		var bar: ColorRect = ColorRect.new()
		bar.size = Vector2(9, 2)
		bar.pivot_offset = Vector2(4.5, 1.0)
		bar.position = (spec[0] as Vector2) - Vector2(4.5, 1.0)
		bar.rotation_degrees = float(spec[1])
		bar.color = Color(1.0, 0.92, 0.82, 0.96)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ch7_hitmarker_root.add_child(bar)
		_ch7_hitmarker_bars.append(bar)


func trigger_handgun_hitmarker(is_kill: bool = false) -> void:
	if _ch7_hitmarker_root == null:
		return
	var col: Color = Color(1.0, 0.32, 0.24, 1.0) if is_kill else Color(1.0, 0.92, 0.78, 0.98)
	for bar: ColorRect in _ch7_hitmarker_bars:
		bar.color = col
	_ch7_hitmarker_root.visible = true
	_ch7_hitmarker_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_ch7_hitmarker_root.scale = Vector2(1.35, 1.35) if is_kill else Vector2(1.18, 1.18)
	if _ch7_hitmarker_tween != null and _ch7_hitmarker_tween.is_valid():
		_ch7_hitmarker_tween.kill()
	_ch7_hitmarker_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_ch7_hitmarker_tween.tween_property(_ch7_hitmarker_root, "scale", Vector2.ONE, 0.14)
	_ch7_hitmarker_tween.tween_property(_ch7_hitmarker_root, "modulate:a", 0.0, 0.28 if is_kill else 0.20)
	_ch7_hitmarker_tween.chain().tween_callback(func() -> void:
		if _ch7_hitmarker_root != null:
			_ch7_hitmarker_root.visible = false
	)


func _update_ch7_crosshair_layout(spread_px: float) -> void:
	if _ch7_crosshair_ticks.size() < 4:
		return
	var gap: float = 6.0 + spread_px
	_ch7_crosshair_ticks[0].position = Vector2(-1.0, -(gap + 8.0))
	_ch7_crosshair_ticks[1].position = Vector2(-1.0, gap)
	_ch7_crosshair_ticks[2].position = Vector2(-(gap + 8.0), -1.0)
	_ch7_crosshair_ticks[3].position = Vector2(gap, -1.0)


func _on_handgun_fired_hud(_origin: Vector3, _direction: Vector3) -> void:
	_ch7_crosshair_spread = 14.0
	_update_ch7_crosshair_layout(_ch7_crosshair_spread)
	var tw: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_method(_update_ch7_crosshair_layout, 14.0, 0.0, 0.28)
	_refresh_ch7_handgun_hud()


func _refresh_ch7_handgun_hud() -> void:
	if _ch7_handgun_toggle_btn == null:
		return
	var usable: bool = QuestManager.is_handgun_usable_now() and GameManager.state == GameManager.GameState.PLAYING
	var eq: bool = usable and _player != null and _player.has_method("is_handgun_equipped") and bool(_player.call("is_handgun_equipped"))
	_ch7_handgun_toggle_btn.visible = usable
	if _ch7_crosshair_root != null:
		_ch7_crosshair_root.visible = eq
	if _crosshair_dot != null:
		_crosshair_dot.visible = (not eq) and (_center_interact_wrap == null or not _center_interact_wrap.visible)

	# Sinkronkan tombol Action/Interact (kiri Sneak/Sprint): ganti jadi tombol TEMBAK saat pegang senjata
	if _interact_touch_btn != null and is_instance_valid(_interact_touch_btn):
		if eq:
			if _interact_touch_icon != null and _shoot_icon_tex != null:
				_interact_touch_icon.texture = _shoot_icon_tex
			if QuestManager.handgun_ammo > 0:
				_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.96)
				_interact_touch_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.28, 0.07, 0.07, 0.64), Color(0.98, 0.46, 0.42, 0.88), Color(0.94, 0.26, 0.22, 0.34), 54, 2, 10))
			else:
				_interact_touch_btn.modulate = Color(0.75, 0.75, 0.78, 0.55)
				_interact_touch_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.06, 0.06, 0.08, 0.52), Color(1.0, 1.0, 1.0, 0.28), 54, 1))
		else:
			if _interact_touch_icon != null:
				_interact_touch_icon.texture = _get_interact_icon(_active_interact_ctx)
			if _active_interact_ctx != "default":
				var accent: Color = _get_context_accent(_active_interact_ctx)
				_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
				_interact_touch_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.14, 0.12, 0.09, 0.58), accent, Color(accent.r, accent.g, accent.b, 0.42), 54, 2, 12))
			else:
				_interact_touch_btn.modulate = Color(1.0, 1.0, 1.0, 0.58)
				_interact_touch_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.04, 0.045, 0.06, 0.54), Color(1.0, 1.0, 1.0, 0.34), 54, 1))

	if not usable:
		return

	var low_ammo: bool = (not GameManager.god_mode_enabled) and QuestManager.handgun_ammo <= 1
	var ammo_lbl: String = "%d" % QuestManager.handgun_ammo if GameManager.god_mode_enabled else "%d/5" % QuestManager.handgun_ammo
	if _ch7_handgun_ammo_lbl != null:
		if QuestManager.handgun_ammo <= 0:
			_ch7_handgun_ammo_lbl.text = "0/5"
			_ch7_handgun_ammo_lbl.add_theme_color_override("font_color", Color(0.76, 0.52, 0.52))
		elif low_ammo:
			_ch7_handgun_ammo_lbl.text = "1/5!"
			_ch7_handgun_ammo_lbl.add_theme_color_override("font_color", Color(1.0, 0.60, 0.40))
		else:
			_ch7_handgun_ammo_lbl.text = ammo_lbl
			_ch7_handgun_ammo_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94))

	if eq:
		_ch7_handgun_toggle_btn.add_theme_stylebox_override("normal", _make_glow_circle_style(Color(0.14, 0.12, 0.08, 0.72), Color(0.96, 0.84, 0.52, 0.92), Color(0.96, 0.80, 0.42, 0.32), 38, 2, 10))
	else:
		_ch7_handgun_toggle_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.04, 0.045, 0.06, 0.56), Color(1.0, 1.0, 1.0, 0.36), 38, 1))

	if _ch7_crosshair_root != null and eq:
		var c_col: Color = Color(1.0, 0.48, 0.36, 0.92) if low_ammo else Color(0.98, 0.94, 0.84, 0.90)
		if _ch7_crosshair_dot != null:
			_ch7_crosshair_dot.color = c_col
		for tk: ColorRect in _ch7_crosshair_ticks:
			tk.color = Color(c_col.r, c_col.g, c_col.b, 0.78)


func _pulse_warung_saldo(positive: bool) -> void:
	if _warung_saldo_pill == null:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(18)
	var flash_col: Color = Color(0.75, 1.0, 0.80) if positive else Color(1.0, 0.86, 0.52)
	_warung_saldo_pill.modulate = flash_col
	var tw: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_warung_saldo_pill, "modulate", Color.WHITE, 0.28)


func _refresh_warung_shop() -> void:
	if _warung_title_label != null:
		if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_5:
			_warung_title_label.text = "STOK DARURAT WARUNG (KOTAK KEJUJURAN)"
		else:
			_warung_title_label.text = "WARUNG PAK SLAMET"

	if _warung_sub_label != null:
		var phase: String = QuestManager.get_warung_phase_key()
		if phase == "ch5":
			_warung_sub_label.text = "Desa Kalirejo • Bab 5 • Desa Kosong, Stok Sangat Terbatas"
		elif phase == "day5":
			_warung_sub_label.text = "Desa Kalirejo • Hari 5 • Pasokan Kota Mulai Tersendat"
		else:
			_warung_sub_label.text = "Desa Kalirejo • Hari 4 • Bekal Lapangan & Barter Hasil Hutan"

	if _warung_saldo_label != null:
		_warung_saldo_label.text = QuestManager.format_rupiah(QuestManager.rupiah)

	if _warung_discount_badge != null:
		_warung_discount_badge.visible = QuestManager.get_warung_discount_rate() > 0.0

	# Update tab button states + Titipan ready count badge
	var ready_titipan: int = QuestManager.get_ready_titipan_count()
	for tid_v: Variant in _warung_tab_buttons.keys():
		var tid: String = str(tid_v)
		var btn: Button = _warung_tab_buttons[tid] as Button
		if btn == null:
			continue
		if tid == "titipan":
			btn.text = "Titipan Warga (%d)" % ready_titipan if ready_titipan > 0 else "Titipan Warga"
		var is_active: bool = (tid == _warung_active_tab)
		if is_active:
			btn.add_theme_stylebox_override("normal", _make_warung_box(Color(0.86, 0.72, 0.42, 0.22), Color(0.92, 0.76, 0.42, 0.85), 8, 1, 10, 6))
			btn.add_theme_stylebox_override("hover", _make_warung_box(Color(0.86, 0.72, 0.42, 0.28), Color(0.95, 0.82, 0.48, 0.92), 8, 1, 10, 6))
			btn.add_theme_color_override("font_color", Color(0.98, 0.92, 0.76))
		else:
			btn.add_theme_stylebox_override("normal", _make_warung_box(Color(1.0, 1.0, 1.0, 0.05), Color(1.0, 1.0, 1.0, 0.14), 8, 1, 10, 6))
			btn.add_theme_stylebox_override("hover", _make_warung_box(Color(1.0, 1.0, 1.0, 0.11), Color(1.0, 1.0, 1.0, 0.26), 8, 1, 10, 6))
			btn.add_theme_color_override("font_color", Color(0.76, 0.80, 0.86))

	if _warung_content_vb == null:
		return
	for child: Node in _warung_content_vb.get_children():
		child.queue_free()

	match _warung_active_tab:
		"buy":
			_populate_warung_buy_tab()
		"upgrade":
			_populate_warung_upgrade_tab()
		"sell":
			_populate_warung_sell_tab()
		"titipan":
			_populate_warung_titipan_tab()


func _make_warung_icon_box(icon_path: String, box_px: int = 58) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	frame.custom_minimum_size = Vector2(box_px, box_px)
	frame.add_theme_stylebox_override("panel", _make_warung_box(Color(0.03, 0.04, 0.055, 0.92), Color(1.0, 1.0, 1.0, 0.12), 10, 1, 5, 5))
	var tex: TextureRect = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if ResourceLoader.exists(icon_path):
		tex.texture = ResourceLoader.load(icon_path) as Texture2D
	frame.add_child(tex)
	return frame


func _make_warung_action_btn(label_txt: String, accent_green: bool, enabled: bool) -> Button:
	var btn: Button = Button.new()
	btn.text = label_txt
	btn.disabled = not enabled
	btn.focus_mode = Control.FOCUS_ALL
	btn.custom_minimum_size = Vector2(94, 34)
	btn.add_theme_font_size_override("font_size", 12)
	if not enabled:
		btn.add_theme_stylebox_override("disabled", _make_warung_box(Color(1.0, 1.0, 1.0, 0.04), Color(1.0, 1.0, 1.0, 0.10), 8, 1, 10, 4))
		btn.add_theme_color_override("font_disabled_color", Color(0.50, 0.54, 0.60))
	elif accent_green:
		btn.add_theme_stylebox_override("normal", _make_warung_box(Color(0.14, 0.34, 0.22, 0.92), Color(0.42, 0.82, 0.56, 0.78), 8, 1, 10, 4))
		btn.add_theme_stylebox_override("hover", _make_warung_box(Color(0.18, 0.42, 0.28, 0.96), Color(0.52, 0.90, 0.64, 0.92), 8, 1, 10, 4))
		btn.add_theme_stylebox_override("pressed", _make_warung_box(Color(0.10, 0.26, 0.16, 0.96), Color(0.38, 0.78, 0.52, 0.85), 8, 1, 10, 4))
		btn.add_theme_color_override("font_color", Color(0.92, 0.99, 0.94))
	else:
		btn.add_theme_stylebox_override("normal", _make_warung_box(Color(0.34, 0.24, 0.08, 0.92), Color(0.88, 0.68, 0.30, 0.78), 8, 1, 10, 4))
		btn.add_theme_stylebox_override("hover", _make_warung_box(Color(0.42, 0.30, 0.10, 0.96), Color(0.95, 0.78, 0.38, 0.92), 8, 1, 10, 4))
		btn.add_theme_stylebox_override("pressed", _make_warung_box(Color(0.26, 0.18, 0.06, 0.96), Color(0.82, 0.62, 0.26, 0.85), 8, 1, 10, 4))
		btn.add_theme_color_override("font_color", Color(0.99, 0.94, 0.82))
	return btn


func _populate_warung_buy_tab() -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_warung_content_vb.add_child(grid)

	for entry: Dictionary in QuestManager.get_warung_buy_catalog():
		var item_id: String = str(entry["id"])
		var item_name: String = str(entry["name"])
		var item_eff: String = str(entry["effect"])
		var base_price: int = int(entry["price"])
		var final_price: int = QuestManager.get_warung_price(base_price)
		var base_stock: int = int(entry["stock"])
		var max_s: int = QuestManager.get_warung_stock_max(base_stock)
		var rem_s: int = QuestManager.get_warung_stock_remaining(item_id, base_stock)
		var owned_qty: int = int(QuestManager.consumables.get(item_id, 0))
		var can_buy: bool = (rem_s > 0) and (QuestManager.rupiah >= final_price)

		var item_card: PanelContainer = PanelContainer.new()
		item_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var border_c: Color = Color(1.0, 1.0, 1.0, 0.13) if rem_s > 0 else Color(0.85, 0.35, 0.35, 0.22)
		item_card.add_theme_stylebox_override("panel", _make_warung_box(Color(0.065, 0.08, 0.105, 0.92), border_c, 10, 1, 12, 10))
		grid.add_child(item_card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		item_card.add_child(row)

		row.add_child(_make_warung_icon_box(str(entry["icon"]), 58))

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 3)
		row.add_child(info_vb)

		var name_lbl: Label = Label.new()
		name_lbl.text = item_name
		name_lbl.add_theme_font_size_override("font_size", 13)
		name_lbl.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
		info_vb.add_child(name_lbl)

		var eff_lbl: Label = Label.new()
		eff_lbl.text = item_eff
		eff_lbl.add_theme_font_size_override("font_size", 11)
		eff_lbl.add_theme_color_override("font_color", Color(0.56, 0.88, 0.66))
		info_vb.add_child(eff_lbl)

		var meta_lbl: Label = Label.new()
		var stock_str: String = "Stok %d/%d" % [rem_s, max_s] if rem_s > 0 else "Stok Habis"
		meta_lbl.text = "%s  •  Tas: %d" % [stock_str, owned_qty]
		meta_lbl.add_theme_font_size_override("font_size", 10)
		meta_lbl.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80) if rem_s > 0 else Color(0.92, 0.48, 0.48))
		info_vb.add_child(meta_lbl)

		var foot: HBoxContainer = HBoxContainer.new()
		foot.add_theme_constant_override("separation", 8)
		info_vb.add_child(foot)

		var price_lbl: Label = Label.new()
		price_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		price_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		price_lbl.text = QuestManager.format_rupiah(final_price)
		price_lbl.add_theme_font_size_override("font_size", 12)
		price_lbl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.48) if final_price < base_price else Color(0.92, 0.90, 0.84))
		foot.add_child(price_lbl)

		var buy_btn: Button = _make_warung_action_btn("Habis" if rem_s <= 0 else "Beli", true, can_buy)
		buy_btn.custom_minimum_size = Vector2(72, 30)
		buy_btn.pressed.connect(func() -> void:
			if QuestManager.buy_warung_item(item_id, final_price, item_name, false, base_stock):
				_pulse_warung_saldo(false)
			_refresh_warung_shop()
		)
		foot.add_child(buy_btn)


func _populate_warung_upgrade_tab() -> void:
	for entry: Dictionary in QuestManager.get_warung_upgrade_catalog():
		var upg_id: String = str(entry["id"])
		var upg_name: String = str(entry["name"])
		var upg_eff: String = str(entry["effect"])
		var upg_desc: String = str(entry["desc"])
		var base_price: int = int(entry["price"])
		var final_price: int = QuestManager.get_warung_price(base_price)
		var owned: bool = QuestManager.has_upgrade(upg_id)
		var can_buy: bool = (not owned) and (QuestManager.rupiah >= final_price)

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bc: Color = Color(0.38, 0.80, 0.54, 0.55) if owned else Color(1.0, 1.0, 1.0, 0.14)
		card.add_theme_stylebox_override("panel", _make_warung_box(Color(0.065, 0.08, 0.105, 0.92), bc, 10, 1, 14, 12))
		_warung_content_vb.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		row.add_child(_make_warung_icon_box(str(entry["icon"]), 62))

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 3)
		row.add_child(info_vb)

		var title_lbl: Label = Label.new()
		title_lbl.text = upg_name
		title_lbl.add_theme_font_size_override("font_size", 14)
		title_lbl.add_theme_color_override("font_color", Color(0.97, 0.95, 0.90))
		info_vb.add_child(title_lbl)

		var eff_lbl: Label = Label.new()
		eff_lbl.text = upg_eff
		eff_lbl.add_theme_font_size_override("font_size", 11)
		eff_lbl.add_theme_color_override("font_color", Color(0.58, 0.90, 0.68))
		info_vb.add_child(eff_lbl)

		var desc_lbl: Label = Label.new()
		desc_lbl.text = upg_desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.add_theme_color_override("font_color", Color(0.68, 0.72, 0.78))
		info_vb.add_child(desc_lbl)

		if owned:
			var badge: PanelContainer = PanelContainer.new()
			badge.add_theme_stylebox_override("panel", _make_warung_box(Color(0.12, 0.30, 0.18, 0.90), Color(0.42, 0.84, 0.56, 0.75), 8, 1, 12, 8))
			row.add_child(badge)
			var bl: Label = Label.new()
			bl.text = "TERPASANG"
			bl.add_theme_font_size_override("font_size", 11)
			bl.add_theme_color_override("font_color", Color(0.76, 0.98, 0.82))
			badge.add_child(bl)
		else:
			var right_vb: VBoxContainer = VBoxContainer.new()
			right_vb.add_theme_constant_override("separation", 4)
			right_vb.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_child(right_vb)

			var pl: Label = Label.new()
			pl.text = QuestManager.format_rupiah(final_price)
			pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			pl.add_theme_font_size_override("font_size", 12)
			pl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.48))
			right_vb.add_child(pl)

			var btn: Button = _make_warung_action_btn("Pasang", false, can_buy)
			btn.pressed.connect(func() -> void:
				if QuestManager.buy_warung_item(upg_id, final_price, upg_name, true, 99):
					_pulse_warung_saldo(false)
				_refresh_warung_shop()
			)
			right_vb.add_child(btn)


func _populate_warung_sell_tab() -> void:
	var hint: Label = Label.new()
	hint.text = "Pak Slamet membeli hasil hutan dari sekitar Pos Sektor IV untuk tambahan biaya bekal & upgrade."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80))
	_warung_content_vb.add_child(hint)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_warung_content_vb.add_child(grid)

	for entry: Dictionary in QuestManager.get_warung_sell_catalog():
		var item_id: String = str(entry["id"])
		var item_name: String = str(entry["name"])
		var sell_price: int = int(entry["price"])
		var qty: int = int(QuestManager.consumables.get(item_id, 0))

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_warung_box(Color(0.065, 0.08, 0.105, 0.90), Color(1.0, 1.0, 1.0, 0.13 if qty > 0 else 0.06), 10, 1, 12, 10))
		grid.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		row.add_child(_make_warung_icon_box(str(entry["icon"]), 50))

		var ivb: VBoxContainer = VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ivb.add_theme_constant_override("separation", 2)
		row.add_child(ivb)

		var nl: Label = Label.new()
		nl.text = item_name
		nl.add_theme_font_size_override("font_size", 13)
		nl.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90) if qty > 0 else Color(0.58, 0.62, 0.68))
		ivb.add_child(nl)

		var ql: Label = Label.new()
		ql.text = "Di tas: x%d  •  +%s" % [qty, QuestManager.format_rupiah(sell_price)]
		ql.add_theme_font_size_override("font_size", 11)
		ql.add_theme_color_override("font_color", Color(0.64, 0.92, 0.72) if qty > 0 else Color(0.52, 0.56, 0.62))
		ivb.add_child(ql)

		var sell_btn: Button = _make_warung_action_btn("Jual 1", false, qty > 0)
		sell_btn.custom_minimum_size = Vector2(74, 32)
		sell_btn.pressed.connect(func() -> void:
			if QuestManager.sell_forest_item(item_id, sell_price, item_name):
				_pulse_warung_saldo(true)
			_refresh_warung_shop()
		)
		row.add_child(sell_btn)


func _populate_warung_titipan_tab() -> void:
	var hint: Label = Label.new()
	hint.text = "Titipan opsional warga Desa Kalirejo. Selesaikan sambil patroli untuk uang tambahan, diskon warung, dan perlengkapan khusus."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80))
	_warung_content_vb.add_child(hint)

	for t: Dictionary in QuestManager.get_titipan_catalog():
		var tid: String = str(t["id"])
		var done: bool = bool(t["done"])
		var can_claim: bool = bool(t["can_claim"])

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bc: Color = Color(0.38, 0.80, 0.54, 0.55) if done else (Color(0.92, 0.76, 0.36, 0.70) if can_claim else Color(1.0, 1.0, 1.0, 0.14))
		card.add_theme_stylebox_override("panel", _make_warung_box(Color(0.065, 0.08, 0.105, 0.92), bc, 10, 1, 14, 12))
		_warung_content_vb.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		row.add_child(_make_warung_icon_box(str(t["icon"]), 56))

		var ivb: VBoxContainer = VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ivb.add_theme_constant_override("separation", 3)
		row.add_child(ivb)

		var tl: Label = Label.new()
		tl.text = "%s  •  %s" % [str(t["title"]), str(t["giver"])]
		tl.add_theme_font_size_override("font_size", 13)
		tl.add_theme_color_override("font_color", Color(0.97, 0.95, 0.90))
		ivb.add_child(tl)

		var dl: Label = Label.new()
		dl.text = str(t["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", Color(0.70, 0.74, 0.80))
		ivb.add_child(dl)

		var pl: Label = Label.new()
		pl.text = "%s   |   Hadiah: %s" % [str(t["progress_text"]), str(t["reward_text"])]
		pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pl.add_theme_font_size_override("font_size", 11)
		pl.add_theme_color_override("font_color", Color(0.58, 0.90, 0.68) if (can_claim or done) else Color(0.92, 0.78, 0.46))
		ivb.add_child(pl)

		if done:
			var badge: PanelContainer = PanelContainer.new()
			badge.add_theme_stylebox_override("panel", _make_warung_box(Color(0.12, 0.30, 0.18, 0.90), Color(0.42, 0.84, 0.56, 0.75), 8, 1, 12, 8))
			row.add_child(badge)
			var bl: Label = Label.new()
			bl.text = "SELESAI"
			bl.add_theme_font_size_override("font_size", 11)
			bl.add_theme_color_override("font_color", Color(0.76, 0.98, 0.82))
			badge.add_child(bl)
		else:
			var claim_btn: Button = _make_warung_action_btn("Serahkan" if can_claim else "Belum Cukup", true, can_claim)
			claim_btn.custom_minimum_size = Vector2(106, 36)
			claim_btn.pressed.connect(func() -> void:
				if QuestManager.claim_titipan_warga(tid):
					_pulse_warung_saldo(true)
				_refresh_warung_shop()
			)
			row.add_child(claim_btn)


func set_benchmark_mode(on: bool) -> void:
	if on:
		if _main_menu_panel != null:
			_main_menu_panel.visible = false
		if _pause_panel != null:
			_pause_panel.visible = false
		if _settings_panel != null:
			_settings_panel.visible = false
		if _gameplay_hud != null:
			_gameplay_hud.visible = false
	else:
		_on_state_changed(GameManager.state)


func _apply_mobile_safe_area() -> void:
	if not (OS.has_feature("mobile") or OS.has_feature("android")):
		return
	var win_size: Vector2 = Vector2(DisplayServer.window_get_size())
	var ui_size: Vector2 = get_viewport_rect().size
	if win_size.x <= 1.0 or win_size.y <= 1.0 or ui_size.x <= 1.0 or ui_size.y <= 1.0:
		return
	var win_rect: Rect2 = Rect2(Vector2(DisplayServer.window_get_position()), win_size)
	var safe_rect: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	var inner: Rect2 = safe_rect.intersection(win_rect)
	if not inner.has_area():
		return
	var scale_u: Vector2 = ui_size / win_size
	var pad_left: float = maxf(0.0, (inner.position.x - win_rect.position.x) * scale_u.x)
	var pad_top: float = maxf(0.0, (inner.position.y - win_rect.position.y) * scale_u.y)
	var pad_right: float = maxf(0.0, (win_rect.end.x - inner.end.x) * scale_u.x)
	var pad_bottom: float = maxf(0.0, (win_rect.end.y - inner.end.y) * scale_u.y)

	if _stats_panel != null and is_instance_valid(_stats_panel):
		_stats_panel.position = Vector2(18.0 + pad_left, 18.0 + pad_top)
		_sync_hunger_alert_pos()
	if _top_center_hud != null and is_instance_valid(_top_center_hud):
		_top_center_hud.offset_top = 16.0 + pad_top
		_top_center_hud.offset_bottom = 98.0 + pad_top
	if _top_right_hud != null and is_instance_valid(_top_right_hud):
		_top_right_hud.offset_left = -182.0 - pad_right
		_top_right_hud.offset_right = -18.0 - pad_right
		_top_right_hud.offset_top = 18.0 + pad_top
	if _cutscene_sub_bg != null and is_instance_valid(_cutscene_sub_bg):
		_cutscene_sub_bg.offset_left = 48.0 + pad_left
		_cutscene_sub_bg.offset_right = -48.0 - pad_right
		_cutscene_sub_bg.offset_bottom = -12.0 - pad_bottom
	if _autosave_pill != null and is_instance_valid(_autosave_pill):
		_autosave_pill.offset_left = 18.0 + pad_left
		_autosave_pill.offset_top = 18.0 + pad_top
	_apply_touch_hud_customization()


func _apply_subtitle_size_style() -> void:
	var sz_idx: int = clampi(GameManager.gfx_subtitle_size, 0, 2)
	var px: int = 17 if sz_idx == 0 else (20 if sz_idx == 1 else 23)
	if _cutscene_sub_label != null and is_instance_valid(_cutscene_sub_label):
		_cutscene_sub_label.add_theme_font_size_override("font_size", px)
	if _cutscene_bar_bot != null and is_instance_valid(_cutscene_bar_bot):
		_cutscene_bar_bot.offset_top = -98 if sz_idx == 0 else (-110 if sz_idx == 1 else -124)
	if _cutscene_sub_bg != null and is_instance_valid(_cutscene_sub_bg):
		_cutscene_sub_bg.offset_top = -90 if sz_idx == 0 else (-100 if sz_idx == 1 else -114)
		if GameManager.gfx_subtitle_bg:
			var sb_sub: StyleBoxFlat = _make_box_style(Color(0.015, 0.018, 0.024, 0.45), Color(0.0, 0.0, 0.0, 0.0), 0, 0)
			sb_sub.content_margin_left = 18.0
			sb_sub.content_margin_right = 18.0
			sb_sub.content_margin_top = 8.0
			sb_sub.content_margin_bottom = 8.0
			_cutscene_sub_bg.add_theme_stylebox_override("panel", sb_sub)
		else:
			var sb_empty: StyleBoxEmpty = StyleBoxEmpty.new()
			sb_empty.content_margin_left = 10.0
			sb_empty.content_margin_right = 10.0
			sb_empty.content_margin_top = 4.0
			sb_empty.content_margin_bottom = 4.0
			_cutscene_sub_bg.add_theme_stylebox_override("panel", sb_empty)
	if _sub_bg_chk != null and is_instance_valid(_sub_bg_chk):
		_sub_bg_chk.set_pressed_no_signal(GameManager.gfx_subtitle_bg)
	for i: int in range(_sub_size_btns.size()):
		var b: Button = _sub_size_btns[i]
		if is_instance_valid(b):
			var active: bool = (i == sz_idx)
			b.add_theme_stylebox_override("normal", _make_box_style(
				Color(1.0, 1.0, 1.0, 0.16) if active else Color(0.05, 0.06, 0.08, 0.68),
				Color(1.0, 1.0, 1.0, 0.68) if active else Color(1.0, 1.0, 1.0, 0.14),
				6, 1
			))
			b.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if active else Color(0.76, 0.78, 0.82))


func _refresh_shake_scale_buttons() -> void:
	var active_idx: int = 0 if GameManager.camera_shake_scale <= 0.1 else (1 if GameManager.camera_shake_scale < 0.75 else 2)
	for i: int in range(_shake_scale_btns.size()):
		var b: Button = _shake_scale_btns[i]
		if is_instance_valid(b):
			var active: bool = (i == active_idx)
			b.add_theme_stylebox_override("normal", _make_box_style(
				Color(1.0, 1.0, 1.0, 0.16) if active else Color(0.05, 0.06, 0.08, 0.68),
				Color(1.0, 1.0, 1.0, 0.68) if active else Color(1.0, 1.0, 1.0, 0.14),
				6, 1
			))
			b.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if active else Color(0.76, 0.78, 0.82))


func _open_chapter_select_panel() -> void:
	if _chapter_select_panel == null:
		_build_chapter_select_panel()
	_refresh_chapter_select_ui()
	_chapter_select_panel.visible = true


func _build_chapter_select_panel() -> void:
	_chapter_select_panel = Control.new()
	_chapter_select_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapter_select_panel.visible = false
	_chapter_select_panel.z_index = 45
	add_child(_chapter_select_panel)

	_chapter_select_panel.add_child(_make_frosted_backdrop(Color(0.014, 0.018, 0.026, 0.64), 6.2))

	var card: PanelContainer = PanelContainer.new()
	card.anchor_left = 0.08
	card.anchor_right = 0.92
	card.anchor_top = 0.05
	card.anchor_bottom = 0.95
	card.offset_left = 0
	card.offset_right = 0
	card.offset_top = 0
	card.offset_bottom = 0
	card.add_theme_stylebox_override("panel", _make_pc_glass_panel())
	_chapter_select_panel.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_vb)

	var ttl: Label = Label.new()
	_bind_loc(ttl, "chselect_title")
	ttl.add_theme_font_size_override("font_size", 19)
	ttl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	title_vb.add_child(ttl)

	_chapter_select_sub_lbl = Label.new()
	_chapter_select_sub_lbl.add_theme_font_size_override("font_size", 13)
	_chapter_select_sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.84, 0.88))
	title_vb.add_child(_chapter_select_sub_lbl)

	var close_btn: Button = _make_menu_button("Tutup", false)
	close_btn.custom_minimum_size = Vector2(96, 40)
	close_btn.pressed.connect(func() -> void: _chapter_select_panel.visible = false)
	hdr.add_child(close_btn)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	_chapter_select_list = VBoxContainer.new()
	_chapter_select_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chapter_select_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_chapter_select_list)


func _refresh_chapter_select_ui() -> void:
	if _chapter_select_panel == null or _chapter_select_list == null:
		return
	var unlocked_cnt: int = AchievementManager.get_unlocked_chapters_count()
	var total_cnt: int = AchievementManager.get_total_chapters_count()
	var end_cnt: int = GameManager.get_profile_ending_count()
	var ev_cnt: int = GameManager.get_profile_evidence_count()
	var nm_tag: String = Loc.t("chselect_nightmare_done") if GameManager.profile_nightmare_cleared else ""
	if _chapter_select_sub_lbl != null:
		_chapter_select_sub_lbl.text = Loc.tf("chselect_sub", [unlocked_cnt, total_cnt, end_cnt, ev_cnt, nm_tag])
	for ch: Node in _chapter_select_list.get_children():
		ch.queue_free()
	# Galeri Ending Permanen (clean monochrome glass)
	var eg_card: PanelContainer = PanelContainer.new()
	eg_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eg_card.add_theme_stylebox_override("panel", _make_box_style(Color(1.0, 1.0, 1.0, 0.05), Color(1.0, 1.0, 1.0, 0.22), 10, 1))
	_chapter_select_list.add_child(eg_card)
	var eg_m: MarginContainer = MarginContainer.new()
	eg_m.add_theme_constant_override("margin_left", 12)
	eg_m.add_theme_constant_override("margin_right", 12)
	eg_m.add_theme_constant_override("margin_top", 8)
	eg_m.add_theme_constant_override("margin_bottom", 8)
	eg_card.add_child(eg_m)
	var eg_vb: VBoxContainer = VBoxContainer.new()
	eg_vb.add_theme_constant_override("separation", 4)
	eg_m.add_child(eg_vb)
	var eg_hdr: Label = Label.new()
	eg_hdr.text = Loc.tf("chselect_ending_gallery", [end_cnt])
	eg_hdr.add_theme_font_size_override("font_size", 13)
	eg_hdr.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	eg_vb.add_child(eg_hdr)
	for end_def: Dictionary in GameManager.ENDING_CATALOG:
		var eid: String = str(end_def.get("id", ""))
		var e_open: bool = GameManager.is_ending_unlocked(eid)
		var e_lbl: Label = Label.new()
		e_lbl.text = (Loc.t("chselect_unlocked") + str(end_def.get("title", ""))) if e_open else (Loc.t("chselect_locked") + str(end_def.get("hint", "")))
		e_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e_lbl.add_theme_font_size_override("font_size", 11)
		e_lbl.add_theme_color_override("font_color", Color(0.90, 0.94, 0.96) if e_open else Color(0.54, 0.58, 0.64))
		eg_vb.add_child(e_lbl)
	for entry: Dictionary in AchievementManager.CHAPTER_CATALOG:
		var cid: int = int(entry.get("id", 1))
		var is_open: bool = AchievementManager.is_chapter_unlocked(cid)
		var c_card: PanelContainer = PanelContainer.new()
		c_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg_c: Color = Color(1.0, 1.0, 1.0, 0.07) if is_open else Color(0.05, 0.06, 0.08, 0.76)
		var bd_c: Color = Color(1.0, 1.0, 1.0, 0.32) if is_open else Color(1.0, 1.0, 1.0, 0.11)
		c_card.add_theme_stylebox_override("panel", _make_box_style(bg_c, bd_c, 10, 1))
		_chapter_select_list.add_child(c_card)

		var cm: MarginContainer = MarginContainer.new()
		cm.add_theme_constant_override("margin_left", 12)
		cm.add_theme_constant_override("margin_right", 12)
		cm.add_theme_constant_override("margin_top", 9)
		cm.add_theme_constant_override("margin_bottom", 9)
		c_card.add_child(cm)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		cm.add_child(row)

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		row.add_child(info_vb)

		var title_l: Label = Label.new()
		title_l.text = "%s - %s" % [str(entry.get("code", "")), str(entry.get("title", "")) if is_open else "Terkunci"]
		title_l.add_theme_font_size_override("font_size", 15)
		title_l.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99) if is_open else Color(0.58, 0.62, 0.68))
		info_vb.add_child(title_l)

		var desc_l: Label = Label.new()
		desc_l.text = str(entry.get("desc", "")) if is_open else "Capai bab ini dalam alur cerita untuk membukanya."
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.add_theme_font_size_override("font_size", 12)
		desc_l.add_theme_color_override("font_color", Color(0.78, 0.82, 0.86) if is_open else Color(0.50, 0.54, 0.60))
		info_vb.add_child(desc_l)

		var play_btn: Button = _make_menu_button("Mainkan" if is_open else "Terkunci", is_open)
		play_btn.custom_minimum_size = Vector2(108, 42)
		play_btn.disabled = not is_open
		var ch_enum: GameManager.ChapterId = cid as GameManager.ChapterId
		play_btn.pressed.connect(func() -> void:
			_chapter_select_panel.visible = false
			_trigger_menu_game_launch(func() -> void: GameManager.start_new_game(ch_enum == GameManager.ChapterId.CHAPTER_1, ch_enum))
		)
		row.add_child(play_btn)


func _build_autosave_indicator() -> void:
	_autosave_pill = PanelContainer.new()
	_autosave_pill.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_autosave_pill.offset_left = 18
	_autosave_pill.offset_top = 18
	_autosave_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_autosave_pill.visible = false
	_autosave_pill.z_index = 45
	var sb_as: StyleBoxFlat = _make_box_style(Color(0.03, 0.035, 0.045, 0.84), Color(1.0, 1.0, 1.0, 0.22), 14, 1)
	sb_as.content_margin_left = 12.0
	sb_as.content_margin_right = 14.0
	sb_as.content_margin_top = 6.0
	sb_as.content_margin_bottom = 6.0
	_autosave_pill.add_theme_stylebox_override("panel", sb_as)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_autosave_pill.add_child(row)
	var dot: Panel = Panel.new()
	dot.custom_minimum_size = Vector2(8, 8)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_theme_stylebox_override("panel", _make_box_style(Color(0.95, 0.97, 1.0, 0.95), Color(1.0, 1.0, 1.0, 0.0), 4, 0))
	row.add_child(dot)
	_autosave_lbl = Label.new()
	_autosave_lbl.text = "PROGRES TERSIMPAN"
	_autosave_lbl.add_theme_font_size_override("font_size", 11)
	_autosave_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.99))
	_autosave_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_autosave_lbl)
	add_child(_autosave_pill)


func _show_autosave_indicator(label_text: String = "") -> void:
	if label_text.is_empty():
		label_text = Loc.t("autosave_saved")
	if _autosave_pill == null or _autosave_lbl == null:
		return
	_autosave_lbl.text = label_text
	if _autosave_tween != null and _autosave_tween.is_valid():
		_autosave_tween.kill()
	_autosave_pill.visible = true
	_autosave_pill.modulate.a = 0.0
	_autosave_tween = create_tween()
	_autosave_tween.tween_property(_autosave_pill, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_autosave_tween.tween_interval(1.60)
	_autosave_tween.tween_property(_autosave_pill, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_autosave_tween.tween_callback(func() -> void:
		if _autosave_pill != null:
			_autosave_pill.visible = false
	)


func _on_gamepad_mode_changed(active: bool) -> void:
	if _touch_layer != null:
		_touch_layer.visible = (not _cutscene_active) and (GameManager.state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()
	if _runner_controls_overlay != null:
		_runner_controls_overlay.visible = _runner_controls_enabled and (GameManager.state == GameManager.GameState.PLAYING) and GameManager.is_touch_mode()
	if _opt_camera_mode_btn != null and is_instance_valid(_opt_camera_mode_btn):
		_opt_camera_mode_btn.text = "Mode Kamera: %s" % ("Third Person (RE4)" if GameManager.third_person_camera else "First Person")
	if _opt_renderer_btn != null and is_instance_valid(_opt_renderer_btn):
		var ren_txt: String = "Vulkan" if GameManager.is_active_vulkan_renderer() else "GLES3 (Stabil)"
		_opt_renderer_btn.text = "Renderer Android: %s" % ren_txt
	_update_cam_mode_hud_icon()
	if _opt_touch_toggle_btn != null and is_instance_valid(_opt_touch_toggle_btn):
		_opt_touch_toggle_btn.text = "Mode Kontrol: %s" % ("Sentuh Android" if GameManager.is_touch_mode() else ("Gamepad Bluetooth" if GameManager.gamepad_active else "Keyboard & Mouse"))
	for sc: ScrollContainer in _touch_scroll_containers:
		if sc != null and is_instance_valid(sc):
			sc.follow_focus = active
	if active:
		call_deferred("_ensure_gamepad_focus_on_top_panel")


func _refresh_touch_scale_buttons() -> void:
	var scales: Array[float] = [0.85, 1.0, 1.20]
	for i: int in range(_touch_scale_btns.size()):
		var b: Button = _touch_scale_btns[i]
		if is_instance_valid(b):
			var active: bool = absf(GameManager.hud_touch_scale - scales[i]) < 0.06
			b.add_theme_stylebox_override("normal", _make_box_style(
				Color(1.0, 1.0, 1.0, 0.16) if active else Color(0.05, 0.06, 0.08, 0.68),
				Color(1.0, 1.0, 1.0, 0.68) if active else Color(1.0, 1.0, 1.0, 0.14),
				6, 1
			))
			b.add_theme_color_override("font_color", Color(0.98, 0.99, 1.0) if active else Color(0.76, 0.78, 0.82))


func _apply_touch_hud_customization() -> void:
	if _touch_layer == null or not is_instance_valid(_touch_layer):
		return
	var s: float = clampf(GameManager.hud_touch_scale, 0.80, 1.25)
	_touch_layer.modulate.a = clampf(GameManager.hud_touch_opacity, 0.40, 1.00)
	var left_hand: bool = GameManager.hud_left_handed
	if _joy_base != null and is_instance_valid(_joy_base):
		if left_hand:
			_joy_base.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			_joy_base.offset_left = -190
			_joy_base.offset_top = -186
			_joy_base.offset_right = -34
			_joy_base.offset_bottom = -30
			_joy_base.pivot_offset = Vector2(156, 156)
		else:
			_joy_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			_joy_base.offset_left = 78
			_joy_base.offset_top = -186
			_joy_base.offset_right = 234
			_joy_base.offset_bottom = -30
			_joy_base.pivot_offset = Vector2(0, 156)
		_joy_base.scale = Vector2(s, s)
	if _sprint_touch_btn != null and is_instance_valid(_sprint_touch_btn):
		if left_hand:
			_sprint_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			_sprint_touch_btn.offset_left = 22
			_sprint_touch_btn.offset_top = -142
			_sprint_touch_btn.offset_right = 138
			_sprint_touch_btn.offset_bottom = -26
			_sprint_touch_btn.pivot_offset = Vector2(0, 116)
		else:
			_sprint_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			_sprint_touch_btn.offset_left = -138
			_sprint_touch_btn.offset_top = -142
			_sprint_touch_btn.offset_right = -22
			_sprint_touch_btn.offset_bottom = -26
			_sprint_touch_btn.pivot_offset = Vector2(116, 116)
		_sprint_touch_btn.scale = Vector2(s, s)
	if _interact_touch_btn != null and is_instance_valid(_interact_touch_btn):
		var gap_x: float = 156.0 + (s - 1.0) * 120.0
		if left_hand:
			_interact_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			_interact_touch_btn.offset_left = gap_x
			_interact_touch_btn.offset_top = -138
			_interact_touch_btn.offset_right = gap_x + 108.0
			_interact_touch_btn.offset_bottom = -30
			_interact_touch_btn.pivot_offset = Vector2(0, 108)
		else:
			_interact_touch_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			_interact_touch_btn.offset_left = -(gap_x + 108.0)
			_interact_touch_btn.offset_top = -138
			_interact_touch_btn.offset_right = -gap_x
			_interact_touch_btn.offset_bottom = -30
			_interact_touch_btn.pivot_offset = Vector2(108, 108)
		_interact_touch_btn.scale = Vector2(s, s)
	var aux_btns: Array[Button] = [_stone_touch_btn, _breath_touch_btn, _focus_touch_btn]
	for ai: int in range(aux_btns.size()):
		var ab: Button = aux_btns[ai]
		if ab == null or not is_instance_valid(ab):
			continue
		var x_off: float = 36.0 + float(ai) * 82.0 * s
		var y_off: float = 156.0 * s
		if left_hand:
			ab.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			ab.offset_left = x_off
			ab.offset_right = x_off + 68.0
			ab.offset_bottom = -y_off
			ab.offset_top = -(y_off + 68.0)
			ab.pivot_offset = Vector2(0, 68)
		else:
			ab.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			ab.offset_right = -x_off
			ab.offset_left = -(x_off + 68.0)
			ab.offset_bottom = -y_off
			ab.offset_top = -(y_off + 68.0)
			ab.pivot_offset = Vector2(68, 68)
		ab.scale = Vector2(s, s)
	if _ch7_handgun_toggle_btn != null and is_instance_valid(_ch7_handgun_toggle_btn):
		var top_y: float = 156.0 + (s - 1.0) * 120.0
		if left_hand:
			_ch7_handgun_toggle_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			_ch7_handgun_toggle_btn.offset_left = 42.0
			_ch7_handgun_toggle_btn.offset_top = -(top_y + 76.0)
			_ch7_handgun_toggle_btn.offset_right = 118.0
			_ch7_handgun_toggle_btn.offset_bottom = -top_y
			_ch7_handgun_toggle_btn.pivot_offset = Vector2(0.0, 76.0)
		else:
			_ch7_handgun_toggle_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			_ch7_handgun_toggle_btn.offset_left = -118.0
			_ch7_handgun_toggle_btn.offset_top = -(top_y + 76.0)
			_ch7_handgun_toggle_btn.offset_right = -42.0
			_ch7_handgun_toggle_btn.offset_bottom = -top_y
			_ch7_handgun_toggle_btn.pivot_offset = Vector2(76.0, 76.0)
		_ch7_handgun_toggle_btn.scale = Vector2(s, s)
	_refresh_touch_scale_buttons()

func _play_fana_intro_splash() -> void:
	if _fana_intro_played:
		return
	_fana_intro_played = true
	if DisplayServer.get_name() == "headless":
		return

	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "FaNaIntroLayer"
	layer.layer = 125
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	_fana_intro_layer = layer

	var overlay: ColorRect = ColorRect.new()
	overlay.name = "FaNaIntroOverlay"
	overlay.color = Color(0.0, 0.0, 0.0, 1.0)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(overlay)
	_fana_intro_overlay = overlay

	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var vp_w: float = maxf(vp_size.x, 640.0)
	var vp_h: float = maxf(vp_size.y, 360.0)
	var stage_scale: float = clampf(minf((vp_w * 0.48) / 640.0, (vp_h * 0.56) / 345.0), 0.36, 0.85)
	var scaled_w: float = 640.0 * stage_scale
	var scaled_h: float = 345.0 * stage_scale

	# Explicit center-anchored stage (no CenterContainer frame-0 layout lag)
	var stage_box: Control = Control.new()
	stage_box.anchor_left = 0.5
	stage_box.anchor_top = 0.5
	stage_box.anchor_right = 0.5
	stage_box.anchor_bottom = 0.5
	stage_box.offset_left = -scaled_w * 0.5
	stage_box.offset_top = -scaled_h * 0.5
	stage_box.offset_right = scaled_w * 0.5
	stage_box.offset_bottom = scaled_h * 0.5
	stage_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(stage_box)

	var stage: Control = Control.new()
	stage.position = Vector2.ZERO
	stage.size = Vector2(640.0, 345.0)
	stage.scale = Vector2(stage_scale, stage_scale)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_box.add_child(stage)

	_fana_intro_t = 0.0
	_fana_intro_warmup = 0
	_fana_intro_skipping = false
	_fana_intro_skip_t = 0.0
	_fana_intro_pieces.clear()
	_fana_intro_sub_clip = null
	_fana_intro_fallback_tr = null

	var has_pieces: bool = ResourceLoader.exists("res://assets/textures/ui/fana_intro/fana_p_F.png")
	if has_pieces:
		var defs: Array = [
			["fana_p_F.png", 89.0, 101.0, 107.0, 162.0, 0.08, 0.36, "pop"],
			["fana_p_mullet.png", 25.0, 25.0, 194.0, 244.0, 0.26, 0.46, "hair_l"],
			["fana_p_a1.png", 186.0, 137.0, 108.0, 128.0, 0.44, 0.34, "pop"],
			["fana_p_N.png", 342.0, 126.0, 120.0, 137.0, 0.62, 0.36, "pop"],
			["fana_p_hairN.png", 296.0, 50.0, 211.0, 219.0, 0.78, 0.46, "hair_t"],
			["fana_p_a2.png", 507.0, 137.0, 109.0, 128.0, 0.98, 0.34, "pop"],
		]
		for item in defs:
			var tex_path: String = "res://assets/textures/ui/fana_intro/" + String(item[0])
			var tex: Texture2D = ResourceLoader.load(tex_path) as Texture2D
			if tex == null:
				continue
			var tr: TextureRect = TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var px: float = float(item[1])
			var py: float = float(item[2])
			var pw: float = float(item[3])
			var ph: float = float(item[4])
			tr.position = Vector2(px, py)
			tr.size = Vector2(pw, ph)
			tr.pivot_offset = Vector2(pw * 0.5, ph * 0.5)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
			stage.add_child(tr)
			_fana_intro_pieces.append({
				"node": tr,
				"px": px,
				"py": py,
				"delay": float(item[5]),
				"dur": float(item[6]),
				"kind": String(item[7]),
			})

		var sub_tex: Texture2D = ResourceLoader.load("res://assets/textures/ui/fana_intro/fana_p_sub.png") as Texture2D
		if sub_tex != null:
			var sub_clip: Control = Control.new()
			sub_clip.clip_contents = true
			sub_clip.position = Vector2(167.0, 297.0)
			sub_clip.size = Vector2(0.0, 34.0)
			sub_clip.modulate = Color(1.0, 1.0, 1.0, 0.0)
			sub_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stage.add_child(sub_clip)
			var sub_tr: TextureRect = TextureRect.new()
			sub_tr.texture = sub_tex
			sub_tr.position = Vector2.ZERO
			sub_tr.size = Vector2(319.0, 34.0)
			sub_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sub_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sub_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sub_clip.add_child(sub_tr)
			_fana_intro_sub_clip = sub_clip

	if _fana_intro_pieces.is_empty():
		var logo_tex: Texture2D = ResourceLoader.load("res://assets/textures/ui/fana_logo.png") as Texture2D
		if logo_tex != null:
			var fb: TextureRect = TextureRect.new()
			fb.texture = logo_tex
			fb.position = Vector2.ZERO
			fb.size = Vector2(640.0, 345.0)
			fb.pivot_offset = Vector2(320.0, 172.5)
			fb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			fb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			fb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fb.modulate = Color(1.0, 1.0, 1.0, 0.0)
			stage.add_child(fb)
			_fana_intro_fallback_tr = fb

	# Tap anywhere to skip intro smoothly
	overlay.gui_input.connect(func(ev: InputEvent) -> void:
		var pressed: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed) or (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed)
		if pressed and not _fana_intro_skipping and _fana_intro_t > 0.25:
			_fana_intro_skipping = true
			_fana_intro_skip_t = 0.0
	)


func _fana_ease_back_out(u: float) -> float:
	var c1: float = 1.70158
	var c3: float = c1 + 1.0
	var x: float = clampf(u, 0.0, 1.0) - 1.0
	return 1.0 + c3 * x * x * x + c1 * x * x


func _fana_ease_elastic_out(u: float) -> float:
	var x: float = clampf(u, 0.0, 1.0)
	if x <= 0.0:
		return 0.0
	if x >= 1.0:
		return 1.0
	var c4: float = (2.0 * PI) / 3.0
	return pow(2.0, -10.0 * x) * sin((x * 10.0 - 0.75) * c4) + 1.0


func _tick_fana_intro(delta: float) -> void:
	if _fana_intro_layer == null or not is_instance_valid(_fana_intro_layer):
		_fana_intro_layer = null
		_fana_intro_overlay = null
		return
	# Wait 3 rendered frames so Android GLES3 cold-start shader compilation never skips the intro
	if _fana_intro_warmup < 3:
		_fana_intro_warmup += 1
		return
	var dt: float = minf(delta, 0.033)
	if _fana_intro_skipping:
		_fana_intro_skip_t += dt
		var a: float = clampf(1.0 - (_fana_intro_skip_t / 0.22), 0.0, 1.0)
		if is_instance_valid(_fana_intro_overlay):
			_fana_intro_overlay.modulate.a = a
		if _fana_intro_skip_t >= 0.22:
			_finish_fana_intro()
		return

	_fana_intro_t += dt
	var t: float = _fana_intro_t

	for p in _fana_intro_pieces:
		var tr: TextureRect = p["node"] as TextureRect
		if not is_instance_valid(tr):
			continue
		var dly: float = float(p["delay"])
		var dur: float = float(p["dur"])
		var px: float = float(p["px"])
		var py: float = float(p["py"])
		var kind: String = String(p["kind"])
		if t < dly:
			tr.modulate.a = 0.0
			continue
		var u: float = clampf((t - dly) / dur, 0.0, 1.0)
		tr.modulate.a = clampf((t - dly) / 0.12, 0.0, 1.0)
		if kind == "pop":
			var eb: float = _fana_ease_back_out(u)
			tr.position = Vector2(px, lerpf(py + 44.0, py, eb))
			var sc: float = lerpf(0.45, 1.0, eb)
			tr.scale = Vector2(sc, sc)
		elif kind == "hair_l":
			var ee: float = _fana_ease_elastic_out(u)
			var eb2: float = _fana_ease_back_out(u)
			tr.position = Vector2(lerpf(px - 28.0, px, ee), lerpf(py - 32.0, py, ee))
			tr.rotation_degrees = lerpf(-16.0, 0.0, ee)
			var sc2: float = lerpf(0.75, 1.0, eb2)
			tr.scale = Vector2(sc2, sc2)
		else:
			var ee2: float = _fana_ease_elastic_out(u)
			var eb3: float = _fana_ease_back_out(u)
			tr.position = Vector2(px, lerpf(py - 40.0, py, ee2))
			tr.rotation_degrees = lerpf(10.0, 0.0, ee2)
			var sc3: float = lerpf(0.78, 1.0, eb3)
			tr.scale = Vector2(sc3, sc3)

	if _fana_intro_sub_clip != null and is_instance_valid(_fana_intro_sub_clip):
		var sub_dly: float = 1.24
		if t >= sub_dly:
			var su: float = clampf((t - sub_dly) / 0.56, 0.0, 1.0)
			var ec: float = 1.0 - pow(1.0 - su, 3.0)
			_fana_intro_sub_clip.modulate.a = clampf((t - sub_dly) / 0.18, 0.0, 1.0)
			var yu: float = clampf((t - sub_dly) / 0.28, 0.0, 1.0)
			_fana_intro_sub_clip.position.y = lerpf(297.0, 287.0, 1.0 - pow(1.0 - yu, 3.0))
			_fana_intro_sub_clip.size.x = 319.0 * ec

	if _fana_intro_fallback_tr != null and is_instance_valid(_fana_intro_fallback_tr):
		var fu: float = clampf(t / 0.65, 0.0, 1.0)
		var ef: float = _fana_ease_back_out(fu)
		_fana_intro_fallback_tr.modulate.a = clampf(t / 0.35, 0.0, 1.0)
		var fsc: float = lerpf(0.84, 1.0, ef)
		_fana_intro_fallback_tr.scale = Vector2(fsc, fsc)

	# Hold logo until 2.75s then fade cleanly into Main Menu by 3.20s
	if t >= 2.75:
		var fade_u: float = clampf((t - 2.75) / 0.45, 0.0, 1.0)
		var alpha: float = 1.0 - (fade_u * fade_u * fade_u)
		if is_instance_valid(_fana_intro_overlay):
			_fana_intro_overlay.modulate.a = alpha
		if fade_u >= 1.0:
			_finish_fana_intro()


func _finish_fana_intro() -> void:
	if _fana_intro_layer != null and is_instance_valid(_fana_intro_layer):
		_fana_intro_layer.queue_free()
	_fana_intro_layer = null
	_fana_intro_overlay = null
	_fana_intro_pieces.clear()
	_fana_intro_sub_clip = null
	_fana_intro_fallback_tr = null


func _show_renderer_confirm_modal(target_id: String) -> void:
	if _renderer_confirm_modal != null and is_instance_valid(_renderer_confirm_modal):
		_renderer_confirm_modal.queue_free()
		_renderer_confirm_modal = null
	var want_vulkan: bool = (target_id == "mobile")
	var overlay: ColorRect = ColorRect.new()
	overlay.name = "RendererConfirmOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.0, 0.0, 0.0, 0.72)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_renderer_confirm_modal = overlay

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 0)
	card.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.09, 0.96), Color(0.95, 0.74, 0.34, 0.72) if want_vulkan else Color(0.68, 0.84, 0.96, 0.65), 14, 2))
	center.add_child(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	card.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	margin.add_child(vb)

	var title: Label = Label.new()
	title.text = "Ganti Renderer ke Vulkan?" if want_vulkan else "Kembali ke Renderer GLES3?"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.56) if want_vulkan else Color(0.88, 0.95, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)

	var desc: Label = Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.88, 0.90, 0.94))
	if want_vulkan:
		desc.text = "Vulkan (eksperimental) bisa membuat pencahayaan lebih halus & ringan di HP menengah ke atas, namun berisiko layar hitam atau shader stutter di HP lama.\n\nGame akan restart untuk menerapkan perubahan. Jika crash saat boot, game otomatis rollback kembali ke GLES3."
	else:
		desc.text = "GLES3 adalah renderer default yang paling stabil dan aman di semua perangkat Android.\n\nGame akan restart untuk menerapkan perubahan."
	vb.add_child(desc)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	var cancel_btn: Button = _make_menu_button("Batal", false)
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size = Vector2(0, 44)
	cancel_btn.pressed.connect(func() -> void:
		if _renderer_confirm_modal != null and is_instance_valid(_renderer_confirm_modal):
			_renderer_confirm_modal.queue_free()
			_renderer_confirm_modal = null
	)
	btn_row.add_child(cancel_btn)

	var ok_btn: Button = _make_menu_button("Ya, Ganti & Restart", true)
	ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_btn.custom_minimum_size = Vector2(0, 44)
	ok_btn.pressed.connect(func() -> void:
		if _renderer_confirm_modal != null and is_instance_valid(_renderer_confirm_modal):
			_renderer_confirm_modal.queue_free()
			_renderer_confirm_modal = null
		GameManager.apply_renderer_override(target_id, true)
	)
	btn_row.add_child(ok_btn)

	add_child(overlay)


func _show_vulkan_rollback_notice() -> void:
	if not GameManager.vulkan_rollback_notice:
		return
	GameManager.vulkan_rollback_notice = false
	GameManager.push_notification("Auto-Rollback ke GLES3", "Boot Vulkan sebelumnya bermasalah. Renderer otomatis dikembalikan ke GLES3 agar stabil.", 6.0)


func _format_menu_version_text() -> String:
	return "%s · %s · Cek Update" % [PatchLoader.get_display_version(), GameManager.get_renderer_short_label()]
