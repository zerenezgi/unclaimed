<p align="center">
  <img src="gorseller/logo.png.png" alt="UNCLAIMED" width="420" />
</p>

# UNCLAIMED

Yağmurlu bir tren garının gece vardiyası kayıp eşya bürosunda geçen, noir atmosferli 3D dedektiflik ve karar oyunu.

---

## Bağlantılar

- **Oynanabilir Prototip (itch.io)**: [zerenezgi.itch.io/unclaimed](https://zerenezgi.itch.io/unclaimed)
- **Oynanış / Demo Videosu (YouTube)**: [YouTube Demo Videosu](https://www.youtube.com/watch?v=uRl640L19D4)

---

## Oyun Hakkında

Kayıp eşya bürosunun devri nedeniyle üzerine kalan **-12.000 TL** bakiye (borç) ile gece vardiyasına başlıyorsun. Masana bırakılan eşyaları elinde 3D çevirip inceliyor, gizli izleri ortaya çıkarmak için UV feneri kullanıyor ve pencereye gelen ziyaretçilerin ifadelerini kanıtlarla karşılaştırarak karar veriyorsun. Vereceğin her karar, hem bakiyeni hem de sabah gazetesinin manşetini belirliyor.

---

## Öne Çıkan Özellikler

- **3D Eşya İnceleme**: Masadaki cep saati ve broşu eline alıp döndürerek inceleme; detayları okumak için özel inceleme ve parıltı ışıkları.
- **Ziyaretçi Sorgulama ve Pencere Modu**: Pencere dışından yürüyerek gelen seslendirmeli ziyaretçiyle etkileşim; **Sorgula**, **Eşyayı Ver** ve **Reddet** seçenekleri, sarı dış çizgi (outline) ve hover vurgusuyla masadaki eşyaları inceleme.
- **Çekmece ve Canlı UV Feneri**: Sol masa çekmecesinden alınan UV feneriyle inceleme ekranında fareyi takip eden mor UV ışığı; broşun arka yüzündeki gizli **Müze Mührü** yalnızca ışık tam üzerine tutuldukça beliriyor.
- **Telefon Kararı**: Mühür keşfedildiğinde çalan ve titreşen telefon üzerinden **Polisi Ara** (`+1.500`) veya **Karaborsaya Sat** (`+6.000`) seçimi.
- **Şalter, Vardiya Faturası ve Sabah Gazetesi**: Karardan sonra duvardaki şalteri indirerek vardiyayı bitirme, fatura/hesap pusulası düzeninde özet ekranı ve karara göre değişen animasyonlu **Sabah Gazetesi** manşeti.
- **Noir Atmosfer ve Ses**:
  - Yağmur parçacıkları, 2.5D gece garı arka planı, `ReflectionProbe` yansımaları ve pencereden 4 kesik vagon ışığıyla geçen tren efekti (3D incelemede kamera sarsıntısı devre dışı).
  - Tıklanabilir radyo (2 saniyelik yumuşak ses/ışık geçişi ve yükselen nota efektleri).
  - `Cinzel`, `Courier Prime` ve `Special Elite` fontlarıyla hazırlanmış ortak noir arayüz teması, bulanık canlı 3D ana menü, şalter ve UI ses efektleri.

---

## Kontroller

| Girdi | İşlev |
| :--- | :--- |
| `WASD` | Büro içinde hareket |
| `Fare` | Etrafa bakma |
| `Sol Tık` | Eşya, çekmece, UV feneri, telefon, radyo ve şalter ile etkileşim |
| `Sol Tık + Sürükle` | 3D inceleme modunda eşyayı döndürme *(çıkmak için sağ üstteki `X` butonu)* |
| `ESC` | Serbest bakınma modunda fare imlecini serbest bırakma / yakalama |

---

## Kullanılan Teknolojiler

- **Oyun Motoru**: Godot Engine 4.8 Stable
- **Render**: Forward+ (`d3d12`)
- **Fizik Motoru**: Jolt Physics
- **Dil**: GDScript

---

## Proje Yapısı

```text
unclaimed/
├── ana_sahne.tscn        # Ana 3D büro sahnesi, ışıklar, dekor ve çarpışmalar
├── ana_sahne.gd          # Oyun akışı, diyalog, UV mühür, sesler, UI teması ve belgeler
├── kamera_kontrol.gd     # Hareket, pencere modu, outline shader ve 3D inceleme kontrolü
├── nisan_gosterge.gd     # Yuvarlak crosshair ve etkileşim etiketleri
├── export_presets.cfg    # Windows Desktop (64-bit) export ayarları
├── project.godot         # Godot proje yapılandırması
├── modeller/             # 3D modeller (.glb, .gltf, .fbx) ve dokuları
├── gorseller/            # Logo, müze mührü ve duvar/gar dokuları
├── sesler/               # Yağmur, müzik, tren, telefon, şalter, UI ve ziyaretçi sesleri
└── fontlar/              # Cinzel, Courier Prime ve Special Elite yazı tipleri
```

---

## Nasıl Çalıştırılır?

1. Repoyu klonla:
   ```bash
   git clone https://github.com/zerenezgi/unclaimed.git
   ```
2. **Godot Engine 4.8 Stable** uygulamasını aç ve **İçe Aktar (Import)** diyerek `project.godot` dosyasını seç.
3. Proje yüklendikten sonra **`F5`** ile oyunu başlat.

> Windows 64-bit çıktı almak için hazır **Windows Desktop** ayarı `export_presets.cfg` içinde tanımlıdır.
