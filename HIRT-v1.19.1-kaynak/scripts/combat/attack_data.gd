class_name AttackData
extends Resource



@export var id: String = ""
@export var display_name: String = ""

@export var anim: String = ""
@export var mirror: bool = false

@export var duration: float = 0.4

@export var hit_time: float = 0.15
@export var active_len: float = 0.08

@export var recovery: float = 0.3

@export var combo_window: float = 0.45
@export var damage: float = 1.0
@export var reach: float = 1.7

@export var arc: float = 0.45
@export var stamina: float = 6.0
@export var heavy: bool = false

@export var zone: String = "bas"
@export var poise: float = 1.0
@export var knockback: float = 2.0

@export var effect: String = ""

@export var lunge: float = 2.6

@export var limb: String = "hand_r"

@export var kind: String = "punch"

@export var unlock: String = ""
@export var sound: String = "punch"
