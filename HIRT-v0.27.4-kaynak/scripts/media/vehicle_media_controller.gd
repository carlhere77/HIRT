class_name VehicleMediaController
extends Node
## v0.62.0: araç multimedya ekranı (orta konsol ekranı).
## Oyuncu araca binip gösterge paneli (CarCockpit) kurulunca oluşur; araçtan inince panel silinir ve oynatma kapanır.
## Araç park hâlindeyken E ile YouTube açılır. Araç hareket edince video duraklar ve ekran görüntüsü kapanır;
## araç yeniden durunca arayüzden devam edilebilir. Mevcut araç modeline dokunulmaz: ekran, kokpitin
## mevcut orta ekranının birkaç milimetre önüne konan ayrı bir yüzeydir.

const MOVE_LIMIT: = 0.8   # m/sn (~3 km/sa) üstü "hareket hâlinde"

var car: Node3D
var cockpit: Node3D
var screen: MediaScreen3D
var title: = "Araç ekranı"

static func attach(p_cockpit: Node3D, p_car: Node3D, screen_parent: Node3D, center: Vector3, size: Vector2) -> VehicleMediaController:
	var v: = VehicleMediaController.new()
	v.name = "AracMedya"
	v.car = p_car
	v.cockpit = p_cockpit
	p_cockpit.add_child(v)
	v.screen = MediaScreen3D.create(screen_parent, center, Vector3(0, 0, 1), size, 0.0)
	v.title = str(p_car.get("display_name"))
	return v

func is_moving() -> bool:
	return car != null and is_instance_valid(car) and absf(float(car.get("speed"))) > MOVE_LIMIT

func on_interact() -> void:
	if not MediaManager.available():
		MediaManager.notify_unavailable()
		return
	if is_moving():
		MediaManager.notify("Araç hareket hâlindeyken video izlenemez. Önce dur.")
		return
	if MediaManager.active_owner() == self:
		MediaManager.open_ui()
	else:
		MediaManager.start_session(self, screen)
	_set_label(false)

func on_session_ended() -> void:
	if screen != null and is_instance_valid(screen):
		screen.show_off()
	_set_label(true)

func can_play() -> bool:
	return not is_moving()

func blocked_text() -> String:
	return "Sürüş sırasında video kapalı\nDurunca E: devam"

func hear_factor(_listener: Vector3) -> float:
	return 1.0

func must_be_seen() -> bool:
	return false

## Kokpit ekranındaki saat/radyo yazısı oynatıcının önünde kalmasın
func _set_label(on: bool) -> void:
	if cockpit != null and is_instance_valid(cockpit) and cockpit.has_method("set_screen_text_visible"):
		cockpit.call("set_screen_text_visible", on)

func _exit_tree() -> void:
	# araçtan inildi (kokpit silindi): oynatma kapanır
	if MediaManager.active_owner() == self:
		MediaManager.end_session()
