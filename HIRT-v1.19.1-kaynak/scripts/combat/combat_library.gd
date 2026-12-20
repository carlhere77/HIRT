class_name CombatLibrary
extends Resource


@export var attacks: Array[AttackData] = []
@export var weapons: Array[WeaponData] = []

@export var zone_mult: Dictionary = {"bas": 1.6, "govde": 1.0, "sag_kol": 0.7, "sol_kol": 0.7, "sag_bacak": 0.75, "sol_bacak": 0.75}

@export var combos: Array[Dictionary] = []

@export var styles: Dictionary = {}
