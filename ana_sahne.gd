extends Node3D

# Yuvarlak crosshair ve _draw() ikon scriptini yukle
const NisanGosterge = preload("res://nisan_gosterge.gd")

# Ses seviyeleri (dB cinsinden) ve gecis sureleri (saniye)
const yagmur_ses: float = 1.0
const muzik_ses: float = -10.0
const ortam_fade_in_suresi: float = 2.5
const radyo_gecis_suresi: float = 2.0
const ziyaretci_ses_db: float = -5.0
const telefon_ses_db: float = -2.0
const tren_ses_db: float = -3.0
const salter_ses_db: float = 2.0
const ui_basma_ses_db: float = -3.0
const ui_hover_ses_db: float = -13.0
const ui_hover_pitch: float = 1.15
const ui_tik_sonrasi_hover_engel: float = 0.25
const ui_hover_bekleme: float = 0.08
const buton_hover_sure: float = 0.10
const buton_hover_olcek: Vector2 = Vector2(1.04, 1.04)
const tren_titresim_siddeti: float = 0.0034
const tren_lamba_dalga_siddeti: float = 0.24
const gazete_buton_gecikme: float = 5.0
const logo_nefes_suresi: float = 2.8
const logo_nefes_olcek: Vector2 = Vector2(1.028, 1.028)

# Ortak noir UI renk paleti (yeni logodan)
const renk_panel_arka: Color = Color(0.075, 0.10, 0.135, 0.90)
const renk_pirinc: Color = Color(0.83, 0.61, 0.29, 1.0)
const renk_krem_yazi: Color = Color(0.91, 0.87, 0.78, 1.0)
const renk_murekkep: Color = Color(0.11, 0.13, 0.16, 1.0)
const renk_parsomen: Color = Color(0.90, 0.85, 0.74, 1.0)
const renk_fatura_kagit: Color = Color(0.91, 0.87, 0.77, 1.0)
const renk_gazete_kagit: Color = Color(0.92, 0.88, 0.78, 1.0)
const renk_uv_mor: Color = Color(0.55, 0.36, 0.96, 1.0)
const renk_bakiye_uyari: Color = Color(0.68, 0.16, 0.14, 1.0)

# Tren gecis zamanlama sabitleri
const tren_ilk_gecis_suresi: float = 12.0
const tren_aralik_min: float = 28.0
const tren_aralik_max: float = 38.0
const tren_gecis_suresi: float = 4.6

# Tum diyalog ve bilgi metinleri (ekip arkadasi sadece burayi duzenleyebilir)
const METINLER: Dictionary = {
	"gorevli_notu": "Görevli: Bunu 2. peronda buldum.",
	"ziyaretci_adi": "Takım Elbiseli Adam",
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
	"buton_hikaye": "Hikâye",
	"buton_sonsuz": "Sonsuz Mod",
	"buton_sonsuz_not": "Geliştirme aşamasında",
	"ihbarname_kurum": "GAR KREDİ VE İPOTEK BANKASI",
	"ihbarname_baslik": "BORÇ İHBARNAMESİ",
	"ihbarname_govde": "Gar Kayıp Eşya Bürosu'nun devri nedeniyle doğan 12.000 TL borcun ödenmesi gerekmektedir. Ödeme yapılmazsa büro kapatılacaktır.",
	"ihbarname_alt": "— Banka",
	"ihbarname_atla": "Atla",
	"ozet_alt_baslik": "GECE VARDİYASI HESAP PUSULASI",
	"gazete_alt_bilgi": "SABAH BASKISI  •  TREN GARI BÖLGE HABERLERİ",
	"gazete_not_baslik": "— GELİŞTİRİCİ NOTU —",
	"gazete_gelistirici_notu": "Bu demo, 20–21 Aralık tarihleri arasında GameUP Türkiye Girişimcilik Bootcamp Programı için yapıldı. Godot'ta ilk oyun denemem; devamı gelir mi emin değilim ama yine de kalmasını istedim. Benimle zerenxezgi@gmail.com üzerinden iletişime geçebilirsiniz :)",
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
var muhur_kesfedildi: bool = false
var karar: String = ""
var telefon_paneli_acik: bool = false
var vardiya_bitti: bool = false
var ust_not_sayaci: int = 0

# UV isik ayarlari
const dolgu_isik_normal: float = 1.6
const dolgu_isik_uv_orani: float = 0.30
const uv_mesafe_siniri: float = 0.14
const uv_piksel_yaricap: float = 160.0
const uv_belirme_suresi: float = 0.35
const uv_solma_suresi: float = 0.25
const uv_arka_yuz_esik: float = 0.2
const el_fener_acik_konum: Vector3 = Vector3(0.16, -0.115, -0.22)
const el_fener_gizli_konum: Vector3 = Vector3(0.24, -0.26, -0.18)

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
@onready var bros_modeli: Node3D = $Bros/BrosModeli
@onready var bros_carpismasi: CollisionShape3D = $Bros/BrosCarpisma
@onready var muze_muhru_quad: MeshInstance3D = $Bros/MuzeMuhruQuad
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
var salter_sesi: AudioStreamPlayer = null
var ui_basma_sesi: AudioStreamPlayer = null
var ui_hover_sesi: AudioStreamPlayer = null
var son_ui_tik_zamani: float = -10.0
var son_ui_hover_zamani: float = -10.0
var buton_tweenleri: Dictionary = {}
var yagmur_fade_tween: Tween = null
var muze_muhru_malzeme: StandardMaterial3D = null
var masa_lambasi_normal_enerji: float = 7.5
var tren_sayaci: float = tren_ilk_gecis_suresi
var tren_geciyor: bool = false
var tren_gecis_zamani: float = 0.0
var uv_isigi: OmniLight3D
var el_uv_feneri: Node3D = null
var el_fener_tween: Tween = null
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
var ozet_satir_kutusu: VBoxContainer
var gazete_paneli: PanelContainer
var gazete_manset: Label
var gazete_altyazi: Label
var gazete_tween: Tween = null
var gazete_yeniden_butonu: Button = null
var gazete_buton_tween: Tween = null
var ana_ekran: ColorRect
var ana_ekran_gecis_suruyor: bool = false
var ana_menu_logo: TextureRect = null
var logo_nefes_tween: Tween = null
var bros_altin_normal_dokusu: NoiseTexture2D = null
var acilis_arka_plan: ColorRect
var ihbarname_paneli: PanelContainer

# Yuklenen font ve tema kaynaklari
var font_baslik: Font = null
var font_alt_baslik: Font = null
var font_metin: Font = null
var font_metin_kalin: Font = null
var font_damga: Font = null
var oyun_temasi: Theme = null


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
		logo_nefes_animasyonunu_baslat.call_deferred()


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

	# Bros modelinin asiri metalik/karanlik malzemelerini yumusat ve okunur hale getir
	bros_malzemesini_ayarla(bros_modeli)

	# Muze muhru durumunu sifirla, dokuyu yukle ve saydam malzemesini olustur
	muhur_goruldu = false
	muhur_kesfedildi = false
	var muhur_dokusu: Texture2D = load("res://gorseller/muze_muhru.png") as Texture2D
	if muhur_dokusu == null:
		push_error("Muze muhru dokusu yuklenemedi: res://gorseller/muze_muhru.png")
	if muze_muhru_quad != null:
		var kopya_muhur: StandardMaterial3D = StandardMaterial3D.new()
		kopya_muhur.albedo_texture = muhur_dokusu
		kopya_muhur.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		kopya_muhur.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		kopya_muhur.cull_mode = BaseMaterial3D.CULL_DISABLED
		kopya_muhur.render_priority = 2
		kopya_muhur.albedo_color = Color(1.0, 0.25, 0.25, 0.0)
		muze_muhru_quad.material_override = kopya_muhur
		muze_muhru_malzeme = kopya_muhur
		muze_muhru_quad.visible = false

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

	# Muze muhru yalnizca UV tam ustune tutuldukca gorunsun, gidince yumusakca solsun
	uv_muhru_guncelle(delta)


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

	# Salter indirme sesi oynaticisi (16-bit stereo PCM WAV, Master bus, 2.0 dB)
	salter_sesi = AudioStreamPlayer.new()
	salter_sesi.name = "SalterSesi"
	salter_sesi.bus = "Master"
	salter_sesi.volume_db = salter_ses_db
	var salter_akisi: AudioStream = load("res://sesler/salter_sesi.wav") as AudioStream
	if salter_akisi != null:
		salter_sesi.stream = salter_akisi
	else:
		push_error("Salter sesi yuklenemedi: res://sesler/salter_sesi.wav")
	add_child(salter_sesi)

	# UI buton tiklama sesi oynaticisi (ayri ui_basma.wav dosyasi, -3.0 dB)
	ui_basma_sesi = AudioStreamPlayer.new()
	ui_basma_sesi.name = "UiBasmaSesi"
	ui_basma_sesi.bus = "Master"
	ui_basma_sesi.volume_db = ui_basma_ses_db
	var ui_basma_akisi: AudioStream = load("res://sesler/ui_basma.wav") as AudioStream
	if ui_basma_akisi != null:
		ui_basma_sesi.stream = ui_basma_akisi
	else:
		push_error("UI basma sesi yuklenemedi: res://sesler/ui_basma.wav")
	add_child(ui_basma_sesi)

	# UI hover sesi oynaticisi (ui_tik.wav dosyasi, -13.0 dB, pitch 1.15)
	ui_hover_sesi = AudioStreamPlayer.new()
	ui_hover_sesi.name = "UiHoverSesi"
	ui_hover_sesi.bus = "Master"
	ui_hover_sesi.volume_db = ui_hover_ses_db
	ui_hover_sesi.pitch_scale = ui_hover_pitch
	var ui_hover_akisi: AudioStream = load("res://sesler/ui_tik.wav") as AudioStream
	if ui_hover_akisi != null:
		ui_hover_sesi.stream = ui_hover_akisi
	else:
		push_error("UI hover sesi yuklenemedi: res://sesler/ui_tik.wav")
	add_child(ui_hover_sesi)


func salter_sesi_cal() -> void:
	# Salter kolu asagi inerken salter sesini cal
	if salter_sesi != null and salter_sesi.stream != null:
		salter_sesi.stop()
		salter_sesi.play()


func ui_tik_sesi_cal() -> void:
	# Ayni karede cift tetiklemeyi engelle, hover sesini sustur ve ui_basma.wav cal
	var simdi: float = float(Time.get_ticks_msec()) * 0.001
	if simdi - son_ui_tik_zamani < 0.04:
		return
	son_ui_tik_zamani = simdi
	if ui_hover_sesi != null and ui_hover_sesi.playing:
		ui_hover_sesi.stop()
	if ui_basma_sesi != null and ui_basma_sesi.stream != null:
		ui_basma_sesi.stop()
		ui_basma_sesi.play()


func ui_hover_sesi_cal() -> void:
	# Tiklamadan sonraki 0.25 sn ve 0.08 sn aralik icinde hover sesini engelle
	var simdi: float = float(Time.get_ticks_msec()) * 0.001
	if simdi - son_ui_tik_zamani < ui_tik_sonrasi_hover_engel:
		return
	if simdi - son_ui_hover_zamani < ui_hover_bekleme:
		return
	son_ui_hover_zamani = simdi
	if ui_hover_sesi != null and ui_hover_sesi.stream != null:
		ui_hover_sesi.stop()
		ui_hover_sesi.pitch_scale = ui_hover_pitch
		ui_hover_sesi.play()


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

	# Gecis suresince (4.6s) hissedilir kamera ve masa lambasi titresimi
	tren_gecis_zamani += delta
	var oran: float = clampf(tren_gecis_zamani / tren_gecis_suresi, 0.0, 1.0)
	var siddet: float = sin(oran * PI)
	if kamera_dugumu != null:
		# 3D inceleme modundayken incelenen esya sallanmasin (ofsetler 0.0 kalsin)
		if kamera_dugumu.inceleme_modu:
			kamera_dugumu.h_offset = 0.0
			kamera_dugumu.v_offset = 0.0
		else:
			var titreme_x: float = sin(tren_gecis_zamani * 48.0) * tren_titresim_siddeti * siddet
			var titreme_y: float = cos(tren_gecis_zamani * 61.0) * tren_titresim_siddeti * siddet * 0.7
			kamera_dugumu.h_offset = titreme_x
			kamera_dugumu.v_offset = titreme_y
	if masa_lambasi_isigi != null:
		var dalga: float = sin(tren_gecis_zamani * 33.0) * tren_lamba_dalga_siddeti * siddet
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


func bros_normal_haritasi_hazirla() -> NoiseTexture2D:
	# Antik dovme metal pariltisi icin prosedurel NoiseTexture2D normal haritasi uret
	if bros_altin_normal_dokusu != null:
		return bros_altin_normal_dokusu
	var gurultu: FastNoiseLite = FastNoiseLite.new()
	gurultu.noise_type = FastNoiseLite.TYPE_SIMPLEX
	gurultu.frequency = 0.08
	var doku: NoiseTexture2D = NoiseTexture2D.new()
	doku.width = 256
	doku.height = 256
	doku.seamless = true
	doku.as_normal_map = true
	doku.bump_strength = 2.5
	doku.noise = gurultu
	bros_altin_normal_dokusu = doku
	return bros_altin_normal_dokusu


func bros_malzemesini_ayarla(dugum: Node) -> void:
	# Dugum bossa hata vermeden cik
	if dugum == null:
		return
	# Bros modelindeki tum malzemeleri unique yapip antik metal gorunumunu ayarla
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			var mesh_dugumu: MeshInstance3D = cocuk as MeshInstance3D
			mesh_dugumu.material_overlay = null
			if mesh_dugumu.mesh != null:
				for i in range(mesh_dugumu.mesh.get_surface_count()):
					var mevcut_mat: Material = mesh_dugumu.get_active_material(i)
					if mevcut_mat != null and mevcut_mat is BaseMaterial3D:
						var yeni_mat: BaseMaterial3D = mevcut_mat.duplicate() as BaseMaterial3D
						if yeni_mat != null:
							var mat_adi: String = yeni_mat.resource_name.to_lower()
							# Unshaded/emission/rim ve metal-roughness dokularini kesin temizle
							yeni_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
							yeni_mat.emission_enabled = false
							yeni_mat.rim_enabled = false
							yeni_mat.metallic_texture = null
							yeni_mat.roughness_texture = null
							if mat_adi.contains("green") or (yeni_mat.albedo_color.get_luminance() < 0.20 and yeni_mat.albedo_color.g > yeni_mat.albedo_color.r):
								yeni_mat.metallic = 0.28
								yeni_mat.roughness = 0.16
								yeni_mat.specular = 0.85
								yeni_mat.clearcoat_enabled = true
								yeni_mat.clearcoat = 0.75
								yeni_mat.clearcoat_roughness = 0.12
								if yeni_mat.albedo_texture == null:
									yeni_mat.albedo_color = Color(0.10, 0.44, 0.24, 1.0)
							else:
								# Zengin koyu antik pirinc/altin ve dovme metal normal haritasi
								yeni_mat.albedo_color = Color(0.56, 0.40, 0.16, 1.0)
								yeni_mat.metallic = 0.72
								yeni_mat.roughness = 0.26
								yeni_mat.specular = 0.8
								yeni_mat.clearcoat_enabled = true
								yeni_mat.clearcoat = 0.45
								yeni_mat.clearcoat_roughness = 0.20
								yeni_mat.normal_enabled = true
								yeni_mat.normal_texture = bros_normal_haritasi_hazirla()
								yeni_mat.normal_scale = 0.35
							mesh_dugumu.set_surface_override_material(i, yeni_mat)
		bros_malzemesini_ayarla(cocuk)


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


func yagmur_oynaticisini_bul() -> AudioStreamPlayer:
	# Kalici SesYoneticisi icindeki YagmurOynatici dugumunu dondur
	var dugum: Node = get_tree().root.get_node_or_null("SesYoneticisi/YagmurOynatici")
	if dugum is AudioStreamPlayer:
		return dugum as AudioStreamPlayer
	return null


func ortam_seslerini_ac() -> void:
	# Ihbarname bittikten sonra yagmur ve radyoyu 2.5 saniyede yumusakca ac
	var yagmur_oynatici: AudioStreamPlayer = yagmur_oynaticisini_bul()
	if yagmur_oynatici != null:
		if yagmur_fade_tween != null and yagmur_fade_tween.is_valid():
			yagmur_fade_tween.kill()
		if not yagmur_oynatici.playing:
			yagmur_oynatici.play()
		yagmur_fade_tween = create_tween()
		yagmur_fade_tween.set_trans(Tween.TRANS_SINE)
		yagmur_fade_tween.set_ease(Tween.EASE_IN_OUT)
		yagmur_fade_tween.tween_property(yagmur_oynatici, "volume_db", yagmur_ses, ortam_fade_in_suresi)

	var muzik_oynatici: AudioStreamPlayer = muzik_oynaticisini_bul()
	if muzik_oynatici != null:
		if radyo_tween != null and radyo_tween.is_valid():
			radyo_tween.kill()
		if not muzik_oynatici.playing:
			muzik_oynatici.play()
		radyo_tween = create_tween()
		radyo_tween.set_trans(Tween.TRANS_SINE)
		radyo_tween.set_ease(Tween.EASE_IN_OUT)
		radyo_tween.tween_property(muzik_oynatici, "volume_db", muzik_ses, ortam_fade_in_suresi)


func sesleri_kur() -> void:
	# Yeniden baslatmada seslerin ust uste binmemesi icin kokte tek bir SesYoneticisi tut
	var mevcut_ses: Node = get_tree().root.get_node_or_null("SesYoneticisi")
	if mevcut_ses != null:
		# Yeniden baslatmada sesleri sessiz baslatma; oyunu_baslat icinde fade-in ile acilir
		var mevcut_yagmur: AudioStreamPlayer = yagmur_oynaticisini_bul()
		if mevcut_yagmur != null:
			mevcut_yagmur.volume_db = radyo_kapali_ses
		var mevcut_muzik: AudioStreamPlayer = muzik_oynaticisini_bul()
		if mevcut_muzik != null:
			mevcut_muzik.volume_db = radyo_kapali_ses
		return

	# Kalici ses kapsayicisi olustur (ana menu ve ihbarname boyunca sessiz baslar)
	var ses_yoneticisi: Node = Node.new()
	ses_yoneticisi.name = "SesYoneticisi"

	# Yagmur sesi oynaticisi (finished sinyali ile surekli dongu, ilk basta sessiz)
	var yagmur_oynatici: AudioStreamPlayer = AudioStreamPlayer.new()
	yagmur_oynatici.name = "YagmurOynatici"
	var yagmur_akisi: AudioStream = load("res://sesler/yagmur.wav") as AudioStream
	if yagmur_akisi != null:
		yagmur_oynatici.stream = yagmur_akisi
		yagmur_oynatici.volume_db = radyo_kapali_ses
		yagmur_oynatici.autoplay = true
		yagmur_oynatici.finished.connect(yagmur_oynatici.play)
	ses_yoneticisi.add_child(yagmur_oynatici)

	# Muzik oynaticisi (finished sinyali ile surekli dongu, ilk basta sessiz)
	var muzik_oynatici: AudioStreamPlayer = AudioStreamPlayer.new()
	muzik_oynatici.name = "MuzikOynatici"
	var muzik_akisi: AudioStream = load("res://sesler/muzik.wav") as AudioStream
	if muzik_akisi != null:
		muzik_oynatici.stream = muzik_akisi
		muzik_oynatici.volume_db = radyo_kapali_ses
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


func fontlari_yukle() -> void:
	# res://fontlar/ icindeki Turkce destekli fontlari guvenli yukle (yoksa varsayilan kalir)
	font_baslik = load("res://fontlar/Cinzel/static/Cinzel-Bold.ttf") as Font
	font_alt_baslik = load("res://fontlar/Cinzel/static/Cinzel-SemiBold.ttf") as Font
	font_metin = load("res://fontlar/Courier_Prime/CourierPrime-Regular.ttf") as Font
	font_metin_kalin = load("res://fontlar/Courier_Prime/CourierPrime-Bold.ttf") as Font
	font_damga = load("res://fontlar/Special_Elite/SpecialElite-Regular.ttf") as Font


func oyun_temasini_olustur() -> Theme:
	# Yeni logoya uyumlu ortak noir Theme kaynagi (koyu arduvaz + pirinc + krem)
	var tema: Theme = Theme.new()
	if font_metin != null:
		tema.default_font = font_metin
	tema.default_font_size = 16

	# PanelContainer varsayilan stili
	tema.set_stylebox("panel", "PanelContainer", panel_stili_olustur(16.0, 12.0))

	# Label varsayilan rengi ve fontu
	tema.set_color("font_color", "Label", renk_krem_yazi)
	if font_metin != null:
		tema.set_font("font", "Label", font_metin)

	# Button varsayilan noir stilleri (2-4px kose, ince pirinc kenarlik)
	var btn_normal: StyleBoxFlat = buton_stili_olustur(Color(0.095, 0.125, 0.17, 0.92), Color(0.83, 0.61, 0.29, 0.72), 1)
	var btn_hover: StyleBoxFlat = buton_stili_olustur(Color(0.145, 0.185, 0.24, 0.98), renk_pirinc, 2)
	var btn_pressed: StyleBoxFlat = buton_stili_olustur(Color(0.06, 0.08, 0.11, 0.98), renk_pirinc, 2)
	tema.set_stylebox("normal", "Button", btn_normal)
	tema.set_stylebox("hover", "Button", btn_hover)
	tema.set_stylebox("pressed", "Button", btn_pressed)
	tema.set_stylebox("focus", "Button", btn_hover)
	tema.set_color("font_color", "Button", renk_krem_yazi)
	tema.set_color("font_hover_color", "Button", Color(1.0, 0.96, 0.86, 1.0))
	tema.set_color("font_pressed_color", "Button", renk_pirinc)
	if font_alt_baslik != null:
		tema.set_font("font", "Button", font_alt_baslik)
	return tema


func panel_stili_olustur(ic_bosluk_x: float, ic_bosluk_y: float) -> StyleBoxFlat:
	# Noir arduvaz/lacivert zemin, ince kose ve pirinc cizgili panel stili
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = renk_panel_arka
	stil.corner_radius_top_left = 3
	stil.corner_radius_top_right = 3
	stil.corner_radius_bottom_left = 3
	stil.corner_radius_bottom_right = 3
	stil.border_width_left = 1
	stil.border_width_top = 1
	stil.border_width_right = 1
	stil.border_width_bottom = 1
	stil.border_color = Color(0.83, 0.61, 0.29, 0.78)
	stil.content_margin_left = ic_bosluk_x
	stil.content_margin_right = ic_bosluk_x
	stil.content_margin_top = ic_bosluk_y
	stil.content_margin_bottom = ic_bosluk_y
	return stil


func belge_stili_olustur(arka_renk: Color, ic_bosluk_x: float, ic_bosluk_y: float) -> StyleBoxFlat:
	# Eskitme parsomen / fatura / gazete belgeleri icin acik kagit stili
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = arka_renk
	stil.corner_radius_top_left = 2
	stil.corner_radius_top_right = 2
	stil.corner_radius_bottom_left = 2
	stil.corner_radius_bottom_right = 2
	stil.border_width_left = 2
	stil.border_width_top = 2
	stil.border_width_right = 2
	stil.border_width_bottom = 2
	stil.border_color = Color(0.18, 0.16, 0.13, 0.92)
	stil.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	stil.shadow_size = 14
	stil.content_margin_left = ic_bosluk_x
	stil.content_margin_right = ic_bosluk_x
	stil.content_margin_top = ic_bosluk_y
	stil.content_margin_bottom = ic_bosluk_y
	return stil


func uv_slot_stili_olustur(secili: bool, uzerinde: bool = false) -> StyleBoxFlat:
	# UV slotu: normalde koyu arduvaz + pirinc cerceve, aktifken UV moru vurgu
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	if secili:
		stil.bg_color = Color(0.21, 0.14, 0.34, 0.96) if uzerinde else Color(0.16, 0.11, 0.26, 0.92)
	else:
		stil.bg_color = Color(0.13, 0.17, 0.23, 0.96) if uzerinde else renk_panel_arka
	stil.corner_radius_top_left = 4
	stil.corner_radius_top_right = 4
	stil.corner_radius_bottom_left = 4
	stil.corner_radius_bottom_right = 4
	var kenar_kalinligi: int = 2 if (secili or uzerinde) else 1
	stil.border_width_left = kenar_kalinligi
	stil.border_width_top = kenar_kalinligi
	stil.border_width_right = kenar_kalinligi
	stil.border_width_bottom = kenar_kalinligi
	if secili:
		stil.border_color = Color(0.72, 0.56, 1.0, 1.0) if uzerinde else renk_uv_mor
	else:
		stil.border_color = renk_pirinc if uzerinde else Color(0.83, 0.61, 0.29, 0.72)
	return stil


func buton_stili_olustur(arka_renk: Color, kenar_renk: Color = Color(0.83, 0.61, 0.29, 0.78), kenar_kalinlik: int = 1) -> StyleBoxFlat:
	# Noir tema buton stili (2-4px ince kose, pirinc kenarlik)
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = arka_renk
	stil.corner_radius_top_left = 3
	stil.corner_radius_top_right = 3
	stil.corner_radius_bottom_left = 3
	stil.corner_radius_bottom_right = 3
	stil.border_width_left = kenar_kalinlik
	stil.border_width_top = kenar_kalinlik
	stil.border_width_right = kenar_kalinlik
	stil.border_width_bottom = kenar_kalinlik
	stil.border_color = kenar_renk
	return stil


func butonu_noir_yap(buton: Button, font_boyut: int = 15) -> void:
	# Verilen butona ortak noir pirinc/arduvaz gorunumunu uygula
	buton.add_theme_stylebox_override("normal", buton_stili_olustur(Color(0.095, 0.125, 0.17, 0.92), Color(0.83, 0.61, 0.29, 0.72), 1))
	buton.add_theme_stylebox_override("hover", buton_stili_olustur(Color(0.15, 0.19, 0.25, 0.98), renk_pirinc, 2))
	buton.add_theme_stylebox_override("pressed", buton_stili_olustur(Color(0.06, 0.08, 0.11, 0.98), renk_pirinc, 2))
	buton.add_theme_color_override("font_color", renk_krem_yazi)
	buton.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.86, 1.0))
	buton.add_theme_color_override("font_pressed_color", renk_pirinc)
	buton.add_theme_font_size_override("font_size", font_boyut)
	if font_alt_baslik != null:
		buton.add_theme_font_override("font", font_alt_baslik)
	buton_etkilesimi_bagla(buton)


func buton_etkilesimi_bagla(buton: Button) -> void:
	# Tum UI butonlarina ortak tik/hover sesi ve yumusak hover hareketi bagla (cift baglantiyi engelle)
	if buton == null or buton.has_meta("ui_etkilesim_bagli"):
		return
	if not buton.pressed.is_connected(ui_tik_sesi_cal):
		buton.pressed.connect(ui_tik_sesi_cal)
	var hover_basla_cagri: Callable = buton_hover_basla.bind(buton)
	if not buton.mouse_entered.is_connected(hover_basla_cagri):
		buton.mouse_entered.connect(hover_basla_cagri)
	var hover_bitir_cagri: Callable = buton_hover_bitir.bind(buton)
	if not buton.mouse_exited.is_connected(hover_bitir_cagri):
		buton.mouse_exited.connect(hover_bitir_cagri)
	buton.set_meta("ui_etkilesim_bagli", true)


func buton_hover_basla(buton: Button) -> void:
	# Fare butonun ustune gelince hafif tiz hover sesi ve 0.10 sn olcek/parlama gecisi
	if buton == null or not is_instance_valid(buton) or buton.disabled:
		return
	ui_hover_sesi_cal()
	buton.pivot_offset = buton.size * 0.5
	var kimlik: int = buton.get_instance_id()
	if buton_tweenleri.has(kimlik):
		var eski_tween: Tween = buton_tweenleri[kimlik] as Tween
		if eski_tween != null and eski_tween.is_valid():
			eski_tween.kill()
	var yeni_tween: Tween = create_tween()
	yeni_tween.set_parallel(true)
	yeni_tween.set_trans(Tween.TRANS_SINE)
	yeni_tween.set_ease(Tween.EASE_OUT)
	yeni_tween.tween_property(buton, "scale", buton_hover_olcek, buton_hover_sure)
	yeni_tween.tween_property(buton, "modulate", Color(1.12, 1.09, 1.04, 1.0), buton_hover_sure)
	buton_tweenleri[kimlik] = yeni_tween


func buton_hover_bitir(buton: Button) -> void:
	# Fare butondan cikinca 0.10 sn icinde eski boyut ve rengine don
	if buton == null or not is_instance_valid(buton) or buton.disabled:
		return
	buton.pivot_offset = buton.size * 0.5
	var kimlik: int = buton.get_instance_id()
	if buton_tweenleri.has(kimlik):
		var eski_tween: Tween = buton_tweenleri[kimlik] as Tween
		if eski_tween != null and eski_tween.is_valid():
			eski_tween.kill()
	var yeni_tween: Tween = create_tween()
	yeni_tween.set_parallel(true)
	yeni_tween.set_trans(Tween.TRANS_SINE)
	yeni_tween.set_ease(Tween.EASE_OUT)
	yeni_tween.tween_property(buton, "scale", Vector2.ONE, buton_hover_sure)
	yeni_tween.tween_property(buton, "modulate", Color(1.0, 1.0, 1.0, 1.0), buton_hover_sure)
	buton_tweenleri[kimlik] = yeni_tween


func ana_menu_blur_materyali_olustur() -> ShaderMaterial:
	# Canli 3D sahneyi hafif bulandiran ve koyu vinyet veren screen-reading shader
	var blur_shader: Shader = Shader.new()
	blur_shader.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_gucu = 2.6;
uniform vec4 vinyet_rengi : source_color = vec4(0.03, 0.05, 0.08, 0.52);
void fragment() {
	vec4 sahne = textureLod(screen_tex, SCREEN_UV, blur_gucu);
	float uzaklik = distance(UV, vec2(0.5, 0.5)) * 1.45;
	float vinyet = clamp(uzaklik * uzaklik, 0.0, 1.0);
	vec3 renk = mix(sahne.rgb * 0.74, vinyet_rengi.rgb, clamp(vinyet_rengi.a + vinyet * 0.34, 0.0, 0.92));
	COLOR = vec4(renk, 1.0);
}
"""
	var malzeme: ShaderMaterial = ShaderMaterial.new()
	malzeme.shader = blur_shader
	return malzeme


func logo_dokusu_yukle() -> Texture2D:
	# Yeni logoyu gercek dosya adiyla yukle (yedek yollarla guvenli)
	var adaylar: Array = [
		"res://gorseller/logo.png.png",
		"res://gorseller/logo.png",
		"res://ui/logo.png",
	]
	for yol in adaylar:
		var doku: Texture2D = load(str(yol)) as Texture2D
		if doku != null:
			return doku
	return null


func fatura_satiri_ekle(kutu: VBoxContainer, sol_metin: String, sag_metin: String, renk: Color, kalin: bool = false, boyut: int = 16) -> void:
	# Fatura icinde sol etiket - sag hizali tutar satiri olustur
	var satir: HBoxContainer = HBoxContainer.new()
	satir.add_theme_constant_override("separation", 12)
	var sol: Label = Label.new()
	sol.text = sol_metin
	sol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sol.add_theme_color_override("font_color", renk)
	sol.add_theme_font_size_override("font_size", boyut)
	var secilen_font: Font = font_metin_kalin if (kalin and font_metin_kalin != null) else font_metin
	if secilen_font != null:
		sol.add_theme_font_override("font", secilen_font)
	satir.add_child(sol)

	var sag: Label = Label.new()
	sag.text = sag_metin
	sag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sag.add_theme_color_override("font_color", renk)
	sag.add_theme_font_size_override("font_size", boyut)
	if secilen_font != null:
		sag.add_theme_font_override("font", secilen_font)
	satir.add_child(sag)
	kutu.add_child(satir)


func arayuz_kur() -> Dictionary:
	# Ortak fontlari ve noir temasini hazirla
	fontlari_yukle()
	oyun_temasi = oyun_temasini_olustur()

	# Ekranin ortasindaki crosshair ve tum arayuz icin CanvasLayer + ortak Theme koku olustur
	var katman: CanvasLayer = CanvasLayer.new()
	katman.name = "ArayuzKatmani"
	add_child(katman)

	var kok: Control = Control.new()
	kok.name = "ArayuzKoku"
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.theme = oyun_temasi
	katman.add_child(kok)

	# Yuvarlak _draw() crosshair (ekran merkezine sabit, nesneye gore etiket gosterir)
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
	kok.add_child(nisan)

	# Sadece inceleme modunda gorunecek tam ekran arayuz kapsayicisi
	var inceleme_paneli: Control = Control.new()
	inceleme_paneli.name = "IncelemeArayuzu"
	inceleme_paneli.set_anchors_preset(Control.PRESET_FULL_RECT)
	inceleme_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inceleme_paneli.visible = false
	kok.add_child(inceleme_paneli)

	# Sag ust kosedeki "X" kapatma butonu (noir pirinc kenarlikli)
	var kapat_butonu: Button = Button.new()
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
	butonu_noir_yap(kapat_butonu, 20)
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
	var bos_stil: StyleBoxFlat = uv_slot_stili_olustur(false, false)
	var bos_hover_stil: StyleBoxFlat = uv_slot_stili_olustur(false, true)
	uv_slotu.add_theme_stylebox_override("normal", bos_stil)
	uv_slotu.add_theme_stylebox_override("hover", bos_hover_stil)
	uv_slotu.add_theme_stylebox_override("pressed", bos_hover_stil)
	uv_slotu.pressed.connect(uv_slotu_tiklandi)
	buton_etkilesimi_bagla(uv_slotu)
	inceleme_paneli.add_child(uv_slotu)

	# UV slotunun icinde mor fener simgesi ve "UV" yazisi
	var slot_icerik: VBoxContainer = VBoxContainer.new()
	slot_icerik.name = "UvSlotIcerik"
	slot_icerik.set_anchors_preset(Control.PRESET_FULL_RECT)
	slot_icerik.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_icerik.add_theme_constant_override("separation", 3)
	slot_icerik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	uv_slotu.add_child(slot_icerik)

	var simge_kutu: HBoxContainer = HBoxContainer.new()
	simge_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	simge_kutu.add_theme_constant_override("separation", 2)
	simge_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_icerik.add_child(simge_kutu)

	var simge_govde: ColorRect = ColorRect.new()
	simge_govde.custom_minimum_size = Vector2(18.0, 8.0)
	simge_govde.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	simge_govde.color = renk_uv_mor
	simge_govde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simge_kutu.add_child(simge_govde)

	var simge_uc: ColorRect = ColorRect.new()
	simge_uc.custom_minimum_size = Vector2(5.0, 10.0)
	simge_uc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	simge_uc.color = Color(0.78, 0.62, 1.0, 1.0)
	simge_uc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	simge_kutu.add_child(simge_uc)

	var slot_etiket: Label = Label.new()
	slot_etiket.name = "UvSlotEtiket"
	slot_etiket.text = METINLER["uv_slot_etiket"]
	slot_etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slot_etiket.add_theme_color_override("font_color", renk_krem_yazi)
	slot_etiket.add_theme_font_size_override("font_size", 13)
	if font_alt_baslik != null:
		slot_etiket.add_theme_font_override("font", font_alt_baslik)
	slot_etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_icerik.add_child(slot_etiket)

	# UV seciliyken fare etrafina cizilen ince mor halka
	uv_halkasi = Panel.new()
	uv_halkasi.name = "UvHalkasi"
	uv_halkasi.custom_minimum_size = Vector2(44.0, 44.0)
	uv_halkasi.size = Vector2(44.0, 44.0)
	uv_halkasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	uv_halkasi.visible = false
	var halka_stili: StyleBoxFlat = StyleBoxFlat.new()
	halka_stili.bg_color = Color(0.55, 0.36, 0.96, 0.08)
	halka_stili.border_width_left = 2
	halka_stili.border_width_top = 2
	halka_stili.border_width_right = 2
	halka_stili.border_width_bottom = 2
	halka_stili.border_color = renk_uv_mor
	halka_stili.corner_radius_top_left = 22
	halka_stili.corner_radius_top_right = 22
	halka_stili.corner_radius_bottom_left = 22
	halka_stili.corner_radius_bottom_right = 22
	uv_halkasi.add_theme_stylebox_override("panel", halka_stili)
	inceleme_paneli.add_child(uv_halkasi)

	# Sol ust kosedeki bakiye sayaci paneli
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
	borc_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(16.0, 9.0))
	kok.add_child(borc_paneli)

	borc_yazisi = Label.new()
	borc_yazisi.name = "BorcYazisi"
	borc_yazisi.text = METINLER["bakiye_etiket"] + borc_bicimlendir(bakiye)
	borc_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borc_yazisi.add_theme_color_override("font_color", renk_krem_yazi)
	borc_yazisi.add_theme_font_size_override("font_size", 18)
	if font_metin_kalin != null:
		borc_yazisi.add_theme_font_override("font", font_metin_kalin)
	borc_paneli.add_child(borc_yazisi)

	# Ust ortada kisa sureli bilgi notu paneli
	gorevli_notu_paneli = PanelContainer.new()
	gorevli_notu_paneli.name = "GorevliNotuPaneli"
	gorevli_notu_paneli.anchor_left = 0.5
	gorevli_notu_paneli.anchor_top = 0.0
	gorevli_notu_paneli.anchor_right = 0.5
	gorevli_notu_paneli.anchor_bottom = 0.0
	gorevli_notu_paneli.offset_left = -290.0
	gorevli_notu_paneli.offset_top = 20.0
	gorevli_notu_paneli.offset_right = 290.0
	gorevli_notu_paneli.offset_bottom = 64.0
	gorevli_notu_paneli.visible = false
	gorevli_notu_paneli.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gorevli_notu_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(18.0, 8.0))
	kok.add_child(gorevli_notu_paneli)

	ust_not_yazisi = Label.new()
	ust_not_yazisi.name = "GorevliNotu"
	ust_not_yazisi.text = METINLER["gorevli_notu"]
	ust_not_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ust_not_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ust_not_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust_not_yazisi.add_theme_color_override("font_color", renk_krem_yazi)
	ust_not_yazisi.add_theme_font_size_override("font_size", 15)
	gorevli_notu_paneli.add_child(ust_not_yazisi)

	# Ekranin alt ortasindaki noir diyalog paneli
	diyalog_paneli = PanelContainer.new()
	diyalog_paneli.name = "DiyalogPaneli"
	diyalog_paneli.anchor_left = 0.5
	diyalog_paneli.anchor_top = 1.0
	diyalog_paneli.anchor_right = 0.5
	diyalog_paneli.anchor_bottom = 1.0
	diyalog_paneli.offset_left = -370.0
	diyalog_paneli.offset_top = -176.0
	diyalog_paneli.offset_right = 370.0
	diyalog_paneli.offset_bottom = -18.0
	diyalog_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	diyalog_paneli.visible = false
	diyalog_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(22.0, 14.0))
	kok.add_child(diyalog_paneli)

	var diyalog_kutu: VBoxContainer = VBoxContainer.new()
	diyalog_kutu.name = "DiyalogKutu"
	diyalog_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diyalog_kutu.add_theme_constant_override("separation", 10)
	diyalog_paneli.add_child(diyalog_kutu)

	konusan_adi = Label.new()
	konusan_adi.name = "KonusanAdi"
	konusan_adi.text = METINLER["ziyaretci_adi"]
	konusan_adi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	konusan_adi.add_theme_color_override("font_color", renk_pirinc)
	konusan_adi.add_theme_font_size_override("font_size", 18)
	if font_baslik != null:
		konusan_adi.add_theme_font_override("font", font_baslik)
	diyalog_kutu.add_child(konusan_adi)

	diyalog_metni = Label.new()
	diyalog_metni.name = "DiyalogMetni"
	diyalog_metni.text = ""
	diyalog_metni.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	diyalog_metni.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diyalog_metni.add_theme_color_override("font_color", renk_krem_yazi)
	diyalog_metni.add_theme_font_size_override("font_size", 16)
	diyalog_kutu.add_child(diyalog_metni)

	diyalog_buton_kutusu = HBoxContainer.new()
	diyalog_buton_kutusu.name = "DiyalogButonKutusu"
	diyalog_buton_kutusu.alignment = BoxContainer.ALIGNMENT_CENTER
	diyalog_buton_kutusu.add_theme_constant_override("separation", 14)
	diyalog_kutu.add_child(diyalog_buton_kutusu)

	var sorgula_butonu: Button = Button.new()
	sorgula_butonu.name = "SorgulaButonu"
	sorgula_butonu.text = METINLER["buton_sorgula"]
	sorgula_butonu.custom_minimum_size = Vector2(156.0, 40.0)
	sorgula_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(sorgula_butonu, 15)
	sorgula_butonu.pressed.connect(ziyaretciyi_sorgula)
	diyalog_buton_kutusu.add_child(sorgula_butonu)

	var ver_butonu: Button = Button.new()
	ver_butonu.name = "VerButonu"
	ver_butonu.text = METINLER["buton_esyayi_ver"]
	ver_butonu.custom_minimum_size = Vector2(156.0, 40.0)
	ver_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(ver_butonu, 15)
	ver_butonu.pressed.connect(esyayi_ver)
	diyalog_buton_kutusu.add_child(ver_butonu)

	var reddet_butonu: Button = Button.new()
	reddet_butonu.name = "ReddetButonu"
	reddet_butonu.text = METINLER["buton_reddet"]
	reddet_butonu.custom_minimum_size = Vector2(156.0, 40.0)
	reddet_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(reddet_butonu, 15)
	reddet_butonu.pressed.connect(ziyaretciyi_reddet)
	diyalog_buton_kutusu.add_child(reddet_butonu)

	# Ekranin ortasinda acilan telefon karar paneli
	telefon_karar_paneli = PanelContainer.new()
	telefon_karar_paneli.name = "TelefonKararPaneli"
	telefon_karar_paneli.anchor_left = 0.5
	telefon_karar_paneli.anchor_top = 0.5
	telefon_karar_paneli.anchor_right = 0.5
	telefon_karar_paneli.anchor_bottom = 0.5
	telefon_karar_paneli.offset_left = -250.0
	telefon_karar_paneli.offset_top = -100.0
	telefon_karar_paneli.offset_right = 250.0
	telefon_karar_paneli.offset_bottom = 100.0
	telefon_karar_paneli.visible = false
	telefon_karar_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	telefon_karar_paneli.add_theme_stylebox_override("panel", panel_stili_olustur(26.0, 20.0))
	kok.add_child(telefon_karar_paneli)

	var telefon_kutu: VBoxContainer = VBoxContainer.new()
	telefon_kutu.name = "TelefonKutu"
	telefon_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	telefon_kutu.add_theme_constant_override("separation", 16)
	telefon_karar_paneli.add_child(telefon_kutu)

	var telefon_baslik: Label = Label.new()
	telefon_baslik.name = "TelefonBaslik"
	telefon_baslik.text = METINLER["telefon_baslik"]
	telefon_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	telefon_baslik.add_theme_color_override("font_color", renk_pirinc)
	telefon_baslik.add_theme_font_size_override("font_size", 22)
	if font_baslik != null:
		telefon_baslik.add_theme_font_override("font", font_baslik)
	telefon_kutu.add_child(telefon_baslik)

	telefon_buton_kutusu = HBoxContainer.new()
	telefon_buton_kutusu.name = "TelefonButonKutusu"
	telefon_buton_kutusu.alignment = BoxContainer.ALIGNMENT_CENTER
	telefon_buton_kutusu.add_theme_constant_override("separation", 16)
	telefon_kutu.add_child(telefon_buton_kutusu)

	var polis_butonu: Button = Button.new()
	polis_butonu.name = "PolisButonu"
	polis_butonu.text = METINLER["polisi_ara"]
	polis_butonu.custom_minimum_size = Vector2(188.0, 46.0)
	polis_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(polis_butonu, 15)
	polis_butonu.pressed.connect(telefon_karari_ver.bind("polis"))
	telefon_buton_kutusu.add_child(polis_butonu)

	var karaborsa_butonu: Button = Button.new()
	karaborsa_butonu.name = "KaraborsaButonu"
	karaborsa_butonu.text = METINLER["karaborsaya_sat"]
	karaborsa_butonu.custom_minimum_size = Vector2(188.0, 46.0)
	karaborsa_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(karaborsa_butonu, 15)
	karaborsa_butonu.pressed.connect(telefon_karari_ver.bind("karaborsa"))
	telefon_buton_kutusu.add_child(karaborsa_butonu)

	telefon_sonuc_yazisi = Label.new()
	telefon_sonuc_yazisi.name = "TelefonSonucYazisi"
	telefon_sonuc_yazisi.text = ""
	telefon_sonuc_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	telefon_sonuc_yazisi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	telefon_sonuc_yazisi.add_theme_color_override("font_color", renk_krem_yazi)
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
	kok.add_child(karartma_perdesi)

	# Eskitme fatura/hesap pusulasi tasarimli Vardiya Sonu paneli
	vardiya_ozeti_paneli = PanelContainer.new()
	vardiya_ozeti_paneli.name = "VardiyaOzetiPaneli"
	vardiya_ozeti_paneli.anchor_left = 0.5
	vardiya_ozeti_paneli.anchor_top = 0.5
	vardiya_ozeti_paneli.anchor_right = 0.5
	vardiya_ozeti_paneli.anchor_bottom = 0.5
	vardiya_ozeti_paneli.offset_left = -255.0
	vardiya_ozeti_paneli.offset_top = -205.0
	vardiya_ozeti_paneli.offset_right = 255.0
	vardiya_ozeti_paneli.offset_bottom = 205.0
	vardiya_ozeti_paneli.visible = false
	vardiya_ozeti_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	vardiya_ozeti_paneli.add_theme_stylebox_override("panel", belge_stili_olustur(renk_fatura_kagit, 30.0, 24.0))
	kok.add_child(vardiya_ozeti_paneli)

	var ozet_kutu: VBoxContainer = VBoxContainer.new()
	ozet_kutu.name = "OzetKutu"
	ozet_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	ozet_kutu.add_theme_constant_override("separation", 10)
	vardiya_ozeti_paneli.add_child(ozet_kutu)

	var ozet_alt_baslik: Label = Label.new()
	ozet_alt_baslik.text = METINLER["ozet_alt_baslik"]
	ozet_alt_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ozet_alt_baslik.add_theme_color_override("font_color", Color(0.32, 0.28, 0.22, 1.0))
	ozet_alt_baslik.add_theme_font_size_override("font_size", 12)
	if font_alt_baslik != null:
		ozet_alt_baslik.add_theme_font_override("font", font_alt_baslik)
	ozet_kutu.add_child(ozet_alt_baslik)

	var ozet_baslik: Label = Label.new()
	ozet_baslik.name = "OzetBaslik"
	ozet_baslik.text = METINLER["vardiya_baslik"]
	ozet_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ozet_baslik.add_theme_color_override("font_color", renk_murekkep)
	ozet_baslik.add_theme_font_size_override("font_size", 26)
	if font_damga != null:
		ozet_baslik.add_theme_font_override("font", font_damga)
	ozet_kutu.add_child(ozet_baslik)

	var ozet_ayirici: Label = Label.new()
	ozet_ayirici.text = "----------------------------------------"
	ozet_ayirici.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ozet_ayirici.add_theme_color_override("font_color", Color(0.28, 0.25, 0.20, 0.8))
	ozet_ayirici.add_theme_font_size_override("font_size", 13)
	ozet_kutu.add_child(ozet_ayirici)

	ozet_satir_kutusu = VBoxContainer.new()
	ozet_satir_kutusu.name = "OzetSatirKutusu"
	ozet_satir_kutusu.add_theme_constant_override("separation", 8)
	ozet_kutu.add_child(ozet_satir_kutusu)

	var devam_butonu: Button = Button.new()
	devam_butonu.name = "DevamButonu"
	devam_butonu.text = METINLER["devam_butonu"]
	devam_butonu.custom_minimum_size = Vector2(180.0, 42.0)
	devam_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	devam_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(devam_butonu, 15)
	devam_butonu.pressed.connect(gazeteyi_goster)
	ozet_kutu.add_child(devam_butonu)

	# Eskitme gazete sayfasi duzeninde Sabah Gazetesi paneli
	gazete_paneli = PanelContainer.new()
	gazete_paneli.name = "GazetePaneli"
	gazete_paneli.anchor_left = 0.5
	gazete_paneli.anchor_top = 0.5
	gazete_paneli.anchor_right = 0.5
	gazete_paneli.anchor_bottom = 0.5
	gazete_paneli.offset_left = -335.0
	gazete_paneli.offset_top = -265.0
	gazete_paneli.offset_right = 335.0
	gazete_paneli.offset_bottom = 265.0
	gazete_paneli.pivot_offset = Vector2(335.0, 265.0)
	gazete_paneli.visible = false
	gazete_paneli.mouse_filter = Control.MOUSE_FILTER_STOP
	gazete_paneli.add_theme_stylebox_override("panel", belge_stili_olustur(renk_gazete_kagit, 34.0, 26.0))
	kok.add_child(gazete_paneli)

	var gazete_kutu: VBoxContainer = VBoxContainer.new()
	gazete_kutu.name = "GazeteKutu"
	gazete_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	gazete_kutu.add_theme_constant_override("separation", 10)
	gazete_paneli.add_child(gazete_kutu)

	var gazete_ust_cizgi: ColorRect = ColorRect.new()
	gazete_ust_cizgi.custom_minimum_size = Vector2(0.0, 4.0)
	gazete_ust_cizgi.color = renk_murekkep
	gazete_kutu.add_child(gazete_ust_cizgi)

	var gazete_baslik: Label = Label.new()
	gazete_baslik.name = "GazeteBaslik"
	gazete_baslik.text = METINLER["gazete_baslik"]
	gazete_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gazete_baslik.add_theme_color_override("font_color", renk_murekkep)
	gazete_baslik.add_theme_font_size_override("font_size", 32)
	if font_damga != null:
		gazete_baslik.add_theme_font_override("font", font_damga)
	gazete_kutu.add_child(gazete_baslik)

	var gazete_alt_bilgi: Label = Label.new()
	gazete_alt_bilgi.text = METINLER["gazete_alt_bilgi"]
	gazete_alt_bilgi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gazete_alt_bilgi.add_theme_color_override("font_color", Color(0.28, 0.25, 0.21, 1.0))
	gazete_alt_bilgi.add_theme_font_size_override("font_size", 11)
	gazete_kutu.add_child(gazete_alt_bilgi)

	var gazete_cizgi_2: ColorRect = ColorRect.new()
	gazete_cizgi_2.custom_minimum_size = Vector2(0.0, 2.0)
	gazete_cizgi_2.color = renk_murekkep
	gazete_kutu.add_child(gazete_cizgi_2)

	gazete_manset = Label.new()
	gazete_manset.name = "GazeteManset"
	gazete_manset.text = ""
	gazete_manset.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gazete_manset.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gazete_manset.add_theme_color_override("font_color", renk_murekkep)
	gazete_manset.add_theme_font_size_override("font_size", 25)
	if font_baslik != null:
		gazete_manset.add_theme_font_override("font", font_baslik)
	gazete_kutu.add_child(gazete_manset)

	# Iki sutunlu gazete gorunumu
	var sutun_kutu: HBoxContainer = HBoxContainer.new()
	sutun_kutu.add_theme_constant_override("separation", 18)
	gazete_kutu.add_child(sutun_kutu)

	gazete_altyazi = Label.new()
	gazete_altyazi.name = "GazeteAltyazi"
	gazete_altyazi.text = ""
	gazete_altyazi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gazete_altyazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	gazete_altyazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gazete_altyazi.add_theme_color_override("font_color", Color(0.18, 0.17, 0.15, 1.0))
	gazete_altyazi.add_theme_font_size_override("font_size", 15)
	sutun_kutu.add_child(gazete_altyazi)

	var sutun_ayirici: ColorRect = ColorRect.new()
	sutun_ayirici.custom_minimum_size = Vector2(1.0, 64.0)
	sutun_ayirici.color = Color(0.25, 0.22, 0.18, 0.55)
	sutun_kutu.add_child(sutun_ayirici)

	var sag_sutun: Label = Label.new()
	sag_sutun.text = "İstasyon yetkilileri olayla ilgili soruşturmanın sürdüğünü ve gece vardiyası kayıtlarının incelendiğini bildirdi."
	sag_sutun.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sag_sutun.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sag_sutun.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sag_sutun.add_theme_color_override("font_color", Color(0.25, 0.23, 0.20, 1.0))
	sag_sutun.add_theme_font_size_override("font_size", 13)
	sutun_kutu.add_child(sag_sutun)

	# Gazete altinda gelistirici notu kutusu
	var not_paneli: PanelContainer = PanelContainer.new()
	not_paneli.name = "GazeteGelistiriciNotuPaneli"
	var not_stili: StyleBoxFlat = StyleBoxFlat.new()
	not_stili.bg_color = Color(0.86, 0.81, 0.70, 0.90)
	not_stili.corner_radius_top_left = 2
	not_stili.corner_radius_top_right = 2
	not_stili.corner_radius_bottom_left = 2
	not_stili.corner_radius_bottom_right = 2
	not_stili.border_width_left = 1
	not_stili.border_width_top = 1
	not_stili.border_width_right = 1
	not_stili.border_width_bottom = 1
	not_stili.border_color = Color(0.28, 0.24, 0.19, 0.55)
	not_stili.content_margin_left = 14.0
	not_stili.content_margin_right = 14.0
	not_stili.content_margin_top = 10.0
	not_stili.content_margin_bottom = 10.0
	not_paneli.add_theme_stylebox_override("panel", not_stili)
	gazete_kutu.add_child(not_paneli)

	var not_kutu: VBoxContainer = VBoxContainer.new()
	not_kutu.add_theme_constant_override("separation", 4)
	not_paneli.add_child(not_kutu)

	var not_baslik: Label = Label.new()
	not_baslik.name = "GazeteNotBaslik"
	not_baslik.text = METINLER["gazete_not_baslik"]
	not_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	not_baslik.add_theme_color_override("font_color", Color(0.32, 0.26, 0.19, 1.0))
	not_baslik.add_theme_font_size_override("font_size", 11)
	if font_alt_baslik != null:
		not_baslik.add_theme_font_override("font", font_alt_baslik)
	not_kutu.add_child(not_baslik)

	var not_metni: Label = Label.new()
	not_metni.name = "GazeteGelistiriciNotu"
	not_metni.text = METINLER["gazete_gelistirici_notu"]
	not_metni.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	not_metni.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	not_metni.add_theme_color_override("font_color", Color(0.22, 0.20, 0.17, 1.0))
	not_metni.add_theme_font_size_override("font_size", 12)
	if font_metin != null:
		not_metni.add_theme_font_override("font", font_metin)
	not_kutu.add_child(not_metni)

	var yeniden_butonu: Button = Button.new()
	yeniden_butonu.name = "YenidenBaslaButonu"
	yeniden_butonu.text = METINLER["yeniden_basla"]
	yeniden_butonu.custom_minimum_size = Vector2(204.0, 44.0)
	yeniden_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	yeniden_butonu.focus_mode = Control.FOCUS_NONE
	# Ilk acilista 5 saniye gizli ve tiklanamaz dursun (layout kaymasin)
	yeniden_butonu.modulate.a = 0.0
	yeniden_butonu.disabled = true
	yeniden_butonu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	butonu_noir_yap(yeniden_butonu, 15)
	yeniden_butonu.pressed.connect(oyunu_yeniden_baslat)
	gazete_yeniden_butonu = yeniden_butonu
	gazete_kutu.add_child(yeniden_butonu)

	# Blurlu canli 3D sahneli Ana Menu (logo + "Hikâye" + "Sonsuz Mod")
	ana_ekran = ColorRect.new()
	ana_ekran.name = "AnaEkran"
	ana_ekran.set_anchors_preset(Control.PRESET_FULL_RECT)
	ana_ekran.color = Color(1.0, 1.0, 1.0, 1.0)
	ana_ekran.material = ana_menu_blur_materyali_olustur()
	ana_ekran.mouse_filter = Control.MOUSE_FILTER_STOP
	ana_ekran.visible = false
	kok.add_child(ana_ekran)

	var ana_kutu: VBoxContainer = VBoxContainer.new()
	ana_kutu.name = "AnaEkranKutu"
	ana_kutu.anchor_left = 0.14
	ana_kutu.anchor_top = 0.0
	ana_kutu.anchor_right = 0.86
	ana_kutu.anchor_bottom = 1.0
	ana_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	ana_kutu.add_theme_constant_override("separation", 18)
	ana_ekran.add_child(ana_kutu)

	var logo: TextureRect = TextureRect.new()
	logo.name = "LogoResmi"
	logo.texture = logo_dokusu_yukle()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Logo yaklasik %33 buyutuldu (320 -> 425 px, orani korunur)
	logo.custom_minimum_size = Vector2(0.0, 425.0)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ana_menu_logo = logo
	ana_kutu.add_child(logo)

	var menu_butonlari: VBoxContainer = VBoxContainer.new()
	menu_butonlari.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_butonlari.add_theme_constant_override("separation", 12)
	ana_kutu.add_child(menu_butonlari)

	var hikaye_butonu: Button = Button.new()
	hikaye_butonu.name = "HikayeButonu"
	hikaye_butonu.text = METINLER["buton_hikaye"]
	hikaye_butonu.custom_minimum_size = Vector2(230.0, 48.0)
	hikaye_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hikaye_butonu.focus_mode = Control.FOCUS_NONE
	butonu_noir_yap(hikaye_butonu, 19)
	hikaye_butonu.pressed.connect(hikaye_secildi)
	menu_butonlari.add_child(hikaye_butonu)

	# Pasif ve soluk Sonsuz Mod butonu + altinda gelistirme asamasi notu
	var sonsuz_kapsayici: VBoxContainer = VBoxContainer.new()
	sonsuz_kapsayici.name = "SonsuzModKapsayici"
	sonsuz_kapsayici.alignment = BoxContainer.ALIGNMENT_CENTER
	sonsuz_kapsayici.add_theme_constant_override("separation", 4)
	menu_butonlari.add_child(sonsuz_kapsayici)

	var sonsuz_butonu: Button = Button.new()
	sonsuz_butonu.name = "SonsuzModButonu"
	sonsuz_butonu.text = METINLER["buton_sonsuz"]
	sonsuz_butonu.custom_minimum_size = Vector2(230.0, 48.0)
	sonsuz_butonu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sonsuz_butonu.focus_mode = Control.FOCUS_NONE
	sonsuz_butonu.disabled = true
	sonsuz_butonu.mouse_default_cursor_shape = Control.CURSOR_ARROW
	butonu_noir_yap(sonsuz_butonu, 19)
	sonsuz_butonu.add_theme_stylebox_override("disabled", buton_stili_olustur(Color(0.075, 0.095, 0.13, 0.50), Color(0.55, 0.46, 0.32, 0.32), 1))
	sonsuz_butonu.add_theme_color_override("font_disabled_color", Color(0.68, 0.65, 0.59, 0.50))
	sonsuz_kapsayici.add_child(sonsuz_butonu)

	var sonsuz_not: Label = Label.new()
	sonsuz_not.name = "SonsuzModNotu"
	sonsuz_not.text = METINLER["buton_sonsuz_not"]
	sonsuz_not.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sonsuz_not.add_theme_font_size_override("font_size", 12)
	sonsuz_not.add_theme_color_override("font_color", Color(0.76, 0.72, 0.64, 0.68))
	sonsuz_not.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sonsuz_kapsayici.add_child(sonsuz_not)

	# Acilis ekrani siyah arka plani (Borc Ihbarnamesi bunun icinde gosterilir)
	acilis_arka_plan = ColorRect.new()
	acilis_arka_plan.name = "AcilisArkaPlan"
	acilis_arka_plan.set_anchors_preset(Control.PRESET_FULL_RECT)
	acilis_arka_plan.color = Color(0.02, 0.025, 0.035, 1.0)
	acilis_arka_plan.mouse_filter = Control.MOUSE_FILTER_STOP
	acilis_arka_plan.visible = false
	kok.add_child(acilis_arka_plan)

	# Eskitme parsomen resmi banka belgesi gorunumunde Borc Ihbarnamesi
	ihbarname_paneli = PanelContainer.new()
	ihbarname_paneli.name = "IhbarnamePaneli"
	ihbarname_paneli.anchor_left = 0.5
	ihbarname_paneli.anchor_top = 0.5
	ihbarname_paneli.anchor_right = 0.5
	ihbarname_paneli.anchor_bottom = 0.5
	ihbarname_paneli.offset_left = -305.0
	ihbarname_paneli.offset_top = -180.0
	ihbarname_paneli.offset_right = 305.0
	ihbarname_paneli.offset_bottom = 180.0
	ihbarname_paneli.modulate = Color(1.0, 1.0, 1.0, 0.0)
	ihbarname_paneli.add_theme_stylebox_override("panel", belge_stili_olustur(renk_parsomen, 36.0, 28.0))
	acilis_arka_plan.add_child(ihbarname_paneli)

	var ihbarname_kutu: VBoxContainer = VBoxContainer.new()
	ihbarname_kutu.name = "IhbarnameKutu"
	ihbarname_kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	ihbarname_kutu.add_theme_constant_override("separation", 14)
	ihbarname_paneli.add_child(ihbarname_kutu)

	var ihbarname_kurum: Label = Label.new()
	ihbarname_kurum.text = METINLER["ihbarname_kurum"]
	ihbarname_kurum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ihbarname_kurum.add_theme_color_override("font_color", Color(0.32, 0.27, 0.21, 1.0))
	ihbarname_kurum.add_theme_font_size_override("font_size", 12)
	if font_alt_baslik != null:
		ihbarname_kurum.add_theme_font_override("font", font_alt_baslik)
	ihbarname_kutu.add_child(ihbarname_kurum)

	var ihbarname_baslik: Label = Label.new()
	ihbarname_baslik.name = "IhbarnameBaslik"
	ihbarname_baslik.text = METINLER["ihbarname_baslik"]
	ihbarname_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ihbarname_baslik.add_theme_color_override("font_color", Color(0.55, 0.14, 0.12, 1.0))
	ihbarname_baslik.add_theme_font_size_override("font_size", 27)
	if font_damga != null:
		ihbarname_baslik.add_theme_font_override("font", font_damga)
	ihbarname_kutu.add_child(ihbarname_baslik)

	var ihbarname_cizgi: ColorRect = ColorRect.new()
	ihbarname_cizgi.name = "IhbarnameCizgi"
	ihbarname_cizgi.custom_minimum_size = Vector2(0.0, 2.0)
	ihbarname_cizgi.color = renk_murekkep
	ihbarname_kutu.add_child(ihbarname_cizgi)

	var ihbarname_govde: Label = Label.new()
	ihbarname_govde.name = "IhbarnameGovde"
	ihbarname_govde.text = METINLER["ihbarname_govde"]
	ihbarname_govde.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ihbarname_govde.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ihbarname_govde.add_theme_color_override("font_color", renk_murekkep)
	ihbarname_govde.add_theme_font_size_override("font_size", 16)
	ihbarname_kutu.add_child(ihbarname_govde)

	var ihbarname_alt: Label = Label.new()
	ihbarname_alt.name = "IhbarnameAlt"
	ihbarname_alt.text = METINLER["ihbarname_alt"]
	ihbarname_alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ihbarname_alt.add_theme_color_override("font_color", renk_murekkep)
	ihbarname_alt.add_theme_font_size_override("font_size", 16)
	if font_metin_kalin != null:
		ihbarname_alt.add_theme_font_override("font", font_metin_kalin)
	ihbarname_kutu.add_child(ihbarname_alt)

	# Sag alt kosede noir temali "Atla" butonu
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
	butonu_noir_yap(atla_butonu, 15)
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

	# Inceleme modunda UV acikken sag altta gorunecek 3D el fenerini hazirla
	el_uv_feneri_kur()


func dugum_golgelerini_kapat(dugum: Node) -> void:
	# Dugum ve tum alt MeshInstance3D cocuklarinda golge atmayi kapat
	if dugum == null:
		return
	if dugum is MeshInstance3D:
		var mesh_dugumu: MeshInstance3D = dugum as MeshInstance3D
		mesh_dugumu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for cocuk in dugum.get_children():
		dugum_golgelerini_kapat(cocuk)


func el_uv_feneri_kur() -> void:
	# Kameranin altina incelemede sag altta belirecek UV feneri modelini ekle
	if kamera_dugumu == null:
		return
	el_uv_feneri = Node3D.new()
	el_uv_feneri.name = "ElUvFeneri"
	el_uv_feneri.position = el_fener_gizli_konum
	el_uv_feneri.visible = false
	kamera_dugumu.add_child(el_uv_feneri)

	var fener_sahne: PackedScene = load("res://modeller/uv_flashlight.glb") as PackedScene
	if fener_sahne != null:
		var fener_gorsel: Node3D = fener_sahne.instantiate() as Node3D
		if fener_gorsel != null:
			# Genis lens ucu +Z yonunde oldugundan -Z bakis yonune cevrilir
			fener_gorsel.scale = Vector3(0.65, 0.65, 0.65)
			fener_gorsel.rotation = Vector3(0.0, PI, 0.0)
			dugum_golgelerini_kapat(fener_gorsel)
			el_uv_feneri.add_child(fener_gorsel)

	# UV ucunun icinde gomulu duran duz mor lens cami (disari top gibi tasmaz)
	var lens_noktasi: MeshInstance3D = MeshInstance3D.new()
	lens_noktasi.name = "UvLensPariltisi"
	var lens_disk: CylinderMesh = CylinderMesh.new()
	lens_disk.top_radius = 0.011
	lens_disk.bottom_radius = 0.011
	lens_disk.height = 0.002
	var lens_mat: StandardMaterial3D = StandardMaterial3D.new()
	lens_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lens_mat.albedo_color = Color(0.58, 0.24, 1.0, 1.0)
	lens_disk.material = lens_mat
	lens_noktasi.mesh = lens_disk
	lens_noktasi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	lens_noktasi.position = Vector3(0.0, 0.0, -0.071)
	lens_noktasi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	el_uv_feneri.add_child(lens_noktasi)


func el_uv_feneri_durum_guncelle(acik: bool) -> void:
	# UV acilinca feneri sag alttan yumusakca cikar, kapaninca geri indir
	if el_uv_feneri == null or not is_instance_valid(el_uv_feneri):
		return
	if el_fener_tween != null and el_fener_tween.is_valid():
		el_fener_tween.kill()
		el_fener_tween = null
	if acik and kamera_dugumu != null and kamera_dugumu.inceleme_modu:
		el_uv_feneri.visible = true
		el_fener_tween = create_tween()
		el_fener_tween.set_trans(Tween.TRANS_CUBIC)
		el_fener_tween.set_ease(Tween.EASE_OUT)
		el_fener_tween.tween_property(el_uv_feneri, "position", el_fener_acik_konum, 0.22)
	else:
		el_fener_tween = create_tween()
		el_fener_tween.set_trans(Tween.TRANS_SINE)
		el_fener_tween.set_ease(Tween.EASE_IN)
		el_fener_tween.tween_property(el_uv_feneri, "position", el_fener_gizli_konum, 0.16)
		el_fener_tween.tween_callback(el_uv_feneri_gizle)


func el_uv_feneri_gizle() -> void:
	# Kapanis animasyonu bittikten sonra el UV fenerini gizle
	if not uv_acik and el_uv_feneri != null and is_instance_valid(el_uv_feneri):
		el_uv_feneri.visible = false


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
		var normal_stil: StyleBoxFlat = uv_slot_stili_olustur(acik, false)
		var hover_stil: StyleBoxFlat = uv_slot_stili_olustur(acik, true)
		uv_slotu.add_theme_stylebox_override("normal", normal_stil)
		uv_slotu.add_theme_stylebox_override("hover", hover_stil)
		uv_slotu.add_theme_stylebox_override("pressed", hover_stil)
	if uv_halkasi != null:
		uv_halkasi.visible = acik
	if kamera_dugumu != null and kamera_dugumu.has_method("inceleme_isik_orani_ayarla"):
		kamera_dugumu.call("inceleme_isik_orani_ayarla", dolgu_isik_uv_orani if acik else 1.0)
	if not acik and uv_isigi != null:
		uv_isigi.visible = false
	el_uv_feneri_durum_guncelle(acik)
	# Muhur alfasinin 0.0'a solmasi _process icindeki uv_muhru_guncelle ile yumusakca yapilir


func uv_muhru_guncelle(delta: float) -> void:
	# Muhur sadece UV tam arka yuzdeki muhre tutuldukca gorunsun, aksi halde solup gizlensin
	if muze_muhru_quad == null or muze_muhru_malzeme == null:
		return

	var muhur_aydinlaniyor: bool = false
	if uv_acik and kamera_dugumu != null and kamera_dugumu.inceleme_modu and kamera_dugumu.incelenen_nesne == bros_dugumu:
		var muhur_normali: Vector3 = muze_muhru_quad.global_transform.basis.z.normalized()
		var kameraya_yon: Vector3 = (kamera_dugumu.global_position - muze_muhru_quad.global_position).normalized()
		if muhur_normali.dot(kameraya_yon) > uv_arka_yuz_esik and not kamera_dugumu.is_position_behind(muze_muhru_quad.global_position):
			var fare_konumu: Vector2 = get_viewport().get_mouse_position()
			var muhur_ekran: Vector2 = kamera_dugumu.unproject_position(muze_muhru_quad.global_position)
			if fare_konumu.distance_to(muhur_ekran) <= uv_piksel_yaricap:
				muhur_aydinlaniyor = true

	if muhur_aydinlaniyor:
		var yeni_alfa: float = minf(1.0, muze_muhru_malzeme.albedo_color.a + delta / uv_belirme_suresi)
		muze_muhru_malzeme.albedo_color.a = yeni_alfa
		muze_muhru_quad.visible = yeni_alfa > 0.01
		# Tek seferlik kesif tetigi: sonradan UV cekilse bile true kalir
		if not muhur_kesfedildi and yeni_alfa >= 0.7:
			muhur_kesfedildi = true
			muhur_goruldu = true
	else:
		var dusen_alfa: float = maxf(0.0, muze_muhru_malzeme.albedo_color.a - delta / uv_solma_suresi)
		muze_muhru_malzeme.albedo_color.a = dusen_alfa
		muze_muhru_quad.visible = dusen_alfa > 0.01


func _physics_process(_delta: float) -> void:
	# UV sadece inceleme modunda seciliyken calisir
	if not uv_acik or kamera_dugumu == null or not kamera_dugumu.inceleme_modu or kamera_dugumu.incelenen_nesne == null:
		if uv_isigi != null:
			uv_isigi.visible = false
		return

	# Mor UI halkasini fare imlecine tasi
	var fare_konumu: Vector2 = get_viewport().get_mouse_position()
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
	else:
		uv_isigi.visible = false

	# Brosta fare kenarda kalsa bile arka yuzdeki muhre yakinsa mor isik yansin
	if kamera_dugumu.incelenen_nesne == bros_dugumu and not uv_isigi.visible and muze_muhru_quad != null:
		var muhur_normali: Vector3 = muze_muhru_quad.global_transform.basis.z.normalized()
		var kameraya_yon: Vector3 = (kamera_dugumu.global_position - muze_muhru_quad.global_position).normalized()
		if muhur_normali.dot(kameraya_yon) > uv_arka_yuz_esik and not kamera_dugumu.is_position_behind(muze_muhru_quad.global_position):
			var muhur_ekran: Vector2 = kamera_dugumu.unproject_position(muze_muhru_quad.global_position)
			if fare_konumu.distance_to(muhur_ekran) <= uv_piksel_yaricap:
				uv_isigi.global_position = muze_muhru_quad.global_position + muhur_normali * 0.03
				uv_isigi.visible = true

	# Sag alttaki 3D UV fenerini yumusakca fare/isik noktasina yoneldir
	if el_uv_feneri != null and el_uv_feneri.visible:
		var hedef_nokta: Vector3 = uv_isigi.global_position if (uv_isigi != null and uv_isigi.visible) else (baslangic + yon * 0.42)
		if el_uv_feneri.global_position.distance_to(hedef_nokta) > 0.05:
			var mevcut_donus: Basis = el_uv_feneri.global_transform.basis.orthonormalized()
			var hedef_donus: Basis = el_uv_feneri.global_transform.looking_at(hedef_nokta, Vector3.UP).basis.orthonormalized()
			el_uv_feneri.global_transform.basis = mevcut_donus.slerp(hedef_donus, 0.25)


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

	# Salter kolu asagi inerken salter sesini cal
	salter_sesi_cal()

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
	# Fatura satirlarini temizleyip hizali olarak yeniden doldur
	if ozet_satir_kutusu != null:
		for cocuk in ozet_satir_kutusu.get_children():
			cocuk.queue_free()
		var odul: int = 1500 if karar == "polis" else 6000
		var tazminat_metni: String = "-" + borc_bicimlendir(tazminat_toplami) if tazminat_toplami > 0 else "0"
		fatura_satiri_ekle(ozet_satir_kutusu, METINLER["ozet_baslangic"], borc_bicimlendir(baslangic_bakiyesi), renk_murekkep)
		fatura_satiri_ekle(ozet_satir_kutusu, METINLER["ozet_tazminat"], tazminat_metni, renk_bakiye_uyari if tazminat_toplami > 0 else renk_murekkep)
		fatura_satiri_ekle(ozet_satir_kutusu, METINLER["ozet_odul"], "+" + borc_bicimlendir(odul), Color(0.16, 0.42, 0.22, 1.0))
		fatura_satiri_ekle(ozet_satir_kutusu, "Vardiya gideri:", "-300", renk_murekkep)

		var alt_cizgi: Label = Label.new()
		alt_cizgi.text = "----------------------------------------"
		alt_cizgi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		alt_cizgi.add_theme_color_override("font_color", Color(0.28, 0.25, 0.20, 0.8))
		alt_cizgi.add_theme_font_size_override("font_size", 13)
		ozet_satir_kutusu.add_child(alt_cizgi)

		var bakiye_renk: Color = renk_bakiye_uyari if bakiye < 0 else renk_murekkep
		fatura_satiri_ekle(ozet_satir_kutusu, METINLER["ozet_kalan"], borc_bicimlendir(bakiye), bakiye_renk, true, 18)
	vardiya_ozeti_paneli.visible = true


func gazete_yeniden_butonunu_etkinlestir() -> void:
	# 5 saniye dolunca Yeniden Basla butonunu tiklanabilir yap
	if gazete_yeniden_butonu == null or not is_instance_valid(gazete_yeniden_butonu):
		return
	gazete_yeniden_butonu.disabled = false
	gazete_yeniden_butonu.mouse_filter = Control.MOUSE_FILTER_STOP


func logo_nefes_animasyonunu_baslat() -> void:
	# Logoya cok yumusak ve surekli nefes alma olcek animasyonu uygula
	if ana_menu_logo == null or not is_instance_valid(ana_menu_logo) or ana_ekran == null or not ana_ekran.visible:
		return
	ana_menu_logo.pivot_offset = ana_menu_logo.size * 0.5
	ana_menu_logo.scale = Vector2.ONE
	if logo_nefes_tween != null and logo_nefes_tween.is_valid():
		logo_nefes_tween.kill()
	logo_nefes_tween = create_tween()
	logo_nefes_tween.set_loops()
	logo_nefes_tween.set_trans(Tween.TRANS_SINE)
	logo_nefes_tween.set_ease(Tween.EASE_IN_OUT)
	logo_nefes_tween.tween_property(ana_menu_logo, "scale", logo_nefes_olcek, logo_nefes_suresi)
	logo_nefes_tween.tween_property(ana_menu_logo, "scale", Vector2.ONE, logo_nefes_suresi)


func logo_nefes_animasyonunu_durdur() -> void:
	# Logo nefes alma animasyonunu temiz durdur ve olcegi sifirla
	if logo_nefes_tween != null and logo_nefes_tween.is_valid():
		logo_nefes_tween.kill()
	logo_nefes_tween = null
	if ana_menu_logo != null and is_instance_valid(ana_menu_logo):
		ana_menu_logo.scale = Vector2.ONE


func gazeteyi_goster() -> void:
	# Ozet panelini kapat ve sabah gazetesini alttan merkeze 0.6s kaydirarak ac
	vardiya_ozeti_paneli.visible = false
	if karar == "polis":
		gazete_manset.text = METINLER["gazete_polis_manset"]
		gazete_altyazi.text = METINLER["gazete_polis_altyazi"]
	else:
		gazete_manset.text = METINLER["gazete_karaborsa_manset"]
		gazete_altyazi.text = METINLER["gazete_karaborsa_altyazi"]
	gazete_paneli.visible = true
	gazete_paneli.offset_top = 420.0
	gazete_paneli.offset_bottom = 950.0
	gazete_paneli.rotation = deg_to_rad(-6.0)
	if gazete_tween != null and gazete_tween.is_valid():
		gazete_tween.kill()
	gazete_tween = create_tween()
	gazete_tween.set_parallel(true)
	gazete_tween.set_trans(Tween.TRANS_CUBIC)
	gazete_tween.set_ease(Tween.EASE_OUT)
	gazete_tween.tween_property(gazete_paneli, "offset_top", -265.0, 0.6)
	gazete_tween.tween_property(gazete_paneli, "offset_bottom", 265.0, 0.6)
	gazete_tween.tween_property(gazete_paneli, "rotation", 0.0, 0.6)

	# Yeniden Basla butonunu 5 saniye gizli/pasif tut, sonra 0.6 sn fade-in ile ac
	if gazete_buton_tween != null and gazete_buton_tween.is_valid():
		gazete_buton_tween.kill()
		gazete_buton_tween = null
	if el_fener_tween != null and el_fener_tween.is_valid():
		el_fener_tween.kill()
		el_fener_tween = null
	if gazete_yeniden_butonu != null and is_instance_valid(gazete_yeniden_butonu):
		gazete_yeniden_butonu.modulate.a = 0.0
		gazete_yeniden_butonu.scale = Vector2.ONE
		gazete_yeniden_butonu.disabled = true
		gazete_yeniden_butonu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gazete_buton_tween = create_tween()
		gazete_buton_tween.tween_interval(gazete_buton_gecikme)
		gazete_buton_tween.tween_callback(gazete_yeniden_butonunu_etkinlestir)
		gazete_buton_tween.tween_property(gazete_yeniden_butonu, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func hikaye_secildi() -> void:
	# Ana menuyu ve blur'u yumusakca gizleyip Borc Ihbarnamesini baslat
	if ana_ekran_gecis_suruyor or oyun_basladi:
		return
	ana_ekran_gecis_suruyor = true
	logo_nefes_animasyonunu_durdur()
	var menu_fade: Tween = create_tween()
	menu_fade.tween_property(ana_ekran, "modulate:a", 0.0, 0.4)
	await menu_fade.finished
	ana_ekran.visible = false
	ana_ekran.modulate.a = 1.0
	ana_ekran_gecis_suruyor = false
	acilis_ekranini_baslat()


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
	logo_nefes_animasyonunu_durdur()
	# Ihbarname bittikten hemen sonra yagmur ve radyoyu 2.5s fade-in ile ac
	ortam_seslerini_ac()
	# Ilk tren oyun basladiktan 12 saniye sonra gecsin
	tren_sayaci = tren_ilk_gecis_suresi
	if borc_paneli != null:
		borc_paneli.visible = true
	bakiye_ekranini_guncelle()
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(false)
	ust_not_goster(METINLER["gorevli_notu"], 5.0)


func oyunu_yeniden_baslat() -> void:
	# Calisan sesleri, tren gecisini, ziyaretci animasyonunu ve tween'leri temiz sifirla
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
	if yagmur_fade_tween != null and yagmur_fade_tween.is_valid():
		yagmur_fade_tween.kill()
		yagmur_fade_tween = null
	if gazete_tween != null and gazete_tween.is_valid():
		gazete_tween.kill()
		gazete_tween = null
	if gazete_buton_tween != null and gazete_buton_tween.is_valid():
		gazete_buton_tween.kill()
		gazete_buton_tween = null
	if el_fener_tween != null and el_fener_tween.is_valid():
		el_fener_tween.kill()
		el_fener_tween = null
	if gazete_yeniden_butonu != null and is_instance_valid(gazete_yeniden_butonu):
		gazete_yeniden_butonu.modulate.a = 0.0
		gazete_yeniden_butonu.disabled = true
		gazete_yeniden_butonu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_nefes_animasyonunu_durdur()
	for tween_oge in buton_tweenleri.values():
		var b_tween: Tween = tween_oge as Tween
		if b_tween != null and b_tween.is_valid():
			b_tween.kill()
	buton_tweenleri.clear()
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
