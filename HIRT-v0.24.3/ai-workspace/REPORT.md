# Görev Raporu

## Görev ID
HIRT-001 — Proje yapısını analiz et (Sorumlu: Claude, 07.11.2026)

Yöntem: Yalnızca Filesystem MCP araçları (list_allowed_directories, directory_tree, list_directory_with_sizes, search_files, read_text_file). Hiçbir oyun dosyası değiştirilmedi, silinmedi, taşınmadı.

## İncelenen dosyalar
İzin verilen tek klasör: `C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3`

| Yol | Boyut | Ne |
|---|---|---|
| HIRT.exe | 172,48 MB | Godot Windows çalıştırıcısı (export şablonu) |
| HIRT.pck | 58,61 MB | Oyunun paketlenmiş verisi (scriptler, sahneler, assetler — derlenmiş/paketli) |
| OKUBENI.md | 11,53 KB | Oyuncu için sürüm notları (okundu) |
| GODOT-LICENSE.txt | 1,12 KB | Godot lisansı |
| GODOT-THIRD-PARTY.json | 105,57 KB | Godot üçüncü taraf lisansları |
| lisanslar/ses-efektleri.txt | — | Ses efekti lisansları |
| concert_tracks/anakondas.mp3, arasan_da.mp3, OKU_BENI.txt | — | Eski konser şarkıları |
| ai-workspace/ (RULES.md, TASK.md, REPORT.md) | — | Bu görevde oluşturuldu |

`search_files **/project.godot` → **sonuç yok**. Klasörde `.gd`, `.tscn`, `.tres`, `project.godot` veya `.git` bulunmuyor.

## Tespit edilen hatalar
1. **Bu klasör proje değil, derlenmiş oyun (export).** Kaynak kod (project.godot, scripts/, scenes/, assets/) burada yok. Kaynak şu an yalnızca Claude'un bulut çalışma ortamında duruyor; her sürümde oradan HIRT.pck üretilip bu klasöre yazılıyor. Sonuç: ChatGPT kaynağı göremez, iki yapay zekâ aynı dosyalar üzerinde çalışamaz.
2. **Git deposu yok.** RULES.md madde 4 ("büyük değişikliklerden önce Git yedeği al") şu an uygulanamaz.
3. **Godot sürümü uyuşmuyor.** RULES.md "Godot 4.4" diyor; oyun Godot **4.7.2** ile geliştiriliyor ve dışa aktarılıyor (HIRT.exe bu sürümün şablonu). 4.7'de yazılmış proje 4.4'te açılmayabilir veya hata verebilir; yeni kod 4.4'e göre yazılırsa da 4.7 projesinde uyumsuzluk çıkabilir.
4. **OKUBENI.md güncel değil.** Başlık "HIRT v0.24.3" diyor; oyunun güncel sürümü **v0.27.4**. İçindeki bazı bilgiler artık yanlış: Uzi yan hikâyesi ve GNG mağazası (v0.27.3'te kaldırıldı), konserin `concert_tracks` klasöründen çalması, Necmi Oto Galeri'nin Güney Yamacı'nda olması (v0.27.1'de Çakal Yamacı'na taşındı).
5. **`concert_tracks` klasörü artık kullanılmıyor.** v0.27.3'ten beri oyun bu klasörü okumuyor; içindeki iki mp3 eski Uzi parçaları. Gereksiz yer kaplıyor ve dağıtılırsa sorun çıkarabilir.
6. **Klasör adı yanıltıcı.** "HIRT-v0.24.3" adı içindeki v0.27.4 sürümüyle uyuşmuyor.
7. **Seslendirme dosyaları bu klasörde değil.** Oyun sesleri `C:\Users\muham\AppData\Roaming\HIRT\seslendirme` klasöründen okuyor; bu klasör Filesystem izinlerinin dışında.

## Önerilen değişiklikler
(Hiçbiri uygulanmadı — her biri senin onayını bekliyor.)
1. **Kaynak klasörü oluştur:** Claude, projenin tam kaynağını bilgisayarına ayrı bir klasöre (öneri: `Desktop\HIRT-kaynak`) kopyalasın. Bu klasörü Filesystem MCP'ye izinli klasör olarak ekle; böylece ChatGPT ve Claude aynı kaynağı görür.
2. **Git başlat:** Kaynak klasörde `git init` ve ilk commit (v0.27.4), `.gitignore` ile `.godot/` ve `studyo.anahtar` dışarıda. OneDrive senkronu `.git` klasörünü bozabildiği için kaynak klasörü OneDrive dışında (örn. `C:\Projeler\HIRT`) tutmak daha güvenli.
3. **RULES.md'de Godot sürümünü düzelt:** "Godot 4.4" → "Godot 4.7.2". (Ya da gerçekten 4.4'e geçilecekse ayrı bir görev olarak dönüşüm planı yapılsın.)
4. **OKUBENI.md'yi v0.27.4'e güncelle** (yeni özellikler, kaldırılan Uzi/GNG içeriği).
5. **`concert_tracks` klasörünü sil** — RULES madde 3 gereği izninle.
6. İstersen oyun klasörünün adını `HIRT` veya `HIRT-oyun` yap (bu durumda Filesystem izin yolunun da güncellenmesi gerekir).
7. Görev dağıtımı için TASK.md'ye "Kilit: ChatGPT / Claude / boş" satırı eklensin (RULES madde 6'yı uygulamak için).

## Test sonuçları
- Filesystem erişimi: ✅ okuma ve yazma çalışıyor (ai-workspace oluşturuldu).
- project.godot varlık kontrolü: ❌ yok (bu klasör export klasörü).
- Kod/derleme testi: bu görevde yapılmadı — kaynak bu klasörde olmadığı ve görev yalnızca Filesystem MCP ile sınırlı olduğu için çalıştırma/derleme testi mümkün değil.
- Bilgi notu: Mevcut HIRT.pck (v0.27.4), önceki çalışmada Claude'un bulut ortamında dışa aktarılıp açılış testinden script hatası olmadan geçmişti.

## Tamamlanma durumu
**Tamamlandı (sınırlı kapsam).** Erişilebilen klasörün yapısı analiz edildi. Asıl kaynak kodun analizi için önce Önerilen Değişiklikler madde 1 ve 2 yapılmalı. Sonraki görev önerisi: **HIRT-002 — Kaynağı yerel klasöre aktar + Git başlat.**
