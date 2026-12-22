extends Node

var _music_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _current_music_path: String = ""
var _current_ambient_path: String = ""
var _stream_cache: Dictionary = {}
var _voice_queue: Array[String] = []
var _voice_queue_vol_db: float = -1.5
var _music_base_db: float = -18.0
var _ambient_base_db: float = -20.0
var _voice_base_db: float = -1.5
var _last_random_voice: Dictionary = {}
var _heartbeat_player: AudioStreamPlayer
var _breathing_player: AudioStreamPlayer
var _voice_duck_db: float = 0.0
var _app_background_muted: bool = false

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
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -14.0
	add_child(_music_player)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.volume_db = -16.0
	add_child(_ambient_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.volume_db = -1.5
	_voice_player.finished.connect(_on_voice_finished)
	add_child(_voice_player)

	for i: int in range(SFX_POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_sfx_players.append(p)

	_heartbeat_player = AudioStreamPlayer.new()
	_heartbeat_player.name = "BioHeartbeatPlayer"
	_heartbeat_player.volume_db = -80.0
	add_child(_heartbeat_player)

	_breathing_player = AudioStreamPlayer.new()
	_breathing_player.name = "BioBreathingPlayer"
	_breathing_player.volume_db = -80.0
	add_child(_breathing_player)

	call_deferred("preload_common_sfx")


func _vol_offset_db(vol: float) -> float:
	if vol <= 0.01:
		return -80.0
	return linear_to_db(clampf(vol, 0.01, 1.0))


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
	var target_duck: float = -7.5 if is_voice_playing() else 0.0
	if absf(_voice_duck_db - target_duck) > 0.04:
		var duck_speed: float = 9.0 if target_duck < _voice_duck_db else 3.2
		_voice_duck_db = lerpf(_voice_duck_db, target_duck, 1.0 - exp(-duck_speed * delta))
		_apply_bgm_volumes_with_duck()
	elif _voice_duck_db != target_duck:
		_voice_duck_db = target_duck
		_apply_bgm_volumes_with_duck()


func _apply_bgm_volumes_with_duck() -> void:
	var bgm_off: float = _vol_offset_db(GameManager.audio_bgm_vol)
	if _music_player != null:
		_music_player.volume_db = _music_base_db + bgm_off + _voice_duck_db
	if _ambient_player != null:
		_ambient_player.volume_db = _ambient_base_db + bgm_off + _voice_duck_db


func apply_audio_volumes() -> void:
	_apply_bgm_volumes_with_duck()
	if _voice_player != null:
		_voice_player.volume_db = _voice_base_db + _vol_offset_db(GameManager.audio_voice_vol)


func preload_common_sfx() -> void:
	for sfx_path: String in PRELOAD_SFX_PATHS:
		_load_stream(sfx_path)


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
	_music_base_db = volume_db
	if _current_music_path == resolved and _music_player.playing:
		_music_player.volume_db = _music_base_db + _vol_offset_db(GameManager.audio_bgm_vol) + _voice_duck_db
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	_ensure_loop(stream)
	_current_music_path = resolved
	_music_player.stream = stream
	_music_player.volume_db = _music_base_db + _vol_offset_db(GameManager.audio_bgm_vol) + _voice_duck_db
	_music_player.play()


func play_ambient(path: String, volume_db: float = -16.0, fallback_path: String = "") -> void:
	var resolved: String = resolve_audio_path(path, fallback_path)
	if resolved.is_empty():
		return
	_ambient_base_db = volume_db
	if _current_ambient_path == resolved and _ambient_player.playing:
		_ambient_player.volume_db = _ambient_base_db + _vol_offset_db(GameManager.audio_bgm_vol) + _voice_duck_db
		return
	var stream: AudioStream = _load_stream(resolved)
	if stream == null:
		return
	_ensure_loop(stream)
	_current_ambient_path = resolved
	_ambient_player.stream = stream
	_ambient_player.volume_db = _ambient_base_db + _vol_offset_db(GameManager.audio_bgm_vol) + _voice_duck_db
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
	_voice_player.stop()


func play_sfx(path: String, volume_db: float = -6.0, pitch_jitter: float = 0.06, fallback_path: String = "") -> void:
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
	player.volume_db = volume_db + _vol_offset_db(GameManager.audio_sfx_vol)
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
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
	p3d.stream = stream
	p3d.volume_db = volume_db + _vol_offset_db(GameManager.audio_sfx_vol)
	p3d.max_distance = maxf(1.0, max_distance)
	p3d.unit_size = clampf(max_distance * 0.25, 2.0, 10.0)
	p3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p3d.finished.connect(p3d.queue_free)
	var host: Node = get_tree().current_scene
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
			_heartbeat_player.volume_db = lerpf(-26.0, -4.5, clampf(tension_norm, 0.0, 1.0)) + sfx_off
			_heartbeat_player.pitch_scale = lerpf(0.92, 1.32, clampf(tension_norm, 0.0, 1.0))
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
			_breathing_player.volume_db = lerpf(-28.0, -9.5, clampf(fatigue_norm, 0.0, 1.0)) + sfx_off
			_breathing_player.pitch_scale = lerpf(0.96, 1.18, clampf(fatigue_norm, 0.0, 1.0))
	elif _breathing_player.playing:
		_breathing_player.stop()
