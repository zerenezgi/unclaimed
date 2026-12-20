extends Node3D

# Kamera kontrol scriptini yukle
const KameraKontrol = preload("res://kamera_kontrol.gd")


func _ready() -> void:
	# Oda, masa ve lamba ana_sahne.tscn icinde node olarak tanimlidir
	# Kalan sahne parcalarini sirayla olustur
	ortam_kur()
	etkilesim_kubu_kur()
	var arayuz := arayuz_kur()
	kamera_kur(arayuz)


func ortam_kur() -> void:
	# Gece atmosferi icin koyu lacivert arka plan ve hafif ortam isigi ekle
	var dunya_ortami := WorldEnvironment.new()
	dunya_ortami.name = "DunyaOrtami"
	var ortam := Environment.new()
	ortam.background_mode = Environment.BG_COLOR
	ortam.background_color = Color(0.03, 0.05, 0.12)
	ortam.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ortam.ambient_light_color = Color(0.09, 0.12, 0.22)
	ortam.ambient_light_energy = 0.35
	dunya_ortami.environment = ortam
	add_child(dunya_ortami)


func etkilesim_kubu_kur() -> void:
	# Cep saati yerine gececek etkilesimli kup (RayCast3D carpmasi icin StaticBody3D)
	var govde := StaticBody3D.new()
	govde.name = "CepSaatiKubu"
	govde.position = Vector3(0.0, 0.85, -1.0)
	# "etkilesim" grubuna ekle
	govde.add_to_group("etkilesim")

	# Carpisma sekli (kutu)
	var carpisma := CollisionShape3D.new()
	carpisma.name = "CarpismaSekli"
	var sekil := BoxShape3D.new()
	sekil.size = Vector3(0.12, 0.12, 0.12)
	carpisma.shape = sekil
	govde.add_child(carpisma)

	# Gorunen kup modeli
	var gorunum := MeshInstance3D.new()
	gorunum.name = "KupGorunumu"
	var kup_agi := BoxMesh.new()
	kup_agi.size = Vector3(0.12, 0.12, 0.12)
	gorunum.mesh = kup_agi
	var pirinc_malzeme := StandardMaterial3D.new()
	pirinc_malzeme.albedo_color = Color(0.85, 0.68, 0.28)
	gorunum.material_override = pirinc_malzeme
	govde.add_child(gorunum)

	# Kupun arka yuzune buyuk, kalin ve yuksek kontrastli "A.K." yazisi ekle
	var yazi := Label3D.new()
	yazi.name = "BasHarfYazisi"
	yazi.text = "A.K."
	# Kalin sistem yazi tipi olustur
	var yazi_tipi := SystemFont.new()
	yazi_tipi.font_weight = 900
	yazi.font = yazi_tipi
	# Kup yuzeyine sigacak buyukluk ve yuksek kontrast ayarlari
	yazi.font_size = 72
	yazi.pixel_size = 0.00065
	yazi.modulate = Color(1.0, 1.0, 1.0, 1.0)
	yazi.outline_modulate = Color(0.0, 0.0, 0.0, 1.0)
	yazi.outline_size = 18
	yazi.double_sided = false
	yazi.shaded = false
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Yaziyi arka (-Z) yuzeyin hemen disina disa bakacak sekilde yerlestir
	yazi.position = Vector3(0.0, 0.0, -0.061)
	yazi.rotation = Vector3(0.0, PI, 0.0)
	govde.add_child(yazi)

	add_child(govde)


func buton_stili_olustur(arka_renk: Color) -> StyleBoxFlat:
	# Kapatma butonu icin koyu gri yari saydam cerceveli stil olustur
	var stil := StyleBoxFlat.new()
	stil.bg_color = arka_renk
	stil.corner_radius_top_left = 6
	stil.corner_radius_top_right = 6
	stil.corner_radius_bottom_left = 6
	stil.corner_radius_bottom_right = 6
	stil.border_width_left = 1
	stil.border_width_top = 1
	stil.border_width_right = 1
	stil.border_width_bottom = 1
	stil.border_color = Color(1.0, 1.0, 1.0, 0.25)
	return stil


func arayuz_kur() -> Dictionary:
	# Ekranin ortasindaki crosshair ve inceleme arayuzu icin CanvasLayer olustur
	var katman := CanvasLayer.new()
	katman.name = "ArayuzKatmani"
	add_child(katman)

	# Kucuk kare crosshair (ekran merkezine sabit)
	var nisan := ColorRect.new()
	nisan.name = "Crosshair"
	nisan.anchor_left = 0.5
	nisan.anchor_top = 0.5
	nisan.anchor_right = 0.5
	nisan.anchor_bottom = 0.5
	nisan.offset_left = -4.0
	nisan.offset_top = -4.0
	nisan.offset_right = 4.0
	nisan.offset_bottom = 4.0
	nisan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nisan.color = Color(1.0, 1.0, 1.0, 0.85)
	katman.add_child(nisan)

	# Sadece inceleme modunda gorunecek tam ekran arayuz kapsayicisi
	var inceleme_paneli := Control.new()
	inceleme_paneli.name = "IncelemeArayuzu"
	inceleme_paneli.set_anchors_preset(Control.PRESET_FULL_RECT)
	inceleme_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inceleme_paneli.visible = false
	katman.add_child(inceleme_paneli)

	# Sag ust kosedeki "X" kapatma butonu
	var kapat_butonu := Button.new()
	kapat_butonu.name = "KapatButonu"
	kapat_butonu.text = "X"
	kapat_butonu.focus_mode = Control.FOCUS_NONE
	kapat_butonu.anchor_left = 1.0
	kapat_butonu.anchor_top = 0.0
	kapat_butonu.anchor_right = 1.0
	kapat_butonu.anchor_bottom = 0.0
	kapat_butonu.offset_left = -64.0
	kapat_butonu.offset_top = 20.0
	kapat_butonu.offset_right = -20.0
	kapat_butonu.offset_bottom = 64.0
	# Butonun yari saydam koyu gri arka plan stilleri
	kapat_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.18, 0.18, 0.20, 0.78)))
	kapat_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.30, 0.30, 0.34, 0.90)))
	kapat_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.12, 0.12, 0.14, 0.95)))
	# Beyaz yazi ve boyut ayarlari
	kapat_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	kapat_butonu.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	kapat_butonu.add_theme_color_override("font_pressed_color", Color(0.9, 0.9, 0.9, 1.0))
	kapat_butonu.add_theme_font_size_override("font_size", 22)
	inceleme_paneli.add_child(kapat_butonu)

	return {
		"crosshair": nisan,
		"inceleme_arayuzu": inceleme_paneli,
		"kapat_butonu": kapat_butonu,
	}


func kamera_kur(arayuz: Dictionary) -> void:
	# Sandalye konumunda first-person kamera olustur
	var kamera: Camera3D = KameraKontrol.new()
	kamera.name = "OyuncuKamerasi"
	kamera.position = Vector3(0.0, 1.35, 0.15)
	# Arayuz referanslarini kameraya bagla
	kamera.crosshair = arayuz["crosshair"]
	kamera.inceleme_arayuzu = arayuz["inceleme_arayuzu"]
	kamera.kapat_butonu = arayuz["kapat_butonu"]
	add_child(kamera)
