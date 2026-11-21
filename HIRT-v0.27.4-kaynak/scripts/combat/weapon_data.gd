class_name WeaponData
extends Resource
## v0.64.0: ateşli / yakın dövüş silahının düzenlenebilir verisi. Açılışta Game.ITEMS üzerine yazılır.

@export var id: String = ""
@export var display_name: String = ""
## "tabanca", "revolver", "pompali", "hafif_makineli", "otomatik_tufek", "bicak", "dogaclama"
@export var weapon_class: String = "tabanca"
@export var damage: float = 30.0
## iki atış arası saniye
@export var fire_interval: float = 0.2
@export var recoil: float = 0.04
## derece cinsinden temel dağılım
@export var spread: float = 1.0
@export var magazine: int = 12
@export var reload_time: float = 1.4
@export var range_m: float = 70.0
## silah sesinin duyulduğu mesafe (m)
@export var noise: float = 60.0
## kg — hareket hızını ve nişan oturmasını etkiler
@export var weight: float = 1.0
## kılıftan çekme süresi
@export var draw_time: float = 0.35
@export var pellets: int = 1
@export var automatic: bool = false
## hareket hâlindeyken dağılım çarpanı
@export var move_spread: float = 1.8
## nişan alırken dağılım çarpanı
@export var aim_spread: float = 0.55
## yakın dövüş silahı için kaç vuruşta kırılır (0: kırılmaz)
@export var durability: int = 0
