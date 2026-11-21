class_name CombatLibrary
extends Resource
## v0.64.0: dövüş verilerinin hepsi tek dosyada — data/combat/combat_library.tres (editörde düzenlenebilir).

@export var attacks: Array[AttackData] = []
@export var weapons: Array[WeaponData] = []
## bölge → hasar çarpanı
@export var zone_mult: Dictionary = {"bas": 1.6, "govde": 1.0, "sag_kol": 0.7, "sol_kol": 0.7, "sag_bacak": 0.75, "sol_bacak": 0.75}
## kombolar: {"name", "seq": [girdi], "moves": [hareket], "bonus": çarpan, "style": ""}
@export var combos: Array[Dictionary] = []
## stiller: id → {"ad", "aciklama", çarpanlar...}
@export var styles: Dictionary = {}
