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

	call_deferred("preload_common_sfx")


func preload_common_sfx() -> void:
	for sfx_path: String in PRELOAD_SFX_PATHS:
		_load_stream(sfx_path)


func _load_stream(path: String) -> AudioStream:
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


func play_music(path: String, volume_db: float = -14.0) -> void:
	if _current_music_path == path and _music_player.playing:
		_music_player.volume_db = volume_db
		return
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	_ensure_loop(stream)
	_current_music_path = path
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()


func play_ambient(path: String, volume_db: float = -16.0) -> void:
	if _current_ambient_path == path and _ambient_player.playing:
		_ambient_player.volume_db = volume_db
		return
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	_ensure_loop(stream)
	_current_ambient_path = path
	_ambient_player.stream = stream
	_ambient_player.volume_db = volume_db
	_ambient_player.play()


func play_voice(path: String, volume_db: float = -1.5) -> void:
	_voice_queue.clear()
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.volume_db = volume_db
	_voice_player.play()


func play_voice_sequence(paths: Array[String], volume_db: float = -1.5) -> void:
	_voice_queue.clear()
	for p: String in paths:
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
		_voice_player.stream = stream
		_voice_player.volume_db = _voice_queue_vol_db
		_voice_player.play()
		return


func _on_voice_finished() -> void:
	if not _voice_queue.is_empty():
		_play_next_queued_voice()


func stop_voice() -> void:
	_voice_queue.clear()
	_voice_player.stop()


func play_sfx(path: String, volume_db: float = -6.0, pitch_jitter: float = 0.06) -> void:
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % SFX_POOL_SIZE
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	player.play()
