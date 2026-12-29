extends Node

signal status_changed(state: String, message: String)
signal update_check_finished(has_update: bool, apk_required: bool, remote_version: String, notes: String)
signal download_progress(downloaded_bytes: int, total_bytes: int)
signal patch_ready(new_version: String)

const REPO_SLUG: String = "fazriachyar/wono-peteng-godot"
const RELEASE_TAG: String = "latest-apk"
const MANIFEST_URL: String = "https://github.com/fazriachyar/wono-peteng-godot/releases/download/latest-apk/patch-manifest.json"
const DEFAULT_PCK_URL: String = "https://github.com/fazriachyar/wono-peteng-godot/releases/download/latest-apk/WonoPeteng-patch.pck"
const DEFAULT_APK_URL: String = "https://github.com/fazriachyar/wono-peteng-godot/releases/download/latest-apk/WonoPeteng.apk"
const PATCH_FILE_PATH: String = "user://patch.pck"
const PATCH_TMP_PATH: String = "user://patch_pending.pck"
const PATCH_META_PATH: String = "user://patch_meta.json"
const PATCH_BOOT_CANARY_PATH: String = "user://patch_boot_pending.flag"
const BASE_VERSION_CODE: int = 408

var patch_loaded: bool = false
var active_version: String = ""
var active_version_code: int = BASE_VERSION_CODE

var remote_version: String = ""
var remote_version_code: int = 0
var remote_min_apk_version_code: int = 0
var remote_apk_required: bool = false
var remote_pck_url: String = DEFAULT_PCK_URL
var remote_apk_url: String = DEFAULT_APK_URL
var remote_pck_sha256: String = ""
var remote_pck_size: int = 0
var remote_notes: String = ""

var _busy: bool = false
var _manifest_req: HTTPRequest = null
var _pck_req: HTTPRequest = null


func _init() -> void:
	active_version = str(ProjectSettings.get_setting("application/config/version", "1.3.121"))
	active_version_code = BASE_VERSION_CODE
	_try_mount_local_patch()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	if patch_loaded and FileAccess.file_exists(PATCH_BOOT_CANARY_PATH):
		var t: SceneTreeTimer = get_tree().create_timer(3.0)
		t.timeout.connect(_clear_boot_canary)


func _clear_boot_canary() -> void:
	_remove_file_safe(PATCH_BOOT_CANARY_PATH)


func _try_mount_local_patch() -> void:
	if not FileAccess.file_exists(PATCH_FILE_PATH):
		_remove_file_safe(PATCH_BOOT_CANARY_PATH)
		return
	# Boot-loop guard: jika boot sebelumnya crash sebelum _ready() selesai, hapus patch rusak
	if FileAccess.file_exists(PATCH_BOOT_CANARY_PATH):
		_remove_file_safe(PATCH_FILE_PATH)
		_remove_file_safe(PATCH_META_PATH)
		_remove_file_safe(PATCH_BOOT_CANARY_PATH)
		return
	var meta: Dictionary = _read_patch_meta()
	var meta_code: int = int(meta.get("version_code", 0))
	var meta_ver: String = str(meta.get("version", ""))
	var meta_sha: String = str(meta.get("pck_sha256", "")).strip_edges().to_lower()
	var meta_size: int = int(meta.get("pck_size", 0))
	var meta_min_apk: int = int(meta.get("min_apk_version_code", 0))
	# Jika APK yang terpasang lebih baru/sama dengan patch lama, atau APK terlalu lama untuk patch ini
	if meta_code <= BASE_VERSION_CODE or (meta_min_apk > 0 and BASE_VERSION_CODE < meta_min_apk):
		_remove_file_safe(PATCH_FILE_PATH)
		_remove_file_safe(PATCH_META_PATH)
		return
	if not _is_valid_pck_file(PATCH_FILE_PATH, meta_size, meta_sha):
		_remove_file_safe(PATCH_FILE_PATH)
		_remove_file_safe(PATCH_META_PATH)
		return
	_write_boot_canary()
	var ok: bool = ProjectSettings.load_resource_pack(PATCH_FILE_PATH, true)
	if ok:
		patch_loaded = true
		active_version_code = meta_code
		if not meta_ver.is_empty():
			active_version = meta_ver
	else:
		_remove_file_safe(PATCH_FILE_PATH)
		_remove_file_safe(PATCH_META_PATH)
		_remove_file_safe(PATCH_BOOT_CANARY_PATH)


func _write_boot_canary() -> void:
	var f: FileAccess = FileAccess.open(PATCH_BOOT_CANARY_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("pending")
		f.close()


func _is_valid_pck_file(path: String, expected_size: int = 0, expected_sha256: String = "") -> bool:
	if not FileAccess.file_exists(path):
		return false
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var sz: int = f.get_length()
	if sz < 1024:
		f.close()
		return false
	if expected_size > 0 and sz != expected_size:
		f.close()
		return false
	var magic: PackedByteArray = f.get_buffer(4)
	f.close()
	if magic.size() < 4:
		return false
	# Header standar Godot PCK = "GDPC" (0x47, 0x44, 0x50, 0x43)
	if not (magic[0] == 71 and magic[1] == 68 and magic[2] == 80 and magic[3] == 67):
		return false
	var clean_sha: String = expected_sha256.strip_edges().to_lower()
	if not clean_sha.is_empty():
		var actual_sha: String = FileAccess.get_sha256(path).strip_edges().to_lower()
		if actual_sha != clean_sha:
			return false
	return true


func _read_patch_meta() -> Dictionary:
	if not FileAccess.file_exists(PATCH_META_PATH):
		return {}
	var f: FileAccess = FileAccess.open(PATCH_META_PATH, FileAccess.READ)
	if f == null:
		return {}
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _write_patch_meta(ver: String, ver_code: int, notes: String, pck_sha: String, pck_sz: int, min_apk_code: int) -> void:
	var data: Dictionary = {
		"version": ver,
		"version_code": ver_code,
		"base_apk_code": BASE_VERSION_CODE,
		"min_apk_version_code": min_apk_code,
		"pck_sha256": pck_sha,
		"pck_size": pck_sz,
		"notes": notes,
	}
	var f: FileAccess = FileAccess.open(PATCH_META_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
		f.close()


func _remove_file_safe(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func get_display_version() -> String:
	if patch_loaded:
		return "v%s (Patch)" % active_version
	return "v%s" % active_version


func is_busy() -> bool:
	return _busy


func check_for_updates() -> void:
	if _busy:
		return
	_busy = true
	status_changed.emit("checking", "Menghubungi GitHub Releases...")
	if _manifest_req != null and is_instance_valid(_manifest_req):
		_manifest_req.queue_free()
	_manifest_req = HTTPRequest.new()
	_manifest_req.use_threads = true
	_manifest_req.timeout = 15.0
	_manifest_req.max_redirects = 8
	add_child(_manifest_req)
	_manifest_req.request_completed.connect(_on_manifest_completed)
	var url: String = "%s?t=%d" % [MANIFEST_URL, int(Time.get_unix_time_from_system())]
	var headers: PackedStringArray = PackedStringArray([
		"User-Agent: WonoPeteng-Updater/%s" % active_version,
		"Accept: application/json",
	])
	var err: Error = _manifest_req.request(url, headers)
	if err != OK:
		_busy = false
		status_changed.emit("error", "Gagal memulai koneksi (kode %d). Pastikan internet aktif." % int(err))


func _on_manifest_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_busy = false
	if _manifest_req != null and is_instance_valid(_manifest_req):
		_manifest_req.queue_free()
		_manifest_req = null
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		status_changed.emit("error", "Gagal cek update (HTTP %d / net %d). Coba lagi nanti." % [response_code, result])
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not (parsed is Dictionary):
		status_changed.emit("error", "Format manifest update tidak valid.")
		return
	var d: Dictionary = parsed as Dictionary
	remote_version = str(d.get("version", ""))
	remote_version_code = int(d.get("version_code", 0))
	remote_min_apk_version_code = int(d.get("min_apk_version_code", 0))
	var manifest_apk_req: bool = bool(d.get("apk_required", false))
	remote_apk_required = manifest_apk_req or (remote_min_apk_version_code > 0 and BASE_VERSION_CODE < remote_min_apk_version_code)
	remote_pck_url = str(d.get("pck_url", DEFAULT_PCK_URL))
	remote_apk_url = str(d.get("apk_url", DEFAULT_APK_URL))
	remote_pck_sha256 = str(d.get("pck_sha256", "")).strip_edges().to_lower()
	remote_pck_size = int(d.get("pck_size", 0))
	remote_notes = str(d.get("notes", ""))
	if remote_version_code > active_version_code:
		if remote_apk_required:
			status_changed.emit("apk_required", "Update v%s tersedia (butuh APK baru karena ada perubahan aset/sistem)." % remote_version)
		else:
			var size_hint: String = ""
			if remote_pck_size > 0:
				size_hint = " (~%.1f MB)" % (float(remote_pck_size) / 1048576.0)
			status_changed.emit("patch_available", "Patch ringan v%s%s siap diunduh! (tanpa install ulang APK)" % [remote_version, size_hint])
		update_check_finished.emit(true, remote_apk_required, remote_version, remote_notes)
	else:
		status_changed.emit("up_to_date", "Game sudah versi terbaru (%s)." % get_display_version())
		update_check_finished.emit(false, false, active_version, remote_notes)


func download_latest_patch() -> void:
	if _busy:
		return
	if remote_pck_url.is_empty():
		status_changed.emit("error", "URL patch tidak ditemukan.")
		return
	_busy = true
	_remove_file_safe(PATCH_TMP_PATH)
	status_changed.emit("downloading", "Mengunduh patch v%s..." % remote_version)
	if _pck_req != null and is_instance_valid(_pck_req):
		_pck_req.queue_free()
	_pck_req = HTTPRequest.new()
	_pck_req.use_threads = true
	_pck_req.timeout = 90.0
	_pck_req.max_redirects = 8
	_pck_req.download_file = PATCH_TMP_PATH
	add_child(_pck_req)
	_pck_req.request_completed.connect(_on_pck_download_completed)
	set_process(true)
	var url: String = "%s?t=%d" % [remote_pck_url, int(Time.get_unix_time_from_system())]
	var headers: PackedStringArray = PackedStringArray([
		"User-Agent: WonoPeteng-Updater/%s" % active_version,
	])
	var err: Error = _pck_req.request(url, headers)
	if err != OK:
		_busy = false
		set_process(false)
		status_changed.emit("error", "Gagal mulai unduhan patch (kode %d)." % int(err))


func _process(_delta: float) -> void:
	if _pck_req != null and is_instance_valid(_pck_req):
		var total: int = _pck_req.get_body_size()
		if total <= 0 and remote_pck_size > 0:
			total = remote_pck_size
		download_progress.emit(_pck_req.get_downloaded_bytes(), total)


func _on_pck_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_busy = false
	set_process(false)
	if _pck_req != null and is_instance_valid(_pck_req):
		_pck_req.queue_free()
		_pck_req = null
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		_remove_file_safe(PATCH_TMP_PATH)
		status_changed.emit("error", "Unduhan patch gagal (HTTP %d / net %d)." % [response_code, result])
		return
	if not _is_valid_pck_file(PATCH_TMP_PATH, remote_pck_size, remote_pck_sha256):
		_remove_file_safe(PATCH_TMP_PATH)
		status_changed.emit("error", "File patch rusak atau terpotong (gagal verifikasi SHA-256/ukuran). Coba unduh ulang.")
		return
	_remove_file_safe(PATCH_FILE_PATH)
	var mv_err: Error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(PATCH_TMP_PATH),
		ProjectSettings.globalize_path(PATCH_FILE_PATH)
	)
	if mv_err != OK:
		_remove_file_safe(PATCH_TMP_PATH)
		status_changed.emit("error", "Gagal menyimpan file patch (kode %d)." % int(mv_err))
		return
	_remove_file_safe(PATCH_BOOT_CANARY_PATH)
	_write_patch_meta(remote_version, remote_version_code, remote_notes, remote_pck_sha256, remote_pck_size, remote_min_apk_version_code)
	status_changed.emit("ready_restart", "Patch v%s terpasang & terverifikasi! Tutup & buka ulang game untuk mengaktifkan." % remote_version)
	patch_ready.emit(remote_version)


func open_apk_download() -> void:
	var target: String = remote_apk_url if not remote_apk_url.is_empty() else DEFAULT_APK_URL
	OS.shell_open(target)


func clear_patch() -> void:
	_remove_file_safe(PATCH_FILE_PATH)
	_remove_file_safe(PATCH_META_PATH)
	_remove_file_safe(PATCH_BOOT_CANARY_PATH)
	patch_loaded = false
	active_version = str(ProjectSettings.get_setting("application/config/version", "1.3.121"))
	active_version_code = BASE_VERSION_CODE
	status_changed.emit("cleared", "Patch dibersihkan. Buka ulang game untuk kembali ke versi APK dasar.")
