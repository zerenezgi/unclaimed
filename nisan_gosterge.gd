extends Control

# Crosshair renk, boyut ve gecis sabitleri (dis dosya kullanmadan _draw ile cizilir)
const normal_renk: Color = Color(1.0, 1.0, 1.0, 0.85)
const etkilesim_renk: Color = Color(1.0, 0.84, 0.32, 0.96)
const normal_yaricap: float = 9.0
const etkilesim_yaricap: float = 13.0
const boyut_gecis_hizi: float = 14.0

# Aktif hedef turu ve altinda gorunecek kisa etiket
var hedef_turu: String = ""
var etiket_metni: String = ""
var mevcut_yaricap: float = normal_yaricap
var etiket_yazisi: Label


func _ready() -> void:
	# Alt etiketin 64x64 kontrol sinirinin disinda kirpilmadan gorunmesini sagla
	clip_contents = false

	# Halkanin hemen altinda ortalanmis, ince koyu dis cizgili kucuk etiket olustur
	etiket_yazisi = Label.new()
	etiket_yazisi.name = "NisanEtiketi"
	etiket_yazisi.text = ""
	etiket_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiket_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	etiket_yazisi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiket_yazisi.position = Vector2(-78.0, 49.0)
	etiket_yazisi.size = Vector2(220.0, 26.0)
	etiket_yazisi.visible = false
	etiket_yazisi.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86, 0.98))
	etiket_yazisi.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.92))
	etiket_yazisi.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	etiket_yazisi.add_theme_constant_override("outline_size", 4)
	etiket_yazisi.add_theme_constant_override("shadow_offset_x", 1)
	etiket_yazisi.add_theme_constant_override("shadow_offset_y", 1)
	etiket_yazisi.add_theme_font_size_override("font_size", 15)
	add_child(etiket_yazisi)


func durum_ayarla(yeni_tur: String, yeni_etiket: String = "") -> void:
	# Sadece tur veya etiket degistiginde guncelle
	if hedef_turu == yeni_tur and etiket_metni == yeni_etiket:
		return
	hedef_turu = yeni_tur
	etiket_metni = yeni_etiket
	if etiket_yazisi != null:
		etiket_yazisi.text = yeni_etiket
		etiket_yazisi.visible = (yeni_tur != "" and yeni_etiket != "")
	queue_redraw()


func _process(delta: float) -> void:
	# Etkilesimli nesneye bakarken halkayi yumusakca buyut/kucult
	var hedef_yaricap: float = etkilesim_yaricap if hedef_turu != "" else normal_yaricap
	if absf(mevcut_yaricap - hedef_yaricap) > 0.05:
		mevcut_yaricap = lerpf(mevcut_yaricap, hedef_yaricap, minf(delta * boyut_gecis_hizi, 1.0))
		queue_redraw()
	elif mevcut_yaricap != hedef_yaricap:
		mevcut_yaricap = hedef_yaricap
		queue_redraw()


func _draw() -> void:
	var merkez: Vector2 = size * 0.5
	var etkilesimli: bool = hedef_turu != ""
	var renk: Color = etkilesim_renk if etkilesimli else normal_renk

	# Dis ince halka ve ortadaki kucuk nokta (etkilesimde ikisi de sicak sari/amber olur)
	var cizgi_kalinligi: float = 2.0 if etkilesimli else 1.5
	draw_arc(merkez, mevcut_yaricap, 0.0, TAU, 36, renk, cizgi_kalinligi, true)
	draw_circle(merkez, 2.0, renk)
