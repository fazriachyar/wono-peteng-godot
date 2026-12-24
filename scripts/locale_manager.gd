class_name Loc
extends Object

# Sistem Lokalisasi Terpusat (JSON-driven) untuk Wono Peteng.
# Menambah bahasa baru cukup dengan:
# 1) Menambah berkas assets/localization/<kode>.json (UI)
# 2) Menambah berkas assets/localization/story_<kode>.json (cerita, quest, subtitle)
# 3) Mendaftarkan entri barunya di SUPPORTED_LANGUAGES di bawah ini.

const LOC_DIR: String = "res://assets/localization/"
const DEFAULT_FALLBACK_LANG: String = "id"
const INTERNATIONAL_DEFAULT_LANG: String = "en"

const SUPPORTED_LANGUAGES: Array[Dictionary] = [
	{"code": "id", "native_name": "Bahasa Indonesia"},
	{"code": "en", "native_name": "English"},
]

static var _initialized: bool = false
static var _language_mode: String = "auto"
static var _active_lang: String = "id"
static var _cache: Dictionary = {}
static var _story_cache: Dictionary = {}
static var _num_regex: RegEx = null


static func ensure_initialized() -> void:
	if _initialized:
		return
	_initialized = true
	_load_table(DEFAULT_FALLBACK_LANG)
	apply_language_mode(_language_mode)


static func get_supported_codes() -> Array[String]:
	var out: Array[String] = []
	for item: Dictionary in SUPPORTED_LANGUAGES:
		out.append(str(item.get("code", "")))
	return out


static func is_supported_code(code: String) -> bool:
	var c: String = code.strip_edges().to_lower()
	for item: Dictionary in SUPPORTED_LANGUAGES:
		if str(item.get("code", "")) == c:
			return true
	return false


static func resolve_system_language() -> String:
	var sys_lang: String = OS.get_locale_language().strip_edges().to_lower()
	if sys_lang.is_empty():
		var full_loc: String = OS.get_locale().strip_edges().to_lower()
		if not full_loc.is_empty():
			sys_lang = full_loc.split("_")[0].split("-")[0]
	# Android lama kadang melaporkan "in" untuk Bahasa Indonesia
	if sys_lang == "in":
		sys_lang = "id"
	if is_supported_code(sys_lang):
		return sys_lang
	return INTERNATIONAL_DEFAULT_LANG


static func apply_language_mode(mode: String) -> String:
	var m: String = mode.strip_edges().to_lower()
	if m != "auto" and not is_supported_code(m):
		m = "auto"
	_language_mode = m
	_active_lang = resolve_system_language() if m == "auto" else m
	_load_table(DEFAULT_FALLBACK_LANG)
	_load_table(_active_lang)
	if _active_lang != DEFAULT_FALLBACK_LANG:
		_load_story_table(_active_lang)
	_initialized = true
	return _active_lang


static func get_language_mode() -> String:
	ensure_initialized()
	return _language_mode


static func get_active_language() -> String:
	ensure_initialized()
	return _active_lang


static func get_native_name(code: String) -> String:
	var c: String = code.strip_edges().to_lower()
	for item: Dictionary in SUPPORTED_LANGUAGES:
		if str(item.get("code", "")) == c:
			return str(item.get("native_name", c.to_upper()))
	return c.to_upper()


static func _load_table(lang_code: String) -> Dictionary:
	if _cache.has(lang_code):
		return _cache[lang_code] as Dictionary
	var path: String = LOC_DIR + lang_code + ".json"
	var table: Dictionary = {}
	if FileAccess.file_exists(path):
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				table = parsed as Dictionary
	_cache[lang_code] = table
	return table


static func _load_story_table(lang_code: String) -> Dictionary:
	if _story_cache.has(lang_code):
		return _story_cache[lang_code] as Dictionary
	var path: String = LOC_DIR + "story_" + lang_code + ".json"
	var table: Dictionary = {}
	if FileAccess.file_exists(path):
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				table = parsed as Dictionary
	_story_cache[lang_code] = table
	return table


static func t(key: String, fallback: String = "") -> String:
	ensure_initialized()
	var active_tbl: Dictionary = _load_table(_active_lang)
	if active_tbl.has(key):
		return str(active_tbl[key])
	var def_tbl: Dictionary = _load_table(DEFAULT_FALLBACK_LANG)
	if def_tbl.has(key):
		return str(def_tbl[key])
	return fallback if not fallback.is_empty() else key


static func tf(key: String, args: Array, fallback: String = "") -> String:
	var tpl: String = t(key, fallback)
	if args.is_empty():
		return tpl
	return tpl % args


static func tr_story(text: String) -> String:
	ensure_initialized()
	if text.is_empty() or _active_lang == DEFAULT_FALLBACK_LANG:
		return text
	var tbl: Dictionary = _load_story_table(_active_lang)
	if tbl.is_empty():
		return text
	if tbl.has(text):
		return str(tbl[text])
	# Cek pencocokan pola angka dinamis (misal "(1/3)", "#2", "2 / 2")
	if _num_regex == null:
		_num_regex = RegEx.new()
		_num_regex.compile("\\d+")
	var matches: Array[RegExMatch] = _num_regex.search_all(text)
	if not matches.is_empty():
		var nums: Array = []
		for m: RegExMatch in matches:
			nums.append(int(m.get_string()))
		var templated: String = _num_regex.sub(text, "%d", true)
		if tbl.has(templated):
			var target_tpl: String = str(tbl[templated])
			var out_str: String = target_tpl
			for n: Variant in nums:
				var pos: int = out_str.find("%d")
				if pos == -1:
					break
				out_str = out_str.substr(0, pos) + str(n) + out_str.substr(pos + 2)
			return out_str
	# Cek awalan prefiks standar seperti "[Jantung Wono Peteng] " atau "Angklo Bara - "
	if text.begins_with("[Jantung Wono Peteng] "):
		var rest: String = text.substr(22)
		var pref: String = str(tbl.get("[Jantung Wono Peteng] ", "[Heart of Wono Peteng] "))
		return pref + tr_story(rest)
	if text.begins_with("Angklo Bara - "):
		var zone: String = text.substr(14)
		var pref2: String = str(tbl.get("Angklo Bara - ", "Ember Brazier - "))
		return pref2 + tr_story(zone)
	return text
