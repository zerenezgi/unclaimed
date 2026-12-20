extends Node3D

# Kamera kontrol scriptini yukle
const KameraKontrol = preload("res://kamera_kontrol.gd")

# Ses seviyeleri (dB cinsinden)
const yagmur_ses: float = -6.0
const muzik_ses: float = -27.0

# Masa lambasi modeli olcek carpani (1.0 = otomatik 0.5 birim yukseklik) ve masa konumu
const lamba_olcek: float = 1.0
const lamba_konum: Vector3 = Vector3(-0.75, 0.79, -1.25)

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
	"vardiya_baslik": "Vardiya Sonu",
	"ozet_baslangic": "Başlangıç borcu: ",
	"ozet_tazminat": "Yanlış teslim tazminatı: ",
	"ozet_odul": "Ödül: ",
	"ozet_gider": "Vardiya gideri: +300",
	"ozet_kalan": "Kalan borç: ",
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
}

# Oyun durum degiskenleri
var oyun_basladi: bool = false
var baslangic_borcu: int = 12000
var borc: int = 12000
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

# Normal ortam ve UV isik ayarlari
const dolgu_isik_normal: float = 1.6
const dolgu_isik_uv_orani: float = 0.30
const uv_mesafe_siniri: float = 0.12
var normal_ortam_rengi: Color = Color(0.09, 0.12, 0.22)
var normal_ortam_enerjisi: float = 0.35

# Sahne ve arayuz referanslari
var ortam_kaynagi: Environment
var uv_isigi: OmniLight3D
var uv_slotu: Button
var uv_halkasi: Panel
var bros_dugumu: StaticBody3D
var bros_carpismasi: CollisionShape3D
var muze_muhru_yazisi: Label3D
var ziyaretci_dugumu: Node3D
var kamera_dugumu: Camera3D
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
var salter_kolu: Node3D
var cekmece_dugumu: StaticBody3D
var uv_feneri_dugumu: StaticBody3D
var uv_feneri_carpismasi: CollisionShape3D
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
	# Oda, masa ve lamba ana_sahne.tscn icinde node olarak tanimlidir
	# Kalan sahne parcalarini sirayla olustur
	ortam_kur()
	lamba_modeli_kur()
	uv_isigi_kur()
	sesleri_kur()
	etkilesim_kubu_kur()
	bros_kur()
	telefon_kur()
	salter_kur()
	cekmece_kur()
	ziyaretci_kur()
	var arayuz := arayuz_kur()
	kamera_kur(arayuz)
	borc_ekranini_guncelle()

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


func ortam_kur() -> void:
	# Gece atmosferi icin koyu lacivert arka plan ve hafif ortam isigi ekle
	var dunya_ortami := WorldEnvironment.new()
	dunya_ortami.name = "DunyaOrtami"
	var ortam := Environment.new()
	ortam.background_mode = Environment.BG_COLOR
	ortam.background_color = Color(0.03, 0.05, 0.12)
	ortam.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ortam.ambient_light_color = normal_ortam_rengi
	ortam.ambient_light_energy = normal_ortam_enerjisi
	ortam_kaynagi = ortam
	dunya_ortami.environment = ortam
	add_child(dunya_ortami)


func lamba_modeli_kur() -> void:
	# Sahnede bulunan Lamba dugumunu al ve konumunu sabitten uygula
	var lamba_dugumu: Node3D = get_node_or_null("Lamba") as Node3D
	if lamba_dugumu == null:
		return
	lamba_dugumu.position = lamba_konum

	# Gercek masa lambasi GLB modelini yukle ve olustur
	var lamba_sahnesi: PackedScene = load("res://modeller/masalambasi.glb")
	if lamba_sahnesi == null:
		return
	var model: Node3D = lamba_sahnesi.instantiate() as Node3D
	if model == null:
		return
	model.name = "LambaModeli"
	lamba_dugumu.add_child(model)

	# Modelin AABB'sini hesaplayip yuksekligini yaklasik 0.5 birime olcekle
	var aabb := model_aabb_hesapla(model, Transform3D.IDENTITY)
	if aabb.size.y > 0.0001:
		var otomatik_olcek: float = 0.5 / aabb.size.y
		var son_olcek: float = otomatik_olcek * lamba_olcek
		model.scale = Vector3.ONE * son_olcek
		# Modeli X/Z ekseninde ortala ve tabanini masa yuzeyine (y = 0) oturt
		var merkez := aabb.get_center()
		model.position = Vector3(-merkez.x * son_olcek, -aabb.position.y * son_olcek, -merkez.z * son_olcek)

	# Model malzemesini sicak sari masa lambasi atmosferine gore yumusakca duzelt
	lamba_malzemesini_ayarla(model)

	# SpotLight3D'yi abajurun ic altina hizala ve masanin ortasina cevir (renk/aci/enerji ayni)
	var isik: SpotLight3D = lamba_dugumu.get_node_or_null("MasaLambasiIsigi") as SpotLight3D
	if isik != null:
		isik.position = Vector3(0.05, 0.36, 0.04)
		isik.look_at(Vector3(0.0, 0.79, -1.0), Vector3.UP)


func model_aabb_hesapla(dugum: Node, donusum: Transform3D) -> AABB:
	# Model icindeki tum MeshInstance3D'lerin birlesik yerel AABB sinirini hesapla
	var birlesik := AABB()
	var ilk_parca: bool = true
	for cocuk in dugum.get_children():
		var alt_donusum := donusum
		if cocuk is Node3D:
			alt_donusum = donusum * cocuk.transform
		if cocuk is MeshInstance3D and cocuk.mesh != null:
			var parca_aabb: AABB = alt_donusum * cocuk.mesh.get_aabb()
			if ilk_parca:
				birlesik = parca_aabb
				ilk_parca = false
			else:
				birlesik = birlesik.merge(parca_aabb)
		var alt_aabb := model_aabb_hesapla(cocuk, alt_donusum)
		if alt_aabb.size != Vector3.ZERO:
			if ilk_parca:
				birlesik = alt_aabb
				ilk_parca = false
			else:
				birlesik = birlesik.merge(alt_aabb)
	return birlesik


func lamba_malzemesini_ayarla(dugum: Node) -> void:
	# Lamba govdesi isigin onunu kesmesin ve sicak sari hafif parlasin
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			cocuk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if cocuk.mesh != null:
				for i in range(cocuk.mesh.get_surface_count()):
					var mevcut_malzeme: Material = cocuk.get_active_material(i)
					if mevcut_malzeme != null and mevcut_malzeme is BaseMaterial3D:
						var yeni_malzeme: BaseMaterial3D = mevcut_malzeme.duplicate() as BaseMaterial3D
						if yeni_malzeme != null:
							yeni_malzeme.roughness = clampf(yeni_malzeme.roughness, 0.35, 0.85)
							yeni_malzeme.emission_enabled = true
							yeni_malzeme.emission = Color(1.0, 0.78, 0.38)
							yeni_malzeme.emission_energy_multiplier = 0.22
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


func sesleri_kur() -> void:
	# Yeniden baslatmada seslerin ust uste binmemesi icin kokte tek bir SesYoneticisi tut
	var mevcut_ses: Node = get_tree().root.get_node_or_null("SesYoneticisi")
	if mevcut_ses != null:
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


func bros_kur() -> void:
	# Dolandirici gittikten sonra masaya gelecek bros (yassi pirinc silindir)
	bros_dugumu = StaticBody3D.new()
	bros_dugumu.name = "BrosNesnesi"
	bros_dugumu.position = Vector3(0.28, 0.805, -0.95)
	bros_dugumu.visible = false
	# "etkilesim" grubuna ekle
	bros_dugumu.add_to_group("etkilesim")

	# Carpisma sekli (gizliyken devre disi ki gorunmez brosa tiklanmasin)
	bros_carpismasi = CollisionShape3D.new()
	bros_carpismasi.name = "BrosCarpisma"
	var sekil := CylinderShape3D.new()
	sekil.radius = 0.065
	sekil.height = 0.03
	bros_carpismasi.shape = sekil
	bros_carpismasi.disabled = true
	bros_dugumu.add_child(bros_carpismasi)

	# Yassi pirinc renkli silindir model
	var gorunum := MeshInstance3D.new()
	gorunum.name = "BrosGorunumu"
	var silindir := CylinderMesh.new()
	silindir.top_radius = 0.065
	silindir.bottom_radius = 0.065
	silindir.height = 0.03
	gorunum.mesh = silindir
	var pirinc_malzeme := StandardMaterial3D.new()
	pirinc_malzeme.albedo_color = Color(0.82, 0.64, 0.26)
	pirinc_malzeme.metallic = 0.4
	pirinc_malzeme.roughness = 0.35
	gorunum.material_override = pirinc_malzeme
	bros_dugumu.add_child(gorunum)

	# Arka (-Y) yuzde yalnizca UV isigi yaklastiginda parlayan buyuk, kalin "MUZE MUHRU" yazisi
	muze_muhru_yazisi = Label3D.new()
	muze_muhru_yazisi.name = "MuzeMuhruYazisi"
	muze_muhru_yazisi.text = METINLER["muze_muhru"]
	var yazi_tipi := SystemFont.new()
	yazi_tipi.font_weight = 900
	muze_muhru_yazisi.font = yazi_tipi
	muze_muhru_yazisi.font_size = 64
	muze_muhru_yazisi.pixel_size = 0.00052
	muze_muhru_yazisi.autowrap_mode = TextServer.AUTOWRAP_WORD
	muze_muhru_yazisi.width = 230.0
	# Parlak beyazimsi mor UV rengi ve yuksek kontrastli koyu mor dis cizgi (basta gorunmez)
	muze_muhru_yazisi.modulate = Color(0.92, 0.75, 1.0, 0.0)
	muze_muhru_yazisi.outline_modulate = Color(0.32, 0.05, 0.65, 0.0)
	muze_muhru_yazisi.outline_size = 20
	muze_muhru_yazisi.shaded = false
	muze_muhru_yazisi.double_sided = false
	muze_muhru_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	muze_muhru_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	muze_muhru_yazisi.position = Vector3(0.0, -0.016, 0.0)
	muze_muhru_yazisi.rotation = Vector3(PI / 2.0, 0.0, 0.0)
	# UV kapaliyken hic gorunmesin
	muze_muhru_yazisi.visible = false
	bros_dugumu.add_child(muze_muhru_yazisi)

	add_child(bros_dugumu)


func telefon_kur() -> void:
	# Masada duran basit telefon (kucuk koyu kutu + ustte silindir ahize)
	var telefon := StaticBody3D.new()
	telefon.name = "TelefonNesnesi"
	telefon.position = Vector3(0.72, 0.79, -1.15)
	# Etkilesim ve telefon gruplarina ekle
	telefon.add_to_group("etkilesim")
	telefon.add_to_group("telefon")

	# Carpisma sekli
	var carpisma := CollisionShape3D.new()
	carpisma.name = "TelefonCarpisma"
	var sekil := BoxShape3D.new()
	sekil.size = Vector3(0.24, 0.17, 0.20)
	carpisma.shape = sekil
	carpisma.position = Vector3(0.0, 0.085, 0.0)
	telefon.add_child(carpisma)

	# Koyu telefon malzemesi
	var koyu_malzeme := StandardMaterial3D.new()
	koyu_malzeme.albedo_color = Color(0.11, 0.11, 0.13)

	# Telefon govdesi (kucuk kutu)
	var govde := MeshInstance3D.new()
	govde.name = "TelefonGovde"
	var kutu := BoxMesh.new()
	kutu.size = Vector3(0.22, 0.10, 0.18)
	govde.mesh = kutu
	govde.material_override = koyu_malzeme
	govde.position = Vector3(0.0, 0.05, 0.0)
	telefon.add_child(govde)

	# Telefon ahizesi (ustte yatay kucuk silindir)
	var ahize := MeshInstance3D.new()
	ahize.name = "TelefonAhize"
	var silindir := CylinderMesh.new()
	silindir.top_radius = 0.032
	silindir.bottom_radius = 0.032
	silindir.height = 0.24
	ahize.mesh = silindir
	ahize.material_override = koyu_malzeme
	ahize.position = Vector3(0.0, 0.125, 0.0)
	ahize.rotation = Vector3(0.0, 0.0, PI / 2.0)
	telefon.add_child(ahize)

	add_child(telefon)


func salter_kur() -> void:
	# Masanin yanindaki duvarda vardiya sonu salter kutusu (koyu gri kutu + kirmizi kol)
	var salter := StaticBody3D.new()
	salter.name = "SalterNesnesi"
	salter.position = Vector3(1.30, 1.28, -2.09)
	# Etkilesim ve salter gruplarina ekle
	salter.add_to_group("etkilesim")
	salter.add_to_group("salter")

	# Carpisma sekli
	var carpisma := CollisionShape3D.new()
	carpisma.name = "SalterCarpisma"
	var sekil := BoxShape3D.new()
	sekil.size = Vector3(0.24, 0.30, 0.18)
	carpisma.shape = sekil
	salter.add_child(carpisma)

	# Koyu gri salter kutusu
	var kutu_gorunum := MeshInstance3D.new()
	kutu_gorunum.name = "SalterKutu"
	var kutu_agi := BoxMesh.new()
	kutu_agi.size = Vector3(0.20, 0.26, 0.08)
	kutu_gorunum.mesh = kutu_agi
	var kutu_malzeme := StandardMaterial3D.new()
	kutu_malzeme.albedo_color = Color(0.22, 0.23, 0.25)
	kutu_gorunum.material_override = kutu_malzeme
	salter.add_child(kutu_gorunum)

	# Kirmizi kolun donus mentese noktasi (baslangicta yukari kalkik)
	salter_kolu = Node3D.new()
	salter_kolu.name = "SalterKolu"
	salter_kolu.position = Vector3(0.0, 0.0, 0.04)
	salter_kolu.rotation = Vector3(deg_to_rad(-35.0), 0.0, 0.0)
	salter.add_child(salter_kolu)

	# Kirmizi kol malzemesi (hafif gorunur olsun diye dusuk emisyonlu)
	var kol_malzeme := StandardMaterial3D.new()
	kol_malzeme.albedo_color = Color(0.85, 0.15, 0.15)
	kol_malzeme.emission_enabled = true
	kol_malzeme.emission = Color(0.12, 0.02, 0.02)

	# Salter kolu cubugu
	var kol_cubuk := MeshInstance3D.new()
	kol_cubuk.name = "KolCubuk"
	var cubuk_agi := BoxMesh.new()
	cubuk_agi.size = Vector3(0.03, 0.03, 0.12)
	kol_cubuk.mesh = cubuk_agi
	kol_cubuk.material_override = kol_malzeme
	kol_cubuk.position = Vector3(0.0, 0.0, 0.06)
	salter_kolu.add_child(kol_cubuk)

	# Salter kolu tutamaci
	var kol_tutamac := MeshInstance3D.new()
	kol_tutamac.name = "KolTutamac"
	var tutamac_agi := BoxMesh.new()
	tutamac_agi.size = Vector3(0.07, 0.035, 0.035)
	kol_tutamac.mesh = tutamac_agi
	kol_tutamac.material_override = kol_malzeme
	kol_tutamac.position = Vector3(0.0, 0.0, 0.115)
	salter_kolu.add_child(kol_tutamac)

	add_child(salter)


func cekmece_kur() -> void:
	# Masanin sol on yuzunde koyu ahsap acilir cekmece
	cekmece_dugumu = StaticBody3D.new()
	cekmece_dugumu.name = "CekmeceNesnesi"
	cekmece_dugumu.position = Vector3(-0.58, 0.61, cekmece_kapali_z)
	# Etkilesim ve cekmece gruplarina ekle
	cekmece_dugumu.add_to_group("etkilesim")
	cekmece_dugumu.add_to_group("cekmece")

	# Koyu ahsap ve pirinc tutamak malzemeleri
	var ahsap_malzeme := StandardMaterial3D.new()
	ahsap_malzeme.albedo_color = Color(0.24, 0.15, 0.09)
	var tutamak_malzeme := StandardMaterial3D.new()
	tutamak_malzeme.albedo_color = Color(0.65, 0.55, 0.30)

	# Cekmece parcalari icin kisa yardimci dizi: [ad, boyut, konum, malzeme]
	var parcalar: Array = [
		["CekmeceTaban", Vector3(0.54, 0.02, 0.50), Vector3(0.0, -0.07, 0.0), ahsap_malzeme],
		["CekmeceOn", Vector3(0.54, 0.16, 0.025), Vector3(0.0, 0.0, 0.24), ahsap_malzeme],
		["CekmeceArka", Vector3(0.54, 0.16, 0.02), Vector3(0.0, 0.0, -0.24), ahsap_malzeme],
		["CekmeceSol", Vector3(0.02, 0.16, 0.50), Vector3(-0.26, 0.0, 0.0), ahsap_malzeme],
		["CekmeceSag", Vector3(0.02, 0.16, 0.50), Vector3(0.26, 0.0, 0.0), ahsap_malzeme],
		["CekmeceTutamak", Vector3(0.14, 0.025, 0.03), Vector3(0.0, 0.01, 0.265), tutamak_malzeme],
	]
	for veri in parcalar:
		var parca := MeshInstance3D.new()
		parca.name = veri[0]
		var kutu := BoxMesh.new()
		kutu.size = veri[1]
		parca.mesh = kutu
		parca.material_override = veri[3]
		parca.position = veri[2]
		cekmece_dugumu.add_child(parca)

	# On yuz carpismasi (ust kisim acik kalir ki fener rahat hedeflensin)
	var on_carpisma := CollisionShape3D.new()
	on_carpisma.name = "CekmeceOnCarpisma"
	var on_sekil := BoxShape3D.new()
	on_sekil.size = Vector3(0.56, 0.18, 0.08)
	on_carpisma.shape = on_sekil
	on_carpisma.position = Vector3(0.0, 0.0, 0.25)
	cekmece_dugumu.add_child(on_carpisma)

	# Taban carpismasi
	var taban_carpisma := CollisionShape3D.new()
	taban_carpisma.name = "CekmeceTabanCarpisma"
	var taban_sekil := BoxShape3D.new()
	taban_sekil.size = Vector3(0.54, 0.03, 0.50)
	taban_carpisma.shape = taban_sekil
	taban_carpisma.position = Vector3(0.0, -0.07, 0.0)
	cekmece_dugumu.add_child(taban_carpisma)

	# Cekmece icindeki kucuk UV feneri nesnesi
	uv_feneri_dugumu = StaticBody3D.new()
	uv_feneri_dugumu.name = "UvFeneriNesnesi"
	uv_feneri_dugumu.position = Vector3(0.0, -0.02, 0.10)
	uv_feneri_dugumu.add_to_group("etkilesim")
	uv_feneri_dugumu.add_to_group("uv_feneri")

	# Fener carpismasi (sadece cekmece acikken ve alinmamisken etkin)
	uv_feneri_carpismasi = CollisionShape3D.new()
	uv_feneri_carpismasi.name = "FenerCarpisma"
	var fener_sekil := BoxShape3D.new()
	fener_sekil.size = Vector3(0.20, 0.08, 0.08)
	uv_feneri_carpismasi.shape = fener_sekil
	uv_feneri_carpismasi.disabled = true
	uv_feneri_dugumu.add_child(uv_feneri_carpismasi)

	# Fener govdesi (koyu mor-mavi kucuk silindir)
	var fener_govde := MeshInstance3D.new()
	fener_govde.name = "FenerGovdesi"
	var govde_silindir := CylinderMesh.new()
	govde_silindir.top_radius = 0.024
	govde_silindir.bottom_radius = 0.024
	govde_silindir.height = 0.16
	fener_govde.mesh = govde_silindir
	var govde_malzeme := StandardMaterial3D.new()
	govde_malzeme.albedo_color = Color(0.16, 0.10, 0.30)
	govde_malzeme.emission_enabled = true
	govde_malzeme.emission = Color(0.04, 0.02, 0.08)
	fener_govde.material_override = govde_malzeme
	fener_govde.rotation = Vector3(0.0, 0.0, PI / 2.0)
	uv_feneri_dugumu.add_child(fener_govde)

	# Fener ucu (parlak kucuk mor isik noktasi)
	var fener_ucu := MeshInstance3D.new()
	fener_ucu.name = "FenerUcu"
	var uc_kure := SphereMesh.new()
	uc_kure.radius = 0.022
	uc_kure.height = 0.044
	fener_ucu.mesh = uc_kure
	var uc_malzeme := StandardMaterial3D.new()
	uc_malzeme.albedo_color = Color(0.75, 0.30, 1.0)
	uc_malzeme.emission_enabled = true
	uc_malzeme.emission = Color(0.75, 0.30, 1.0)
	uc_malzeme.emission_energy_multiplier = 2.0
	fener_ucu.material_override = uc_malzeme
	fener_ucu.position = Vector3(0.082, 0.0, 0.0)
	uv_feneri_dugumu.add_child(fener_ucu)

	cekmece_dugumu.add_child(uv_feneri_dugumu)
	add_child(cekmece_dugumu)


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

	# Borc miktari yazisi
	borc_yazisi = Label.new()
	borc_yazisi.name = "BorcYazisi"
	borc_yazisi.text = "Borç: 12.000"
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

	return {
		"crosshair": nisan,
		"inceleme_arayuzu": inceleme_paneli,
		"kapat_butonu": kapat_butonu,
		"uv_slotu": uv_slotu,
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
	kamera.uv_slotu = arayuz["uv_slotu"]
	kamera.diyalog_paneli = diyalog_paneli
	# Inceleme modu, telefon ve salter sinyallerini bagla, kamera referansini sakla
	kamera.inceleme_basladi.connect(inceleme_baslayinca)
	kamera.inceleme_bitti.connect(inceleme_bitince)
	kamera.telefon_tiklandi.connect(telefon_tiklaninca)
	kamera.salter_tiklandi.connect(salter_tiklaninca)
	kamera.cekmece_tiklandi.connect(cekmece_tiklaninca)
	kamera.uv_feneri_tiklandi.connect(uv_feneri_tiklaninca)
	kamera_dugumu = kamera
	add_child(kamera)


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
	if kamera_dugumu != null and kamera_dugumu.inceleme_isigi != null:
		kamera_dugumu.inceleme_isigi.light_energy = dolgu_isik_normal * dolgu_isik_uv_orani if acik else dolgu_isik_normal
		kamera_dugumu.inceleme_isigi.light_color = Color(1.0, 0.96, 0.90)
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

	# Fare konumundan incelenen nesneye isin at
	var baslangic := kamera_dugumu.project_ray_origin(fare_konumu)
	var yon := kamera_dugumu.project_ray_normal(fare_konumu)
	var sorgu := PhysicsRayQueryParameters3D.create(baslangic, baslangic + yon * 2.0)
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
	# Karar panelini ac ve kamerayi kilitle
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

	# Secime gore borcu azalt ve sonuc mesajini ayarla
	if secim == "polis":
		borc_degistir(-1500)
		telefon_sonuc_yazisi.text = METINLER["polis_sonuc"]
	else:
		borc_degistir(-6000)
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

	# Vardiya bitisini baslat, kamerayi kilitle ve imleci gorunur yap
	vardiya_bitti = true
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(true)
	if diyalog_paneli != null:
		diyalog_paneli.visible = false
	if gorevli_notu_paneli != null:
		gorevli_notu_paneli.visible = false

	# Kirmizi salter kolunu asagi indir
	if salter_kolu != null:
		var kol_anim := create_tween()
		kol_anim.tween_property(salter_kolu, "rotation:x", deg_to_rad(45.0), 0.3)

	# Ekrani 1 saniyede siyaha soldur
	karartma_perdesi.color = Color(0.0, 0.0, 0.0, 0.0)
	karartma_perdesi.visible = true
	var karartma_anim := create_tween()
	karartma_anim.tween_property(karartma_perdesi, "color:a", 1.0, 1.0)
	await karartma_anim.finished

	# Vardiya giderini (+300) borca ekle ve ozet ekranini ac
	borc_degistir(300)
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
	# Ozet satirlarini hazirla ve paneli goster
	var odul: int = 1500 if karar == "polis" else 6000
	var satirlar: Array[String] = [
		METINLER["ozet_baslangic"] + borc_bicimlendir(baslangic_borcu),
		METINLER["ozet_tazminat"] + borc_bicimlendir(tazminat_toplami),
		METINLER["ozet_odul"] + borc_bicimlendir(odul),
		METINLER["ozet_gider"],
		METINLER["ozet_kalan"] + borc_bicimlendir(borc),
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
	ana_ekran.visible = false
	acilis_arka_plan.visible = true
	ihbarname_paneli.modulate = Color(1.0, 1.0, 1.0, 0.0)

	# 1 saniyede belirsin
	var acilis_anim := create_tween()
	acilis_anim.tween_property(ihbarname_paneli, "modulate:a", 1.0, 1.0)
	await acilis_anim.finished

	# 4 saniye ekranda kalsin
	await get_tree().create_timer(4.0).timeout

	# 1 saniyede siyaha solsun
	var kapanis_anim := create_tween()
	kapanis_anim.tween_property(ihbarname_paneli, "modulate:a", 0.0, 1.0)
	await kapanis_anim.finished

	# Acilis ekranini kapat ve oyunu baslat
	acilis_arka_plan.visible = false
	oyunu_baslat()


func oyunu_baslat() -> void:
	# Oyunu aktif hale getir, borc sayacini ve gorevli notunu goster, imleci yakala
	oyun_basladi = true
	if borc_paneli != null:
		borc_paneli.visible = true
	borc_ekranini_guncelle()
	if kamera_dugumu != null:
		kamera_dugumu.kilitle(false)
	ust_not_goster(METINLER["gorevli_notu"], 5.0)


func oyunu_yeniden_baslat() -> void:
	# Ana ekran ve ihbarnameyi atlayip dogrudan oyuna donmek icin isaret birak
	get_tree().root.set_meta("ana_ekrani_atla", true)
	# Sahneyi yeniden yukleyerek tum degiskenleri sifirla (sesler tek kopya devam eder)
	get_tree().reload_current_scene()


func ziyaretciyi_gecikmeli_getir() -> void:
	# 2 saniye bekle ve ilk ziyaretciyi pencere disinda goster
	await get_tree().create_timer(2.0).timeout
	ziyaretci_aktif = true
	karar_verildi = false
	ziyaretci_dugumu.visible = true
	konusan_adi.text = METINLER["ziyaretci_adi"]
	diyalog_metni.text = METINLER["ziyaretci_ilk_soz"]
	diyalog_buton_kutusu.visible = true
	# Inceleme modundaysa paneli gizli tut, cikinca pencere moduna gecilecek
	if kamera_dugumu != null and kamera_dugumu.inceleme_modu:
		diyalog_paneli.visible = false
	else:
		diyalog_paneli.visible = true
		if kamera_dugumu != null:
			kamera_dugumu.pencere_moduna_gec()


func ziyaretciyi_sorgula() -> void:
	# Sorgula butonu: ziyaretcinin ikinci sozunu goster
	if not ziyaretci_aktif or karar_verildi:
		return
	diyalog_metni.text = METINLER["ziyaretci_ikinci_soz"]


func esyayi_ver() -> void:
	# Esyayi Ver butonu: yanlis teslim, tazminat ve borc 500 artar
	if not ziyaretci_aktif or karar_verildi:
		return
	karar_verildi = true
	tazminat_toplami += 500
	borc_degistir(500)
	sonuc_goster(METINLER["yanlis_teslim"])


func ziyaretciyi_reddet() -> void:
	# Reddet butonu: dogru karar, borc degismez
	if not ziyaretci_aktif or karar_verildi:
		return
	karar_verildi = true
	sonuc_goster(METINLER["dogru_red"])


func sonuc_goster(mesaj: String) -> void:
	# Karar mesajini gosterirken sahne tiklamalarini ve vurguyu kapat
	if kamera_dugumu != null:
		kamera_dugumu.pencere_etkilesimi_acik = false
		kamera_dugumu.vurguyu_temizle()
	konusan_adi.text = METINLER["sonuc_baslik"]
	diyalog_metni.text = mesaj
	diyalog_buton_kutusu.visible = false
	# 2 saniye sonra ziyaretciyi ve paneli gizle, kamerayi serbest bakinmaya dondur
	await get_tree().create_timer(2.0).timeout
	ziyaretci_aktif = false
	ziyaretci_dugumu.visible = false
	diyalog_paneli.visible = false
	if kamera_dugumu != null:
		await kamera_dugumu.pencere_modundan_cik()
	# Ziyaretci gittikten 2 saniye sonra brosu masaya getir
	bros_gecikmeli_getir()
