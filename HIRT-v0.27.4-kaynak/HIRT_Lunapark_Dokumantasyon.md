# HIRT LUNAPARK — Teknik Dokümantasyon (v0.91.1)

## 1. Konum ve yerleşim
Sahilkent'in güney rıhtımından (z −352) denize uzanan **180 × 120 m'lik ahşap iskele** (x 800–980, z −352…−472, güverte üstü y 0.12).
Doğu Bulvarı (x 890) doğrudan giriş kapısına çıkar; mevcut hiçbir arsa, ev ya da yol değiştirilmedi. Rıhtım korkuluğu yalnız iskelenin bağlandığı yerde (x 800–980) açıldı.

| Yapı | Konum (x, z) | Not |
|---|---|---|
| Giriş kapısı | 890, −356.5 | iki kule, "HIRT LUNAPARK" tabelası, 2 bilet gişesi, 4 turnike |
| Fıskiye meydanı | 890, −400 | çeşme + banklar |
| Dev dönme dolap | 890, −455 | 34 m çap, 16 kabin, 32 koltuk |
| Atlı karınca | 848, −384 | 18 at + 2 kuğu arabası, 22 koltuk |
| Çarpışan arabalar | 838, −428 | 30 × 20 m pist, 6 araba |
| Zincirli salıncak | 845, −458 | 16 koltuk |
| Korsan gemisi | 936, −382 | 18 koltuk |
| Mini hız treni "Deniz Ejderi" | 944, −436 | 135 m ray, 4 vagon, 8 koltuk, tünel, istasyon |
| Pamuk şeker / dondurma / mısır | 879–880.5, −368…−391 | ana aksın batısı |
| Oyuncakçı / hediyelik / fotoğraf alanı | 899–902.5, −368…−391.5 | ana aksın doğusu |
| Oyun standları (balon, halka, ördek) | 912–951, −391 | |
| Deniz Kafe + deniz manzaralı masalar | 814, −392 | batı kıyısı |
| Kıyı gezinti şeridi + banklar | z −468 | denize bakan 16 bank |

## 2. Blender (anim_blender/lp_*.py)
- `lp_ortak.py` — yardımcılar, pastel malzeme paleti, hiyerarşi, NLA animasyon, GLB dışa aktarım
- `lp_dolap.py`, `lp_atli.py`, `lp_carpisan.py`, `lp_korsan.py`, `lp_salincak.py`, `lp_tren.py`, `lp_giris.py`, `lp_stand.py`
- `lp_render.py` — Cycles tanıtım render sahnesi (oyun modellerinden ayrı)

Kurallar: hareketli her parça ayrı boş nesneye bağlı (pivot doğru), statik parçalar malzemeye göre birleşik; koltuklar `SeatAnchor_*` boş nesneleri (binenin baktığı yön döndürülmüş, oturma pozu için minder − 0.46 m); ampul malzemeleri `lp_led_*` / `lp_neon_*` adlı (Godot gece/kovalama ışığı).

## 3. Animasyonlar
| Ad | Kaynak | Süre | Döngü | Hız |
|---|---|---|---|---|
| FerrisWheel_Rotate | GLB (17 düğüm: teker + 16 kabin karşı dönüş) | 90 sn/tur | evet | speed_scale |
| FerrisWheel_Lights | Godot (LunaparkFX) | 1.5 sn | evet | 3 grup kovalayan ışık |
| Carousel_Rotate | GLB | 18 sn/tur | evet | |
| Carousel_Horses | GLB (18 at, faz kaymalı ±0.16 m) | 3 sn | evet | |
| BumperCars_Drive | GLB (gövde titreşimi + kıvılcım) | 0.5 sn | evet | |
| BumperCars_Collision | GLB (yalpalama) | 0.6 sn | hayır (çarpışmada) | |
| PirateShip_Swing | GLB (±50° sinüs) | 7 sn | evet | |
| MiniCoaster_Ride | Godot (PathFollow3D, 8 sn istasyon bekleme) | 44 sn | evet | |
| SwingRide_Rotate | GLB | 6 sn/tur | evet | koltuk açısına bağlı |
| SwingRide_Chairs | GLB (0°→38°→0°) | 30 sn | evet | |
| Park_Lights | Godot | 4 sn | evet | ampul nabzı |
| Park_Decoration | GLB (flamalar, balon demetleri) | 6 sn | evet | |

Not: glTF dışa aktarımı her animasyona diğer animasyonun düğümlerini dinlenme pozuyla yazar; Godot tarafı (Lunapark._keep_tracks) aynı anda oynayan animasyonlarda her animasyonu yalnız kendi düğümlerine indirir.

## 4. Godot entegrasyonu
- `scripts/world/lunapark_builder.gd` — iskele, yollar, korkuluk, aletler, standlar, dekor, çarpışma kutuları, gece ışıkları
- `scripts/systems/lunapark.gd` — binme sistemi, animasyonlar, tren, çarpışan arabalar, ziyaretçiler, ses, ışık
- `scripts/actors/human_model.gd` — yeni "atli" pozu (ata binme)
- `scripts/core/main.gd` — kurulum, [E] Bin/İn, binerken araç tuşu kilidi, kayıtta güvenli konum
- `scripts/world/sea.gd` — rıhtım korkuluğu iskele bağlantısında açık
- `scripts/ui/minimap.gd` — LUNAPARK katmanı
- `scripts/systems/cutscene.gd` — ara sahne başlarken aletten güvenli iniş

### Binme akışı
Biniş noktasına yaklaş → **[E] Bin** → kontrol güvenle kapanır (frozen, çarpışma kapalı, işlem durur) → model 0.45 sn'de koltuğa süzülür, oturma pozu → kamera koltuğu izler → **[E] İn** → güvenli iniş noktası, kontrol ve çarpışma katmanları tam geri yüklenir.
- **v0.91.1 — her yandan binme:** her aletin çevresine ~3 m aralıkla biniş noktaları dizildi (dolap 13, atlı karınca 15, korsan 22, salıncak 15, çarpışan 38, tren peronu 8). Oyuncu aletin hangi yanındaysa "[E] Bin" çıkar, o yana en yakın boş koltuğa oturur ve inince bindiği yere bırakılır.
- **v0.91.1 — koltuk kamerası:** binince [V] ile iç (koltuk) kamera ↔ dış kamera. Göz binenin başında (baş gizli); alet dönerken/sallanırken kamera koltukla döner, fareyle etrafa bakılır. Dönme dolapta içeriden başlar.
- **v0.91.1 — dönme dolap tutunma barı:** her kabinde iki bankın arasında altın tutunma çerçevesi (lp_dolap.py); oyuncu ve kabindeki ziyaretçiler yeni "sit_bar" pozunda iki eliyle bara tutunur.
- Dönme dolap: en alttaki boş kabine biner. Atlı karınca: en yakın at (ata binme pozu) ya da kuğu arabası.
- Hız treni: tren istasyondayken binilir; turdaysa oyuncu peronda bekler, tren gelince otomatik biner.
- Çarpışan arabalar: boş arabaya biner; **W/S** gaz-geri, **A/D** direksiyon; NPC arabalar dolaşır, birbirine/duvara çarpar (fiziksel tepki + ses + yalpalama animasyonu + kamera sarsıntısı).
- Koltuk doluluğu tek tablodan: oyuncu ya da ziyaretçi; aynı koltuğa ikinci kişi oturamaz.

### Ziyaretçiler
~60 kişi: aletlere binmiş (33), banklarda oturan, satıcılar, gezenler (yol ağında yürür, standlarda bekler, fotoğraf alanında telefonla çeker, aletleri izler). Çocuklar küçük ölçekli. Oyuncu 240 m'den uzaktayken gizlenir, işlenmez.

### Ses (assets/ses/lunapark, kodla sentezlenmiş özgün sesler)
atlı karınca valsi, dönme dolap mekanik, korsan gemisi, tren ray, salıncak rüzgârı, çarpışan araba motoru + çarpma, pamuk şeker makinesi, deniz dalgaları, genel ambiyans — hepsi 3B konumlu, mesafeyle azalır (maks 18–110 m).

### Performans
Görünürlük mesafeleri: dolap/kapı 700 m, aletler 320 m, standlar 220 m, dekor 160 m. Gece yalnız 9 nokta ışık (gölgesiz), ampuller emisyonla. Ziyaretçi/çarpışan araba güncellemeleri yalnız yakındayken. Toplam ~470 bin üçgen.

## 5. Test sonuçları (bulut deneme ortamı)
| Alet | Binme | Koltuk hareket ediyor | Oyuncu koltukta kalıyor | İniş + kontrol geri |
|---|---|---|---|---|
| Dönme dolap | ✔ | ✔ | ✔ | ✔ |
| Atlı karınca | ✔ | ✔ | ✔ | ✔ |
| Korsan gemisi | ✔ | ✔ | ✔ | ✔ |
| Zincirli salıncak | ✔ | ✔ | ✔ | ✔ |
| Hız treni | ✔ (istasyonda) | ✔ | ✔ | ✔ |
| Çarpışan arabalar | ✔ | ✔ (sürüş) | ✔ | ✔ |

## 6. Renderlar (RENDERS/)
DAY: 01 havadan genel, 02 sinematik geniş, 03 giriş kapısı, 06 deniz manzarası · DETAILS: 04 dönme dolap yakın, 05 atlıkarınca yakın · SUNSET: 07 gün batımı · NIGHT: 08 gece genel, 09 gece dolap, 10 gece giriş — Cycles, 3840×2160, en çok 256 örnek, denoise, AgX Medium High Contrast.
