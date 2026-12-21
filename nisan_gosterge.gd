extends Control

# Crosshair renk, boyut ve gecis sabitleri (dis dosya kullanmadan _draw ile cizilir)
const normal_renk: Color = Color(1.0, 1.0, 1.0, 0.85)
const etkilesim_renk: Color = Color(1.0, 0.86, 0.35, 0.96)
const normal_yaricap: float = 9.0
const etkilesim_yaricap: float = 17.0
const boyut_gecis_hizi: float = 14.0

# Aktif hedef turu: "", "telefon", "cekmece", "salter", "esya"
var hedef_turu: String = ""
var mevcut_yaricap: float = normal_yaricap


func durum_ayarla(yeni_tur: String) -> void:
	# Sadece tur degistiginde yeniden cizim iste
	if hedef_turu == yeni_tur:
		return
	hedef_turu = yeni_tur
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

	# Dis ince halka
	var cizgi_kalinligi: float = 2.0 if etkilesimli else 1.5
	draw_arc(merkez, mevcut_yaricap, 0.0, TAU, 36, renk, cizgi_kalinligi, true)

	# Etkilesimli olmayan yerde sadece orta nokta goster
	if not etkilesimli:
		draw_circle(merkez, 2.0, renk)
		return

	# Hedef grubuna gore basit vektor ikon ciz
	if hedef_turu == "telefon":
		# Hafif kavisli ahize govdesi ve iki yuvarlak ucu
		var yay_merkez: Vector2 = merkez + Vector2(0.0, 5.0)
		draw_arc(yay_merkez, 9.0, deg_to_rad(205.0), deg_to_rad(335.0), 18, renk, 2.6, true)
		draw_circle(merkez + Vector2(-7.8, 1.8), 3.0, renk)
		draw_circle(merkez + Vector2(7.8, 1.8), 3.0, renk)
	elif hedef_turu == "cekmece":
		# Kucuk dikdortgen cekmece on yuzu ve ortasinda yatay tutamak
		var kutu: Rect2 = Rect2(merkez + Vector2(-8.0, -5.0), Vector2(16.0, 10.0))
		draw_rect(kutu, renk, false, 1.8)
		draw_line(merkez + Vector2(-3.5, 0.0), merkez + Vector2(3.5, 0.0), renk, 2.0, true)
	elif hedef_turu == "salter":
		# Kucuk kare salter kutusu, pivot ve yukari-saga egik kol
		var kare: Rect2 = Rect2(merkez + Vector2(-6.0, -6.0), Vector2(12.0, 12.0))
		draw_rect(kare, renk, false, 1.8)
		var pivot: Vector2 = merkez + Vector2(0.0, 2.5)
		var uc: Vector2 = merkez + Vector2(4.2, -4.0)
		draw_circle(pivot, 1.6, renk)
		draw_line(pivot, uc, renk, 2.2, true)
		draw_circle(uc, 1.8, renk)
	else:
		# Saat/kup, bros ve UV feneri icin halka icinde kucuk elmas (4 noktali polygon)
		var noktalar: PackedVector2Array = PackedVector2Array([
			merkez + Vector2(0.0, -6.5),
			merkez + Vector2(5.5, 0.0),
			merkez + Vector2(0.0, 6.5),
			merkez + Vector2(-5.5, 0.0),
		])
		draw_colored_polygon(noktalar, renk)
