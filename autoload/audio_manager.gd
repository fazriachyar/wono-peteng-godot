extends Node

var _music_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _current_music_path: String = ""
var _stream_cache: Dictionary = {}

const SFX_POOL_SIZE: int = 6
const PRELOAD_SFX_PATHS: Array[String] = [
	"res://assets/audio/sfx/branch_snap.ogg",
	"res://assets/audio/sfx/footsteps_horror.ogg",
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
	_voice_player.volume_db = -2.0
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


func play_music(path: String, volume_db: float = -14.0) -> void:
	if _current_music_path == path and _music_player.playing:
		return
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	_current_music_path = path
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()


func play_ambient(path: String, volume_db: float = -16.0) -> void:
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	if _ambient_player.stream == stream and _ambient_player.playing:
		return
	_ambient_player.stream = stream
	_ambient_player.volume_db = volume_db
	_ambient_player.play()


func play_voice(path: String, volume_db: float = -1.5) -> void:
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.volume_db = volume_db
	_voice_player.play()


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
