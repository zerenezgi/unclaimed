extends Node3D

# Kamera kontrol scriptini yukle
const KameraKontrol = preload("res://kamera_kontrol.gd")

# Tum diyalog ve bilgi metinleri (ekip arkadasi sadece burayi duzenleyebilir)
const METINLER: Dictionary = {
	"gorevli_notu": "Görevli: Bunu 2. peronda buldum.",
	"ziyaretci_adi": "Trençkotlu Adam",
	"ziyaretci_ilk_soz": "Dün gece 3. peronda düşürdüm... Saatin arkası düz olmalı.",
	"ziyaretci_ikinci_soz": "Arkasında hiçbir şey yok, sadece düz bir kapak. Yemin ederim benim.",
	"tus_ipucu": "[Q] Sorgula  [E] Eşyayı Ver  [R] Reddet",
	"sonuc_baslik": "Sonuç",
	"yanlis_teslim": "Yanlış kişiye verdin. Tazminat: 500.",
	"dogru_red": "Doğru karar. Dolandırıcı gitti.",
}

# Oyun durum degiskenleri
var borc: int = 12000
var ziyaretci_aktif: bool = false
var ilk_inceleme_yapildi: bool = false
var karar_verildi: bool = false

# Sahne ve arayuz referanslari
var ziyaretci_dugumu: Node3D
var kamera_dugumu: Camera3D
var diyalog_paneli: PanelContainer
var konusan_adi: Label
var diyalog_metni: Label
var tus_ipucu: Label
var gorevli_notu_paneli: PanelContainer
var borc_yazisi: Label


func _ready() -> void:
	# Oda, masa ve lamba ana_sahne.tscn icinde node olarak tanimlidir
	# Kalan sahne parcalarini sirayla olustur
	ortam_kur()
	etkilesim_kubu_kur()
	ziyaretci_kur()
	var arayuz := arayuz_kur()
	kamera_kur(arayuz)
	borc_ekranini_guncelle()
	gorevli_notunu_gizle()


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


func ziyaretci_kur() -> void:
	# Pencere disinda duracak basit dolandirici figurunu olustur
	ziyaretci_dugumu = Node3D.new()
	ziyaretci_dugumu.name = "Ziyaretci"
	ziyaretci_dugumu.position = Vector3(0.0, 0.0, -2.75)
	# Ilk incelemeden 2 saniye sonra gorunecegi icin baslangicta gizli
	ziyaretci_dugumu.visible = false

	# Karanlikta silueti okunabilsin diye hafif isikli koyu malzemeler
	var trenckot_malzeme := StandardMaterial3D.new()
	trenckot_malzeme.albedo_color = Color(0.14, 0.14, 0.16)
	trenckot_malzeme.emission_enabled = true
	trenckot_malzeme.emission = Color(0.04, 0.04, 0.05)

	var kafa_malzeme := StandardMaterial3D.new()
	kafa_malzeme.albedo_color = Color(0.32, 0.29, 0.27)
	kafa_malzeme.emission_enabled = true
	kafa_malzeme.emission = Color(0.10, 0.09, 0.08)

	var sapka_malzeme := StandardMaterial3D.new()
	sapka_malzeme.albedo_color = Color(0.08, 0.08, 0.10)
	sapka_malzeme.emission_enabled = true
	sapka_malzeme.emission = Color(0.025, 0.025, 0.03)

	# Kapsul govde (trenckot hissi)
	var govde := MeshInstance3D.new()
	govde.name = "Govde"
	var govde_agi := CapsuleMesh.new()
	govde_agi.radius = 0.24
	govde_agi.height = 1.30
	govde.mesh = govde_agi
	govde.material_override = trenckot_malzeme
	govde.position = Vector3(0.0, 0.75, 0.0)
	ziyaretci_dugumu.add_child(govde)

	# Kure kafa
	var kafa := MeshInstance3D.new()
	kafa.name = "Kafa"
	var kafa_agi := SphereMesh.new()
	kafa_agi.radius = 0.16
	kafa_agi.height = 0.32
	kafa.mesh = kafa_agi
	kafa.material_override = kafa_malzeme
	kafa.position = Vector3(0.0, 1.56, 0.0)
	ziyaretci_dugumu.add_child(kafa)

	# Yassi silindir sapka
	var sapka := MeshInstance3D.new()
	sapka.name = "Sapka"
	var sapka_agi := CylinderMesh.new()
	sapka_agi.top_radius = 0.24
	sapka_agi.bottom_radius = 0.26
	sapka_agi.height = 0.08
	sapka.mesh = sapka_agi
	sapka.material_override = sapka_malzeme
	sapka.position = Vector3(0.0, 1.71, 0.0)
	ziyaretci_dugumu.add_child(sapka)

	add_child(ziyaretci_dugumu)


func panel_stili_olustur(ic_bosluk_x: float, ic_bosluk_y: float) -> StyleBoxFlat:
	# Diyalog, not ve borc panelleri icin koyu yari saydam stil olustur
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.08, 0.09, 0.12, 0.84)
	stil.corner_radius_top_left = 8
	stil.corner_radius_top_right = 8
	stil.corner_radius_bottom_left = 8
	stil.corner_radius_bottom_right = 8
	stil.border_width_left = 1
	stil.border_width_top = 1
	stil.border_width_right = 1
	stil.border_width_bottom = 1
	stil.border_color = Color(1.0, 1.0, 1.0, 0.22)
	stil.content_margin_left = ic_bosluk_x
	stil.content_margin_right = ic_bosluk_x
	stil.content_margin_top = ic_bosluk_y
	stil.content_margin_bottom = ic_bosluk_y
	return stil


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

	# Sol ust kosedeki borc sayaci paneli
	var borc_paneli := PanelContainer.new()
	borc_paneli.name = "BorcPaneli"
	borc_paneli.anchor_left = 0.0
	borc_paneli.anchor_top = 0.0
	borc_paneli.anchor_right = 0.0
	borc_paneli.anchor_bottom = 0.0
	borc_paneli.offset_left = 20.0
	borc_paneli.offset_top = 20.0
	borc_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borc_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(14.0, 8.0))
	katman.add_child(borc_paneli)

	# Borc miktari yazisi
	borc_yazisi = Label.new()
	borc_yazisi.name = "BorcYazisi"
	borc_yazisi.text = "Borç: 12.000"
	borc_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borc_yazisi.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88, 1.0))
	borc_yazisi.add_theme_font_size_override("font_size", 18)
	borc_paneli.add_child(borc_yazisi)

	# Ust ortada oyun basinda 5 saniye gorunen gorevli notu paneli
	gorevli_notu_paneli = PanelContainer.new()
	gorevli_notu_paneli.name = "GorevliNotuPaneli"
	gorevli_notu_paneli.anchor_left = 0.5
	gorevli_notu_paneli.anchor_top = 0.0
	gorevli_notu_paneli.anchor_right = 0.5
	gorevli_notu_paneli.anchor_bottom = 0.0
	gorevli_notu_paneli.offset_left = -210.0
	gorevli_notu_paneli.offset_top = 20.0
	gorevli_notu_paneli.offset_right = 210.0
	gorevli_notu_paneli.offset_bottom = 62.0
	gorevli_notu_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gorevli_notu_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(16.0, 8.0))
	katman.add_child(gorevli_notu_paneli)

	# Gorevli notu metni
	var gorevli_notu := Label.new()
	gorevli_notu.name = "GorevliNotu"
	gorevli_notu.text = METINLER["gorevli_notu"]
	gorevli_notu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gorevli_notu.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gorevli_notu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gorevli_notu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
	gorevli_notu.add_theme_font_size_override("font_size", 16)
	gorevli_notu_paneli.add_child(gorevli_notu)

	# Ekranin alt ortasindaki koyu yari saydam diyalog paneli
	diyalog_paneli = PanelContainer.new()
	diyalog_paneli.name = "DiyalogPaneli"
	diyalog_paneli.anchor_left = 0.5
	diyalog_paneli.anchor_top = 1.0
	diyalog_paneli.anchor_right = 0.5
	diyalog_paneli.anchor_bottom = 1.0
	diyalog_paneli.offset_left = -360.0
	diyalog_paneli.offset_top = -155.0
	diyalog_paneli.offset_right = 360.0
	diyalog_paneli.offset_bottom = -20.0
	diyalog_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diyalog_paneli.visible = false
	diyalog_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(20.0, 14.0))
	katman.add_child(diyalog_paneli)

	# Diyalog icerigini dikey olarak dizen kapsayici
	var diyalog_kutu := VBoxContainer.new()
	diyalog_kutu.name = "DiyalogKutu"
	diyalog_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diyalog_kutu.add_theme_constant_override("separation", 8)
	diyalog_paneli.add_child(diyalog_kutu)

	# Konusan kisi adi
	konusan_adi = Label.new()
	konusan_adi.name = "KonusanAdi"
	konusan_adi.text = METINLER["ziyaretci_adi"]
	konusan_adi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	konusan_adi.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 1.0))
	konusan_adi.add_theme_font_size_override("font_size", 18)
	diyalog_kutu.add_child(konusan_adi)

	# Ziyaretcinin soyledigi metin
	diyalog_metni = Label.new()
	diyalog_metni.name = "DiyalogMetni"
	diyalog_metni.text = ""
	diyalog_metni.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	diyalog_metni.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diyalog_metni.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	diyalog_metni.add_theme_font_size_override("font_size", 17)
	diyalog_kutu.add_child(diyalog_metni)

	# Panelin altindaki tus ipucu yazisi
	tus_ipucu = Label.new()
	tus_ipucu.name = "TusIpucu"
	tus_ipucu.text = METINLER["tus_ipucu"]
	tus_ipucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tus_ipucu.add_theme_color_override("font_color", Color(0.75, 0.78, 0.84, 0.95))
	tus_ipucu.add_theme_font_size_override("font_size", 14)
	diyalog_kutu.add_child(tus_ipucu)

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
	# Inceleme modu sinyallerini bagla ve kamera referansini sakla
	kamera.inceleme_basladi.connect(inceleme_baslayinca)
	kamera.inceleme_bitti.connect(inceleme_bitince)
	kamera_dugumu = kamera
	add_child(kamera)


func gorevli_notunu_gizle() -> void:
	# Gorevli notunu 5 saniye sonra gizle
	await get_tree().create_timer(5.0).timeout
	if gorevli_notu_paneli != null:
		gorevli_notu_paneli.visible = false


func borc_bicimlendir(tutar: int) -> String:
	# Borc sayisini binlik noktali bicime cevir (ornegin 12000 -> "12.000")
	var metin := str(abs(tutar))
	var sonuc := ""
	var sayac := 0
	for i in range(metin.length() - 1, -1, -1):
		if sayac > 0 and sayac % 3 == 0:
			sonuc = "." + sonuc
		sonuc = metin[i] + sonuc
		sayac += 1
	if tutar < 0:
		sonuc = "-" + sonuc
	return sonuc


func borc_ekranini_guncelle() -> void:
	# Sol ustteki borc etiketini guncelle
	if borc_yazisi != null:
		borc_yazisi.text = "Borç: " + borc_bicimlendir(borc)


func borc_degistir(fark: int) -> void:
	# Borc degiskenini guncelle ve ekrani yenile
	borc += fark
	borc_ekranini_guncelle()


func inceleme_baslayinca() -> void:
	# Inceleme modundayken diyalog panelini gizle
	if diyalog_paneli != null:
		diyalog_paneli.visible = false


func inceleme_bitince() -> void:
	# Ziyaretci hala buradaysa diyalog panelini geri goster
	if ziyaretci_aktif and diyalog_paneli != null:
		diyalog_paneli.visible = true
	# Ilk incelemeden cikildiginda 2 saniye sonra ziyaretciyi getir
	if not ilk_inceleme_yapildi:
		ilk_inceleme_yapildi = true
		ziyaretciyi_gecikmeli_getir()


func ziyaretciyi_gecikmeli_getir() -> void:
	# 2 saniye bekle ve ilk ziyaretciyi pencere disinda goster
	await get_tree().create_timer(2.0).timeout
	ziyaretci_aktif = true
	karar_verildi = false
	ziyaretci_dugumu.visible = true
	konusan_adi.text = METINLER["ziyaretci_adi"]
	diyalog_metni.text = METINLER["ziyaretci_ilk_soz"]
	tus_ipucu.visible = true
	# Inceleme modundaysa paneli gizli tut, cikinca gosterilecek
	diyalog_paneli.visible = kamera_dugumu == null or not kamera_dugumu.inceleme_modu


func sonuc_goster(mesaj: String) -> void:
	# Karar mesajini goster, 2 saniye sonra ziyaretciyi ve paneli gizle
	konusan_adi.text = METINLER["sonuc_baslik"]
	diyalog_metni.text = mesaj
	tus_ipucu.visible = false
	await get_tree().create_timer(2.0).timeout
	ziyaretci_aktif = false
	ziyaretci_dugumu.visible = false
	diyalog_paneli.visible = false


func _input(olay: InputEvent) -> void:
	# Q, E, R tuslari sadece ziyaretci varken, karar verilmemisken ve inceleme disinda calisir
	if not ziyaretci_aktif or karar_verildi:
		return
	if kamera_dugumu != null and kamera_dugumu.inceleme_modu:
		return

	if olay is InputEventKey and olay.pressed and not olay.echo:
		if olay.keycode == KEY_Q:
			# Sorgula: ziyaretcinin ikinci sozunu goster
			diyalog_metni.text = METINLER["ziyaretci_ikinci_soz"]
		elif olay.keycode == KEY_E:
			# Esyayi ver: yanlis teslim, borc 500 artar
			karar_verildi = true
			borc_degistir(500)
			sonuc_goster(METINLER["yanlis_teslim"])
		elif olay.keycode == KEY_R:
			# Reddet: dogru karar, borc degismez
			karar_verildi = true
			sonuc_goster(METINLER["dogru_red"])
