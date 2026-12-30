extends Node

const BUS_MASTER: StringName = &"Master"
const BUS_BGM: StringName = &"BGM"
const BUS_AMBIENT: StringName = &"Ambient"
const BUS_SFX: StringName = &"SFX"
const BUS_VOICE: StringName = &"Voice"

const MUSIC_CROSSFADE_SEC: float = 1.15
const AMBIENT_CROSSFADE_SEC: float = 1.35
const PAUSE_LPF_OPEN_HZ: float = 20000.0
const PAUSE_LPF_MUFFLED_HZ: float = 1150.0
const INDOOR_LPF_MUFFLED_HZ: float = 1020.0
const INDOOR_AMBIENT_ATTEN_DB: float = -8.5
const SCARE_SILENCE_DUCK_DB: float = -15.0

var _music_player: AudioStreamPlayer
var _music_fade_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _ambient_fade_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _current_music_path: String = ""
var _current_ambient_path: String = ""
var _stream_cache: Dictionary = {}
var _voice_queue: Array[String] = []
var _voice_queue_vol_db: float = -1.5
var _music_base_db: float = -18.0
var _music_fade_base_db: float = -18.0
var _music_fade_progress: float = 1.0
var _ambient_base_db: float = -20.0
var _ambient_fade_base_db: float = -20.0
var _ambient_fade_progress: float = 1.0
var _voice_base_db: float = -1.5
var _last_random_voice: Dictionary = {}
var _last_sfx_pitch: Dictionary = {}
var _heartbeat_player: AudioStreamPlayer
var _breathing_player: AudioStreamPlayer
var _voice_duck_db: float = 0.0
var _pause_duck_db: float = 0.0
var _pause_lpf_factor: float = 0.0
var _bgm_lpf: AudioEffectLowPassFilter
var _ambient_lpf: AudioEffectLowPassFilter
var _app_background_muted: bool = false
var _indoor_target: float = 0.0
var _indoor_factor: float = 0.0
var _indoor_detail_player: AudioStreamPlayer
var _scare_silence_hold: float = 0.0
var _scare_duck_db: float = 0.0

const SFX_POOL_SIZE: int = 8
const PRELOAD_SFX_PATHS: Array[String] = [
	"res://assets/audio/sfx/branch_snap.ogg",
	"res://assets/audio/sfx/flashlight_click.ogg",
	"res://assets/audio/sfx/axe_draw.ogg",
	"res://assets/audio/sfx/door_wood_creak.ogg",
	"res://assets/audio/sfx/door_lock.ogg",
	"res://assets/audio/sfx/paper_tear.ogg",
	"res://assets/audio/sfx/ht_button_beep.ogg",
	"res://assets/audio/sfx/genset_start.ogg",
	"res://assets/audio/sfx/genset_misfire.ogg",
	"res://assets/audio/sfx/wood_chop.ogg",
	"res://assets/audio/sfx/footsteps_horror.ogg",
	"res://assets/audio/sfx/kentongan.ogg",
	"res://assets/audio/sfx/sfx_axe_boss_impact.ogg",
	"res://assets/audio/sfx/ghost_footstep_rush.ogg",
	"res://assets/audio/sfx/ch7_boss_roar.ogg",
	"res://assets/audio/sfx/sfx_handgun_shot.ogg",
	"res://assets/audio/sfx/sfx_handgun_rack.ogg",
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_buses()

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = BUS_BGM
	_music_player.volume_db = -14.0
	add_child(_music_player)

	_music_fade_player = AudioStreamPlayer.new()
	_music_fade_player.bus = BUS_BGM
	_music_fade_player.volume_db = -80.0
	add_child(_music_fade_player)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = BUS_AMBIENT
	_ambient_player.volume_db = -16.0
	add_child(_ambient_player)

	_ambient_fade_player = AudioStreamPlayer.new()
	_ambient_fade_player.bus = BUS_AMBIENT
	_ambient_fade_player.volume_db = -80.0
	add_child(_ambient_fade_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = BUS_VOICE
	_voice_player.volume_db = -1.5
	_voice_player.finished.connect(_on_voice_finished)
	add_child(_voice_player)

	for i: int in range(SFX_POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = BUS_SFX
		p.volume_db = -6.0
		add_child(p)
		_sfx_players.append(p)

	_heartbeat_player = AudioStreamPlayer.new()
	_heartbeat_player.name = "BioHeartbeatPlayer"
	_heartbeat_player.bus = BUS_SFX
	_heartbeat_player.volume_db = -80.0
	add_child(_heartbeat_player)

	_breathing_player = AudioStreamPlayer.new()
	_breathing_player.name = "BioBreathingPlayer"
	_breathing_player.bus = BUS_SFX
	_breathing_player.volume_db = -80.0
	add_child(_breathing_player)

	_indoor_detail_player = AudioStreamPlayer.new()
	_indoor_detail_player.name = "IndoorDetailPlayer"
	_indoor_detail_player.bus = BUS_SFX
	_indoor_detail_player.volume_db = -80.0
	add_child(_indoor_detail_player)

	call_deferred("preload_common_sfx")


func _ensure_bus(bus_name: StringName, send_to: StringName = BUS_MASTER) -> int:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		idx = AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, send_to)
	return idx


func _setup_audio_buses() -> void:
	var master_idx: int = AudioServer.get_bus_index(BUS_MASTER)
	if master_idx >= 0:
		var has_limiter: bool = false
		for ei: int in range(AudioServer.get_bus_effect_count(master_idx)):
			if AudioServer.get_bus_effect(master_idx, ei) is AudioEffectHardLimiter:
				has_limiter = true
				break
		if not has_limiter:
			var limiter: AudioEffectHardLimiter = AudioEffectHardLimiter.new()
			limiter.ceiling_db = -1.0
			limiter.pre_gain_db = 0.0
			limiter.release = 0.1
			AudioServer.add_bus_effect(master_idx, limiter)

	var bgm_idx: int = _ensure_bus(BUS_BGM, BUS_MASTER)
	_bgm_lpf = _ensure_low_pass_effect(bgm_idx)

	var amb_idx: int = _ensure_bus(BUS_AMBIENT, BUS_MASTER)
	_ambient_lpf = _ensure_low_pass_effect(amb_idx)

	_ensure_bus(BUS_SFX, BUS_MASTER)
	_ensure_bus(BUS_VOICE, BUS_MASTER)


func _ensure_low_pass_effect(bus_idx: int) -> AudioEffectLowPassFilter:
	if bus_idx < 0:
		return null
	for ei: int in range(AudioServer.get_bus_effect_count(bus_idx)):
		var fx: AudioEffect = AudioServer.get_bus_effect(bus_idx, ei)
		if fx is AudioEffectLowPassFilter:
			return fx as AudioEffectLowPassFilter
	var lpf: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
	lpf.cutoff_hz = PAUSE_LPF_OPEN_HZ
	lpf.resonance = 0.5
	AudioServer.add_bus_effect(bus_idx, lpf)
	return lpf


func _vol_offset_db(vol: float) -> float:
	if vol <= 0.01:
		return -80.0
	return linear_to_db(clampf(vol, 0.01, 1.0))


func _fade_weight_db(weight: float) -> float:
	if weight <= 0.001:
		return -80.0
	return linear_to_db(clampf(weight, 0.001, 1.0))


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			AudioServer.set_bus_mute(0, true)
			_app_background_muted = true
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			if OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("mobile"):
				AudioServer.set_bus_mute(0, true)
				_app_background_muted = true
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			if _app_background_muted:
				AudioServer.set_bus_mute(0, false)
				_app_background_muted = false


func _process(delta: float) -> void:
	var needs_mix_update: bool = false

	var target_duck: float = -7.5 if is_voice_playing() else 0.0
	if absf(_voice_duck_db - target_duck) > 0.04:
		var duck_speed: float = 9.0 if target_duck < _voice_duck_db else 3.2
		_voice_duck_db = lerpf(_voice_duck_db, target_duck, 1.0 - exp(-duck_speed * delta))
		needs_mix_update = true
	elif _voice_duck_db != target_duck:
		_voice_duck_db = target_duck
		needs_mix_update = true

	var is_paused: bool = GameManager.state == GameManager.GameState.PAUSED
	if _voice_player != null and _voice_player.stream_paused != is_paused:
		_voice_player.stream_paused = is_paused
	if _heartbeat_player != null and _heartbeat_player.stream_paused != is_paused:
		_heartbeat_player.stream_paused = is_paused
	if _breathing_player != null and _breathing_player.stream_paused != is_paused:
		_breathing_player.stream_paused = is_paused
	if _indoor_detail_player != null and _indoor_detail_player.stream_paused != is_paused:
		_indoor_detail_player.stream_paused = is_paused
	var target_pause_duck: float = -3.0 if is_paused else 0.0
	if absf(_pause_duck_db - target_pause_duck) > 0.04:
		var p_speed: float = 10.0 if is_paused else 6.5
		_pause_duck_db = lerpf(_pause_duck_db, target_pause_duck, 1.0 - exp(-p_speed * delta))
		needs_mix_update = true
	elif _pause_duck_db != target_pause_duck:
		_pause_duck_db = target_pause_duck
		needs_mix_update = true

	var lpf_dirty: bool = false
	var target_lpf_factor: float = 1.0 if is_paused else 0.0
	if absf(_pause_lpf_factor - target_lpf_factor) > 0.005:
		var lpf_speed: float = 11.0 if is_paused else 7.5
		_pause_lpf_factor = lerpf(_pause_lpf_factor, target_lpf_factor, 1.0 - exp(-lpf_speed * delta))
		lpf_dirty = true
	elif _pause_lpf_factor != target_lpf_factor:
		_pause_lpf_factor = target_lpf_factor
		lpf_dirty = true

	var target_indoor: float = _indoor_target if GameManager.state == GameManager.GameState.PLAYING else 0.0
	if absf(_indoor_factor - target_indoor) > 0.005:
		_indoor_factor = lerpf(_indoor_factor, target_indoor, 1.0 - exp(-4.8 * delta))
		lpf_dirty = true
		needs_mix_update = true
	elif _indoor_factor != target_indoor:
		_indoor_factor = target_indoor
		lpf_dirty = true
		needs_mix_update = true

	if _scare_silence_hold > 0.0:
		_scare_silence_hold = maxf(0.0, _scare_silence_hold - delta)
	var target_scare_duck: float = SCARE_SILENCE_DUCK_DB if _scare_silence_hold > 0.0 else 0.0
	if absf(_scare_duck_db - target_scare_duck) > 0.05:
		var sc_speed: float = 18.0 if target_scare_duck < _scare_duck_db else 1.45
		_scare_duck_db = lerpf(_scare_duck_db, target_scare_duck, 1.0 - exp(-sc_speed * delta))
		needs_mix_update = true
	elif _scare_duck_db != target_scare_duck:
		_scare_duck_db = target_scare_duck
		needs_mix_update = true

	if lpf_dirty:
		_apply_pause_muffle_filter()

	if _music_fade_progress < 1.0:
		_music_fade_progress = minf(1.0, _music_fade_progress + (delta / MUSIC_CROSSFADE_SEC))
		needs_mix_update = true
		if _music_fade_progress >= 1.0 and _music_fade_player != null and _music_fade_player.playing:
			_music_fade_player.stop()

	if _ambient_fade_progress < 1.0:
		_ambient_fade_progress = minf(1.0, _ambient_fade_progress + (delta / AMBIENT_CROSSFADE_SEC))
		needs_mix_update = true
		if _ambient_fade_progress >= 1.0 and _ambient_fade_player != null and _ambient_fade_player.playing:
			_ambient_fade_player.stop()

	if needs_mix_update:
		_apply_bgm_volumes_with_duck()


func _apply_pause_muffle_filter() -> void:
	# Logarithmic frequency interpolation feels smooth to the human ear.
	var log_open: float = log(PAUSE_LPF_OPEN_HZ)
	var log_pause: float = log(PAUSE_LPF_MUFFLED_HZ)
	var log_indoor: float = log(INDOOR_LPF_MUFFLED_HZ)
	var bgm_cutoff: float = exp(lerpf(log_open, log_pause, clampf(_pause_lpf_factor, 0.0, 1.0)))
	var indoor_cutoff: float = exp(lerpf(log_open, log_indoor, clampf(_indoor_factor, 0.0, 1.0)))
	if _bgm_lpf != null:
		_bgm_lpf.cutoff_hz = bgm_cutoff
	if _ambient_lpf != null:
		_ambient_lpf.cutoff_hz = minf(bgm_cutoff, indoor_cutoff)


func _apply_bgm_volumes_with_duck() -> void:
	var bgm_off: float = _vol_offset_db(GameManager.audio_bgm_vol) + _voice_duck_db + _pause_duck_db + _scare_duck_db
	var indoor_atten: float = INDOOR_AMBIENT_ATTEN_DB * clampf(_indoor_factor, 0.0, 1.0)
	var m_in: float = sin(_music_fade_progress * PI * 0.5)
	var m_out: float = cos(_music_fade_progress * PI * 0.5)
	if _music_player != null:
		_music_player.volume_db = _music_base_db + bgm_off + _fade_weight_db(m_in)
	if _music_fade_player != null and _music_fade_player.playing:
		_music_fade_player.volume_db = _music_fade_base_db + bgm_off + _fade_weight_db(m_out)

	var wp_amb_atten: float = 0.0
	if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 and GameManager.get_night_factor() < 0.35:
		if GameManager.world_phase == GameManager.WorldPhase.SILENT:
			wp_amb_atten = -9.5
		elif GameManager.world_phase == GameManager.WorldPhase.UNEASY:
			wp_amb_atten = -4.5
	var a_in: float = sin(_ambient_fade_progress * PI * 0.5)
	var a_out: float = cos(_ambient_fade_progress * PI * 0.5)
	if _ambient_player != null:
		_ambient_player.volume_db = _ambient_base_db + bgm_off + indoor_atten + wp_amb_atten + _fade_weight_db(a_in)
	if _ambient_fade_player != null and _ambient_fade_player.playing:
		_ambient_fade_player.volume_db = _ambient_fade_base_db + bgm_off + indoor_atten + wp_amb_atten + _fade_weight_db(a_out)

	if _indoor_detail_player != null:
		if _indoor_factor > 0.04 and GameManager.audio_bgm_vol > 0.01:
			if _indoor_detail_player.stream == null:
				var in_s: AudioStream = _load_stream("res://assets/audio/sfx/amb_indoor_silence.ogg")
				if in_s != null:
					_ensure_loop(in_s)
					_indoor_detail_player.stream = in_s
			if _indoor_detail_player.stream != null:
				if not _indoor_detail_player.playing:
					_indoor_detail_player.play()
				_indoor_detail_player.volume_db = lerpf(-42.0, -22.5, _indoor_factor) + _vol_offset_db(GameManager.audio_bgm_vol) + _voice_duck_db * 0.5 + _scare_duck_db
		elif _indoor_detail_player.playing:
			_indoor_detail_player.stop()


func apply_audio_volumes() -> void:
	_apply_bgm_volumes_with_duck()
	if _voice_player != null:
		_voice_player.volume_db = _voice_base_db + _vol_offset_db(GameManager.audio_voice_vol)


func preload_common_sfx() -> void:
	for sfx_path: String in PRELOAD_SFX_PATHS:
		_load_stream(sfx_path)


func clear_chapter_audio_cache() -> void:
	# Bersihkan cache suara dialog & musik bab lama agar RAM Android tidak membengkak lintas bab
	var to_erase: Array[String] = []
	for k: Variant in _stream_cache.keys():
		var ks: String = str(k)
		if ks.begins_with("res://assets/audio/voices/"):
			to_erase.append(ks)
		elif ks.begins_with("res://assets/audio/music/") and ks != _current_music_path:
			to_erase.append(ks)
	for ek: String in to_erase:
		_stream_cache.erase(ek)


func resolve_audio_path(preferred: String, fallback: String = "") -> String:
	if not preferred.is_empty() and (_stream_cache.has(preferred) or ResourceLoader.exists(preferred)):
		return preferred
	if not fallback.is_empty() and (_stream_cache.has(fallback) or ResourceLoader.exists(fallback)):
		return fallback
	return ""


func _load_stream(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if _stream_cache.has(path):
		return _stream_cache[path] as AudioStream
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is AudioStream:
		_stream_cache[path] = res
		return res
	return null


func _ensure_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true


func _ensure_one_shot_stream(stream: AudioStream) -> AudioStream:
	if stream is AudioStreamOggVorbis and (stream as AudioStreamOggVorbis).loop:
		var dup: AudioStreamOggVorbis = (stream as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
		if dup != null:
			dup.loop = false
			return dup
	return stream


func play_music(path: String, volume_db: float = -14.0, fallback_path: String = "") -> void:
	var resolved: String = resolve_audio_path(path, fallback_path)
	if resolved.is_empty():
		return
	if _current_music_path == resolved and _music_player.playing:
		_music_base_db = volume_db
		_apply_bgm_volumes_with_duck()
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	_ensure_loop(stream)
	var had_active: bool = _music_player.playing and _music_player.stream != null
	if had_active:
		var old_player: AudioStreamPlayer = _music_player
		_music_player = _music_fade_player
		_music_fade_player = old_player
		_music_fade_base_db = _music_base_db
		_music_fade_progress = 0.0
	else:
		_music_fade_progress = 1.0
	_music_base_db = volume_db
	_current_music_path = resolved
	_music_player.stream = stream
	_apply_bgm_volumes_with_duck()
	_music_player.play()


func play_ambient(path: String, volume_db: float = -16.0, fallback_path: String = "") -> void:
	var resolved: String = resolve_audio_path(path, fallback_path)
	if resolved.is_empty():
		return
	if _current_ambient_path == resolved and _ambient_player.playing:
		_ambient_base_db = volume_db
		_apply_bgm_volumes_with_duck()
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	_ensure_loop(stream)
	var had_active: bool = _ambient_player.playing and _ambient_player.stream != null
	if had_active:
		var old_player: AudioStreamPlayer = _ambient_player
		_ambient_player = _ambient_fade_player
		_ambient_fade_player = old_player
		_ambient_fade_base_db = _ambient_base_db
		_ambient_fade_progress = 0.0
	else:
		_ambient_fade_progress = 1.0
	_ambient_base_db = volume_db
	_current_ambient_path = resolved
	_ambient_player.stream = stream
	_apply_bgm_volumes_with_duck()
	_ambient_player.play()


func play_voice(path: String, volume_db: float = -1.5, fallback_path: String = "") -> void:
	_voice_queue.clear()
	var resolved: String = resolve_audio_path(path, fallback_path)
	if resolved.is_empty():
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_voice_player.stop()
	_voice_base_db = volume_db
	_voice_player.stream_paused = false
	_voice_player.stream = stream
	_voice_player.volume_db = _voice_base_db + _vol_offset_db(GameManager.audio_voice_vol)
	_voice_player.play()


func play_voice_sequence(paths: Array, volume_db: float = -1.5) -> void:
	_voice_queue.clear()
	for item in paths:
		var p: String = str(item)
		if not p.is_empty():
			_voice_queue.append(p)
	_voice_queue_vol_db = volume_db
	_voice_player.stop()
	_play_next_queued_voice()


func _play_next_queued_voice() -> void:
	while not _voice_queue.is_empty():
		var next_path: String = _voice_queue.pop_front()
		var stream: AudioStream = _load_stream(next_path)
		if stream == null:
			continue
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = false
		_voice_base_db = _voice_queue_vol_db
		_voice_player.stream_paused = false
		_voice_player.stream = stream
		_voice_player.volume_db = _voice_base_db + _vol_offset_db(GameManager.audio_voice_vol)
		_voice_player.play()
		return


func _on_voice_finished() -> void:
	if not _voice_queue.is_empty():
		_play_next_queued_voice()


func is_voice_playing() -> bool:
	return (_voice_player != null and _voice_player.playing) or not _voice_queue.is_empty()


func play_voice_random_no_repeat(category: String, paths: Array, volume_db: float = -1.5) -> String:
	var valid: Array[String] = []
	for item in paths:
		var vp: String = str(item)
		if not vp.is_empty() and (_stream_cache.has(vp) or ResourceLoader.exists(vp)):
			valid.append(vp)
	if valid.is_empty():
		return ""
	var last_picked: String = str(_last_random_voice.get(category, ""))
	var pool: Array[String] = []
	for vp2: String in valid:
		if vp2 != last_picked or valid.size() == 1:
			pool.append(vp2)
	var chosen: String = pool[randi() % pool.size()]
	_last_random_voice[category] = chosen
	play_voice(chosen, volume_db)
	return chosen


func stop_voice() -> void:
	_voice_queue.clear()
	if _voice_player != null:
		_voice_player.stream_paused = false
		_voice_player.stop()


func _pick_varied_pitch(key: String, jitter: float) -> float:
	if jitter <= 0.001:
		return 1.0
	var last_pitch: float = float(_last_sfx_pitch.get(key, -1.0))
	var picked: float = 1.0 + randf_range(-jitter, jitter)
	if last_pitch > 0.0 and absf(picked - last_pitch) < jitter * 0.45:
		picked = 1.0 + randf_range(-jitter, jitter)
	_last_sfx_pitch[key] = picked
	return picked


func play_sfx(path: String, volume_db: float = -6.0, pitch_jitter: float = 0.06, fallback_path: String = "", base_pitch: float = 1.0) -> void:
	var resolved: String = resolve_audio_path(path, fallback_path)
	if resolved.is_empty():
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	stream = _ensure_one_shot_stream(stream)
	var player: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % SFX_POOL_SIZE
	player.stream = stream
	var footstep_offset_db: float = 0.0
	if resolved.ends_with("footsteps_horror.ogg"):
		if GameManager.audio_footstep_vol <= 0.01:
			return
		footstep_offset_db = _vol_offset_db(GameManager.audio_footstep_vol)
	var db_jitter: float = randf_range(-0.8, 0.4) if pitch_jitter > 0.005 else 0.0
	player.volume_db = volume_db + db_jitter + _vol_offset_db(GameManager.audio_sfx_vol) + footstep_offset_db
	player.pitch_scale = clampf(_pick_varied_pitch(resolved, pitch_jitter) * base_pitch, 0.5, 2.0)
	player.play()


func play_sfx_3d(path: String, world_pos: Vector3, volume_db: float = -4.0, max_distance: float = 28.0, fallback_path: String = "") -> void:
	var resolved: String = resolve_audio_path(path, fallback_path)
	if resolved.is_empty():
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	stream = _ensure_one_shot_stream(stream)
	var p3d: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p3d.bus = BUS_SFX
	p3d.stream = stream
	p3d.volume_db = volume_db + _vol_offset_db(GameManager.audio_sfx_vol)
	p3d.pitch_scale = _pick_varied_pitch(resolved + "_3d", 0.035)
	p3d.max_distance = maxf(1.0, max_distance)
	p3d.unit_size = clampf(max_distance * 0.25, 2.0, 10.0)
	p3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p3d.attenuation_filter_cutoff_hz = 4800.0
	p3d.attenuation_filter_db = -14.0
	p3d.finished.connect(p3d.queue_free)
	var tree: SceneTree = get_tree()
	var host: Node = tree.current_scene if tree != null else self
	if host == null:
		host = self
	host.add_child(p3d)
	p3d.global_position = world_pos
	p3d.play()


func stop_bio_audio() -> void:
	if _heartbeat_player != null and _heartbeat_player.playing:
		_heartbeat_player.stop()
	if _breathing_player != null and _breathing_player.playing:
		_breathing_player.stop()


func update_bio_audio(tension_norm: float, fatigue_norm: float, active: bool) -> void:
	if GameManager.is_peaceful_daytime():
		tension_norm = 0.0
	if not active or GameManager.audio_sfx_vol <= 0.01:
		stop_bio_audio()
		return
	var sfx_off: float = _vol_offset_db(GameManager.audio_sfx_vol)
	if tension_norm > 0.12:
		if _heartbeat_player.stream == null:
			var hb_s: AudioStream = _load_stream("res://assets/audio/sfx/sfx_heartbeat_loop.ogg")
			if hb_s != null:
				_ensure_loop(hb_s)
				_heartbeat_player.stream = hb_s
		if _heartbeat_player.stream != null:
			if not _heartbeat_player.playing:
				_heartbeat_player.play()
			var hb_db: float = lerpf(-26.0, -4.5, clampf(tension_norm, 0.0, 1.0)) + sfx_off
			var hb_pitch: float = lerpf(0.92, 1.32, clampf(tension_norm, 0.0, 1.0))
			if absf(_heartbeat_player.volume_db - hb_db) > 0.08:
				_heartbeat_player.volume_db = hb_db
			if absf(_heartbeat_player.pitch_scale - hb_pitch) > 0.01:
				_heartbeat_player.pitch_scale = hb_pitch
	elif _heartbeat_player.playing:
		_heartbeat_player.stop()

	if fatigue_norm > 0.18:
		if _breathing_player.stream == null:
			var br_s: AudioStream = _load_stream("res://assets/audio/sfx/sfx_heavy_breathing.ogg")
			if br_s != null:
				_ensure_loop(br_s)
				_breathing_player.stream = br_s
		if _breathing_player.stream != null:
			if not _breathing_player.playing:
				_breathing_player.play()
			var br_db: float = lerpf(-28.0, -9.5, clampf(fatigue_norm, 0.0, 1.0)) + sfx_off
			var br_pitch: float = lerpf(0.96, 1.18, clampf(fatigue_norm, 0.0, 1.0))
			if absf(_breathing_player.volume_db - br_db) > 0.08:
				_breathing_player.volume_db = br_db
			if absf(_breathing_player.pitch_scale - br_pitch) > 0.01:
				_breathing_player.pitch_scale = br_pitch
	elif _breathing_player.playing:
		_breathing_player.stop()


func set_indoor_acoustic(is_indoor: bool) -> void:
	_indoor_target = 1.0 if is_indoor else 0.0


func trigger_scare_silence(hold_sec: float = 0.65) -> void:
	_scare_silence_hold = maxf(_scare_silence_hold, maxf(0.15, hold_sec))
