extends Camera3D

# Inceleme modunun basladigini ve bittigini bildiren sinyaller
signal inceleme_basladi
signal inceleme_bitti
signal telefon_tiklandi
signal salter_tiklandi
signal cekmece_tiklandi
signal uv_feneri_tiklandi
signal radyo_tiklandi

# Hareket ve etkilesim sabitleri (kolay ayar icin en ustte)
const hareket_hizi: float = 1.6
const tus_ileri: Key = KEY_W
const tus_geri: Key = KEY_S
const tus_sol: Key = KEY_A
const tus_sag: Key = KEY_D
const isin_mesafesi: float = 2.6
const sandalye_gecis_suresi: float = 0.6
const pencere_gecis_suresi: float = 0.8
const goz_yuksekligi: float = 1.35

# Inceleme isik sabitleri (parlama yapmayan sicak beyaz iki zayif isik)
const inceleme_ana_enerji: float = 0.42
const inceleme_ana_konum: Vector3 = Vector3(0.42, 0.38, -0.18)
const inceleme_ana_renk: Color = Color(1.0, 0.94, 0.84)
const inceleme_ana_menzil: float = 1.8
const inceleme_dolgu_enerji: float = 0.16
const inceleme_dolgu_konum: Vector3 = Vector3(-0.45, -0.12, -0.22)
const inceleme_dolgu_renk: Color = Color(1.0, 0.95, 0.88)
const inceleme_dolgu_menzil: float = 1.8
# Metalik yuzeylerde (ozellikle bros) parlama gezdiren capraz ust parilti isigi
const inceleme_parilti_enerji: float = 0.65
const inceleme_parilti_konum: Vector3 = Vector3(-0.28, 0.34, -0.16)
const inceleme_parilti_renk: Color = Color(1.0, 0.96, 0.88)
const inceleme_parilti_menzil: float = 1.6

# Pencere modu dis cizgi (outline) ve hover parlama sabitleri
const outline_kalinlik: float = 0.0035
const outline_hover_kalinlik: float = 0.0045
const outline_rengi: Color = Color(1.0, 0.86, 0.25, 1.0)
const hover_dolgu_rengi: Color = Color(1.0, 0.93, 0.55, 0.34)
const fare_tolerans_piksel: float = 10.0

# Fare donus hassasiyeti
var hassasiyet: float = 0.0025
# Inceleme sirasinda nesne dondurme hassasiyeti
var dondurme_hassasiyeti: float = 0.01
# Yatay ve dikey bakis acilari (radyan)
var yatay_aci: float = 0.0
var dikey_aci: float = 0.0
# Imlecin yakali olup olmadigini tutar
var imlec_yakali: bool = true
# Telefon karar paneli veya menuler acikken tum kamera ve hareketi kilitler
var kilitli: bool = false

# Oyuncu govdesi ve baslangic sandalye noktasi referanslari
var oyuncu_govdesi: CharacterBody3D
var sandalye_noktasi: Marker3D

# Pencere modu durum degiskenleri
var pencere_modu: bool = false
var pencere_etkilesimi_acik: bool = false
var kamera_geciste: bool = false
var eski_kamera_konumu: Vector3
var eski_yatay_aci: float = 0.0
var eski_dikey_aci: float = 0.0
var diyalog_paneli: Control
# Pencere modunda sari outline gosterilecek masa ustu esyalari ve shader kaynaklari
var pencere_esyalari: Array = []
var outline_shader: Shader
var hover_dolgu_shader: Shader
var pencere_overlay_kayitlari: Dictionary = {}
var gecici_hover_kayitlari: Array = []
# Fare uzerine gelince vurgulanan nesne
var vurgulu_nesne: Node3D

# Inceleme modu durum degiskenleri
var inceleme_modu: bool = false
var surukleniyor: bool = false
var incelenen_nesne: Node3D
var eski_ebeveyn: Node
var eski_donusum: Transform3D
# Nesnenin kameranin onunde duracagi nokta ve iki zayif isik
var inceleme_noktasi: Node3D
var inceleme_isigi: OmniLight3D
var inceleme_dolgu_isigi: OmniLight3D
var inceleme_parilti_isigi: OmniLight3D

# Crosshair alt etiketleri ve radyo acik/kapali durumu
var radyo_acik: bool = true
var nisan_etiketleri: Dictionary = {}

# Kamera altindaki RayCast3D ve ekrandaki arayuz referanslari
var isin: RayCast3D
var crosshair: Control
var inceleme_arayuzu: Control
var kapat_butonu: Button
var uv_slotu: Button


func _ready() -> void:
	# Bu kamerayi aktif kamera olarak ayarla ve yakin duzlemi ayarla
	current = true
	near = 0.05
	# Donus sirasini YXZ yaparak eksen kaymasini onle
	rotation_order = EULER_ORDER_YXZ

	# Ust dugum CharacterBody3D oyuncu govdesidir
	oyuncu_govdesi = get_parent() as CharacterBody3D

	# Kameranin altina ileri bakan bir RayCast3D ekle (katman 1 engel + katman 2 etkilesim)
	isin = RayCast3D.new()
	isin.name = "BakmaIsini"
	isin.target_position = Vector3(0.0, 0.0, -isin_mesafesi)
	isin.collision_mask = 3
	isin.enabled = true
	if oyuncu_govdesi != null:
		isin.add_exception(oyuncu_govdesi)
	add_child(isin)

	# Inceleme modunda nesnenin duracagi kamera onu noktasi
	inceleme_noktasi = Node3D.new()
	inceleme_noktasi.name = "IncelemeNoktasi"
	inceleme_noktasi.position = Vector3(0.0, 0.0, -0.35)
	add_child(inceleme_noktasi)

	# Inceleme sirasinda nesneyi hafif yukari ve sag yandan aydinlatan ana isik
	inceleme_isigi = OmniLight3D.new()
	inceleme_isigi.name = "IncelemeAnaIsigi"
	inceleme_isigi.position = inceleme_ana_konum
	inceleme_isigi.light_color = inceleme_ana_renk
	inceleme_isigi.light_energy = inceleme_ana_enerji
	inceleme_isigi.light_specular = 1.0
	inceleme_isigi.omni_range = inceleme_ana_menzil
	inceleme_isigi.visible = false
	add_child(inceleme_isigi)

	# Ters taraftan golgeleri yumusatan cok zayif dolgu isigi
	inceleme_dolgu_isigi = OmniLight3D.new()
	inceleme_dolgu_isigi.name = "IncelemeDolguIsigi"
	inceleme_dolgu_isigi.position = inceleme_dolgu_konum
	inceleme_dolgu_isigi.light_color = inceleme_dolgu_renk
	inceleme_dolgu_isigi.light_energy = inceleme_dolgu_enerji
	inceleme_dolgu_isigi.omni_range = inceleme_dolgu_menzil
	inceleme_dolgu_isigi.visible = false
	add_child(inceleme_dolgu_isigi)

	# Nesne donduruldukce net metalik pariltilar gezdiren capraz ust isik
	inceleme_parilti_isigi = OmniLight3D.new()
	inceleme_parilti_isigi.name = "IncelemePariltiIsigi"
	inceleme_parilti_isigi.position = inceleme_parilti_konum
	inceleme_parilti_isigi.light_color = inceleme_parilti_renk
	inceleme_parilti_isigi.light_energy = inceleme_parilti_enerji
	inceleme_parilti_isigi.light_specular = 1.0
	inceleme_parilti_isigi.omni_range = inceleme_parilti_menzil
	inceleme_parilti_isigi.visible = false
	add_child(inceleme_parilti_isigi)

	# Pencere modu dis cizgi ve hover shader kaynaklarini kodla olustur
	shaderlari_hazirla()

	# Kapatma butonuna tiklaninca inceleme modundan cik
	if kapat_butonu != null and not kapat_butonu.pressed.is_connected(inceleme_bitir):
		kapat_butonu.pressed.connect(inceleme_bitir)

	# Oyun basladiginda fare imlecini yakala
	imlec_ayarla(true)


func shaderlari_hazirla() -> void:
	# Inverted hull dis cizgi shader'i (dunya olcegini telafi ederek esit kalinlik verir)
	outline_shader = Shader.new()
	outline_shader.code = """
shader_type spatial;
render_mode cull_front, unshaded, depth_draw_opaque;
uniform float kalinlik = 0.0035;
uniform vec4 cizgi_rengi : source_color = vec4(1.0, 0.86, 0.25, 1.0);
void vertex() {
	vec3 olcek = vec3(
		length(MODEL_MATRIX[0].xyz),
		length(MODEL_MATRIX[1].xyz),
		length(MODEL_MATRIX[2].xyz)
	);
	VERTEX += NORMAL * (kalinlik / max(olcek, vec3(0.0001)));
}
void fragment() {
	ALBEDO = cizgi_rengi.rgb;
}
"""

	# Fare uzerindeyken acik sari hafif parlama dolgusu veren shader
	hover_dolgu_shader = Shader.new()
	hover_dolgu_shader.code = """
shader_type spatial;
render_mode cull_back, unshaded, blend_mix, depth_draw_never;
uniform vec4 dolgu_rengi : source_color = vec4(1.0, 0.93, 0.55, 0.34);
uniform float doluluk = 0.0;
void fragment() {
	if (doluluk <= 0.01) {
		discard;
	}
	ALBEDO = dolgu_rengi.rgb;
	ALPHA = dolgu_rengi.a * doluluk;
}
"""


func inceleme_isik_orani_ayarla(oran: float) -> void:
	# UV acilinca inceleme isiklarini orantisal olarak kis, kapaninca normale dondur
	if inceleme_isigi != null:
		inceleme_isigi.light_energy = inceleme_ana_enerji * oran
		inceleme_isigi.light_color = inceleme_ana_renk
	if inceleme_dolgu_isigi != null:
		inceleme_dolgu_isigi.light_energy = inceleme_dolgu_enerji * oran
		inceleme_dolgu_isigi.light_color = inceleme_dolgu_renk
	if inceleme_parilti_isigi != null:
		inceleme_parilti_isigi.light_energy = inceleme_parilti_enerji * oran
		inceleme_parilti_isigi.light_color = inceleme_parilti_renk


func baslangic_konumuna_yerlestir() -> void:
	# Oyuncuyu SandalyeNoktasi konumuna ve bakis yonune yerlestir
	var hedef_yatay: float = 0.0
	if sandalye_noktasi != null:
		hedef_yatay = sandalye_noktasi.rotation.y
		if oyuncu_govdesi != null:
			oyuncu_govdesi.position = Vector3(sandalye_noktasi.position.x, 0.0, sandalye_noktasi.position.z)
			oyuncu_govdesi.rotation = Vector3(0.0, hedef_yatay, 0.0)
			oyuncu_govdesi.velocity = Vector3.ZERO
	yatay_aci = hedef_yatay
	dikey_aci = 0.0
	position = Vector3(0.0, goz_yuksekligi, 0.0)
	rotation = Vector3.ZERO if oyuncu_govdesi != null else Vector3(0.0, hedef_yatay, 0.0)


func imlec_ayarla(yakala: bool) -> void:
	# Fare modunu CAPTURED veya VISIBLE olarak guncelle
	imlec_yakali = yakala
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if yakala else Input.MOUSE_MODE_VISIBLE)


func kilitle(durum: bool) -> void:
	# Telefon karar paneli acikken kamerayi kilitle ve imleci goster
	kilitli = durum
	if durum:
		if crosshair != null:
			crosshair.visible = false
			if crosshair.has_method("durum_ayarla"):
				crosshair.call("durum_ayarla", "", "")
		imlec_ayarla(false)
	else:
		if crosshair != null:
			crosshair.visible = true
		imlec_ayarla(true)


func pencere_moduna_gec() -> void:
	# Pencere modunu ac, crosshair'i gizle ve imleci gorunur yap
	pencere_modu = true
	pencere_etkilesimi_acik = false
	kamera_geciste = true
	if oyuncu_govdesi != null:
		oyuncu_govdesi.velocity = Vector3.ZERO
	if crosshair != null:
		crosshair.visible = false
		if crosshair.has_method("durum_ayarla"):
			crosshair.call("durum_ayarla", "", "")
	imlec_ayarla(false)

	# Hedef sandalye konumunu ve acisini oku
	var hedef_konum: Vector3 = Vector3(0.0, 0.0, 0.15)
	var hedef_yatay: float = 0.0
	if sandalye_noktasi != null:
		hedef_konum = Vector3(sandalye_noktasi.position.x, 0.0, sandalye_noktasi.position.z)
		hedef_yatay = sandalye_noktasi.rotation.y

	# 1. asama: 0.6 saniyede oyuncuyu SandalyeNoktasi'na yurut ve pencereye cevir
	if oyuncu_govdesi != null:
		var mevcut_yatay: float = wrapf(oyuncu_govdesi.rotation.y, -PI, PI)
		oyuncu_govdesi.rotation.y = mevcut_yatay
		var en_kisa_hedef: float = mevcut_yatay + wrapf(hedef_yatay - mevcut_yatay, -PI, PI)

		var donus_gecisi: Tween = create_tween()
		donus_gecisi.set_parallel(true)
		donus_gecisi.set_trans(Tween.TRANS_SINE)
		donus_gecisi.set_ease(Tween.EASE_IN_OUT)
		donus_gecisi.tween_property(oyuncu_govdesi, "position", hedef_konum, sandalye_gecis_suresi)
		donus_gecisi.tween_property(oyuncu_govdesi, "rotation:y", en_kisa_hedef, sandalye_gecis_suresi)
		donus_gecisi.tween_property(self, "position", Vector3(0.0, goz_yuksekligi, 0.0), sandalye_gecis_suresi)
		donus_gecisi.tween_property(self, "rotation", Vector3.ZERO, sandalye_gecis_suresi)
		await donus_gecisi.finished
		yatay_aci = hedef_yatay
		dikey_aci = 0.0

	# 2. asama: 0.8 saniyede pencereye dogru hafif one ve asagi egik konuma gec
	eski_kamera_konumu = position
	eski_yatay_aci = hedef_yatay
	eski_dikey_aci = 0.0
	var gecis: Tween = create_tween()
	gecis.set_parallel(true)
	gecis.set_trans(Tween.TRANS_SINE)
	gecis.set_ease(Tween.EASE_IN_OUT)
	gecis.tween_property(self, "position", Vector3(0.0, goz_yuksekligi + 0.03, -0.20), pencere_gecis_suresi)
	gecis.tween_property(self, "rotation", Vector3(deg_to_rad(-14.0), 0.0, 0.0), pencere_gecis_suresi)
	await gecis.finished
	kamera_geciste = false
	pencere_etkilesimi_acik = true
	# Pencere moduna girince masa ustu esyalarinda sari outline goster
	pencere_cizgilerini_ayarla(true)


func pencere_modundan_cik() -> void:
	# Vurguyu ve dis cizgileri temizle, geri donus gecisini baslat
	vurguyu_temizle()
	pencere_cizgilerini_ayarla(false)
	pencere_etkilesimi_acik = false
	kamera_geciste = true

	# 0.8 saniyede kamerayi SandalyeNoktasi goz konumuna ve duz aciya dondur
	var gecis: Tween = create_tween()
	gecis.set_parallel(true)
	gecis.set_trans(Tween.TRANS_SINE)
	gecis.set_ease(Tween.EASE_IN_OUT)
	gecis.tween_property(self, "position", Vector3(0.0, goz_yuksekligi, 0.0), pencere_gecis_suresi)
	gecis.tween_property(self, "rotation", Vector3.ZERO, pencere_gecis_suresi)
	await gecis.finished

	# Acilari guncelle; oyuncu SandalyeNoktasi'nda kalir ve WASD tekrar acilir
	yatay_aci = sandalye_noktasi.rotation.y if sandalye_noktasi != null else 0.0
	dikey_aci = 0.0
	pencere_modu = false
	kamera_geciste = false
	if crosshair != null:
		crosshair.visible = true
	imlec_ayarla(true)


func tek_isin_nesne_bul(ekran_noktasi: Vector2) -> Node3D:
	# Tek bir ekran noktasindan 3D dunyaya isin at ve uygun "etkilesim" nesnesini dondur
	var baslangic: Vector3 = project_ray_origin(ekran_noktasi)
	var yon: Vector3 = project_ray_normal(ekran_noktasi)
	var sorgu: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(baslangic, baslangic + yon * 6.0)
	sorgu.collision_mask = 3
	var sonuc: Dictionary = get_world_3d().direct_space_state.intersect_ray(sorgu)
	if sonuc.is_empty():
		return null
	var hedef: Object = sonuc.get("collider")
	# Pencere modunda cekmece, UV feneri ve radyo tiklanamasin
	if hedef is Node3D and hedef.is_in_group("etkilesim") and not hedef.is_in_group("cekmece") and not hedef.is_in_group("uv_feneri") and not hedef.is_in_group("radyo"):
		return hedef as Node3D
	return null


func fareyle_nesne_bul(fare_konumu: Vector2) -> Node3D:
	# Once tam fare noktasini dene, iskalarsa kucuk piksel toleransiyla komsu noktalari kontrol et
	var dogrudan: Node3D = tek_isin_nesne_bul(fare_konumu)
	if dogrudan != null:
		return dogrudan
	var sapmalar: Array[Vector2] = [
		Vector2(fare_tolerans_piksel, 0.0),
		Vector2(-fare_tolerans_piksel, 0.0),
		Vector2(0.0, fare_tolerans_piksel),
		Vector2(0.0, -fare_tolerans_piksel),
	]
	for sapma in sapmalar:
		var bulunan: Node3D = tek_isin_nesne_bul(fare_konumu + sapma)
		if bulunan != null:
			return bulunan
	return null


func meshleri_topla(dugum: Node, liste: Array[MeshInstance3D]) -> void:
	# Dugum bossa hata vermeden cik
	if dugum == null:
		return
	# Alt agactaki tum MeshInstance3D dugumlerini guvenli sekilde topla (seffaf muhur haric)
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D and cocuk.name != "MuzeMuhruQuad":
			var mesh_dugumu: MeshInstance3D = cocuk as MeshInstance3D
			liste.append(mesh_dugumu)
		meshleri_topla(cocuk, liste)


func pencere_cizgilerini_ayarla(acik: bool) -> void:
	# Once mevcut tum dis cizgi overlay'lerini kaldir
	for anahtar in pencere_overlay_kayitlari.keys():
		var kayit: Dictionary = pencere_overlay_kayitlari[anahtar]
		var mesh_listesi: Array = kayit.get("meshler", [])
		for oge in mesh_listesi:
			var mesh_dugumu: MeshInstance3D = oge as MeshInstance3D
			if mesh_dugumu != null and is_instance_valid(mesh_dugumu):
				mesh_dugumu.material_overlay = null
	pencere_overlay_kayitlari.clear()

	if not acik or outline_shader == null or hover_dolgu_shader == null:
		return

	# Sadece pencere modunda ve gorunur masa ustu esyalarina sari outline + hover dolgu overlay ekle
	for oge in pencere_esyalari:
		var nesne: Node3D = oge as Node3D
		if nesne == null or not is_instance_valid(nesne) or not nesne.visible:
			continue
		var mesh_listesi: Array[MeshInstance3D] = []
		meshleri_topla(nesne, mesh_listesi)
		if mesh_listesi.is_empty():
			continue

		var outline_malzeme: ShaderMaterial = ShaderMaterial.new()
		outline_malzeme.shader = outline_shader
		outline_malzeme.set_shader_parameter("kalinlik", outline_kalinlik)
		outline_malzeme.set_shader_parameter("cizgi_rengi", outline_rengi)

		var dolgu_malzeme: ShaderMaterial = ShaderMaterial.new()
		dolgu_malzeme.shader = hover_dolgu_shader
		dolgu_malzeme.set_shader_parameter("dolgu_rengi", hover_dolgu_rengi)
		dolgu_malzeme.set_shader_parameter("doluluk", 0.0)
		outline_malzeme.next_pass = dolgu_malzeme

		for mesh_dugumu in mesh_listesi:
			mesh_dugumu.material_overlay = outline_malzeme

		pencere_overlay_kayitlari[nesne.get_instance_id()] = {
			"outline": outline_malzeme,
			"dolgu": dolgu_malzeme,
			"meshler": mesh_listesi,
		}


func vurguyu_temizle() -> void:
	# Kalici dis cizgisi olan esyalarda sadece hover dolgusunu ve kalinligi normale dondur
	if vurgulu_nesne != null and is_instance_valid(vurgulu_nesne):
		var kimlik: int = vurgulu_nesne.get_instance_id()
		if pencere_overlay_kayitlari.has(kimlik):
			var kayit: Dictionary = pencere_overlay_kayitlari[kimlik]
			var outline_malzeme: ShaderMaterial = kayit.get("outline") as ShaderMaterial
			var dolgu_malzeme: ShaderMaterial = kayit.get("dolgu") as ShaderMaterial
			if outline_malzeme != null:
				outline_malzeme.set_shader_parameter("kalinlik", outline_kalinlik)
			if dolgu_malzeme != null:
				dolgu_malzeme.set_shader_parameter("doluluk", 0.0)

	# Dis cizgisiz nesnelere eklenen gecici hover overlay'lerini temizle
	for kayit_oge in gecici_hover_kayitlari:
		if not (kayit_oge is Dictionary):
			continue
		var kayit_sozluk: Dictionary = kayit_oge as Dictionary
		var mesh_dugumu: MeshInstance3D = kayit_sozluk.get("mesh") as MeshInstance3D
		var eski_overlay: Material = kayit_sozluk.get("eski_overlay") as Material
		if mesh_dugumu != null and is_instance_valid(mesh_dugumu):
			mesh_dugumu.material_overlay = eski_overlay
	gecici_hover_kayitlari.clear()
	vurgulu_nesne = null


func vurgu_guncelle(nesne: Node3D) -> void:
	# Ayni nesne uzerindeysek tekrar islem yapma
	if nesne == vurgulu_nesne:
		return
	vurguyu_temizle()
	if nesne == null:
		return
	vurgulu_nesne = nesne

	# Pencere esyasindaysa mevcut shader overlay uzerinde sari dolguyu ac ve cizgiyi hafif kalinlastir
	var kimlik: int = nesne.get_instance_id()
	if pencere_overlay_kayitlari.has(kimlik):
		var kayit: Dictionary = pencere_overlay_kayitlari[kimlik]
		var outline_malzeme: ShaderMaterial = kayit.get("outline") as ShaderMaterial
		var dolgu_malzeme: ShaderMaterial = kayit.get("dolgu") as ShaderMaterial
		if outline_malzeme != null:
			outline_malzeme.set_shader_parameter("kalinlik", outline_hover_kalinlik)
		if dolgu_malzeme != null:
			dolgu_malzeme.set_shader_parameter("doluluk", 1.0)
		return

	# Diger etkilesimli nesneler (orn. Telefon/Salter) icin gecici hafif sari parlama dolgusu uygula
	if hover_dolgu_shader == null:
		return
	var mesh_listesi: Array[MeshInstance3D] = []
	meshleri_topla(nesne, mesh_listesi)
	var gecici_malzeme: ShaderMaterial = ShaderMaterial.new()
	gecici_malzeme.shader = hover_dolgu_shader
	gecici_malzeme.set_shader_parameter("dolgu_rengi", hover_dolgu_rengi)
	gecici_malzeme.set_shader_parameter("doluluk", 0.85)
	for mesh_dugumu in mesh_listesi:
		gecici_hover_kayitlari.append({
			"mesh": mesh_dugumu,
			"eski_overlay": mesh_dugumu.material_overlay,
		})
		mesh_dugumu.material_overlay = gecici_malzeme


func inceleme_baslat(nesne: Node3D) -> void:
	# Nesne veya ebeveyni bossa incelemeye girme
	if nesne == null:
		return
	var kaynak_ebeveyn: Node = nesne.get_parent()
	if kaynak_ebeveyn == null:
		return
	# Incelemeye girmeden once fare vurgusunu ve pencere dis cizgilerini kapat
	vurguyu_temizle()
	pencere_cizgilerini_ayarla(false)
	# Incelenen nesne ve tum alt mesh'lerindeki material_overlay katmanini kesin temizle
	var temizlenecek_meshler: Array[MeshInstance3D] = []
	meshleri_topla(nesne, temizlenecek_meshler)
	for mesh_dugumu in temizlenecek_meshler:
		if mesh_dugumu != null and is_instance_valid(mesh_dugumu):
			mesh_dugumu.material_overlay = null
	# Nesnenin eski yerini ve ebeveynini sakla
	incelenen_nesne = nesne
	eski_ebeveyn = kaynak_ebeveyn
	eski_donusum = nesne.transform

	# Nesneyi kameranin onundeki inceleme noktasina tasi
	eski_ebeveyn.remove_child(nesne)
	inceleme_noktasi.add_child(nesne)
	nesne.position = Vector3.ZERO
	nesne.rotation = Vector3.ZERO

	# Inceleme modunu, isiklari ve inceleme arayuzunu ac, crosshair'i gizle
	inceleme_modu = true
	surukleniyor = false
	inceleme_isigi.visible = true
	if inceleme_dolgu_isigi != null:
		inceleme_dolgu_isigi.visible = true
	if inceleme_parilti_isigi != null:
		inceleme_parilti_isigi.visible = true
	if inceleme_arayuzu != null:
		inceleme_arayuzu.visible = true
	if crosshair != null:
		crosshair.visible = false
		if crosshair.has_method("durum_ayarla"):
			crosshair.call("durum_ayarla", "", "")
	imlec_ayarla(false)
	# Inceleme modunun basladigini bildir
	inceleme_basladi.emit()


func inceleme_bitir() -> void:
	# Nesneyi eski ebeveynine ve eski konumuna geri koy
	if incelenen_nesne != null and eski_ebeveyn != null:
		inceleme_noktasi.remove_child(incelenen_nesne)
		eski_ebeveyn.add_child(incelenen_nesne)
		incelenen_nesne.transform = eski_donusum

	# Inceleme degiskenlerini sifirla, isiklari ve inceleme arayuzunu kapat
	incelenen_nesne = null
	eski_ebeveyn = null
	inceleme_modu = false
	surukleniyor = false
	inceleme_isigi.visible = false
	if inceleme_dolgu_isigi != null:
		inceleme_dolgu_isigi.visible = false
	if inceleme_parilti_isigi != null:
		inceleme_parilti_isigi.visible = false
	if inceleme_arayuzu != null:
		inceleme_arayuzu.visible = false

	# Pencere modundaysak X ile cikinca pencere moduna don ve dis cizgileri tekrar ac
	if pencere_modu:
		if crosshair != null:
			crosshair.visible = false
		imlec_ayarla(false)
		if pencere_etkilesimi_acik:
			pencere_cizgilerini_ayarla(true)
	else:
		if crosshair != null:
			crosshair.visible = true
		imlec_ayarla(true)
	# Inceleme modunun bittigini bildir
	inceleme_bitti.emit()


func _input(olay: InputEvent) -> void:
	# Karar paneli acikken veya kamera gecis animasyonundayken islem yapma
	if kilitli or kamera_geciste:
		return

	# Inceleme modundaysa bakinma yerine sadece nesne dondurmeyi isle (cikis sadece X butonuyla)
	if inceleme_modu:
		# Sol tik basili tutuldugunda surukleme durumunu guncelle
		if olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
			# Kapatma butonuna veya UV slotuna tiklandiysa nesne suruklemeyi baslatma
			if olay.pressed and ((kapat_butonu != null and kapat_butonu.visible and kapat_butonu.get_global_rect().has_point(olay.position)) or (uv_slotu != null and uv_slotu.visible and uv_slotu.get_global_rect().has_point(olay.position))):
				return
			surukleniyor = olay.pressed
			return

		# Sol tik ile suruklerken nesneyi yatay ve dikey dondur
		if olay is InputEventMouseMotion and surukleniyor and incelenen_nesne != null:
			incelenen_nesne.rotate(Vector3.UP, olay.relative.x * dondurme_hassasiyeti)
			incelenen_nesne.rotate(Vector3.RIGHT, olay.relative.y * dondurme_hassasiyeti)
			incelenen_nesne.basis = incelenen_nesne.basis.orthonormalized()
		return

	# Pencere modundaysa serbest bakinma yerine fareyle nesne secimi ve vurgu calisir
	if pencere_modu:
		if not pencere_etkilesimi_acik:
			return
		# Fare diyalog paneli uzerindeyse sahneye isin atma
		if olay is InputEventMouse and diyalog_paneli != null and diyalog_paneli.visible and diyalog_paneli.get_global_rect().has_point(olay.position):
			if olay is InputEventMouseMotion:
				vurguyu_temizle()
			return
		# Fare hareket ettikce uzerindeki etkilesimli nesneyi vurgula
		if olay is InputEventMouseMotion:
			vurgu_guncelle(fareyle_nesne_bul(olay.position))
			return
		# Sol tik ile fare altindaki etkilesimli nesneye tikla
		if olay is InputEventMouseButton and olay.pressed and olay.button_index == MOUSE_BUTTON_LEFT:
			var hedef: Node3D = fareyle_nesne_bul(olay.position)
			if hedef != null:
				if hedef.is_in_group("telefon"):
					telefon_tiklandi.emit()
				elif hedef.is_in_group("salter"):
					salter_tiklandi.emit()
				else:
					inceleme_baslat(hedef)
			return
		return

	# ESC tusuna basildiginda imleci serbest birak veya tekrar yakala
	if olay is InputEventKey and olay.pressed and not olay.echo and olay.keycode == KEY_ESCAPE:
		imlec_ayarla(not imlec_yakali)
		return

	# Sol tik kontrolu: imlec serbestse yakala, yakaliysa etkilesim nesnesini incele
	if olay is InputEventMouseButton and olay.pressed and olay.button_index == MOUSE_BUTTON_LEFT:
		if not imlec_yakali:
			imlec_ayarla(true)
			return
		if isin != null and isin.is_colliding():
			var hedef: Object = isin.get_collider()
			if hedef is Node3D and hedef.is_in_group("etkilesim"):
				# Telefon, salter, cekmece veya UV feneri ise inceleme yerine ilgili sinyali yay
				if hedef.is_in_group("telefon"):
					telefon_tiklandi.emit()
				elif hedef.is_in_group("salter"):
					salter_tiklandi.emit()
				elif hedef.is_in_group("cekmece"):
					cekmece_tiklandi.emit()
				elif hedef.is_in_group("uv_feneri"):
					uv_feneri_tiklandi.emit()
				elif hedef.is_in_group("radyo"):
					radyo_tiklandi.emit()
				else:
					inceleme_baslat(hedef)
				return

	# Imlec yakaliysa fare hareketini yatayda govdeye, dikeyde kameraya uygula
	if olay is InputEventMouseMotion and imlec_yakali:
		yatay_aci -= olay.relative.x * hassasiyet
		# Dikey aciyi -60 ile +60 derece arasinda sinirla
		dikey_aci = clamp(dikey_aci - olay.relative.y * hassasiyet, deg_to_rad(-60.0), deg_to_rad(60.0))
		if oyuncu_govdesi != null:
			oyuncu_govdesi.rotation.y = yatay_aci
			rotation = Vector3(dikey_aci, 0.0, 0.0)
		else:
			rotation = Vector3(dikey_aci, yatay_aci, 0.0)


func _physics_process(_delta: float) -> void:
	# Inceleme modundayken, pencere modundayken, geciste, kilitliyken veya imlec serbestken hareket ve RayCast durur
	if inceleme_modu or kilitli or pencere_modu or kamera_geciste or not imlec_yakali:
		if oyuncu_govdesi != null:
			oyuncu_govdesi.velocity = Vector3.ZERO
		return

	# WASD hareketini yalnizca serbest bakinma modunda uygula
	if oyuncu_govdesi != null:
		var girdi: Vector2 = Vector2.ZERO
		if Input.is_key_pressed(tus_ileri):
			girdi.y -= 1.0
		if Input.is_key_pressed(tus_geri):
			girdi.y += 1.0
		if Input.is_key_pressed(tus_sol):
			girdi.x -= 1.0
		if Input.is_key_pressed(tus_sag):
			girdi.x += 1.0

		var yon: Vector3 = (oyuncu_govdesi.global_transform.basis * Vector3(girdi.x, 0.0, girdi.y))
		yon.y = 0.0
		if yon.length_squared() > 0.0:
			yon = yon.normalized() * hareket_hizi
		oyuncu_govdesi.velocity = yon
		oyuncu_govdesi.move_and_slide()
		# Yer cekimi yok; oyuncu zemin duzleminde sabit kalsin
		oyuncu_govdesi.position.y = 0.0

	# Referanslar hazir degilse kontrol yapma
	if crosshair == null or isin == null:
		return

	# Isin bir nesneye carpiyor mu kontrol et ve hedef grubuna gore crosshair etiketini guncelle
	var hedef_turu: String = ""
	var etiket: String = ""
	if isin.is_colliding():
		var hedef: Object = isin.get_collider()
		if hedef != null and hedef.is_in_group("etkilesim"):
			if hedef.is_in_group("telefon"):
				hedef_turu = "telefon"
				etiket = str(nisan_etiketleri.get("telefon", "Telefon"))
			elif hedef.is_in_group("cekmece"):
				hedef_turu = "cekmece"
				etiket = str(nisan_etiketleri.get("cekmece", "Çekmece"))
			elif hedef.is_in_group("uv_feneri"):
				hedef_turu = "uv_feneri"
				etiket = str(nisan_etiketleri.get("uv_feneri", "UV Feneri Al"))
			elif hedef.is_in_group("salter"):
				hedef_turu = "salter"
				etiket = str(nisan_etiketleri.get("salter", "Şalter"))
			elif hedef.is_in_group("radyo"):
				hedef_turu = "radyo"
				if radyo_acik:
					etiket = str(nisan_etiketleri.get("radyo_kapat", "Radyoyu Kapat"))
				else:
					etiket = str(nisan_etiketleri.get("radyo_ac", "Radyoyu Aç"))
			else:
				hedef_turu = "esya"
				etiket = str(nisan_etiketleri.get("incele", "İncele"))
	if crosshair.has_method("durum_ayarla"):
		crosshair.call("durum_ayarla", hedef_turu, etiket)
