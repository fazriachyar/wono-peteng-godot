class_name EquipmentPanel
extends Control

signal closed
signal toggle_flashlight_requested
signal toggle_axe_requested
signal toggle_handgun_requested
signal open_logbook_requested
signal use_item_requested(item_id: String)

const ITEM_CATALOG: Dictionary = {
	"berry": {
		"name": "Buah Berry Hutan",
		"type": "Konsumsi",
		"icon": "res://assets/textures/items/item_berry.png",
		"effect": "Mengganjal lapar ringan & menyegarkan",
		"desc": "Buah liar segar dari pinggir hutan Sektor IV. Cukup mengganjal perut saat patroli.",
	},
	"mushroom": {
		"name": "Jamur Liar",
		"type": "Konsumsi",
		"icon": "res://assets/textures/items/item_mushroom.png",
		"effect": "Mengganjal lapar & meredakan luka ringan",
		"desc": "Jamur hutan aman konsumsi yang tumbuh di tanah lembap sekitar pohon besar.",
	},
	"herb": {
		"name": "Daun Herbal Hutan",
		"type": "Obat Alami",
		"icon": "res://assets/textures/items/item_herb.png",
		"effect": "Meredakan luka gores & kelelahan",
		"desc": "Daun obat tradisional Jawa untuk meredakan luka gores dan kelelahan.",
	},
	"honey": {
		"name": "Sarang Madu Liar",
		"type": "Konsumsi",
		"icon": "res://assets/textures/items/item_honey.png",
		"effect": "Mengembalikan tenaga & mengganjal lapar",
		"desc": "Madu hutan murni berenergi tinggi, sangat berguna saat berlari di malam hari.",
	},
	"bamboo_water": {
		"name": "Air Bambu",
		"type": "Minuman",
		"icon": "res://assets/textures/items/item_bamboo_water.png",
		"effect": "Menyegarkan napas & meredakan dahaga",
		"desc": "Air embun bersih yang ditampung dalam ruas bambu hutan.",
	},
	"resin": {
		"name": "Getah Pinus (Resin)",
		"type": "Daya Senter",
		"icon": "res://assets/textures/items/item_resin.png",
		"effect": "Mengisi daya darurat senter",
		"desc": "Resin pinus pekat untuk memulihkan daya darurat baterai senter dinas.",
	},
	"kopi_tubruk": {
		"name": "Kopi Tubruk Sachet",
		"type": "Minuman Warung",
		"icon": "res://assets/textures/items/item_kopi_tubruk.png",
		"effect": "Menyegarkan tenaga & menenangkan pikiran",
		"desc": "Kopi hitam pekat dari Warung Pak Slamet. Menjaga fokus dan meredakan rasa panik di malam hari.",
	},
	"jamu_tolak": {
		"name": "Jamu Racikan Bu Ratna",
		"type": "Obat Tradisional",
		"icon": "res://assets/textures/items/item_jamu_tolak.png",
		"effect": "Memulihkan luka, tenaga & meredakan panik",
		"desc": "Ramuan empon-empon hangat racikan Bu Ratna. Lebih ampuh dari daun herbal mentah.",
	},
	"battery_alkaline": {
		"name": "Baterai Alkaline AA",
		"type": "Daya Senter",
		"icon": "res://assets/textures/items/item_battery_alkaline.png",
		"effect": "Mengisi ulang daya senter",
		"desc": "Sepasang baterai AA cadangan dari warung desa. Simpan untuk ekspedisi hutan gelap.",
	},
	"p3k_warung": {
		"name": "Kotak P3K Lapangan",
		"type": "Medis",
		"icon": "res://assets/textures/items/item_medkit.png",
		"effect": "Perawatan darurat untuk luka berat",
		"desc": "Perban steril, antiseptik, dan salep luka untuk pemulihan darurat.",
	},
	"ransum_kaleng": {
		"name": "Ransum Kaleng Dinas",
		"type": "Konsumsi",
		"icon": "res://assets/textures/items/item_ration.png",
		"effect": "Mengenyangkan & memulihkan tenaga",
		"desc": "Makanan kaleng padat kalori untuk patroli panjang di luar pos.",
	},
}

var _player_ref: Node = null
var _font_title: Font = null
var _font_mono: Font = null

var _header_meta_lbl: Label = null
var _hp_bar: ProgressBar = null
var _hp_val_lbl: Label = null
var _stamina_bar: ProgressBar = null
var _stamina_val_lbl: Label = null
var _hunger_bar: ProgressBar = null
var _hunger_val_lbl: Label = null
var _battery_bar: ProgressBar = null
var _battery_val_lbl: Label = null
var _tension_lbl: Label = null

var _equip_list_vb: VBoxContainer = null
var _inv_list_vb: VBoxContainer = null
var _clues_lbl: Label = null


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists("res://assets/fonts/Cinzel-Bold.ttf"):
		_font_title = ResourceLoader.load("res://assets/fonts/Cinzel-Bold.ttf") as Font
	if ResourceLoader.exists("res://assets/fonts/SpecialElite-Regular.ttf"):
		_font_mono = ResourceLoader.load("res://assets/fonts/SpecialElite-Regular.ttf") as Font
	_build_ui()


func set_player_ref(p: Node) -> void:
	_player_ref = p


func open_panel() -> void:
	visible = true
	refresh()


func close_panel() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.04, 0.80)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 490)
	panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.03, 0.035, 0.048, 0.88), Color(1.0, 1.0, 1.0, 0.16), 8, 1))
	center.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var main_vb: VBoxContainer = VBoxContainer.new()
	main_vb.add_theme_constant_override("separation", 12)
	margin.add_child(main_vb)

	# Header bar
	var hdr: HBoxContainer = HBoxContainer.new()
	main_vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title_lbl: Label = Label.new()
	title_lbl.text = Loc.t("equip_title")
	title_lbl.add_theme_font_size_override("font_size", 21)
	title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 0.99))
	if _font_title != null:
		title_lbl.add_theme_font_override("font", _font_title)
	title_vb.add_child(title_lbl)

	_header_meta_lbl = Label.new()
	_header_meta_lbl.add_theme_font_size_override("font_size", 12)
	_header_meta_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.80))
	if _font_mono != null:
		_header_meta_lbl.add_theme_font_override("font", _font_mono)
	title_vb.add_child(_header_meta_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = Loc.t("common_close")
	close_btn.custom_minimum_size = Vector2(92, 36)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.09, 0.10, 0.12, 0.90), Color(1.0, 1.0, 1.0, 0.20), 8, 1))
	close_btn.add_theme_stylebox_override("hover", _make_box_style(Color(0.16, 0.18, 0.21, 0.96), Color(1.0, 1.0, 1.0, 0.42), 8, 1))
	close_btn.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	close_btn.pressed.connect(close_panel)
	hdr.add_child(close_btn)

	# 2-Column Content
	var cols: HBoxContainer = HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 14)
	main_vb.add_child(cols)

	# LEFT COLUMN: Bima Stats + Equipped Polhut Gear
	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 0.95
	left_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.06, 0.08, 0.92), Color(1, 1, 1, 0.14), 10, 1))
	cols.add_child(left_panel)

	var left_scroll: ScrollContainer = ScrollContainer.new()
	left_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	left_panel.add_child(left_scroll)

	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.add_theme_constant_override("separation", 8)
	left_scroll.add_child(left_vb)

	left_vb.add_child(_make_section_label(Loc.t("equip_sec_status")))

	var hp_row: Dictionary = _make_stat_row(Loc.t("equip_stat_hp"), Color(0.84, 0.24, 0.24))
	_hp_bar = hp_row["bar"] as ProgressBar
	_hp_val_lbl = hp_row["val"] as Label
	left_vb.add_child(hp_row["root"] as Control)

	var stam_row: Dictionary = _make_stat_row(Loc.t("equip_stat_stamina"), Color(0.24, 0.68, 0.86))
	_stamina_bar = stam_row["bar"] as ProgressBar
	_stamina_val_lbl = stam_row["val"] as Label
	left_vb.add_child(stam_row["root"] as Control)

	var hung_row: Dictionary = _make_stat_row(Loc.t("equip_stat_hunger"), Color(0.76, 0.80, 0.85))
	_hunger_bar = hung_row["bar"] as ProgressBar
	_hunger_val_lbl = hung_row["val"] as Label
	left_vb.add_child(hung_row["root"] as Control)

	var batt_row: Dictionary = _make_stat_row(Loc.t("equip_stat_battery"), Color(0.92, 0.95, 0.98))
	_battery_bar = batt_row["bar"] as ProgressBar
	_battery_val_lbl = batt_row["val"] as Label
	left_vb.add_child(batt_row["root"] as Control)

	_tension_lbl = Label.new()
	_tension_lbl.add_theme_font_size_override("font_size", 12)
	_tension_lbl.add_theme_color_override("font_color", Color(0.78, 0.82, 0.86))
	left_vb.add_child(_tension_lbl)

	left_vb.add_child(_make_section_label(Loc.t("equip_sec_gear")))
	_equip_list_vb = VBoxContainer.new()
	_equip_list_vb.add_theme_constant_override("separation", 6)
	left_vb.add_child(_equip_list_vb)

	# RIGHT COLUMN: Detailed Inventory & Key Clues
	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.15
	right_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.06, 0.08, 0.92), Color(1, 1, 1, 0.14), 10, 1))
	cols.add_child(right_panel)

	var right_scroll: ScrollContainer = ScrollContainer.new()
	right_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	right_panel.add_child(right_scroll)

	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.add_theme_constant_override("separation", 8)
	right_scroll.add_child(right_vb)

	right_vb.add_child(_make_section_label("ISI TAS & LOGISTIK HUTAN"))
	_inv_list_vb = VBoxContainer.new()
	_inv_list_vb.add_theme_constant_override("separation", 6)
	right_vb.add_child(_inv_list_vb)

	right_vb.add_child(_make_section_label("ARSIP & BARANG BUKTI"))
	_clues_lbl = Label.new()
	_clues_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_clues_lbl.add_theme_font_size_override("font_size", 12)
	_clues_lbl.add_theme_color_override("font_color", Color(0.78, 0.82, 0.86))
	right_vb.add_child(_clues_lbl)


func refresh() -> void:
	if not visible:
		return
	var ch_num: int = int(GameManager.current_chapter)
	_header_meta_lbl.text = "Petugas: Bima  |  Chapter %d  |  %s" % [ch_num, GameManager.get_formatted_clock()]

	_hp_bar.value = GameManager.health
	_hp_val_lbl.text = "%d / 100" % int(round(GameManager.health))

	_stamina_bar.value = GameManager.stamina
	_stamina_val_lbl.text = "%d%%" % int(round(GameManager.stamina))

	_hunger_bar.value = GameManager.hunger
	_hunger_val_lbl.text = ("%d%%" % int(round(GameManager.hunger))) if GameManager.current_chapter == GameManager.ChapterId.CHAPTER_1 else "Stabil"

	_battery_bar.value = GameManager.flashlight_battery
	_battery_val_lbl.text = "%d%%" % int(round(GameManager.flashlight_battery))

	var t: float = GameManager.horror_tension
	var mental_txt: String = "Tenang"
	var mental_col: Color = Color(0.62, 0.86, 0.66)
	if t >= 0.78:
		mental_txt = "Sangat Tegang (Detak Jantung Tinggi)"
		mental_col = Color(0.95, 0.44, 0.38)
	elif t >= 0.52:
		mental_txt = "Waspada Tinggi"
		mental_col = Color(0.96, 0.97, 0.99)
	elif t >= 0.32:
		mental_txt = "Siaga"
		mental_col = Color(0.82, 0.86, 0.90)
	_tension_lbl.text = "Kondisi Mental: %s" % mental_txt
	_tension_lbl.add_theme_color_override("font_color", mental_col)

	_rebuild_equipment_list()
	_rebuild_inventory_list()
	_rebuild_clues_summary()


func _rebuild_equipment_list() -> void:
	for c: Node in _equip_list_vb.get_children():
		c.queue_free()

	var fl_on: bool = GameManager.flashlight_on
	_add_equip_row(
		"Senter Taktis Polhut",
		"Status: %s (Baterai %d%%)" % ["NYALA" if fl_on else "MATI", int(round(GameManager.flashlight_battery))],
		"res://assets/textures/items/item_flashlight.png",
		"Matikan" if fl_on else "Nyalakan",
		func() -> void:
			toggle_flashlight_requested.emit()
			refresh()
	)

	var axe_unlocked: bool = (_player_ref != null and _player_ref.has_method("has_axe") and bool(_player_ref.call("has_axe"))) or QuestManager.ch1_axe_collected or int(GameManager.current_chapter) >= 2
	if axe_unlocked:
		var axe_on: bool = _player_ref != null and _player_ref.has_method("is_axe_equipped") and bool(_player_ref.call("is_axe_equipped"))
		_add_equip_row(
			"Kapak Dinas Hutan",
			"Status: %s — Tebang kayu & pertahanan" % ("DIPEGANG" if axe_on else "DI RANSEL"),
			"res://assets/textures/items/item_axe.png",
			"Simpan" if axe_on else "Pegang",
			func() -> void:
				toggle_axe_requested.emit()
				refresh()
		)

	var golok_unlocked: bool = (_player_ref != null and _player_ref.has_method("has_golok") and bool(_player_ref.call("has_golok"))) or QuestManager.ch2_golok_collected or GameManager.god_mode_enabled
	if golok_unlocked:
		var golok_on: bool = _player_ref != null and _player_ref.has_method("is_golok_equipped") and bool(_player_ref.call("is_golok_equipped"))
		_add_item_card(
			"Golok Pembalak",
			"Status: %s | Golok tajam peninggalan pembalak liar" % ("DIPEGANG" if golok_on else "DI RANSEL"),
			"res://assets/textures/items/item_golok.png",
			"Simpan" if golok_on else "Pegang",
			func() -> void:
				if _player_ref != null and _player_ref.has_method("toggle_golok"):
					_player_ref.call("toggle_golok")
				refresh_all(),
			golok_on
		)
	var kayu_unlocked: bool = (_player_ref != null and _player_ref.has_method("has_kayu_sakti") and bool(_player_ref.call("has_kayu_sakti"))) or QuestManager.ch2_kayu_sakti_collected or GameManager.god_mode_enabled
	if kayu_unlocked:
		var kayu_on: bool = _player_ref != null and _player_ref.has_method("is_kayu_sakti_equipped") and bool(_player_ref.call("is_kayu_sakti_equipped"))
		_add_item_card(
			"Kayu Sakti",
			"Status: %s | Ranting tua hangat yang terasa berat di langkah" % ("DIPEGANG" if kayu_on else "DI RANSEL"),
			"res://assets/textures/items/item_kayu_sakti.png",
			"Simpan" if kayu_on else "Pegang",
			func() -> void:
				if _player_ref != null and _player_ref.has_method("toggle_kayu_sakti"):
					_player_ref.call("toggle_kayu_sakti")
				refresh_all(),
			kayu_on
		)
	var belati_unlocked: bool = (_player_ref != null and _player_ref.has_method("has_belati_karat") and bool(_player_ref.call("has_belati_karat"))) or QuestManager.ch2_belati_karat_collected or GameManager.god_mode_enabled
	if belati_unlocked:
		var belati_on: bool = _player_ref != null and _player_ref.has_method("is_belati_karat_equipped") and bool(_player_ref.call("is_belati_karat_equipped"))
		_add_item_card(
			"Belati Karat Rawa",
			"Status: %s | Belati tua berkarat amis yang terasa perih di kulit" % ("DIPEGANG" if belati_on else "DI RANSEL"),
			"res://assets/textures/items/item_belati_karat.png",
			"Simpan" if belati_on else "Pegang",
			func() -> void:
				if _player_ref != null and _player_ref.has_method("toggle_belati_karat"):
					_player_ref.call("toggle_belati_karat")
				refresh_all(),
			belati_on
		)
	if QuestManager.ch5_handgun_found:
		var hg_usable: bool = QuestManager.is_handgun_usable_now()
		var hg_on: bool = _player_ref != null and _player_ref.has_method("is_handgun_equipped") and bool(_player_ref.call("is_handgun_equipped"))
		var hg_status: String = "Siap (%d/5 Peluru) • Khusus Bab 7" % QuestManager.handgun_ammo if hg_usable else "Kosong • Cari Magasin 9mm Pak Darma di Bab 7"
		_add_equip_row(
			"Pistol Dinas Polhut 1996 (HK USP)",
			hg_status,
			"res://assets/textures/items/item_handgun_1996.png",
			("Simpan" if hg_on else "Pegang") if hg_usable else "Terkunci",
			func() -> void:
				if hg_usable:
					if _player_ref != null and _player_ref.has_method("toggle_handgun"):
						_player_ref.call("toggle_handgun")
					toggle_handgun_requested.emit()
					refresh()
				else:
					GameManager.push_notification("Pistol Belum Berpeluru", "Magasin 9mm milik Pak Darma hanya bisa ditemukan di Gerbang Bab 7.", 3.6)
		)

	if QuestManager.ch1_logbook_read:
		_add_equip_row(
			"Buku Log Pak Darma",
			"SOP Polhut & catatan terakhir Sektor IV",
			"res://assets/textures/phone_icon_notes.png",
			"Baca",
			func() -> void:
				close_panel()
				open_logbook_requested.emit()
		)

	for upg: Dictionary in QuestManager.get_warung_upgrade_catalog():
		var upg_id: String = str(upg["id"])
		if QuestManager.has_upgrade(upg_id):
			_add_equip_row(
				str(upg["name"]),
				"Aktif • %s" % str(upg["effect"]),
				str(upg["icon"]),
				"Aktif",
				func() -> void:
					GameManager.push_notification(str(upg["name"]), str(upg["desc"]), 3.2)
			)


func _add_equip_row(title_txt: String, sub_txt: String, icon_path: String, btn_txt: String, cb: Callable) -> void:
	var box: PanelContainer = PanelContainer.new()
	box.add_theme_stylebox_override("panel", _make_box_style(Color(0.10, 0.12, 0.14, 0.90), Color(1, 1, 1, 0.14), 8, 1))
	_equip_list_vb.add_child(box)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	box.add_child(hb)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(36, 36)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(icon_path):
		icon.texture = ResourceLoader.load(icon_path) as Texture2D
	hb.add_child(icon)

	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 1)
	hb.add_child(tvb)

	var tlbl: Label = Label.new()
	tlbl.text = title_txt
	tlbl.add_theme_font_size_override("font_size", 13)
	tlbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	tvb.add_child(tlbl)

	var slbl: Label = Label.new()
	slbl.text = sub_txt
	slbl.add_theme_font_size_override("font_size", 11)
	slbl.add_theme_color_override("font_color", Color(0.70, 0.74, 0.78))
	tvb.add_child(slbl)

	var btn: Button = Button.new()
	btn.text = btn_txt
	btn.custom_minimum_size = Vector2(78, 32)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _make_box_style(Color(1.0, 1.0, 1.0, 0.14), Color(1.0, 1.0, 1.0, 0.45), 6, 1))
	btn.add_theme_color_override("font_color", Color(0.95, 0.97, 0.99))
	btn.pressed.connect(cb)
	hb.add_child(btn)


func _rebuild_inventory_list() -> void:
	for c: Node in _inv_list_vb.get_children():
		c.queue_free()

	var owned_any: bool = false
	for item_id: String in ITEM_CATALOG.keys():
		var qty: int = int(QuestManager.consumables.get(item_id, 0))
		if qty <= 0:
			continue
		owned_any = true
		var meta: Dictionary = ITEM_CATALOG[item_id]
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.07, 0.09, 0.84), Color(1.0, 1.0, 1.0, 0.14), 6, 1))
		_inv_list_vb.add_child(card)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		card.add_child(hb)

		var icon: TextureRect = TextureRect.new()
		icon.custom_minimum_size = Vector2(40, 40)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var ipath: String = str(meta.get("icon", ""))
		if ResourceLoader.exists(ipath):
			icon.texture = ResourceLoader.load(ipath) as Texture2D
		hb.add_child(icon)

		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.add_theme_constant_override("separation", 2)
		hb.add_child(tvb)

		var name_lbl: Label = Label.new()
		name_lbl.text = "%s  (x%d)" % [Loc.tr_story(str(meta.get("name", item_id))), qty]
		name_lbl.add_theme_font_size_override("font_size", 13)
		name_lbl.add_theme_color_override("font_color", Color(0.98, 0.93, 0.82))
		tvb.add_child(name_lbl)

		var eff_lbl: Label = Label.new()
		eff_lbl.text = Loc.tr_story(str(meta.get("effect", "")))
		eff_lbl.add_theme_font_size_override("font_size", 11)
		eff_lbl.add_theme_color_override("font_color", Color(0.58, 0.88, 0.64))
		tvb.add_child(eff_lbl)

		var desc_lbl: Label = Label.new()
		desc_lbl.text = Loc.tr_story(str(meta.get("desc", "")))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.add_theme_color_override("font_color", Color(0.70, 0.74, 0.78))
		tvb.add_child(desc_lbl)

		var use_btn: Button = Button.new()
		use_btn.text = "Pakai"
		use_btn.custom_minimum_size = Vector2(68, 34)
		use_btn.focus_mode = Control.FOCUS_NONE
		use_btn.add_theme_stylebox_override("normal", _make_box_style(Color(0.18, 0.34, 0.22, 0.94), Color(0.46, 0.82, 0.54, 0.85), 6, 1))
		use_btn.add_theme_color_override("font_color", Color(0.92, 1.0, 0.94))
		var captured_id: String = item_id
		use_btn.pressed.connect(func() -> void:
			use_item_requested.emit(captured_id)
			refresh()
		)
		hb.add_child(use_btn)

	if not owned_any:
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Belum ada logistik hutan di dalam tas.\nCari buah berry, jamur, herbal, madu liar, air bambu, atau getah pinus di sekitar hutan."
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_font_size_override("font_size", 12)
		empty_lbl.add_theme_color_override("font_color", Color(0.62, 0.66, 0.70))
		_inv_list_vb.add_child(empty_lbl)


func _rebuild_clues_summary() -> void:
	var lines: Array[String] = []
	if QuestManager.ch1_logbook_read:
		lines.append("• Buku Log Pak Darma (3 halaman terakhir sobek)")
	if QuestManager.ch1_torn_pages_found:
		lines.append("• Sobekan Catatan Nakas: \"Aku tidak cuti — segel Dukuh Sela melemah!\"")
	if QuestManager.ch1_day3_supplies_packed:
		lines.append("• Bekal Darurat & Baterai Cadangan Dapur")
	if GameManager.ch2_returned_to_post:
		lines.append("• Buku Log Terakhir Pak Darma (dari Gua Petilasan)")
	if GameManager.ch5_archive_1966_found:
		lines.append("• Berkas Arsip Rahasia 1966 Pos Induk")
	if lines.is_empty():
		_clues_lbl.text = "Belum ada arsip atau barang bukti khusus yang terkumpul."
	else:
		_clues_lbl.text = "\n".join(lines)


func _make_section_label(txt: String) -> Label:
	var lbl: Label = Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.88, 0.91, 0.95))
	if _font_mono != null:
		lbl.add_theme_font_override("font", _font_mono)
	return lbl


func _make_stat_row(label_txt: String, bar_col: Color) -> Dictionary:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)

	var hb: HBoxContainer = HBoxContainer.new()
	vb.add_child(hb)

	var l: Label = Label.new()
	l.text = label_txt
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(0.86, 0.88, 0.90))
	hb.add_child(l)

	var v: Label = Label.new()
	v.text = "100%"
	v.add_theme_font_size_override("font_size", 12)
	v.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	hb.add_child(v)

	var bar: ProgressBar = ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	var bg_sb: StyleBoxFlat = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.14, 0.16, 0.19, 0.95)
	bg_sb.set_corner_radius_all(4)
	var fill_sb: StyleBoxFlat = StyleBoxFlat.new()
	fill_sb.bg_color = bar_col
	fill_sb.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)
	vb.add_child(bar)

	return {"root": vb, "bar": bar, "val": v}


func _make_box_style(bg: Color, border: Color, radius: int = 8, border_w: int = 1) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb
