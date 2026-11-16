class_name TelevisionController
extends Node3D
## v0.62.0: evlerdeki ve mekânlardaki televizyonlar.
## Dünya kurulurken WorldBuilder.tv_spots'a eklenen her ekran için bir tane oluşur (MediaManager.build_tvs).
## Yaklaşınca "E – Televizyonu Aç"; açıkken E oynatıcı arayüzünü (arama, oynat/duraklat, ses) yeniden açar.
## Ses, oyuncu uzaklaştıkça resmî oynatıcının ses ayarıyla (setVolume) kısılır; çok uzakta ya da ekran
## görünmezken video duraklar (YouTube kuralları: arka planda oynatma yok).

const HEAR_FULL: = 2.5     # bu mesafeye kadar tam ses
const HEAR_MAX: = 12.0     # bu mesafede ses sıfır, video duraklar

var screen: MediaScreen3D
var interact: Interactable
var is_on: = false
var title: = "Televizyon"

static func spawn(parent: Node3D, spot: Dictionary) -> TelevisionController:
	var t: = TelevisionController.new()
	t.name = "Televizyon"
	parent.add_child(t)
	var c: Vector3 = spot["c"]
	var n: Vector3 = (spot["n"] as Vector3).normalized()
	t.title = str(spot.get("ad", "Televizyon"))
	t.screen = MediaScreen3D.create(t, c, n, spot["size"], float(spot.get("off", 0.012)))
	# etkileşim noktası ekranın önünde, göğüs hizasında
	var ip: = Vector3(c.x, maxf(c.y - 0.35, 0.9), c.z) + n * 1.1
	t.interact = Interactable.create(t, ip, 1.7, "Televizyonu Aç", "tv", t)
	return t

func on_interact() -> void:
	if not MediaManager.available():
		MediaManager.notify_unavailable()
		return
	if not is_on:
		is_on = true
		interact.prompt = "Televizyon kumandası"
		MediaManager.start_session(self, screen)
	else:
		MediaManager.open_ui()

## MediaManager oturumu bitirince (kapatıldı ya da başka ekran açıldı) çağırır
func on_session_ended() -> void:
	is_on = false
	interact.prompt = "Televizyonu Aç"
	screen.show_off()

func can_play() -> bool:
	return true

func blocked_text() -> String:
	return ""

## 0..1 ses çarpanı ve görünürlük — MediaManager her 0,2 sn'de sorar
func hear_factor(listener: Vector3) -> float:
	var d: = listener.distance_to(screen.global_position)
	return clampf(1.0 - (d - HEAR_FULL) / (HEAR_MAX - HEAR_FULL), 0.0, 1.0)

func must_be_seen() -> bool:
	return true
