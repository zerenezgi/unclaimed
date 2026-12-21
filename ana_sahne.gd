extends Node3D

# Yuvarlak crosshair ve _draw() ikon scriptini yukle
const NisanGosterge = preload("res://nisan_gosterge.gd")

# Ses seviyeleri (dB cinsinden) ve radyo gecis suresi (saniye)
const yagmur_ses: float = -6.0
const muzik_ses: float = -27.0
const radyo_gecis_suresi: float = 2.0
const ziyaretci_ses_db: float = 0.0
const telefon_ses_db: float = -2.0
const tren_ses_db: float = -3.0
const tren_titresim_siddeti: float = 0.006

# Tren gecis zamanlama sabitleri
const tren_ilk_gecis_suresi: float = 12.0
const tren_aralik_min: float = 28.0
const tren_aralik_max: float = 38.0
const tren_gecis_suresi: float = 4.6

# Tum diyalog ve bilgi metinleri (ekip arkadasi sadece burayi duzenleyebilir)
const METINLER: Dictionary = {
	"gorevli_notu": "Görevli: Bunu 2. peronda buldum.",
	"ziyaretci_adi": "Trençkotlu Adam",
	"ziyaretci_ilk_soz": "Dün gece 3. peronda düşürdüm... Saatin arkası düz olmalı.",
	"ziyaretci_ikinci_soz": "Arkasında hiçbir şey yok, sadece düz bir kapak. Yemin ederim benim.",
	"buton_sorgula": "Sorgula",
	"buton_esyayi_ver": "Eşyayı Ver",
	"buton_reddet": "Reddet",
	"sonuc_baslik": "Sonuç",
	"yanlis_teslim": "Yanlış kişiye verdin. Tazminat: 500.",
	"dogru_red": "Doğru karar. Dolandırıcı gitti.",
	"bros_notu": "Görevli: Bunu müzenin yanındaki rayda buldum. UV feneri sol çekmecede.",
	"uv_feneri_alindi": "UV feneri aldın.",
	"uv_slot_etiket": "UV",
	"muze_muhru": "MÜZE MÜHRÜ",
	"telefon_bos": "Şimdilik aranacak kimse yok.",
	"telefon_baslik": "Telefon",
	"polisi_ara": "Polisi Ara",
	"karaborsaya_sat": "Karaborsaya Sat",
	"polis_sonuc": "Polis broşu müzeye teslim etti. Küçük bir ödül aldın.",
	"karaborsa_sonuc": "Karaborsa alıcısı broşu aldı. Büyük bir kazanç, ama risk büyük.",
	"salter_erken": "Daha işim bitmedi.",
	"bakiye_etiket": "Bakiye: ",
	"vardiya_baslik": "Vardiya Sonu",
	"ozet_baslangic": "Başlangıç bakiyesi: ",
	"ozet_tazminat": "Yanlış teslim tazminatı: ",
	"ozet_odul": "Ödül: ",
	"ozet_gider": "Vardiya gideri: -300",
	"ozet_kalan": "Güncel bakiye: ",
	"devam_butonu": "Devam",
	"gazete_baslik": "SABAH GAZETESİ",
	"gazete_polis_manset": "MÜZENİN KAYIP BROŞU BULUNDU",
	"gazete_polis_altyazi": "Bir kayıp eşya bürosu çalışanı broşu polise teslim etti.",
	"gazete_karaborsa_manset": "MÜZEDE SORUŞTURMA: BROŞ KARABORSADA",
	"gazete_karaborsa_altyazi": "Polis, kayıp broşun yasa dışı bir alıcıya satıldığına dair iz buldu.",
	"yeniden_basla": "Yeniden Başla",
	"basla_butonu": "Başla",
	"ihbarname_baslik": "BORÇ İHBARNAMESİ",
	"ihbarname_govde": "Gar Kayıp Eşya Bürosu'nun devri nedeniyle doğan 12.000 TL borcun ödenmesi gerekmektedir. Ödeme yapılmazsa büro kapatılacaktır.",
	"ihbarname_alt": "— Banka",
	"ihbarname_atla": "Atla",
	"nisan_telefon": "Telefon",
	"nisan_cekmece": "Çekmece",
	"nisan_uv_feneri": "UV Feneri Al",
	"nisan_salter": "Şalter",
	"nisan_radyo_kapat": "Radyoyu Kapat",
	"nisan_radyo_ac": "Radyoyu Aç",
	"nisan_incele": "İncele",
}

# Oyun durum degiskenleri
var oyun_basladi: bool = false
var ihbarname_atlandi: bool = false
var ihbarname_animasyonu: Tween
var baslangic_bakiyesi: int = -12000
var bakiye: int = -12000
var tazminat_toplami: int = 0
var ziyaretci_aktif: bool = false
var ilk_inceleme_yapildi: bool = false
var karar_verildi: bool = false
var bros_masada: bool = false
var uv_acik: bool = false
var uv_fener_alindi: bool = false
var cekmece_acik: bool = false
var cekmece_harekette: bool = false
var cekmece_kapali_z: float = -0.90
var cekmece_acik_z: float = -0.54
var muhur_goruldu: bool = false
var karar: String = ""
var telefon_paneli_acik: bool = false
var vardiya_bitti: bool = false
var ust_not_sayaci: int = 0

# UV isik ayarlari
const dolgu_isik_normal: float = 1.6
const dolgu_isik_uv_orani: float = 0.30
const uv_mesafe_siniri: float = 0.12

# Telefon titresim ayarlari (muhur gorulunce sag-sol titresir)
const telefon_titresim_genlik: float = 0.006
const telefon_titresim_hizi: float = 45.0
var telefon_baslangic_x: float = 0.0
var telefon_titresim_zamani: float = 0.0

# Radyo ses gecisi ve nota efekti sabitleri
const radyo_kapali_ses: float = -80.0
const nota_aralik_min: float = 0.8
const nota_aralik_max: float = 1.1
const nota_omur: float = 1.6
var radyo_acik: bool = true
var radyo_tween: Tween = null
var radyo_isigi_normal_enerji: float = 0.25
var nota_sayaci: float = 0.6
var aktif_notalar: Array = []

# Ziyaretci yuruyus ve donus ayarlari
const ziyaretci_sol_x: float = -2.6
const ziyaretci_orta_x: float = 0.0
const ziyaretci_sag_x: float = 2.6
const ziyaretci_yurume_suresi: float = 2.0
const ziyaretci_donus_suresi: float = 0.25

# .tscn icindeki sabit 3D dugum referanslari (konum/olcek editorden ayarlanir)
@onready var masa_dugumu: Node3D = $Masa
@onready var sandalye_noktasi: Marker3D = $SandalyeNoktasi
@onready var oyuncu_dugumu: CharacterBody3D = $Oyuncu
@onready var kamera_dugumu: Camera3D = $Oyuncu/OyuncuKamerasi
@onready var lamba_modeli: Node3D = $Lamba/LambaModeli
@onready var masa_lambasi_isigi: SpotLight3D = $Lamba/MasaLambasiIsigi
@onready var etkilesim_kubu: StaticBody3D = $EtkilesimKubu
@onready var telefon_dugumu: StaticBody3D = $Telefon
@onready var ust_lamba_dugumu: Node3D = $Dekor/UstLamba
@onready var radyo_isigi: OmniLight3D = $Dekor/Radyo/RadyoIsigi
@onready var radyo_nota_noktasi: Marker3D = $Dekor/Radyo/RadyoNotaNoktasi
@onready var bros_dugumu: StaticBody3D = $Bros
@onready var bros_carpismasi: CollisionShape3D = $Bros/BrosCarpisma
@onready var muze_muhru_yazisi: Label3D = $Bros/MuzeMuhruYazisi
@onready var salter_modeli: Node3D = $Salter/SalterModeli
@onready var ziyaretci_dugumu: Node3D = $Oda/Ziyaretci
@onready var ziyaretci_modeli: Node3D = $Oda/Ziyaretci/ZiyaretciModeli
@onready var cekmece_dugumu: StaticBody3D = $Cekmece
@onready var uv_feneri_dugumu: StaticBody3D = $Cekmece/UVFener
@onready var uv_feneri_carpismasi: CollisionShape3D = $Cekmece/UVFener/FenerCarpisma

# Kodla olusturulan sahne ve arayuz referanslari
var ziyaretci_sesi: AudioStreamPlayer
var ziyaretci_ses_1: AudioStream
var ziyaretci_ses_2: AudioStream
var ziyaretci_anim_oynatici: AnimationPlayer = null
var ziyaretci_tween: Tween = null
var ziyaretci_baslangic_y: float = 0.15
var ziyaretci_baslangic_z: float = -2.85
var salter_anim_oynatici: AnimationPlayer = null
var salter_anim_adi: String = ""
var telefon_zil_sesi: AudioStreamPlayer
var telefon_caliyor: bool = false
var tren_sesi: AudioStreamPlayer
var tren_ses_tween: Tween = null
var masa_lambasi_normal_enerji: float = 7.5
var tren_sayaci: float = tren_ilk_gecis_suresi
var tren_geciyor: bool = false
var tren_gecis_zamani: float = 0.0
var uv_isigi: OmniLight3D
var uv_slotu: Button
var uv_halkasi: Panel
var diyalog_paneli: PanelContainer
var konusan_adi: Label
var diyalog_metni: Label
var diyalog_buton_kutusu: HBoxContainer
var gorevli_notu_paneli: PanelContainer
var ust_not_yazisi: Label
var borc_paneli: PanelContainer
var borc_yazisi: Label
var telefon_karar_paneli: PanelContainer
var telefon_buton_kutusu: HBoxContainer
var telefon_sonuc_yazisi: Label
var karartma_perdesi: ColorRect
var vardiya_ozeti_paneli: PanelContainer
var ozet_metni: Label
var gazete_paneli: PanelContainer
var gazete_manset: Label
var gazete_altyazi: Label
var ana_ekran: ColorRect
var acilis_arka_plan: ColorRect
var ihbarname_paneli: PanelContainer


func _ready() -> void:
	# Sabit 3D nesneler ana_sahne.tscn icindedir; baslangic durumlarini oku ve hazirla
	sahne_nesnelerini_hazirla()
	uv_isigi_kur()
	sesleri_kur()
	efekt_seslerini_kur()
	var arayuz := arayuz_kur()
	kamera_kur(arayuz)
	bakiye_ekranini_guncelle()

	# "Yeniden Basla" ile gelindiyse ana ekran ve ihbarnameyi atla, dogrudan oyuna gir
	if get_tree().root.has_meta("ana_ekrani_atla") and get_tree().root.get_meta("ana_ekrani_atla"):
		get_tree().root.remove_meta("ana_ekrani_atla")
		ana_ekran.visible = false
		acilis_arka_plan.visible = false
		oyunu_baslat()
	else:
		# Ilk acilista ana ekrani goster, imleci serbest birak ve kamerayi kilitle
		ana_ekran.visible = true
		if kamera_dugumu != null:
			kamera_dugumu.kilitle(true)


func sahne_nesnelerini_hazirla() -> void:
	# Cekmece acilma/kapanma mesafesini .tscn konumundan oku (transform degistirilmez)
	cekmece_kapali_z = cekmece_dugumu.position.z
	cekmece_acik_z = cekmece_kapali_z + 0.40

	# Telefonun .tscn icindeki baslangic X konumunu titresim icin sakla
	if telefon_dugumu != null:
		telefon_baslangic_x = telefon_dugumu.position.x

	# Masa lambasi enerjisini .tscn'den oku (tren gecisi titresiminde kullanilir)
	if masa_lambasi_isigi != null:
		masa_lambasi_normal_enerji = masa_lambasi_isigi.light_energy

	# Gercekci salter animasyonunu ve yuruyen insan ziyaretci animasyonlarini hazirla
	salteri_hazirla()
	ziyaretci_hazirla()

	# Radyo oyun basinda (ve Yeniden Basla'da) acik baslasin; baslangic isik enerjisini sakla
	radyo_acik = true
	if radyo_isigi != null:
		radyo_isigi_normal_enerji = radyo_isigi.light_energy
		radyo_isigi.visible = true
		radyo_isigi.light_energy = radyo_isigi_normal_enerji

	# Tavan lambasinda golgeyi kapat ve sadece ampul mesh'ine sicak emission ver
	ust_lamba_ayarla(ust_lamba_dugumu)

	# Masa modelinin dokusunu koruyup roughness degerini ayarla (cekmeceden once)
	masa_malzemesini_ayarla(masa_dugumu)

	# Sol ust cekmecenin model parcalarini (on yuz, plaka, tutamak) Cekmece altina bagla
	cekmece_parcalarini_bagla()

	# Bros oyun basinda gizli ve tiklanamaz olsun
	bros_dugumu.visible = false
	bros_carpismasi.disabled = true

	# Muze muhru metnini METINLER sozlugunden al ve basta gizli tut
	muze_muhru_yazisi.text = METINLER["muze_muhru"]
	muze_muhru_yazisi.visible = false
	muze_muhru_yazisi.modulate.a = 0.0
	muze_muhru_yazisi.outline_modulate.a = 0.0

	# UV feneri cekmece kapaliyken tiklanamaz olsun
	uv_feneri_carpismasi.disabled = true

	# Lamba modelinin golge ve malzeme ayarini uygula (konum/olcege dokunma)
	lamba_malzemesini_ayarla(lamba_modeli)


func ust_lamba_ayarla(dugum: Node) -> void:
	# Dugum bossa hata vermeden cik
	if dugum == null:
		return
	# Tum ust lamba mesh'lerinde golgeyi kapat, sadece ampulde sicak emission ac
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			var mesh_dugumu: MeshInstance3D = cocuk as MeshInstance3D
			mesh_dugumu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# Sadece ampul parcasini (LightBulb) parlat, dis metal cerceveye dokunma
			if mesh_dugumu.name.contains("LightBulb") and mesh_dugumu.mesh != null:
				for i in range(mesh_dugumu.mesh.get_surface_count()):
					var mevcut_malzeme: Material = mesh_dugumu.get_active_material(i)
					if mevcut_malzeme != null and mevcut_malzeme is BaseMaterial3D:
						var yeni_malzeme: BaseMaterial3D = mevcut_malzeme.duplicate() as BaseMaterial3D
						if yeni_malzeme != null:
							yeni_malzeme.emission_enabled = true
							yeni_malzeme.emission = Color(1.0, 0.88, 0.65)
							yeni_malzeme.emission_energy_multiplier = 2.6
							mesh_dugumu.set_surface_override_material(i, yeni_malzeme)
		ust_lamba_ayarla(cocuk)


func _process(delta: float) -> void:
	# Muze brosunde muhur goruldugunde telefon karar verilene kadar sag-sol titresin ve calsin
	if telefon_dugumu != null:
		if bros_masada and muhur_goruldu and karar == "" and not telefon_paneli_acik and not vardiya_bitti:
			telefon_titresim_zamani += delta
			# 1.2 saniye titreyip calsin, 1.0 saniye durup sussun
			if fmod(telefon_titresim_zamani, 2.2) < 1.2:
				telefon_dugumu.position.x = telefon_baslangic_x + sin(telefon_titresim_zamani * telefon_titresim_hizi) * telefon_titresim_genlik
				if not telefon_caliyor and telefon_zil_sesi != null:
					telefon_zil_sesi.play()
					telefon_caliyor = true
			else:
				telefon_dugumu.position.x = telefon_baslangic_x
				if telefon_caliyor:
					telefon_zilini_durdur()
		elif telefon_titresim_zamani > 0.0 or telefon_caliyor:
			telefon_dugumu.position.x = telefon_baslangic_x
			telefon_titresim_zamani = 0.0
			telefon_zilini_durdur()

	# Radyo acikken ustunden yavasca yukselen nota efektlerini guncelle
	radyo_notalarini_guncelle(delta)

	# Disaridan gecen treni, sesini ve kamera/lamba titresimini guncelle
	treni_guncelle(delta)


func efekt_seslerini_kur() -> void:
	# Ziyaretci seslendirme oynaticisi ve ses dosyalari (.mp3)
	ziyaretci_sesi = AudioStreamPlayer.new()
	ziyaretci_sesi.name = "ZiyaretciSesi"
	ziyaretci_sesi.volume_db = ziyaretci_ses_db
	add_child(ziyaretci_sesi)
	ziyaretci_ses_1 = load("res://sesler/ziyaretci_1.mp3") as AudioStream
	ziyaretci_ses_2 = load("res://sesler/ziyaretci_2.mp3") as AudioStream

	# Telefon zil sesi oynaticisi (.wav)
	telefon_zil_sesi = AudioStreamPlayer.new()
	telefon_zil_sesi.name = "TelefonZilSesi"
	telefon_zil_sesi.volume_db = telefon_ses_db
	var telefon_akisi: AudioStream = load("res://sesler/telefon_sesi.wav") as AudioStream
	if telefon_akisi != null:
		telefon_zil_sesi.stream = telefon_akisi
	add_child(telefon_zil_sesi)

	# Gecen tren sesi oynaticisi (.wav)
	tren_sesi = AudioStreamPlayer.new()
	tren_sesi.name = "TrenSesi"
	tren_sesi.volume_db = tren_ses_db
	var tren_akisi: AudioStream = load("res://sesler/tren_sesi.wav") as AudioStream
	if tren_akisi != null:
		tren_sesi.stream = tren_akisi
	add_child(tren_sesi)


func ziyaretci_sesi_cal(akis: AudioStream) -> void:
	# Onceki ziyaretci sesi caliyorsa durdur ve yenisini baslat
	if ziyaretci_sesi == null:
		return
	if ziyaretci_sesi.playing:
		ziyaretci_sesi.stop()
	if akis != null:
		ziyaretci_sesi.stream = akis
		ziyaretci_sesi.volume_db = ziyaretci_ses_db
		ziyaretci_sesi.play()


func ziyaretci_sesini_durdur() -> void:
	# Ziyaretci sesini hemen kes
	if ziyaretci_sesi != null and ziyaretci_sesi.playing:
		ziyaretci_sesi.stop()


func telefon_zilini_durdur() -> void:
	# Telefon zil sesini aninda durdur
	telefon_caliyor = false
	if telefon_zil_sesi != null and telefon_zil_sesi.playing:
		telefon_zil_sesi.stop()


func tren_gecisini_baslat() -> void:
	# Kutu tren yok; sadece tren sesi ve hafif kamera/lamba titresimi baslatilir
	tren_geciyor = true
	tren_gecis_zamani = 0.0
	if tren_ses_tween != null and tren_ses_tween.is_valid():
		tren_ses_tween.kill()
		tren_ses_tween = null
	if tren_sesi != null and tren_sesi.stream != null:
		tren_sesi.stop()
		tren_sesi.volume_db = tren_ses_db
		tren_sesi.play()


func treni_sifirla() -> void:
	# Tren sesini, kamera ofsetini ve lamba enerjisini temiz sifirla
	tren_geciyor = false
	tren_gecis_zamani = 0.0
	if tren_ses_tween != null and tren_ses_tween.is_valid():
		tren_ses_tween.kill()
		tren_ses_tween = null
	if tren_sesi != null:
		tren_sesi.stop()
		tren_sesi.volume_db = tren_ses_db
	if kamera_dugumu != null:
		kamera_dugumu.h_offset = 0.0
		kamera_dugumu.v_offset = 0.0
	if masa_lambasi_isigi != null:
		masa_lambasi_isigi.light_energy = masa_lambasi_normal_enerji


func treni_guncelle(delta: float) -> void:
	# Ana ekranda, karartmada, ozette ve gazetede tren tetiklenmesin
	if not oyun_basladi or vardiya_bitti:
		if tren_geciyor:
			treni_sifirla()
		return

	if not tren_geciyor:
		tren_sayaci -= delta
		if tren_sayaci <= 0.0:
			tren_gecisini_baslat()
		return

	# Gecis suresince (4.6s) hafif kamera h_offset/v_offset ve masa lambasi titresimi
	tren_gecis_zamani += delta
	var oran: float = clampf(tren_gecis_zamani / tren_gecis_suresi, 0.0, 1.0)
	var siddet: float = sin(oran * PI)
	if kamera_dugumu != null:
		var titreme_x: float = sin(tren_gecis_zamani * 52.0) * tren_titresim_siddeti * siddet
		var titreme_y: float = cos(tren_gecis_zamani * 67.0) * tren_titresim_siddeti * siddet * 0.75
		kamera_dugumu.h_offset = titreme_x
		kamera_dugumu.v_offset = titreme_y
	if masa_lambasi_isigi != null:
		var dalga: float = sin(tren_gecis_zamani * 37.0) * 0.35 * siddet
		masa_lambasi_isigi.light_energy = masa_lambasi_normal_enerji + dalga

	# Gecis bitince sifirla, tren sesini yumusakca kisip durdur ve yeni rastgele aralik sec
	if tren_gecis_zamani >= tren_gecis_suresi:
		tren_geciyor = false
		tren_gecis_zamani = 0.0
		if kamera_dugumu != null:
			kamera_dugumu.h_offset = 0.0
			kamera_dugumu.v_offset = 0.0
		if masa_lambasi_isigi != null:
			masa_lambasi_isigi.light_energy = masa_lambasi_normal_enerji
		if tren_sesi != null and tren_sesi.playing:
			if tren_ses_tween != null and tren_ses_tween.is_valid():
				tren_ses_tween.kill()
			tren_ses_tween = create_tween()
			tren_ses_tween.tween_property(tren_sesi, "volume_db", -80.0, 1.2)
			tren_ses_tween.tween_callback(tren_sesi.stop)
		tren_sayaci = randf_range(tren_aralik_min, tren_aralik_max)


func masa_malzemesini_ayarla(dugum: Node) -> void:
	# Dugum bossa hata vermeden cik
	if dugum == null:
		return
	# Masa modeli kendi dokusunu ve rengini korusun, sadece roughness 0.7 olsun
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			var mesh_dugumu: MeshInstance3D = cocuk as MeshInstance3D
			if mesh_dugumu.mesh != null:
				for i in range(mesh_dugumu.mesh.get_surface_count()):
					var mevcut_malzeme: Material = mesh_dugumu.get_active_material(i)
					if mevcut_malzeme != null and mevcut_malzeme is BaseMaterial3D:
						var yeni_malzeme: BaseMaterial3D = mevcut_malzeme.duplicate() as BaseMaterial3D
						if yeni_malzeme != null:
							yeni_malzeme.roughness = 0.7
							mesh_dugumu.set_surface_override_material(i, yeni_malzeme)
		masa_malzemesini_ayarla(cocuk)


func cekmece_parcalarini_bagla() -> void:
	# Godot GLB importu noktalari alt cizgiye cevirebildigi icin her iki adi da ara
	var parca_gruplari: Array = [
		["Cube_135", "Cube.135"],
		["Cylinder_005", "Cylinder.005"],
		["BezierCurve"],
	]
	for adaylar in parca_gruplari:
		var bulunan: Node = null
		for ad in adaylar:
			var sonuc: Node = masa_dugumu.find_child(str(ad), true, false)
			if sonuc != null:
				bulunan = sonuc
				break
		if bulunan != null:
			# Dunya konum/olcek/donusunu koruyarak Cekmece dugumune tasi
			bulunan.reparent(cekmece_dugumu, true)
		else:
			push_warning("Cekmece parcasi bulunamadi: " + str(adaylar[0]))


func lamba_malzemesini_ayarla(dugum: Node) -> void:
	# Dugum bossa hata vermeden cik
	if dugum == null:
		return
	# Lamba kendi dokusunu (albedo) korusun, isigin onunu kesmesin ve hafif sicak parlasin
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			cocuk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if cocuk.mesh != null:
				for i in range(cocuk.mesh.get_surface_count()):
					var mevcut_malzeme: Material = cocuk.get_active_material(i)
					if mevcut_malzeme != null and mevcut_malzeme is BaseMaterial3D:
						var yeni_malzeme: BaseMaterial3D = mevcut_malzeme.duplicate() as BaseMaterial3D
						if yeni_malzeme != null:
							yeni_malzeme.roughness = 0.6
							yeni_malzeme.emission_enabled = true
							yeni_malzeme.emission = Color(1.0, 0.82, 0.48)
							# Doku varsa emisyonu dokudan uret ki Blender dokusu bozulmasin
							if yeni_malzeme.albedo_texture != null:
								yeni_malzeme.emission_texture = yeni_malzeme.albedo_texture
								yeni_malzeme.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
								yeni_malzeme.emission_energy_multiplier = 0.14
							else:
								yeni_malzeme.emission_energy_multiplier = 0.08
							cocuk.set_surface_override_material(i, yeni_malzeme)
		lamba_malzemesini_ayarla(cocuk)


func uv_isigi_kur() -> void:
	# Inceleme modunda fareyi takip eden kucuk mor UV OmniLight3D isigi
	uv_isigi = OmniLight3D.new()
	uv_isigi.name = "UvFareIsigi"
	uv_isigi.light_color = Color(0.68, 0.25, 1.0)
	uv_isigi.light_energy = 1.4
	uv_isigi.omni_range = 0.26
	uv_isigi.visible = false
	add_child(uv_isigi)


func muzik_oynaticisini_bul() -> AudioStreamPlayer:
	# Kalici SesYoneticisi icindeki MuzikOynatici dugumunu dondur
	var dugum: Node = get_tree().root.get_node_or_null("SesYoneticisi/MuzikOynatici")
	if dugum is AudioStreamPlayer:
		return dugum as AudioStreamPlayer
	return null


func radyo_tiklaninca() -> void:
	# Ziyaretci varken, panel acikken veya vardiya bittiginde radyo degistirilmesin
	if ziyaretci_aktif or telefon_paneli_acik or vardiya_bitti:
		return
	if kamera_dugumu != null and kamera_dugumu.pencere_modu:
		return

	# Radyo durumunu tersine cevir ve kamera bilgisini guncelle
	radyo_acik = not radyo_acik
	if kamera_dugumu != null:
		kamera_dugumu.radyo_acik = radyo_acik

	# Onceki gecis hala calisiyorsa durdur ki kaldigi degerden yeni yone devam etsin
	if radyo_tween != null and radyo_tween.is_valid():
		radyo_tween.kill()

	# Muzik sesini ve gosterge isigini paralel olarak 2 saniyede yumusakca degistir
	var muzik_oynatici: AudioStreamPlayer = muzik_oynaticisini_bul()
	if muzik_oynatici != null or radyo_isigi != null:
		radyo_tween = create_tween()
		radyo_tween.set_parallel(true)
		radyo_tween.set_trans(Tween.TRANS_SINE)
		radyo_tween.set_ease(Tween.EASE_IN_OUT)
		if muzik_oynatici != null:
			var hedef_ses: float = muzik_ses if radyo_acik else radyo_kapali_ses
			radyo_tween.tween_property(muzik_oynatici, "volume_db", hedef_ses, radyo_gecis_suresi)
		if radyo_isigi != null:
			# Isigi gizlemek yerine enerjisini 0.0 ile normal degeri arasinda yumusakca degistir
			radyo_isigi.visible = true
			var hedef_enerji: float = radyo_isigi_normal_enerji if radyo_acik else 0.0
			radyo_tween.tween_property(radyo_isigi, "light_energy", hedef_enerji, radyo_gecis_suresi)


func radyo_notasi_olustur() -> void:
	# Radyonun ustunden hafif S cizerek yukselecek gecici nota etiketi uret
	if radyo_nota_noktasi == null:
		return
	var nota: Label3D = Label3D.new()
	nota.text = "♪" if randf() < 0.55 else "♫"
	nota.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nota.shaded = false
	nota.pixel_size = 0.0022
	nota.font_size = 44
	nota.outline_size = 6
	nota.modulate = Color(1.0, 0.88, 0.55, 0.0)
	nota.outline_modulate = Color(0.18, 0.10, 0.04, 0.0)
	var baslangic_konum: Vector3 = radyo_nota_noktasi.global_position + Vector3(randf_range(-0.05, 0.05), 0.0, randf_range(-0.03, 0.03))
	add_child(nota)
	nota.global_position = baslangic_konum
	aktif_notalar.append({
		"dugum": nota,
		"yas": 0.0,
		"baslangic": baslangic_konum,
		"faz": randf_range(0.0, TAU),
		"genlik": randf_range(0.03, 0.055),
		"yukselme": randf_range(0.32, 0.42),
	})


func radyo_notalarini_guncelle(delta: float) -> void:
	# Yeni nota yalnizca oyun aktifken ve radyo acikken uretilir
	if oyun_basladi and radyo_acik and not vardiya_bitti and radyo_nota_noktasi != null:
		nota_sayaci -= delta
		if nota_sayaci <= 0.0:
			radyo_notasi_olustur()
			nota_sayaci = randf_range(nota_aralik_min, nota_aralik_max)

	# Mevcut notalari hareket ettir, soldur ve omru bitince temizle (bellek sizintisi olmasin)
	var indeks: int = aktif_notalar.size() - 1
	while indeks >= 0:
		var kayit_oge: Variant = aktif_notalar[indeks]
		if not (kayit_oge is Dictionary):
			aktif_notalar.remove_at(indeks)
			indeks -= 1
			continue
		var kayit: Dictionary = kayit_oge as Dictionary
		var nota: Label3D = kayit.get("dugum") as Label3D
		if nota == null or not is_instance_valid(nota):
			aktif_notalar.remove_at(indeks)
			indeks -= 1
			continue
		var yas: float = float(kayit.get("yas", 0.0)) + delta
		kayit["yas"] = yas
		if yas >= nota_omur:
			nota.queue_free()
			aktif_notalar.remove_at(indeks)
			indeks -= 1
			continue
		var oran: float = yas / nota_omur
		var baslangic: Vector3 = kayit.get("baslangic", Vector3.ZERO)
		var faz: float = float(kayit.get("faz", 0.0))
		var genlik: float = float(kayit.get("genlik", 0.04))
		var yukselme: float = float(kayit.get("yukselme", 0.36))
		# Hafif S cizerek yukari suzulme hareketi
		var yatay_kayma: float = sin(oran * TAU * 1.15 + faz) * genlik
		nota.global_position = baslangic + Vector3(yatay_kayma, oran * yukselme, 0.0)
		var alfa: float = 1.0
		if oran < 0.2:
			alfa = oran / 0.2
		elif oran > 0.45:
			alfa = clampf(1.0 - (oran - 0.45) / 0.55, 0.0, 1.0)
		nota.modulate.a = alfa
		nota.outline_modulate.a = alfa * 0.85
		indeks -= 1


func sesleri_kur() -> void:
	# Yeniden baslatmada seslerin ust uste binmemesi icin kokte tek bir SesYoneticisi tut
	var mevcut_ses: Node = get_tree().root.get_node_or_null("SesYoneticisi")
	if mevcut_ses != null:
		# Yeniden baslatildiginda radyo muzigini normal seviyesine geri ac
		var mevcut_muzik: AudioStreamPlayer = muzik_oynaticisini_bul()
		if mevcut_muzik != null:
			mevcut_muzik.volume_db = muzik_ses
		return

	# Kalici ses kapsayicisi olustur
	var ses_yoneticisi := Node.new()
	ses_yoneticisi.name = "SesYoneticisi"

	# Yagmur sesi oynaticisi (orta seviye, finished sinyali ile surekli dongu)
	var yagmur_oynatici := AudioStreamPlayer.new()
	yagmur_oynatici.name = "YagmurOynatici"
	var yagmur_akisi: AudioStream = load("res://sesler/yagmur.wav")
	if yagmur_akisi != null:
		yagmur_oynatici.stream = yagmur_akisi
		yagmur_oynatici.volume_db = yagmur_ses
		yagmur_oynatici.autoplay = true
		yagmur_oynatici.finished.connect(yagmur_oynatici.play)
	ses_yoneticisi.add_child(yagmur_oynatici)

	# Muzik oynaticisi (yagmurdan belirgin sekilde kisik, finished sinyali ile surekli dongu)
	var muzik_oynatici := AudioStreamPlayer.new()
	muzik_oynatici.name = "MuzikOynatici"
	var muzik_akisi: AudioStream = load("res://sesler/muzik.wav")
	if muzik_akisi != null:
		muzik_oynatici.stream = muzik_akisi
		muzik_oynatici.volume_db = muzik_ses
		muzik_oynatici.autoplay = true
		muzik_oynatici.finished.connect(muzik_oynatici.play)
	ses_yoneticisi.add_child(muzik_oynatici)

	# _ready icinde root mesgul olabilecegi icin call_deferred ile ekle
	get_tree().root.add_child.call_deferred(ses_yoneticisi)


func salteri_hazirla() -> void:
	# power_switch.glb icindeki AnimationPlayer ve kol indirme animasyonunu bul
	if salter_modeli == null:
		return
	salter_anim_oynatici = salter_modeli.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if salter_anim_oynatici == null:
		return
	if salter_anim_oynatici.has_animation("Po_Bo|Level_Down"):
		salter_anim_adi = "Po_Bo|Level_Down"
	else:
		var liste: PackedStringArray = salter_anim_oynatici.get_animation_list()
		for ad in liste:
			var ad_str: String = str(ad)
			if ad_str != "RESET":
				salter_anim_adi = ad_str
				break
	if salter_anim_adi != "":
		var anim: Animation = salter_anim_oynatici.get_animation(salter_anim_adi)
		if anim != null:
			anim.loop_mode = Animation.LOOP_NONE
		# Baslangicta ve Yeniden Basla'da kol yukari (acik) konumda dursun
		salter_anim_oynatici.play(salter_anim_adi)
		salter_anim_oynatici.seek(0.0, true)
		salter_anim_oynatici.stop()


func en_uygun_animasyonu_bul(oynatici: AnimationPlayer) -> String:
	# RESET disindaki "mixamo" iceren veya en uzun sureli animasyon adini sec
	if oynatici == null:
		return ""
	var liste: PackedStringArray = oynatici.get_animation_list()
	var en_uzun_ad: String = ""
	var en_uzun_sure: float = -1.0
	for ad in liste:
		var ad_str: String = str(ad)
		if ad_str == "RESET":
			continue
		if ad_str.to_lower().contains("mixamo"):
			return ad_str
		var anim: Animation = oynatici.get_animation(ad_str)
		if anim != null and anim.length > en_uzun_sure:
			en_uzun_sure = anim.length
			en_uzun_ad = ad_str
	return en_uzun_ad


func model_yuksekligini_hesapla(dugum: Node) -> float:
	# Alt agactaki tum MeshInstance3D dugumlerinin dunya Y yuksekligini olc
	var min_y: float = INF
	var max_y: float = -INF
	var yigin: Array = [dugum]
	while not yigin.is_empty():
		var su_anki: Node = yigin.pop_back() as Node
		if su_anki == null:
			continue
		if su_anki is MeshInstance3D:
			var mesh_dugumu: MeshInstance3D = su_anki as MeshInstance3D
			if mesh_dugumu.mesh != null:
				var kutu: AABB = mesh_dugumu.global_transform * mesh_dugumu.get_aabb()
				min_y = minf(min_y, kutu.position.y)
				max_y = maxf(max_y, kutu.end.y)
		for cocuk in su_anki.get_children():
			yigin.append(cocuk)
	if min_y == INF or max_y == -INF:
		return 0.0
	return max_y - min_y


func ziyaretci_hazirla() -> void:
	# .tscn icindeki ziyaretci baslangic Y ve Z konumunu oku ve gizle
	if ziyaretci_dugumu == null or ziyaretci_modeli == null:
		return
	ziyaretci_baslangic_y = ziyaretci_dugumu.position.y
	ziyaretci_baslangic_z = ziyaretci_dugumu.position.z
	ziyaretci_dugumu.visible = false

	# FBX santimetre olarak ice aktarildiysa (~179m) 1.75m insan boyuna olcekle
	var olculen_boy: float = model_yuksekligini_hesapla(ziyaretci_modeli)
	if olculen_boy > 5.0:
		var olcek_katsayi: float = 1.75 / olculen_boy
		ziyaretci_modeli.scale = ziyaretci_modeli.scale * olcek_katsayi

	ziyaretci_anim_oynatici = ziyaretci_modeli.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ziyaretci_anim_oynatici == null:
		return

	# Varsayilan animasyon kutuphanesini al veya olustur
	var kutuphane: AnimationLibrary = null
	if ziyaretci_anim_oynatici.has_animation_library(""):
		kutuphane = ziyaretci_anim_oynatici.get_animation_library("")
	else:
		kutuphane = AnimationLibrary.new()
		ziyaretci_anim_oynatici.add_animation_library("", kutuphane)

	# Yurume animasyonunu kopyala, donguye al ve yatay kok kaymasi varsa temizle
	var yurume_adi: String = en_uygun_animasyonu_bul(ziyaretci_anim_oynatici)
	if yurume_adi != "":
		var orijinal_yurume: Animation = ziyaretci_anim_oynatici.get_animation(yurume_adi)
		if orijinal_yurume != null:
			var yurume_kopya: Animation = orijinal_yurume.duplicate() as Animation
			if yurume_kopya != null:
				yurume_kopya.loop_mode = Animation.LOOP_LINEAR
				# Mixamo "In Place" degilse X/Z kaymasini sifirla ki tween ile cakismasin
				for i in range(yurume_kopya.get_track_count()):
					if yurume_kopya.track_get_type(i) == Animation.TYPE_POSITION_3D:
						var iz_yolu: String = str(yurume_kopya.track_get_path(i)).to_lower()
						if iz_yolu.contains("hips") or iz_yolu.contains("root"):
							var anahtar_sayisi: int = yurume_kopya.track_get_key_count(i)
							if anahtar_sayisi > 1:
								var ilk: Vector3 = yurume_kopya.track_get_key_value(i, 0) as Vector3
								var son: Vector3 = yurume_kopya.track_get_key_value(i, anahtar_sayisi - 1) as Vector3
								if Vector2(son.x - ilk.x, son.z - ilk.z).length() > 0.3:
									for k in range(anahtar_sayisi):
										var deger: Vector3 = yurume_kopya.track_get_key_value(i, k) as Vector3
										yurume_kopya.track_set_key_value(i, k, Vector3(ilk.x, deger.y, ilk.z))
				if kutuphane.has_animation("yurume"):
					kutuphane.remove_animation("yurume")
				kutuphane.add_animation("yurume", yurume_kopya)

	# ziyaretci_bekleme.fbx icindeki bekleme animasyonunu ayni iskelete "bekleme" olarak ekle
	var bekleme_sahne: PackedScene = load("res://modeller/ziyaretci_bekleme.fbx") as PackedScene
	if bekleme_sahne != null:
		var gecici_dugum: Node = bekleme_sahne.instantiate()
		if gecici_dugum != null:
			var bekleme_oynatici: AnimationPlayer = gecici_dugum.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if bekleme_oynatici != null:
				var bekleme_adi: String = en_uygun_animasyonu_bul(bekleme_oynatici)
				if bekleme_adi != "":
					var orijinal_bekleme: Animation = bekleme_oynatici.get_animation(bekleme_adi)
					if orijinal_bekleme != null:
						var bekleme_kopya: Animation = orijinal_bekleme.duplicate() as Animation
						if bekleme_kopya != null:
							bekleme_kopya.loop_mode = Animation.LOOP_LINEAR
							if kutuphane.has_animation("bekleme"):
								kutuphane.remove_animation("bekleme")
							kutuphane.add_animation("bekleme", bekleme_kopya)
			gecici_dugum.queue_free()


func ziyaretci_anim_oynat(anim_adi: String, gecis: float = 0.2) -> void:
	# Guvenli sekilde ziyaretci animasyonu oynat
	if ziyaretci_anim_oynatici != null and ziyaretci_anim_oynatici.has_animation(anim_adi):
		ziyaretci_anim_oynatici.play(anim_adi, gecis)


func ziyaretci_tween_durdur() -> void:
	# Aktif ziyaretci yurume/donus tween'ini guvenli sekilde iptal et
	if ziyaretci_tween != null and ziyaretci_tween.is_valid():
		ziyaretci_tween.kill()
	ziyaretci_tween = null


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


func uv_slot_stili_olustur(secili: bool) -> StyleBoxFlat:
	# UV slotu icin secili/secili degil yuvarlak koseli koyu yari saydam stil
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.18, 0.10, 0.28, 0.90) if secili else Color(0.10, 0.10, 0.14, 0.82)
	stil.corner_radius_top_left = 10
	stil.corner_radius_top_right = 10
	stil.corner_radius_bottom_left = 10
	stil.corner_radius_bottom_right = 10
	var kenar_kalinligi: int = 3 if secili else 2
	stil.border_width_left = kenar_kalinligi
	stil.border_width_top = kenar_kalinligi
	stil.border_width_right = kenar_kalinligi
	stil.border_width_bottom = kenar_kalinligi
	stil.border_color = Color(0.75, 0.32, 1.0, 1.0) if secili else Color(1.0, 1.0, 1.0, 0.28)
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


func gazete_stili_olustur() -> StyleBoxFlat:
	# Sabah gazetesi paneli icin krem renkli kagit stili olustur
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.95, 0.91, 0.82, 1.0)
	stil.corner_radius_top_left = 4
	stil.corner_radius_top_right = 4
	stil.corner_radius_bottom_left = 4
	stil.corner_radius_bottom_right = 4
	stil.border_width_left = 3
	stil.border_width_top = 3
	stil.border_width_right = 3
	stil.border_width_bottom = 3
	stil.border_color = Color(0.20, 0.18, 0.15, 1.0)
	stil.content_margin_left = 32.0
	stil.content_margin_right = 32.0
	stil.content_margin_top = 26.0
	stil.content_margin_bottom = 26.0
	return stil


func arayuz_kur() -> Dictionary:
	# Ekranin ortasindaki crosshair ve inceleme arayuzu icin CanvasLayer olustur
	var katman := CanvasLayer.new()
	katman.name = "ArayuzKatmani"
	add_child(katman)

	# Yuvarlak _draw() crosshair (ekran merkezine sabit, nesneye gore ikon degistirir)
	var nisan: Control = NisanGosterge.new()
	nisan.name = "Crosshair"
	nisan.anchor_left = 0.5
	nisan.anchor_top = 0.5
	nisan.anchor_right = 0.5
	nisan.anchor_bottom = 0.5
	nisan.offset_left = -32.0
	nisan.offset_top = -32.0
	nisan.offset_right = 32.0
	nisan.offset_bottom = 32.0
	nisan.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

	# Inceleme modunda alt ortada 64x64 UV slotu (fener alininca gorunur)
	uv_slotu = Button.new()
	uv_slotu.name = "UvSlotu"
	uv_slotu.text = ""
	uv_slotu.focus_mode = Control.FOCUS_NONE
	uv_slotu.anchor_left = 0.5
	uv_slotu.anchor_top = 1.0
	uv_slotu.anchor_right = 0.5
	uv_slotu.anchor_bottom = 1.0
	uv_slotu.offset_left = -32.0
	uv_slotu.offset_top = -84.0
	uv_slotu.offset_right = 32.0
	uv_slotu.offset_bottom = -20.0
	uv_slotu.visible = false
	var bos_stil := uv_slot_stili_olustur(false)
	uv_slotu.add_theme_stylebox_override("normal", bos_stil)
	uv_slotu.add_theme_stylebox_override("hover", bos_stil)
	uv_slotu.add_theme_stylebox_override("pressed", bos_stil)
	uv_slotu.pressed.connect(uv_slotu_tiklandi)
	inceleme_paneli.add_child(uv_slotu)

	# UV slotunun icinde mor fener simgesi ve "UV" yazisi
	var slot_icerik := VBoxContainer.new()
	slot_icerik.name = "UvSlotIcerik"
	slot_icerik.set_anchors_preset(Control.PRESET_FULL_RECT)
	slot_icerik.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_icerik.add_theme_constant_override("separation", 3)
	slot_icerik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	uv_slotu.add_child(slot_icerik)

	# Kucuk mor fener simgesi (govde + parlak uc)
	var simge_kutu := HBoxContainer.new()
	simge_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	simge_kutu.add_theme_constant_override("separation", 2)
	simge_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_icerik.add_child(simge_kutu)

	var simge_govde := ColorRect.new()
	simge_govde.custom_minimum_size = Vector2(18.0, 8.0)
	simge_govde.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	simge_govde.color = Color(0.55, 0.25, 0.85, 1.0)
	simge_govde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simge_kutu.add_child(simge_govde)

	var simge_uc := ColorRect.new()
	simge_uc.custom_minimum_size = Vector2(5.0, 10.0)
	simge_uc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	simge_uc.color = Color(0.85, 0.55, 1.0, 1.0)
	simge_uc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simge_kutu.add_child(simge_uc)

	# Slot altindaki "UV" yazisi
	var slot_etiket := Label.new()
	slot_etiket.name = "UvSlotEtiket"
	slot_etiket.text = METINLER["uv_slot_etiket"]
	slot_etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slot_etiket.add_theme_color_override("font_color", Color(0.95, 0.90, 1.0, 1.0))
	slot_etiket.add_theme_font_size_override("font_size", 14)
	slot_etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_icerik.add_child(slot_etiket)

	# UV seciliyken fare etrafina cizilen ince mor halka
	uv_halkasi = Panel.new()
	uv_halkasi.name = "UvHalkasi"
	uv_halkasi.custom_minimum_size = Vector2(44.0, 44.0)
	uv_halkasi.size = Vector2(44.0, 44.0)
	uv_halkasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	uv_halkasi.visible = false
	var halka_stili := StyleBoxFlat.new()
	halka_stili.bg_color = Color(0.65, 0.25, 1.0, 0.08)
	halka_stili.border_width_left = 2
	halka_stili.border_width_top = 2
	halka_stili.border_width_right = 2
	halka_stili.border_width_bottom = 2
	halka_stili.border_color = Color(0.78, 0.38, 1.0, 0.90)
	halka_stili.corner_radius_top_left = 22
	halka_stili.corner_radius_top_right = 22
	halka_stili.corner_radius_bottom_left = 22
	halka_stili.corner_radius_bottom_right = 22
	uv_halkasi.add_theme_stylebox_override("panel", halka_stili)
	inceleme_paneli.add_child(uv_halkasi)

	# Sol ust kosedeki borc sayaci paneli (oyun baslayinca gorunur)
	borc_paneli = PanelContainer.new()
	borc_paneli.name = "BorcPaneli"
	borc_paneli.anchor_left = 0.0
	borc_paneli.anchor_top = 0.0
	borc_paneli.anchor_right = 0.0
	borc_paneli.anchor_bottom = 0.0
	borc_paneli.offset_left = 20.0
	borc_paneli.offset_top = 20.0
	borc_paneli.visible = false
	borc_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borc_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(14.0, 8.0))
	katman.add_child(borc_paneli)

	# Bakiye miktari yazisi
	borc_yazisi = Label.new()
	borc_yazisi.name = "BorcYazisi"
	borc_yazisi.text = METINLER["bakiye_etiket"] + borc_bicimlendir(bakiye)
	borc_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borc_yazisi.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88, 1.0))
	borc_yazisi.add_theme_font_size_override("font_size", 18)
	borc_paneli.add_child(borc_yazisi)

	# Ust ortada kisa sureli bilgi notu paneli
	gorevli_notu_paneli = PanelContainer.new()
	gorevli_notu_paneli.name = "GorevliNotuPaneli"
	gorevli_notu_paneli.anchor_left = 0.5
	gorevli_notu_paneli.anchor_top = 0.0
	gorevli_notu_paneli.anchor_right = 0.5
	gorevli_notu_paneli.anchor_bottom = 0.0
	gorevli_notu_paneli.offset_left = -250.0
	gorevli_notu_paneli.offset_top = 20.0
	gorevli_notu_paneli.offset_right = 250.0
	gorevli_notu_paneli.offset_bottom = 62.0
	gorevli_notu_paneli.visible = false
	gorevli_notu_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gorevli_notu_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(16.0, 8.0))
	katman.add_child(gorevli_notu_paneli)

	# Ust bilgi notu metni
	ust_not_yazisi = Label.new()
	ust_not_yazisi.name = "GorevliNotu"
	ust_not_yazisi.text = METINLER["gorevli_notu"]
	ust_not_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ust_not_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ust_not_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust_not_yazisi.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
	ust_not_yazisi.add_theme_font_size_override("font_size", 16)
	gorevli_notu_paneli.add_child(ust_not_yazisi)

	# Ekranin alt ortasindaki koyu yari saydam diyalog paneli
	diyalog_paneli = PanelContainer.new()
	diyalog_paneli.name = "DiyalogPaneli"
	diyalog_paneli.anchor_left = 0.5
	diyalog_paneli.anchor_top = 1.0
	diyalog_paneli.anchor_right = 0.5
	diyalog_paneli.anchor_bottom = 1.0
	diyalog_paneli.offset_left = -360.0
	diyalog_paneli.offset_top = -170.0
	diyalog_paneli.offset_right = 360.0
	diyalog_paneli.offset_bottom = -18.0
	diyalog_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	diyalog_paneli.visible = false
	diyalog_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(20.0, 14.0))
	katman.add_child(diyalog_paneli)

	# Diyalog icerigini dikey olarak dizen kapsayici
	var diyalog_kutu := VBoxContainer.new()
	diyalog_kutu.name = "DiyalogKutu"
	diyalog_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diyalog_kutu.add_theme_constant_override("separation", 10)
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

	# Uc tiklanabilir karar butonunu yan yana dizen kapsayici
	diyalog_buton_kutusu = HBoxContainer.new()
	diyalog_buton_kutusu.name = "DiyalogButonKutusu"
	diyalog_buton_kutusu.alignment = BoxContainer.ALIGNMENT_CENTER
	diyalog_buton_kutusu.add_theme_constant_override("separation", 12)
	diyalog_kutu.add_child(diyalog_buton_kutusu)

	# "Sorgula" butonu
	var sorgula_butonu := Button.new()
	sorgula_butonu.name = "SorgulaButonu"
	sorgula_butonu.text = METINLER["buton_sorgula"]
	sorgula_butonu.custom_minimum_size = Vector2(150.0, 38.0)
	sorgula_butonu.focus_mode = Control.FOCUS_NONE
	sorgula_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.20, 0.22, 0.28, 0.92)))
	sorgula_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.30, 0.34, 0.42, 0.98)))
	sorgula_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.14, 0.16, 0.20, 1.0)))
	sorgula_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	sorgula_butonu.add_theme_font_size_override("font_size", 15)
	sorgula_butonu.pressed.connect(ziyaretciyi_sorgula)
	diyalog_buton_kutusu.add_child(sorgula_butonu)

	# "Esyayi Ver" butonu
	var ver_butonu := Button.new()
	ver_butonu.name = "VerButonu"
	ver_butonu.text = METINLER["buton_esyayi_ver"]
	ver_butonu.custom_minimum_size = Vector2(150.0, 38.0)
	ver_butonu.focus_mode = Control.FOCUS_NONE
	ver_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.26, 0.20, 0.16, 0.92)))
	ver_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.38, 0.28, 0.22, 0.98)))
	ver_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.18, 0.14, 0.11, 1.0)))
	ver_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	ver_butonu.add_theme_font_size_override("font_size", 15)
	ver_butonu.pressed.connect(esyayi_ver)
	diyalog_buton_kutusu.add_child(ver_butonu)

	# "Reddet" butonu
	var reddet_butonu := Button.new()
	reddet_butonu.name = "ReddetButonu"
	reddet_butonu.text = METINLER["buton_reddet"]
	reddet_butonu.custom_minimum_size = Vector2(150.0, 38.0)
	reddet_butonu.focus_mode = Control.FOCUS_NONE
	reddet_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.28, 0.16, 0.18, 0.92)))
	reddet_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.40, 0.22, 0.25, 0.98)))
	reddet_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.18, 0.10, 0.12, 1.0)))
	reddet_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	reddet_butonu.add_theme_font_size_override("font_size", 15)
	reddet_butonu.pressed.connect(ziyaretciyi_reddet)
	diyalog_buton_kutusu.add_child(reddet_butonu)

	# Ekranin ortasinda acilan telefon karar paneli
	telefon_karar_paneli = PanelContainer.new()
	telefon_karar_paneli.name = "TelefonKararPaneli"
	telefon_karar_paneli.anchor_left = 0.5
	telefon_karar_paneli.anchor_top = 0.5
	telefon_karar_paneli.anchor_right = 0.5
	telefon_karar_paneli.anchor_bottom = 0.5
	telefon_karar_paneli.offset_left = -240.0
	telefon_karar_paneli.offset_top = -95.0
	telefon_karar_paneli.offset_right = 240.0
	telefon_karar_paneli.offset_bottom = 95.0
	telefon_karar_paneli.visible = false
	telefon_karar_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	telefon_karar_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(24.0, 20.0))
	katman.add_child(telefon_karar_paneli)

	# Telefon panel icerigini dikey dizen kapsayici
	var telefon_kutu := VBoxContainer.new()
	telefon_kutu.name = "TelefonKutu"
	telefon_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	telefon_kutu.add_theme_constant_override("separation", 16)
	telefon_karar_paneli.add_child(telefon_kutu)

	# Telefon panel basligi
	var telefon_baslik := Label.new()
	telefon_baslik.name = "TelefonBaslik"
	telefon_baslik.text = METINLER["telefon_baslik"]
	telefon_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	telefon_baslik.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 1.0))
	telefon_baslik.add_theme_font_size_override("font_size", 20)
	telefon_kutu.add_child(telefon_baslik)

	# Iki karar butonunu yan yana dizen kapsayici
	telefon_buton_kutusu = HBoxContainer.new()
	telefon_buton_kutusu.name = "TelefonButonKutusu"
	telefon_buton_kutusu.alignment = BoxContainer.ALIGNMENT_CENTER
	telefon_buton_kutusu.add_theme_constant_override("separation", 16)
	telefon_kutu.add_child(telefon_buton_kutusu)

	# "Polisi Ara" butonu
	var polis_butonu := Button.new()
	polis_butonu.name = "PolisButonu"
	polis_butonu.text = METINLER["polisi_ara"]
	polis_butonu.custom_minimum_size = Vector2(180.0, 46.0)
	polis_butonu.focus_mode = Control.FOCUS_NONE
	polis_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.16, 0.22, 0.30, 0.90)))
	polis_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.24, 0.33, 0.44, 0.95)))
	polis_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.12, 0.16, 0.22, 1.0)))
	polis_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	polis_butonu.add_theme_font_size_override("font_size", 16)
	polis_butonu.pressed.connect(telefon_karari_ver.bind("polis"))
	telefon_buton_kutusu.add_child(polis_butonu)

	# "Karaborsaya Sat" butonu
	var karaborsa_butonu := Button.new()
	karaborsa_butonu.name = "KaraborsaButonu"
	karaborsa_butonu.text = METINLER["karaborsaya_sat"]
	karaborsa_butonu.custom_minimum_size = Vector2(180.0, 46.0)
	karaborsa_butonu.focus_mode = Control.FOCUS_NONE
	karaborsa_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.28, 0.16, 0.18, 0.90)))
	karaborsa_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.38, 0.22, 0.25, 0.95)))
	karaborsa_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.20, 0.11, 0.13, 1.0)))
	karaborsa_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	karaborsa_butonu.add_theme_font_size_override("font_size", 16)
	karaborsa_butonu.pressed.connect(telefon_karari_ver.bind("karaborsa"))
	telefon_buton_kutusu.add_child(karaborsa_butonu)

	# Telefon kararindan sonra gosterilecek sonuc yazisi
	telefon_sonuc_yazisi = Label.new()
	telefon_sonuc_yazisi.name = "TelefonSonucYazisi"
	telefon_sonuc_yazisi.text = ""
	telefon_sonuc_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	telefon_sonuc_yazisi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	telefon_sonuc_yazisi.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	telefon_sonuc_yazisi.add_theme_font_size_override("font_size", 16)
	telefon_sonuc_yazisi.visible = false
	telefon_kutu.add_child(telefon_sonuc_yazisi)

	# Vardiya sonunda ekrani siyaha solduran tam ekran perde
	karartma_perdesi = ColorRect.new()
	karartma_perdesi.name = "KarartmaPerdesi"
	karartma_perdesi.set_anchors_preset(Control.PRESET_FULL_RECT)
	karartma_perdesi.color = Color(0.0, 0.0, 0.0, 0.0)
	karartma_perdesi.visible = false
	karartma_perdesi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(karartma_perdesi)

	# Siyah zeminde ortalanmis vardiya ozeti paneli
	vardiya_ozeti_paneli = PanelContainer.new()
	vardiya_ozeti_paneli.name = "VardiyaOzetiPaneli"
	vardiya_ozeti_paneli.anchor_left = 0.5
	vardiya_ozeti_paneli.anchor_top = 0.5
	vardiya_ozeti_paneli.anchor_right = 0.5
	vardiya_ozeti_paneli.anchor_bottom = 0.5
	vardiya_ozeti_paneli.offset_left = -240.0
	vardiya_ozeti_paneli.offset_top = -170.0
	vardiya_ozeti_paneli.offset_right = 240.0
	vardiya_ozeti_paneli.offset_bottom = 170.0
	vardiya_ozeti_paneli.visible = false
	vardiya_ozeti_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	vardiya_ozeti_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(28.0, 24.0))
	katman.add_child(vardiya_ozeti_paneli)

	# Ozet icerigini dikey dizen kapsayici
	var ozet_kutu := VBoxContainer.new()
	ozet_kutu.name = "OzetKutu"
	ozet_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	ozet_kutu.add_theme_constant_override("separation", 16)
	vardiya_ozeti_paneli.add_child(ozet_kutu)

	# "Vardiya Sonu" basligi
	var ozet_baslik := Label.new()
	ozet_baslik.name = "OzetBaslik"
	ozet_baslik.text = METINLER["vardiya_baslik"]
	ozet_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ozet_baslik.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 1.0))
	ozet_baslik.add_theme_font_size_override("font_size", 24)
	ozet_kutu.add_child(ozet_baslik)

	# Ozet satirlari metni
	ozet_metni = Label.new()
	ozet_metni.name = "OzetMetni"
	ozet_metni.text = ""
	ozet_metni.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ozet_metni.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95, 1.0))
	ozet_metni.add_theme_font_size_override("font_size", 17)
	ozet_metni.add_theme_constant_override("line_spacing", 8)
	ozet_kutu.add_child(ozet_metni)

	# Gazeteye gecis "Devam" butonu
	var devam_butonu := Button.new()
	devam_butonu.name = "DevamButonu"
	devam_butonu.text = METINLER["devam_butonu"]
	devam_butonu.custom_minimum_size = Vector2(180.0, 44.0)
	devam_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	devam_butonu.focus_mode = Control.FOCUS_NONE
	devam_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.20, 0.22, 0.26, 0.92)))
	devam_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.30, 0.33, 0.38, 0.98)))
	devam_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.14, 0.16, 0.18, 1.0)))
	devam_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	devam_butonu.add_theme_font_size_override("font_size", 16)
	devam_butonu.pressed.connect(gazeteyi_goster)
	ozet_kutu.add_child(devam_butonu)

	# Krem renkli sabah gazetesi paneli
	gazete_paneli = PanelContainer.new()
	gazete_paneli.name = "GazetePaneli"
	gazete_paneli.anchor_left = 0.5
	gazete_paneli.anchor_top = 0.5
	gazete_paneli.anchor_right = 0.5
	gazete_paneli.anchor_bottom = 0.5
	gazete_paneli.offset_left = -300.0
	gazete_paneli.offset_top = -195.0
	gazete_paneli.offset_right = 300.0
	gazete_paneli.offset_bottom = 195.0
	gazete_paneli.visible = false
	gazete_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	gazete_paneli.add_theme_stylebox_override("panel", gazete_stili_olustur())
	katman.add_child(gazete_paneli)

	# Gazete icerigini dikey dizen kapsayici
	var gazete_kutu := VBoxContainer.new()
	gazete_kutu.name = "GazeteKutu"
	gazete_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	gazete_kutu.add_theme_constant_override("separation", 14)
	gazete_paneli.add_child(gazete_kutu)

	# "SABAH GAZETESI" ust basligi
	var gazete_baslik := Label.new()
	gazete_baslik.name = "GazeteBaslik"
	gazete_baslik.text = METINLER["gazete_baslik"]
	gazete_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gazete_baslik.add_theme_color_override("font_color", Color(0.12, 0.10, 0.08, 1.0))
	gazete_baslik.add_theme_font_size_override("font_size", 22)
	gazete_kutu.add_child(gazete_baslik)

	# Baslik alti ince koyu cizgi
	var cizgi := ColorRect.new()
	cizgi.name = "GazeteCizgi"
	cizgi.custom_minimum_size = Vector2(0.0, 2.0)
	cizgi.color = Color(0.18, 0.15, 0.12, 0.85)
	gazete_kutu.add_child(cizgi)

	# Buyuk gazete manseti
	gazete_manset = Label.new()
	gazete_manset.name = "GazeteManset"
	gazete_manset.text = ""
	gazete_manset.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gazete_manset.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gazete_manset.add_theme_color_override("font_color", Color(0.08, 0.07, 0.06, 1.0))
	gazete_manset.add_theme_font_size_override("font_size", 26)
	gazete_kutu.add_child(gazete_manset)

	# Kisa gazete alt yazisi
	gazete_altyazi = Label.new()
	gazete_altyazi.name = "GazeteAltyazi"
	gazete_altyazi.text = ""
	gazete_altyazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gazete_altyazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gazete_altyazi.add_theme_color_override("font_color", Color(0.22, 0.20, 0.18, 1.0))
	gazete_altyazi.add_theme_font_size_override("font_size", 17)
	gazete_kutu.add_child(gazete_altyazi)

	# "Yeniden Basla" butonu
	var yeniden_butonu := Button.new()
	yeniden_butonu.name = "YenidenBaslaButonu"
	yeniden_butonu.text = METINLER["yeniden_basla"]
	yeniden_butonu.custom_minimum_size = Vector2(200.0, 44.0)
	yeniden_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	yeniden_butonu.focus_mode = Control.FOCUS_NONE
	yeniden_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.18, 0.16, 0.14, 0.92)))
	yeniden_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.28, 0.25, 0.22, 0.98)))
	yeniden_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.12, 0.10, 0.09, 1.0)))
	yeniden_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	yeniden_butonu.add_theme_font_size_override("font_size", 16)
	yeniden_butonu.pressed.connect(oyunu_yeniden_baslat)
	gazete_kutu.add_child(yeniden_butonu)

	# Ana ekran (koyu lacivert tam ekran zemin, logo ve "Basla" butonu)
	ana_ekran = ColorRect.new()
	ana_ekran.name = "AnaEkran"
	ana_ekran.set_anchors_preset(Control.PRESET_FULL_RECT)
	ana_ekran.color = Color(0.03, 0.05, 0.12, 1.0)
	ana_ekran.mouse_filter = Control.MOUSE_FILTER_STOP
	ana_ekran.visible = false
	katman.add_child(ana_ekran)

	# Logo ve butonu ekranin ortasinda (~%50 genislik) dikey dizen kapsayici
	var ana_kutu := VBoxContainer.new()
	ana_kutu.name = "AnaEkranKutu"
	ana_kutu.anchor_left = 0.25
	ana_kutu.anchor_top = 0.0
	ana_kutu.anchor_right = 0.75
	ana_kutu.anchor_bottom = 1.0
	ana_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	ana_kutu.add_theme_constant_override("separation", 28)
	ana_ekran.add_child(ana_kutu)

	# Oranini koruyan oyun logosu (res://ui/logo.png)
	var logo := TextureRect.new()
	logo.name = "LogoResmi"
	logo.texture = load("res://ui/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	logo.custom_minimum_size = Vector2(0.0, 320.0)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ana_kutu.add_child(logo)

	# Ana ekran "Basla" butonu
	var basla_butonu := Button.new()
	basla_butonu.name = "BaslaButonu"
	basla_butonu.text = METINLER["basla_butonu"]
	basla_butonu.custom_minimum_size = Vector2(200.0, 50.0)
	basla_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	basla_butonu.focus_mode = Control.FOCUS_NONE
	basla_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.16, 0.19, 0.28, 0.92)))
	basla_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.24, 0.29, 0.42, 0.98)))
	basla_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.10, 0.13, 0.20, 1.0)))
	basla_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	basla_butonu.add_theme_font_size_override("font_size", 20)
	basla_butonu.pressed.connect(acilis_ekranini_baslat)
	ana_kutu.add_child(basla_butonu)

	# Acilis ekrani siyah arka plani (borc ihbarnamesi bunun icinde gosterilir)
	acilis_arka_plan = ColorRect.new()
	acilis_arka_plan.name = "AcilisArkaPlan"
	acilis_arka_plan.set_anchors_preset(Control.PRESET_FULL_RECT)
	acilis_arka_plan.color = Color(0.0, 0.0, 0.0, 1.0)
	acilis_arka_plan.mouse_filter = Control.MOUSE_FILTER_STOP
	acilis_arka_plan.visible = false
	katman.add_child(acilis_arka_plan)

	# Krem kagit renkli ortalanmis borc ihbarnamesi paneli
	ihbarname_paneli = PanelContainer.new()
	ihbarname_paneli.name = "IhbarnamePaneli"
	ihbarname_paneli.anchor_left = 0.5
	ihbarname_paneli.anchor_top = 0.5
	ihbarname_paneli.anchor_right = 0.5
	ihbarname_paneli.anchor_bottom = 0.5
	ihbarname_paneli.offset_left = -280.0
	ihbarname_paneli.offset_top = -150.0
	ihbarname_paneli.offset_right = 280.0
	ihbarname_paneli.offset_bottom = 150.0
	ihbarname_paneli.modulate = Color(1.0, 1.0, 1.0, 0.0)
	ihbarname_paneli.add_theme_stylebox_override("panel", gazete_stili_olustur())
	acilis_arka_plan.add_child(ihbarname_paneli)

	# Ihbarname icerigini dikey dizen kapsayici
	var ihbarname_kutu := VBoxContainer.new()
	ihbarname_kutu.name = "IhbarnameKutu"
	ihbarname_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	ihbarname_kutu.add_theme_constant_override("separation", 16)
	ihbarname_paneli.add_child(ihbarname_kutu)

	# Ihbarname basligi
	var ihbarname_baslik := Label.new()
	ihbarname_baslik.name = "IhbarnameBaslik"
	ihbarname_baslik.text = METINLER["ihbarname_baslik"]
	ihbarname_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ihbarname_baslik.add_theme_color_override("font_color", Color(0.10, 0.08, 0.06, 1.0))
	ihbarname_baslik.add_theme_font_size_override("font_size", 24)
	ihbarname_kutu.add_child(ihbarname_baslik)

	# Baslik alti ince koyu cizgi
	var ihbarname_cizgi := ColorRect.new()
	ihbarname_cizgi.name = "IhbarnameCizgi"
	ihbarname_cizgi.custom_minimum_size = Vector2(0.0, 2.0)
	ihbarname_cizgi.color = Color(0.18, 0.15, 0.12, 0.85)
	ihbarname_kutu.add_child(ihbarname_cizgi)

	# Ihbarname govde metni
	var ihbarname_govde := Label.new()
	ihbarname_govde.name = "IhbarnameGovde"
	ihbarname_govde.text = METINLER["ihbarname_govde"]
	ihbarname_govde.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ihbarname_govde.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ihbarname_govde.add_theme_color_override("font_color", Color(0.16, 0.14, 0.12, 1.0))
	ihbarname_govde.add_theme_font_size_override("font_size", 17)
	ihbarname_kutu.add_child(ihbarname_govde)

	# Ihbarname alt imza metni
	var ihbarname_alt := Label.new()
	ihbarname_alt.name = "IhbarnameAlt"
	ihbarname_alt.text = METINLER["ihbarname_alt"]
	ihbarname_alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ihbarname_alt.add_theme_color_override("font_color", Color(0.20, 0.18, 0.16, 1.0))
	ihbarname_alt.add_theme_font_size_override("font_size", 16)
	ihbarname_kutu.add_child(ihbarname_alt)

	# Ihbarname ekraninin sag alt kosesinde "Atla" butonu (koyu yari saydam)
	var atla_butonu: Button = Button.new()
	atla_butonu.name = "AtlaButonu"
	atla_butonu.text = METINLER["ihbarname_atla"]
	atla_butonu.focus_mode = Control.FOCUS_NONE
	atla_butonu.anchor_left = 1.0
	atla_butonu.anchor_top = 1.0
	atla_butonu.anchor_right = 1.0
	atla_butonu.anchor_bottom = 1.0
	atla_butonu.offset_left = -140.0
	atla_butonu.offset_top = -64.0
	atla_butonu.offset_right = -24.0
	atla_butonu.offset_bottom = -20.0
	atla_butonu.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.14, 0.15, 0.19, 0.86)))
	atla_butonu.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.24, 0.26, 0.32, 0.95)))
	atla_butonu.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.10, 0.11, 0.14, 0.98)))
	atla_butonu.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	atla_butonu.add_theme_font_size_override("font_size", 16)
	atla_butonu.pressed.connect(ihbarnameyi_atla)
	acilis_arka_plan.add_child(atla_butonu)

	return {
		"crosshair": nisan,
		"inceleme_arayuzu": inceleme_paneli,
		"kapat_butonu": kapat_butonu,
		"uv_slotu": uv_slotu,
	}


func kamera_kur(arayuz: Dictionary) -> void:
	# .tscn icindeki Oyuncu/OyuncuKamerasi dugumune arayuz ve sinyalleri bagla
	if kamera_dugumu == null:
		return
	kamera_dugumu.oyuncu_govdesi = oyuncu_dugumu
	kamera_dugumu.sandalye_noktasi = sandalye_noktasi
	kamera_dugumu.crosshair = arayuz["crosshair"]
	kamera_dugumu.inceleme_arayuzu = arayuz["inceleme_arayuzu"]
	kamera_dugumu.kapat_butonu = arayuz["kapat_butonu"]
	kamera_dugumu.uv_slotu = arayuz["uv_slotu"]
	kamera_dugumu.diyalog_paneli = diyalog_paneli
	# Pencere modunda sari outline gosterilecek masa ustu esyalarini bildir
	kamera_dugumu.pencere_esyalari = [etkilesim_kubu, bros_dugumu]
	# Radyo durumunu ve crosshair alt etiketlerini kameraya aktar
	kamera_dugumu.radyo_acik = radyo_acik
	kamera_dugumu.nisan_etiketleri = {
		"telefon": METINLER["nisan_telefon"],
		"cekmece": METINLER["nisan_cekmece"],
		"uv_feneri": METINLER["nisan_uv_feneri"],
		"salter": METINLER["nisan_salter"],
		"radyo_kapat": METINLER["nisan_radyo_kapat"],
		"radyo_ac": METINLER["nisan_radyo_ac"],
		"incele": METINLER["nisan_incele"],
	}

	# Kapatma butonu _ready sirasinda henuz atanmadigi icin burada bagla
	var kapat_butonu: Button = arayuz["kapat_butonu"]
	if kapat_butonu != null and not kapat_butonu.pressed.is_connected(kamera_dugumu.inceleme_bitir):
		kapat_butonu.pressed.connect(kamera_dugumu.inceleme_bitir)

	# Inceleme modu, telefon, salter, cekmece ve UV feneri sinyallerini bagla
	kamera_dugumu.inceleme_basladi.connect(inceleme_baslayinca)
	kamera_dugumu.inceleme_bitti.connect(inceleme_bitince)
	kamera_dugumu.telefon_tiklandi.connect(telefon_tiklaninca)
	kamera_dugumu.salter_tiklandi.connect(salter_tiklaninca)
	kamera_dugumu.cekmece_tiklandi.connect(cekmece_tiklaninca)
	kamera_dugumu.uv_feneri_tiklandi.connect(uv_feneri_tiklaninca)
	kamera_dugumu.radyo_tiklandi.connect(radyo_tiklaninca)

	# Oyuncuyu SandalyeNoktasi konumuna ve bakis acisina yerlestir
	kamera_dugumu.baslangic_konumuna_yerlestir()


func ust_not_goster(metin: String, sure: float) -> void:
	# Ust notu goster ve sure dolunca (yeni not gelmediyse) gizle
	ust_not_sayaci += 1
	var mevcut_id: int = ust_not_sayaci
	if ust_not_yazisi != null:
		ust_not_yazisi.text = metin
	if gorevli_notu_paneli != null:
		gorevli_notu_paneli.visible = true
	await get_tree().create_timer(sure).timeout
	if ust_not_sayaci == mevcut_id and gorevli_notu_paneli != null:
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


func bakiye_ekranini_guncelle() -> void:
	# Sol ustteki bakiye etiketini guncelle (ornegin "Bakiye: -12.000")
	if borc_yazisi != null:
		borc_yazisi.text = METINLER["bakiye_etiket"] + borc_bicimlendir(bakiye)


func bakiye_degistir(fark: int) -> void:
	# Bakiye degiskenini guncelle ve ekrani yenile (odul pozitif, tazminat/gider negatif)
	bakiye += fark
	bakiye_ekranini_guncelle()


func inceleme_baslayinca() -> void:
	# Inceleme modundayken diyalog panelini gizle
	if diyalog_paneli != null:
		diyalog_paneli.visible = false
	# Fener alindiysa UV slotunu goster, her giriste UV kapali baslasin
	if uv_slotu != null:
		uv_slotu.visible = uv_fener_alindi
	uv_ayarla(false)


func inceleme_bitince() -> void:
	# Inceleme kapanirken UV'yi kapat, slotu gizle ve dolgu isigini normale dondur
	uv_ayarla(false)
	if uv_slotu != null:
		uv_slotu.visible = false
	# Ziyaretci hala buradaysa diyalog panelini geri goster ve pencere moduna gec
	if ziyaretci_aktif:
		if diyalog_paneli != null:
			diyalog_paneli.visible = true
		if kamera_dugumu != null and not kamera_dugumu.pencere_modu:
			kamera_dugumu.pencere_moduna_gec()
	# Ilk incelemeden cikildiginda 2 saniye sonra ziyaretciyi getir
	if not ilk_inceleme_yapildi:
		ilk_inceleme_yapildi = true
		ziyaretciyi_gecikmeli_getir()


func uv_slotu_tiklandi() -> void:
	# Sadece fener alinmissa ve inceleme modundayken UV secimini degistir
	if not uv_fener_alindi or kamera_dugumu == null or not kamera_dugumu.inceleme_modu:
		return
	uv_ayarla(not uv_acik)


func uv_ayarla(acik: bool) -> void:
	# UV slotunun gorunumunu, halkayi ve dolgu isigi parlakligini guncelle
	uv_acik = acik
	if uv_slotu != null:
		var stil := uv_slot_stili_olustur(acik)
		uv_slotu.add_theme_stylebox_override("normal", stil)
		uv_slotu.add_theme_stylebox_override("hover", stil)
		uv_slotu.add_theme_stylebox_override("pressed", stil)
	if uv_halkasi != null:
		uv_halkasi.visible = acik
	if kamera_dugumu != null and kamera_dugumu.has_method("inceleme_isik_orani_ayarla"):
		kamera_dugumu.call("inceleme_isik_orani_ayarla", dolgu_isik_uv_orani if acik else 1.0)
	if not acik:
		if uv_isigi != null:
			uv_isigi.visible = false
		if muze_muhru_yazisi != null:
			muze_muhru_yazisi.visible = false
			muze_muhru_yazisi.modulate.a = 0.0
			muze_muhru_yazisi.outline_modulate.a = 0.0


func _physics_process(_delta: float) -> void:
	# UV sadece inceleme modunda seciliyken calisir
	if not uv_acik or kamera_dugumu == null or not kamera_dugumu.inceleme_modu or kamera_dugumu.incelenen_nesne == null:
		if uv_isigi != null:
			uv_isigi.visible = false
		return

	# Mor UI halkasini fare imlecine tasi
	var fare_konumu := get_viewport().get_mouse_position()
	if uv_halkasi != null:
		uv_halkasi.position = fare_konumu - uv_halkasi.size * 0.5

	# Fare konumundan incelenen nesneye isin at (oyuncu kapsulunu yoksay)
	var baslangic: Vector3 = kamera_dugumu.project_ray_origin(fare_konumu)
	var yon: Vector3 = kamera_dugumu.project_ray_normal(fare_konumu)
	var sorgu: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(baslangic, baslangic + yon * 2.0)
	sorgu.collision_mask = 3
	var sonuc: Dictionary = get_world_3d().direct_space_state.intersect_ray(sorgu)

	if not sonuc.is_empty() and sonuc.get("collider") == kamera_dugumu.incelenen_nesne:
		var carpisma_noktasi: Vector3 = sonuc["position"]
		var yuzey_normali: Vector3 = sonuc["normal"]
		# Mor OmniLight3D'yi yuzeyin hemen disina yerlestir
		uv_isigi.global_position = carpisma_noktasi + yuzey_normali * 0.03
		uv_isigi.visible = true

		# Brosta isik muhurlu yuzdeyse mesafeye gore alfasini yumusakca ayarla
		if kamera_dugumu.incelenen_nesne == bros_dugumu and muze_muhru_yazisi != null:
			var yazi_yonu: Vector3 = muze_muhru_yazisi.global_transform.basis.z.normalized()
			if yuzey_normali.dot(yazi_yonu) > 0.5:
				var mesafe: float = muze_muhru_yazisi.global_position.distance_to(uv_isigi.global_position)
				var alfa: float = clampf((uv_mesafe_siniri - mesafe) / (uv_mesafe_siniri - 0.035), 0.0, 1.0)
				muze_muhru_yazisi.visible = alfa > 0.01
				muze_muhru_yazisi.modulate.a = alfa
				muze_muhru_yazisi.outline_modulate.a = alfa
				# Alfa 0.7'yi gectiginde muhur gorulmus sayilir
				if alfa > 0.7:
					muhur_goruldu = true
			else:
				muze_muhru_yazisi.visible = false
				muze_muhru_yazisi.modulate.a = 0.0
				muze_muhru_yazisi.outline_modulate.a = 0.0
	else:
		# Fare esyanin disindaysa mor isigi ve muhru gizle
		uv_isigi.visible = false
		if muze_muhru_yazisi != null:
			muze_muhru_yazisi.visible = false
			muze_muhru_yazisi.modulate.a = 0.0
			muze_muhru_yazisi.outline_modulate.a = 0.0


func bros_gecikmeli_getir() -> void:
	# Ziyaretci gittikten 2 saniye sonra brosu masaya koy ve gorevli notunu goster
	await get_tree().create_timer(2.0).timeout
	bros_masada = true
	bros_dugumu.visible = true
	bros_carpismasi.disabled = false
	ust_not_goster(METINLER["bros_notu"], 5.0)


func telefon_tiklaninca() -> void:
	# Panel zaten aciksa tekrar acma
	if telefon_paneli_acik:
		return
	# Bros gelmediyse, muhur gorulmediyse veya karar verildiyse kisa uyari goster
	if not bros_masada or not muhur_goruldu or karar != "":
		ust_not_goster(METINLER["telefon_bos"], 2.5)
		return
	# Karar panelini ac, zil sesini sustur ve kamerayi kilitle
	telefon_zilini_durdur()
	telefon_paneli_acik = true
	telefon_buton_kutusu.visible = true
	telefon_sonuc_yazisi.visible = false
	telefon_karar_paneli.visible = true
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(true)


func telefon_karari_ver(secim: String) -> void:
	# Ayni anda birden fazla karar verilmesini onle
	if karar != "":
		return
	karar = secim

	# Karar verilince brosu masadan kaldir
	bros_masada = false
	bros_dugumu.visible = false
	bros_carpismasi.disabled = true

	# Secime gore bakiyeyi artir (borc azalir) ve sonuc mesajini ayarla
	if secim == "polis":
		bakiye_degistir(1500)
		telefon_sonuc_yazisi.text = METINLER["polis_sonuc"]
	else:
		bakiye_degistir(6000)
		telefon_sonuc_yazisi.text = METINLER["karaborsa_sonuc"]

	# Butonlari gizle, sonuc mesajini 3 saniye goster
	telefon_buton_kutusu.visible = false
	telefon_sonuc_yazisi.visible = true
	await get_tree().create_timer(3.0).timeout

	# Paneli kapat ve imleci tekrar yakalanmis moda dondur
	telefon_karar_paneli.visible = false
	telefon_paneli_acik = false
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(false)


func salter_tiklaninca() -> void:
	# Vardiya zaten bittiyse veya telefon paneli aciksa islem yapma
	if vardiya_bitti or telefon_paneli_acik:
		return
	# Henuz telefon karari verilmediyse kisa uyari goster
	if karar == "":
		ust_not_goster(METINLER["salter_erken"], 2.5)
		return

	# Vardiya bitisini baslat, ses/tren efektlerini temizle, kamerayi kilitle ve imleci gorunur yap
	vardiya_bitti = true
	telefon_zilini_durdur()
	treni_sifirla()
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(true)
	if diyalog_paneli != null:
		diyalog_paneli.visible = false
	if gorevli_notu_paneli != null:
		gorevli_notu_paneli.visible = false

	# Salter kolunu 0.35 saniyede asagi indir (gercekci model animasyonu veya egim yedegi)
	if salter_anim_oynatici != null and salter_anim_adi != "":
		var salter_anim: Animation = salter_anim_oynatici.get_animation(salter_anim_adi)
		var oynatma_hizi: float = (salter_anim.length / 0.35) if (salter_anim != null and salter_anim.length > 0.01) else 2.38
		salter_anim_oynatici.play(salter_anim_adi, -1.0, oynatma_hizi)
		await get_tree().create_timer(0.35).timeout
	elif salter_modeli != null:
		var egim_tween: Tween = create_tween()
		egim_tween.tween_property(salter_modeli, "rotation:x", deg_to_rad(18.0), 0.35)
		await egim_tween.finished

	# Ekrani 1 saniyede siyaha soldur
	karartma_perdesi.color = Color(0.0, 0.0, 0.0, 0.0)
	karartma_perdesi.visible = true
	var karartma_anim := create_tween()
	karartma_anim.tween_property(karartma_perdesi, "color:a", 1.0, 1.0)
	await karartma_anim.finished

	# Vardiya giderini (-300) bakiyeye yansit ve ozet ekranini ac
	bakiye_degistir(-300)
	vardiya_ozeti_goster()


func cekmece_tiklaninca() -> void:
	# Ziyaretci varken, pencere modundayken veya hareket halindeyken cekmece calismasin
	if ziyaretci_aktif or cekmece_harekette or telefon_paneli_acik or vardiya_bitti:
		return
	if kamera_dugumu != null and kamera_dugumu.pencere_modu:
		return

	# Hareketi baslat ve kapanirken fener carpismasini hemen kapat
	cekmece_harekette = true
	if cekmece_acik and uv_feneri_carpismasi != null:
		uv_feneri_carpismasi.disabled = true

	# 0.5 saniyede disari veya iceri kaydir
	var hedef_z: float = cekmece_kapali_z if cekmece_acik else cekmece_acik_z
	var anim := create_tween()
	anim.set_trans(Tween.TRANS_SINE)
	anim.set_ease(Tween.EASE_IN_OUT)
	anim.tween_property(cekmece_dugumu, "position:z", hedef_z, 0.5)
	await anim.finished

	cekmece_acik = not cekmece_acik
	cekmece_harekette = false
	# Cekmece acildiysa ve fener alinmadiysa tiklanabilir yap
	if cekmece_acik and not uv_fener_alindi and uv_feneri_carpismasi != null:
		uv_feneri_carpismasi.disabled = false


func uv_feneri_tiklaninca() -> void:
	# Fener sadece cekmece acikken, alinmamisken ve serbest modda alinabilir
	if not cekmece_acik or cekmece_harekette or uv_fener_alindi or ziyaretci_aktif:
		return
	uv_fener_alindi = true
	uv_feneri_dugumu.visible = false
	uv_feneri_carpismasi.disabled = true
	ust_not_goster(METINLER["uv_feneri_alindi"], 2.0)


func vardiya_ozeti_goster() -> void:
	# Ozet satirlarini hazirla ve paneli goster (bakiye terminolojisiyle tutarli)
	var odul: int = 1500 if karar == "polis" else 6000
	var tazminat_metni: String = "-" + borc_bicimlendir(tazminat_toplami) if tazminat_toplami > 0 else "0"
	var satirlar: Array[String] = [
		METINLER["ozet_baslangic"] + borc_bicimlendir(baslangic_bakiyesi),
		METINLER["ozet_tazminat"] + tazminat_metni,
		METINLER["ozet_odul"] + "+" + borc_bicimlendir(odul),
		METINLER["ozet_gider"],
		METINLER["ozet_kalan"] + borc_bicimlendir(bakiye),
	]
	ozet_metni.text = "\n".join(satirlar)
	vardiya_ozeti_paneli.visible = true


func gazeteyi_goster() -> void:
	# Ozet panelini kapat ve karara gore sabah gazetesini goster
	vardiya_ozeti_paneli.visible = false
	if karar == "polis":
		gazete_manset.text = METINLER["gazete_polis_manset"]
		gazete_altyazi.text = METINLER["gazete_polis_altyazi"]
	else:
		gazete_manset.text = METINLER["gazete_karaborsa_manset"]
		gazete_altyazi.text = METINLER["gazete_karaborsa_altyazi"]
	gazete_paneli.visible = true


func acilis_ekranini_baslat() -> void:
	# Ana ekrani gizle ve siyah acilis ekraninda ihbarnameyi goster
	ihbarname_atlandi = false
	ana_ekran.visible = false
	acilis_arka_plan.visible = true
	ihbarname_paneli.modulate = Color(1.0, 1.0, 1.0, 0.0)

	# 1 saniyede belirsin
	ihbarname_animasyonu = create_tween()
	ihbarname_animasyonu.tween_property(ihbarname_paneli, "modulate:a", 1.0, 1.0)
	await ihbarname_animasyonu.finished
	if ihbarname_atlandi or oyun_basladi:
		return

	# 4 saniye ekranda kalsin
	await get_tree().create_timer(4.0).timeout
	if ihbarname_atlandi or oyun_basladi:
		return

	# 1 saniyede siyaha solsun
	ihbarname_animasyonu = create_tween()
	ihbarname_animasyonu.tween_property(ihbarname_paneli, "modulate:a", 0.0, 1.0)
	await ihbarname_animasyonu.finished
	if ihbarname_atlandi or oyun_basladi:
		return

	# Acilis ekranini kapat ve oyunu baslat
	acilis_arka_plan.visible = false
	oyunu_baslat()


func ihbarnameyi_atla() -> void:
	# Atla butonuna basildiginda ihbarnameyi hemen kapat ve oyunu normal sekilde baslat
	if ihbarname_atlandi or oyun_basladi:
		return
	ihbarname_atlandi = true
	if ihbarname_animasyonu != null and ihbarname_animasyonu.is_valid():
		ihbarname_animasyonu.kill()
	acilis_arka_plan.visible = false
	oyunu_baslat()


func oyunu_baslat() -> void:
	# Oyunu aktif hale getir, bakiye sayacini ve gorevli notunu goster, imleci yakala
	if oyun_basladi:
		return
	oyun_basladi = true
	# Ilk tren oyun basladiktan 12 saniye sonra gecsin
	tren_sayaci = tren_ilk_gecis_suresi
	if borc_paneli != null:
		borc_paneli.visible = true
	bakiye_ekranini_guncelle()
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(false)
	ust_not_goster(METINLER["gorevli_notu"], 5.0)


func oyunu_yeniden_baslat() -> void:
	# Calisan sesleri, tren gecisini, ziyaretci animasyonunu ve radyo tween'ini temiz sifirla
	ziyaretci_sesini_durdur()
	ziyaretci_tween_durdur()
	if ziyaretci_anim_oynatici != null:
		ziyaretci_anim_oynatici.stop()
	if ziyaretci_dugumu != null:
		ziyaretci_dugumu.visible = false
	telefon_zilini_durdur()
	treni_sifirla()
	if radyo_tween != null and radyo_tween.is_valid():
		radyo_tween.kill()
		radyo_tween = null
	# Ana ekran ve ihbarnameyi atlayip dogrudan oyuna donmek icin isaret birak
	get_tree().root.set_meta("ana_ekrani_atla", true)
	# Sahneyi yeniden yukleyerek tum degiskenleri sifirla (sesler tek kopya devam eder)
	get_tree().reload_current_scene()


func ziyaretciyi_gecikmeli_getir() -> void:
	# 2 saniye bekle ve ziyaretciyi pencerenin sol disindan iceri yurut
	await get_tree().create_timer(2.0).timeout
	if vardiya_bitti:
		return
	if ziyaretci_dugumu != null:
		ziyaretci_tween_durdur()
		ziyaretci_dugumu.position = Vector3(ziyaretci_sol_x, ziyaretci_baslangic_y, ziyaretci_baslangic_z)
		ziyaretci_dugumu.rotation = Vector3(0.0, PI * 0.5, 0.0)
		ziyaretci_dugumu.visible = true
		ziyaretci_anim_oynat("yurume", 0.1)

		ziyaretci_tween = create_tween()
		ziyaretci_tween.set_trans(Tween.TRANS_LINEAR)
		ziyaretci_tween.tween_property(ziyaretci_dugumu, "position:x", ziyaretci_orta_x, ziyaretci_yurume_suresi)
		await ziyaretci_tween.finished
		if vardiya_bitti:
			return

		# Pencere ortasina varinca oyuncuya don ve bekleme animasyonuna gec
		ziyaretci_tween = create_tween()
		ziyaretci_tween.set_trans(Tween.TRANS_SINE)
		ziyaretci_tween.tween_property(ziyaretci_dugumu, "rotation:y", 0.0, ziyaretci_donus_suresi)
		ziyaretci_anim_oynat("bekleme", 0.2)
		await ziyaretci_tween.finished
		if vardiya_bitti:
			return

	ziyaretci_aktif = true
	karar_verildi = false
	konusan_adi.text = METINLER["ziyaretci_adi"]
	diyalog_metni.text = METINLER["ziyaretci_ilk_soz"]
	diyalog_buton_kutusu.visible = true
	# Ilk replik seslendirmesini cal
	ziyaretci_sesi_cal(ziyaretci_ses_1)
	# Inceleme modundaysa paneli gizli tut, cikinca pencere moduna gecilecek
	if kamera_dugumu != null and kamera_dugumu.inceleme_modu:
		diyalog_paneli.visible = false
	else:
		diyalog_paneli.visible = true
		if kamera_dugumu != null:
			kamera_dugumu.pencere_moduna_gec()


func ziyaretciyi_ugurla() -> void:
	# Karar sonrasi ziyaretciyi saga dondurup yuruyerek gorus alanindan cikar
	if ziyaretci_dugumu == null:
		return
	ziyaretci_tween_durdur()
	ziyaretci_tween = create_tween()
	ziyaretci_tween.set_trans(Tween.TRANS_SINE)
	ziyaretci_tween.tween_property(ziyaretci_dugumu, "rotation:y", PI * 0.5, ziyaretci_donus_suresi)
	ziyaretci_anim_oynat("yurume", 0.2)
	await ziyaretci_tween.finished
	if vardiya_bitti or ziyaretci_dugumu == null:
		return
	ziyaretci_tween = create_tween()
	ziyaretci_tween.set_trans(Tween.TRANS_LINEAR)
	ziyaretci_tween.tween_property(ziyaretci_dugumu, "position:x", ziyaretci_sag_x, ziyaretci_yurume_suresi)
	await ziyaretci_tween.finished
	if ziyaretci_dugumu != null:
		ziyaretci_dugumu.visible = false
	if ziyaretci_anim_oynatici != null:
		ziyaretci_anim_oynatici.stop()


func ziyaretciyi_sorgula() -> void:
	# Sorgula butonu: ziyaretcinin ikinci sozunu goster ve sesini cal
	if not ziyaretci_aktif or karar_verildi:
		return
	diyalog_metni.text = METINLER["ziyaretci_ikinci_soz"]
	ziyaretci_sesi_cal(ziyaretci_ses_2)


func esyayi_ver() -> void:
	# Esyayi Ver butonu: yanlis teslim, tazminat 500 ve bakiye 500 azalir
	if not ziyaretci_aktif or karar_verildi:
		return
	karar_verildi = true
	ziyaretci_sesini_durdur()
	tazminat_toplami += 500
	bakiye_degistir(-500)
	sonuc_goster(METINLER["yanlis_teslim"])


func ziyaretciyi_reddet() -> void:
	# Reddet butonu: dogru karar, borc degismez
	if not ziyaretci_aktif or karar_verildi:
		return
	karar_verildi = true
	ziyaretci_sesini_durdur()
	sonuc_goster(METINLER["dogru_red"])


func sonuc_goster(mesaj: String) -> void:
	# Karar mesajini gosterirken sahne tiklamalarini, vurguyu ve dis cizgileri kapat
	if kamera_dugumu != null:
		kamera_dugumu.pencere_etkilesimi_acik = false
		kamera_dugumu.vurguyu_temizle()
		if kamera_dugumu.has_method("pencere_cizgilerini_ayarla"):
			kamera_dugumu.call("pencere_cizgilerini_ayarla", false)
	konusan_adi.text = METINLER["sonuc_baslik"]
	diyalog_metni.text = mesaj
	diyalog_buton_kutusu.visible = false
	# 2 saniye sonra paneli gizle, ziyaretciyi saga yurut ve kamerayi serbest bakinmaya dondur
	await get_tree().create_timer(2.0).timeout
	ziyaretci_aktif = false
	diyalog_paneli.visible = false
	ziyaretciyi_ugurla()
	if kamera_dugumu != null:
		await kamera_dugumu.pencere_modundan_cik()
	# Ziyaretci gittikten 2 saniye sonra brosu masaya getir
	bros_gecikmeli_getir()
