extends Camera3D

# Inceleme modunun basladigini ve bittigini bildiren sinyaller
signal inceleme_basladi
signal inceleme_bitti
signal telefon_tiklandi
signal salter_tiklandi

# Fare donus hassasiyeti
var hassasiyet: float = 0.0025
# Inceleme sirasinda nesne dondurme hassasiyeti
var dondurme_hassasiyeti: float = 0.01
# Yatay ve dikey bakis acilari (radyan)
var yatay_aci: float = 0.0
var dikey_aci: float = 0.0
# Imlecin yakali olup olmadigini tutar
var imlec_yakali: bool = true
# Telefon karar paneli acikken tum kamera ve etkilesimleri kilitler
var kilitli: bool = false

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


func _ready() -> void:
	# Bu kamerayi aktif kamera olarak ayarla
	current = true
	# Donus sirasini YXZ yaparak eksen kaymasini onle
	rotation_order = EULER_ORDER_YXZ

	# Kameranin altina ileri bakan bir RayCast3D ekle
	isin = RayCast3D.new()
	isin.name = "BakmaIsini"
	isin.target_position = Vector3(0.0, 0.0, -5.0)
	isin.enabled = true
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
	if kapat_butonu != null:
		kapat_butonu.pressed.connect(inceleme_bitir)

	# Oyun basladiginda fare imlecini yakala
	imlec_ayarla(true)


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


func inceleme_baslat(nesne: Node3D) -> void:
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

	# Crosshair'i goster ve bakinma moduna don
	if crosshair != null:
		crosshair.visible = true
	imlec_ayarla(true)
	# Inceleme modunun bittigini bildir
	inceleme_bitti.emit()


func _input(olay: InputEvent) -> void:
	# Karar paneli acikken baska hicbir islem yapma
	if kilitli:
		return

	# Inceleme modundaysa bakinma yerine sadece nesne dondurmeyi isle (cikis sadece X butonuyla)
	if inceleme_modu:
		# Sol tik basili tutuldugunda surukleme durumunu guncelle
		if olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
			# Kapatma butonuna tiklandiysa nesne suruklemeyi baslatma
			if olay.pressed and kapat_butonu != null and kapat_butonu.visible and kapat_butonu.get_global_rect().has_point(olay.position):
				return
			surukleniyor = olay.pressed
			return

		# Sol tik ile suruklerken nesneyi yatay ve dikey dondur
		if olay is InputEventMouseMotion and surukleniyor and incelenen_nesne != null:
			incelenen_nesne.rotate(Vector3.UP, olay.relative.x * dondurme_hassasiyeti)
			incelenen_nesne.rotate(Vector3.RIGHT, olay.relative.y * dondurme_hassasiyeti)
			incelenen_nesne.basis = incelenen_nesne.basis.orthonormalized()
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
			var hedef := isin.get_collider()
			if hedef is Node3D and hedef.is_in_group("etkilesim"):
				# Telefon veya salter ise 3D inceleme yerine ilgili sinyali yay
				if hedef.is_in_group("telefon"):
					telefon_tiklandi.emit()
				elif hedef.is_in_group("salter"):
					salter_tiklandi.emit()
				else:
					inceleme_baslat(hedef)
				return

	# Imlec yakaliysa fare hareketini kamera acisina cevir
	if olay is InputEventMouseMotion and imlec_yakali:
		yatay_aci -= olay.relative.x * hassasiyet
		# Dikey aciyi -60 ile +60 derece arasinda sinirla
		dikey_aci = clamp(dikey_aci - olay.relative.y * hassasiyet, deg_to_rad(-60.0), deg_to_rad(60.0))
		rotation = Vector3(dikey_aci, yatay_aci, 0.0)


func _physics_process(_delta: float) -> void:
	# Inceleme modundayken veya kamera kilitliyken RayCast kontrolu yapma
	if inceleme_modu or kilitli:
		return

	# Referanslar hazir degilse kontrol yapma
	if crosshair == null or isin == null:
		return

	# Isin bir nesneye carpiyor mu kontrol et
	if isin.is_colliding():
		var hedef := isin.get_collider()
		# Carpan nesne "etkilesim" grubundaysa crosshair rengini degistir
		if hedef != null and hedef.is_in_group("etkilesim"):
			crosshair.color = etkilesim_renk
		else:
			crosshair.color = normal_renk
	else:
		crosshair.color = normal_renk
