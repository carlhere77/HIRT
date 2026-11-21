class_name AttackData
extends Resource
## v0.64.0: tek bir dövüş hareketinin düzenlenebilir verisi (data/combat/combat_library.tres içinde).
## Süreler saniye cinsinden; hasar, oyuncunun çıplak el hasarıyla (Game.weapon_stats) çarpılır.

@export var id: String = ""
@export var display_name: String = ""
## human_model.gd ACTIONS içindeki animasyon adı
@export var anim: String = ""
@export var mirror: bool = false
## animasyonun toplam süresi
@export var duration: float = 0.4
## vuruşun etkin olduğu an (animasyonla eş) ve etkin pencere uzunluğu
@export var hit_time: float = 0.15
@export var active_len: float = 0.08
## bu andan sonra yeni girdi kabul edilir (toparlanma bitişi)
@export var recovery: float = 0.3
## toparlanmadan sonra kombonun sürdüğü süre
@export var combo_window: float = 0.45
@export var damage: float = 1.0
@export var reach: float = 1.7
## hedef koni (ileri yöne nokta çarpımı alt sınırı)
@export var arc: float = 0.45
@export var stamina: float = 6.0
@export var heavy: bool = false
## "bas", "govde", "kol", "bacak" — bölgesel hasar
@export var zone: String = "bas"
@export var poise: float = 1.0
@export var knockback: float = 2.0
## "", "stun", "knockdown", "push", "grab", "throw", "sweep", "counter"
@export var effect: String = ""
## vuruşa atılma mesafesi
@export var lunge: float = 2.6
## hangi uzuv vurur: "hand_r", "hand_l", "foot_r", "foot_l", "knee_r", "head", "elbow_r"
@export var limb: String = "hand_r"
## "punch", "kick", "knee", "elbow", "head", "push", "grab", "knife", "blunt"
@export var kind: String = "punch"
## öğrenilmesi gereken hareket (boşsa herkes bilir)
@export var unlock: String = ""
@export var sound: String = "punch"
