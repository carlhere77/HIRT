# HIRT — YouTube entegrasyonu (v0.62.0)

## Nasıl çalışır
- Gömülü tarayıcı: [Godot CEF](https://github.com/dsh0416/godot-cef) v2.1.3 (MIT, Chromium Embedded Framework).
  Tek bir `CefTexture` 1280x720'lik bir SubViewport içinde çalışır; dokusu etkin 3D ekrana ve oynatıcı arayüzüne verilir.
- Arama: YouTube'un kendi sayfası (`youtube.com/results`) açılır. API anahtarı kullanılmaz.
- Oynatma: resmî **YouTube IFrame Player API**. Oynatıcı sayfası oyunun içindeki yerel sunucudan
  (`http://127.0.0.1:47630-47659/player.html`) verilir. Oyun yalnız belgelenmiş komutları kullanır:
  `playVideo`, `pauseVideo`, `stopVideo`, `setVolume`.
- Ses Chromium'un kendi çıkışından gelir; mesafeye göre kısma `setVolume` ile yapılır (ses ayrıştırılmaz).

## Dosyalar
| Dosya | Görev |
|---|---|
| `scripts/media/media_manager.gd` | Autoload `MediaManager`: tarayıcı, tek oturum, ses, görünürlük, arayüz |
| `scripts/media/youtube_service.gd` | Arama adresi, video kimliği ayrıştırma, IFrame oynatıcı sayfası ve yerel sunucu |
| `scripts/media/media_screen_3d.gd` | 3D ekran yüzeyi (kapalı / bekleme / video) ve görünürlük testi |
| `scripts/media/television_controller.gd` | Televizyonlar: "E – Televizyonu Aç", mesafeye göre ses |
| `scripts/media/vehicle_media_controller.gd` | Araç orta ekranı: park hâlinde izleme, hareket edince durdurma |
| `scenes/media/MediaPlayerUI.tscn` + `media_player_ui.gd` | Oynatıcı arayüzü |
| `WorldBuilder.tv_spots` | Dünyadaki televizyon ekranları (ev, evler, ofis, kahvehane) |

## Kurulum (oyunu dağıtırken)
`addons/godot_cef/bin/` depoya konmaz (yüzlerce MB). Windows için
`godot_cef-v2.1.3.zip` içindeki `bin/x86_64-pc-windows-msvc/` dosyalarının hepsi (locales klasörü dahil)
**oyunun .exe dosyasının yanına** kopyalanır. Dosyalar yoksa oyun normal çalışır, televizyon yalnızca uyarı verir.

## YouTube kurallarına uyum
- Oynatıcıya dokunulmaz: reklamlar, logo, denetimler, bağlantılar olduğu gibi. İndirme / akış çıkarma yok.
- Aynı anda tek oynatıcı oynar.
- Arka planda oynatma yok: ekran görünmüyorsa ya da oyuncu 12 m'den uzaktaysa video duraklar.
- Oynatıcı arayüzünde görüntünün üstüne hiçbir öğe çizilmez; denetimler görüntünün üstündeki ve altındaki çubuklardadır.
- Gri alan: 3D dünyada ekranın önünden bir karakter geçebilir. Kurallarda oyun içi 3D yüzey açıkça
  yasaklanmamış ama açıkça izin de verilmemiş durumda. Tam uyumlu görünüm için arayüzü kullanın (E).
