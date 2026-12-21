extends Camera3D

# Inceleme modunun basladigini ve bittigini bildiren sinyaller
signal inceleme_basladi
signal inceleme_bitti
signal telefon_tiklandi
signal salter_tiklandi
signal cekmece_tiklandi
signal uv_feneri_tiklandi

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
# Fare uzerine gelince vurgulanan nesne ve eski emisyon degerleri
var vurgulu_nesne: Node3D
var eski_emisyonlar: Array[Dictionary] = []

# Inceleme modu durum degiskenleri
var inceleme_modu: bool = false
var surukleniyor: bool = false
var incelenen_nesne: Node3D
var eski_ebeveyn: Node
var eski_donusum: Transform3D
# Nesnenin kameranin onunde duracagi nokta ve dolgu isigi
var inceleme_noktasi: Node3D
var inceleme_isigi: OmniLight3D

# Crosshair icin normal ve etkilesim renkleri
var normal_renk: Color = Color(1.0, 1.0, 1.0, 0.85)
var etkilesim_renk: Color = Color(0.25, 1.0, 0.45, 1.0)

# Kamera altindaki RayCast3D ve ekrandaki arayuz referanslari
var isin: RayCast3D
var crosshair: ColorRect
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

	# Inceleme sirasinda nesnenin tum yuzlerini aydinlatan dolgu isigi
	inceleme_isigi = OmniLight3D.new()
	inceleme_isigi.name = "IncelemeDolguIsigi"
	inceleme_isigi.position = Vector3(0.18, 0.15, -0.10)
	inceleme_isigi.light_color = Color(1.0, 0.96, 0.90)
	inceleme_isigi.light_energy = 1.6
	inceleme_isigi.omni_range = 1.5
	inceleme_isigi.visible = false
	add_child(inceleme_isigi)

	# Kapatma butonuna tiklaninca inceleme modundan cik
	if kapat_butonu != null and not kapat_butonu.pressed.is_connected(inceleme_bitir):
		kapat_butonu.pressed.connect(inceleme_bitir)

	# Oyun basladiginda fare imlecini yakala
	imlec_ayarla(true)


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


func pencere_modundan_cik() -> void:
	# Vurguyu temizle ve geri donus gecisini baslat
	vurguyu_temizle()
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


func fareyle_nesne_bul(fare_konumu: Vector2) -> Node3D:
	# Fare konumundan 3D dunyaya isin at ve "etkilesim" grubundaki nesneyi bul
	var baslangic: Vector3 = project_ray_origin(fare_konumu)
	var yon: Vector3 = project_ray_normal(fare_konumu)
	var sorgu: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(baslangic, baslangic + yon * 6.0)
	sorgu.collision_mask = 3
	var sonuc: Dictionary = get_world_3d().direct_space_state.intersect_ray(sorgu)
	if sonuc.is_empty():
		return null
	var hedef = sonuc.get("collider")
	# Pencere modunda cekmece ve UV feneri tiklanamasin
	if hedef is Node3D and hedef.is_in_group("etkilesim") and not hedef.is_in_group("cekmece") and not hedef.is_in_group("uv_feneri"):
		return hedef
	return null


func meshleri_topla(dugum: Node, liste: Array[MeshInstance3D]) -> void:
	# Alt agactaki tum MeshInstance3D dugumlerini guvenli sekilde topla (.glb dahil)
	for cocuk in dugum.get_children():
		if cocuk is MeshInstance3D:
			var mesh_dugumu: MeshInstance3D = cocuk as MeshInstance3D
			liste.append(mesh_dugumu)
		meshleri_topla(cocuk, liste)


func vurguyu_temizle() -> void:
	# Vurgulanan nesnenin malzemelerini (override veya yuzey kopyasi) eski haline dondur
	for kayit in eski_emisyonlar:
		var tur: String = str(kayit.get("tur", ""))
		if tur == "override":
			var malzeme: BaseMaterial3D = kayit.get("malzeme") as BaseMaterial3D
			if malzeme != null:
				malzeme.emission_enabled = bool(kayit.get("acik", false))
				malzeme.emission = kayit.get("renk", Color.BLACK)
				malzeme.emission_energy_multiplier = float(kayit.get("enerji", 1.0))
		elif tur == "yuzey":
			var mesh_dugumu: MeshInstance3D = kayit.get("mesh") as MeshInstance3D
			var yuzey_indeks: int = int(kayit.get("yuzey", 0))
			var eski_malzeme: Material = kayit.get("eski_malzeme") as Material
			if mesh_dugumu != null:
				mesh_dugumu.set_surface_override_material(yuzey_indeks, eski_malzeme)
	eski_emisyonlar.clear()
	vurgulu_nesne = null


func vurgu_guncelle(nesne: Node3D) -> void:
	# Ayni nesne uzerindeysek tekrar islem yapma
	if nesne == vurgulu_nesne:
		return
	vurguyu_temizle()
	if nesne == null:
		return
	# Yeni nesnenin tum alt mesh malzemelerine orijinal dokuyu koruyan hafif vurgu uygula
	vurgulu_nesne = nesne
	var mesh_listesi: Array[MeshInstance3D] = []
	meshleri_topla(nesne, mesh_listesi)
	for mesh_dugumu in mesh_listesi:
		if mesh_dugumu.material_override is BaseMaterial3D:
			var malzeme: BaseMaterial3D = mesh_dugumu.material_override as BaseMaterial3D
			eski_emisyonlar.append({
				"tur": "override",
				"malzeme": malzeme,
				"acik": malzeme.emission_enabled,
				"renk": malzeme.emission,
				"enerji": malzeme.emission_energy_multiplier,
			})
			malzeme.emission_enabled = true
			malzeme.emission = Color(0.32, 0.26, 0.14)
		elif mesh_dugumu.mesh != null:
			for i in range(mesh_dugumu.mesh.get_surface_count()):
				var mevcut_malzeme: Material = mesh_dugumu.get_active_material(i)
				if mevcut_malzeme != null and mevcut_malzeme is BaseMaterial3D:
					var eski_yuzey: Material = mesh_dugumu.get_surface_override_material(i)
					var kopya_malzeme: BaseMaterial3D = mevcut_malzeme.duplicate() as BaseMaterial3D
					if kopya_malzeme != null:
						kopya_malzeme.emission_enabled = true
						kopya_malzeme.emission = Color(0.28, 0.23, 0.14)
						kopya_malzeme.emission_energy_multiplier = 0.28
						# Doku varsa emisyonu dokudan carp ki orijinal doku bozulmasin
						if kopya_malzeme.albedo_texture != null:
							kopya_malzeme.emission_texture = kopya_malzeme.albedo_texture
							kopya_malzeme.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
						eski_emisyonlar.append({
							"tur": "yuzey",
							"mesh": mesh_dugumu,
							"yuzey": i,
							"eski_malzeme": eski_yuzey,
						})
						mesh_dugumu.set_surface_override_material(i, kopya_malzeme)


func inceleme_baslat(nesne: Node3D) -> void:
	# Incelemeye girmeden once fare vurgusunu temizle
	vurguyu_temizle()
	# Nesnenin eski yerini ve ebeveynini sakla
	incelenen_nesne = nesne
	eski_ebeveyn = nesne.get_parent()
	eski_donusum = nesne.transform

	# Nesneyi kameranin onundeki inceleme noktasina tasi
	eski_ebeveyn.remove_child(nesne)
	inceleme_noktasi.add_child(nesne)
	nesne.position = Vector3.ZERO
	nesne.rotation = Vector3.ZERO

	# Inceleme modunu, dolgu isigini ve inceleme arayuzunu ac, crosshair'i gizle
	inceleme_modu = true
	surukleniyor = false
	inceleme_isigi.visible = true
	if inceleme_arayuzu != null:
		inceleme_arayuzu.visible = true
	if crosshair != null:
		crosshair.visible = false
	imlec_ayarla(false)
	# Inceleme modunun basladigini bildir
	inceleme_basladi.emit()


func inceleme_bitir() -> void:
	# Nesneyi eski ebeveynine ve eski konumuna geri koy
	if incelenen_nesne != null and eski_ebeveyn != null:
		inceleme_noktasi.remove_child(incelenen_nesne)
		eski_ebeveyn.add_child(incelenen_nesne)
		incelenen_nesne.transform = eski_donusum

	# Inceleme degiskenlerini sifirla, dolgu isigini ve inceleme arayuzunu kapat
	incelenen_nesne = null
	eski_ebeveyn = null
	inceleme_modu = false
	surukleniyor = false
	inceleme_isigi.visible = false
	if inceleme_arayuzu != null:
		inceleme_arayuzu.visible = false

	# Pencere modundaysak X ile cikinca pencere moduna don, degilse serbest bakinmaya don
	if pencere_modu:
		if crosshair != null:
			crosshair.visible = false
		imlec_ayarla(false)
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

	# Isin bir nesneye carpiyor mu kontrol et
	if isin.is_colliding():
		var hedef: Object = isin.get_collider()
		# Carpan nesne "etkilesim" grubundaysa crosshair rengini degistir
		if hedef != null and hedef.is_in_group("etkilesim"):
			crosshair.color = etkilesim_renk
		else:
			crosshair.color = normal_renk
	else:
		crosshair.color = normal_renk
