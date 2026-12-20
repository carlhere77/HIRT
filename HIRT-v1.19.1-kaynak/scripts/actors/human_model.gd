class_name HumanModel
extends Node3D











var look: Dictionary = {}
var mp_yerel: = false   # yerel oyuncunun modeli: animasyon olayları ağa iletilir
var _hip_l: Node3D
var _hip_r: Node3D
var _kn_l: Node3D
var _kn_r: Node3D
var _sh_l: Node3D
var _sh_r: Node3D
var _el_l: Node3D
var _el_r: Node3D
var _pel: Node3D = null
var _torso: Node3D

var _coat_hem: Node3D
var _head: Node3D
var _mats: Dictionary = {}
var _buf: Dictionary = {}
var _phase: = 0.0
var knocked: = false
var pose: = ""
var _pose_t: = -1.0
var _look_target: Variant = null
var _base_hunch: = 0.0
var _seat_drop: = 0.0
var crouch: = false
var cover_crouch: = false
var peek_lean: = 0.0
var _peek_s: = 0.0
var hand_r: Node3D
var _hand_fingers: Dictionary = {}
var _grip: Dictionary = {"l": 0.22, "r": 0.22}
var _hand_rig: Dictionary = {}
var _tesbih: Node3D
var _hand_t: = 0.0
var hand_l: Node3D
var _mag_prop: MeshInstance3D = null
var _mag_dropped: = false
var weapon_id: = ""

var _lids: Array = []
var _jaw: Node3D
var _uzi_face: MeshInstance3D
var _an_l: Node3D
var _an_r: Node3D
var _blink_t: = 2.0
var _blink: = 0.0
var _talk_t: = 0.0
var _breath: = 0.0
var _idle_t: = 0.0
var _glance_t: = 2.0
var _glance: = Vector2.ZERO
var _sh_base_y: = 0.47
var _base_meshes: Array = []
var _shadows: = true

var _act: = ""
var _act_t: = 0.0
var _bob_seed: = randf() * TAU
var _act_dur: = 0.0
var _act_mirror: = false
var _drop: = 0.0
var aim_pitch: = 0.0
var muzzle: Marker3D = null

const DETAIL_RANGE: = 22.0
const FAR_RANGE: = 85.0
const IMP_RANGE: = 36.0
const HAND_RANGE: = 14.0



const ADDITIVE_ACTS: = ["recoil", "recoil_big", "recoil_shotgun", "recoil_smg", "pump"]
const MELEE_ACTS: = ["kick_front", "kick_round", "kick_low", "stomp", "knee", "elbow", "headbutt", "shove", "grab", "throw", "sweep", "run_attack", "dodge_back", "dodge_side", "slip", "parry", "knife_overhead", "jab", "cross", "hook", "uppercut", "upper2", "body", "haymaker", "slash", "backslash", "thrust", "lunge_stab", "stab", "swing", "swing_back", "bat_chop", "bat_power"]



const ACTIONS: = {


	"kick_front": [[0.0, {}], 
		[0.18, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.12, 0.05, 0.0), "hr": Vector3(-1.35, 0.0, 0.05), "kr": Vector3(1.95, 0.0, 0.0), "hl": Vector3(0.05, 0.0, 0.0), "kl": Vector3(0.25, 0.0, 0.0), "drop": 0.03, "head": Vector3(0.15, 0.0, 0.0)}, "in"], 
		[0.42, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.32, 0.1, 0.0), "hr": Vector3(-1.6, 0.0, 0.04), "kr": Vector3(0.12, 0.0, 0.0), "hl": Vector3(0.12, 0.0, 0.0), "kl": Vector3(0.18, 0.0, 0.0), "lunge": 0.12, "head": Vector3(0.25, 0.0, 0.0)}, "in"], 
		[0.58, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.28, 0.1, 0.0), "hr": Vector3(-1.55, 0.0, 0.04), "kr": Vector3(0.2, 0.0, 0.0), "hl": Vector3(0.1, 0.0, 0.0), "kl": Vector3(0.2, 0.0, 0.0), "lunge": 0.12}], 
		[0.78, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.05, 0.0, 0.0), "hr": Vector3(-0.9, 0.0, 0.0), "kr": Vector3(1.6, 0.0, 0.0), "kl": Vector3(0.25, 0.0, 0.0), "drop": 0.02}, "out"], 
		[1.0, {}]], 
	"kick_round": [[0.0, {}], 
		[0.2, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.1, 0.35, 0.15), "hr": Vector3(-0.9, 0.0, 0.95), "kr": Vector3(2.0, 0.0, 0.0), "hl": Vector3(0.05, 0.0, -0.05), "kl": Vector3(0.3, 0.0, 0.0), "drop": 0.04}, "in"], 
		[0.44, {"sr": Vector3(-0.4, 0.0, 0.5), "er": Vector3(-0.9, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.1, -0.7, 0.45), "hr": Vector3(-0.75, 0.0, 1.5), "kr": Vector3(0.2, 0.0, 0.0), "hl": Vector3(0.1, 0.0, -0.15), "kl": Vector3(0.22, 0.0, 0.0), "lunge": 0.06, "head": Vector3(0.1, 0.4, -0.3)}, "in"], 
		[0.6, {"sr": Vector3(-0.4, 0.0, 0.5), "er": Vector3(-0.9, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.1, -0.85, 0.4), "hr": Vector3(-0.7, 0.0, 1.35), "kr": Vector3(0.5, 0.0, 0.0), "hl": Vector3(0.1, 0.0, -0.15), "kl": Vector3(0.25, 0.0, 0.0), "lunge": 0.05}], 
		[0.8, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.0, -0.3, 0.05), "hr": Vector3(-0.4, 0.0, 0.2), "kr": Vector3(1.2, 0.0, 0.0), "kl": Vector3(0.25, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"kick_low": [[0.0, {}], 
		[0.22, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.0, 0.3, 0.0), "hr": Vector3(-0.2, 0.0, 0.45), "kr": Vector3(1.2, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0), "drop": 0.05}, "in"], 
		[0.46, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.05, -0.6, 0.1), "hr": Vector3(-0.55, 0.0, 0.75), "kr": Vector3(0.2, 0.0, 0.0), "hl": Vector3(0.05, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0), "drop": 0.06, "lunge": 0.06}, "in"], 
		[0.62, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.05, -0.7, 0.08), "hr": Vector3(-0.4, 0.0, 0.5), "kr": Vector3(0.4, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0), "drop": 0.05}], 
		[0.85, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.0, -0.15, 0.0), "hr": Vector3(-0.1, 0.0, 0.1), "kr": Vector3(0.6, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"stomp": [[0.0, {}], 
		[0.3, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.35, 0.0, 0.0), "head": Vector3(0.5, 0.0, 0.0), "hr": Vector3(-1.3, 0.0, 0.0), "kr": Vector3(1.9, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0), "drop": 0.04}, "in"], 
		[0.5, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.4, 0.0, 0.0), "head": Vector3(0.55, 0.0, 0.0), "hr": Vector3(-0.45, 0.0, 0.0), "kr": Vector3(0.2, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "drop": 0.08, "lunge": 0.12}, "in"], 
		[0.75, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.25, 0.0, 0.0), "hr": Vector3(-0.2, 0.0, 0.0), "kr": Vector3(0.4, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"knee": [[0.0, {}], 
		[0.2, {"sr": Vector3(-1.35, 0.0, -0.25), "er": Vector3(-1.1, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, 0.25), "el": Vector3(-1.1, 0.0, 0.0), "torso": Vector3(0.15, 0.0, 0.0), "lunge": 0.12, "hr": Vector3(-0.5, 0.0, 0.0), "kr": Vector3(1.0, 0.0, 0.0), "kl": Vector3(0.2, 0.0, 0.0)}], 
		[0.42, {"sr": Vector3(-0.95, 0.0, -0.2), "er": Vector3(-1.6, 0.0, 0.0), "sl": Vector3(-0.95, 0.0, 0.2), "el": Vector3(-1.6, 0.0, 0.0), "torso": Vector3(0.32, 0.0, 0.0), "lunge": 0.2, "hr": Vector3(-1.85, 0.0, 0.0), "kr": Vector3(2.25, 0.0, 0.0), "hl": Vector3(0.12, 0.0, 0.0), "kl": Vector3(0.15, 0.0, 0.0), "head": Vector3(0.25, 0.0, 0.0)}, "in"], 
		[0.6, {"sr": Vector3(-1.0, 0.0, -0.2), "er": Vector3(-1.5, 0.0, 0.0), "sl": Vector3(-1.0, 0.0, 0.2), "el": Vector3(-1.5, 0.0, 0.0), "torso": Vector3(0.28, 0.0, 0.0), "lunge": 0.18, "hr": Vector3(-1.6, 0.0, 0.0), "kr": Vector3(2.1, 0.0, 0.0), "kl": Vector3(0.2, 0.0, 0.0)}], 
		[0.82, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.08, 0.0, 0.0), "hr": Vector3(-0.4, 0.0, 0.0), "kr": Vector3(0.7, 0.0, 0.0), "kl": Vector3(0.2, 0.0, 0.0), "lunge": 0.05}, "out"], 
		[1.0, {}]], 
	"elbow": [[0.0, {}], 
		[0.22, {"sr": Vector3(-1.0, 0.0, 0.3), "er": Vector3(-2.6, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.05, 0.35, 0.0), "hr": Vector3(-0.1, 0.0, 0.1), "kr": Vector3(0.35, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0), "drop": 0.03}, "in"], 
		[0.42, {"sr": Vector3(-1.5, 0.0, 1.25), "er": Vector3(-2.75, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.18, -0.8, 0.05), "hr": Vector3(-0.25, 0.0, 0.12), "kr": Vector3(0.45, 0.0, 0.0), "hl": Vector3(-0.2, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0), "lunge": 0.16, "drop": 0.04, "head": Vector3(0.1, -0.3, 0.0)}, "in"], 
		[0.58, {"sr": Vector3(-1.45, 0.0, 1.1), "er": Vector3(-2.75, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.18, -0.9, 0.05), "kr": Vector3(0.4, 0.0, 0.0), "kl": Vector3(0.35, 0.0, 0.0), "lunge": 0.15}], 
		[0.82, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.05, -0.25, 0.0), "kr": Vector3(0.3, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"headbutt": [[0.0, {}], 
		[0.28, {"sr": Vector3(-1.35, 0.0, -0.3), "er": Vector3(-1.0, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, 0.3), "el": Vector3(-1.0, 0.0, 0.0), "torso": Vector3(-0.3, 0.0, 0.0), "head": Vector3(-0.35, 0.0, 0.0), "lunge": 0.05, "kl": Vector3(0.25, 0.0, 0.0), "kr": Vector3(0.25, 0.0, 0.0)}], 
		[0.45, {"sr": Vector3(-1.1, 0.0, -0.3), "er": Vector3(-1.6, 0.0, 0.0), "sl": Vector3(-1.1, 0.0, 0.3), "el": Vector3(-1.6, 0.0, 0.0), "torso": Vector3(0.55, 0.0, 0.0), "head": Vector3(0.45, 0.0, 0.0), "lunge": 0.26, "hl": Vector3(-0.3, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "kr": Vector3(0.35, 0.0, 0.0), "drop": 0.03}, "in"], 
		[0.6, {"sr": Vector3(-1.1, 0.0, -0.3), "er": Vector3(-1.6, 0.0, 0.0), "sl": Vector3(-1.1, 0.0, 0.3), "el": Vector3(-1.6, 0.0, 0.0), "torso": Vector3(0.45, 0.0, 0.0), "head": Vector3(0.3, 0.0, 0.0), "lunge": 0.22, "kl": Vector3(0.4, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0)}], 
		[0.85, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.1, 0.0, 0.0), "lunge": 0.06}, "out"], 
		[1.0, {}]], 
	"shove": [[0.0, {}], 
		[0.22, {"sr": Vector3(-1.05, 0.0, -0.2), "er": Vector3(-2.2, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.2), "el": Vector3(-2.2, 0.0, 0.0), "torso": Vector3(-0.05, 0.0, 0.0), "hl": Vector3(-0.2, 0.0, 0.0), "kl": Vector3(0.35, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0), "drop": 0.03}], 
		[0.42, {"sr": Vector3(-1.55, 0.0, -0.18), "er": Vector3(-0.15, 0.0, 0.0), "sl": Vector3(-1.55, 0.0, 0.18), "el": Vector3(-0.15, 0.0, 0.0), "torso": Vector3(0.3, 0.0, 0.0), "lunge": 0.32, "hl": Vector3(-0.65, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "hr": Vector3(0.3, 0.0, 0.0), "kr": Vector3(0.25, 0.0, 0.0), "drop": 0.05}, "in"], 
		[0.6, {"sr": Vector3(-1.5, 0.0, -0.18), "er": Vector3(-0.3, 0.0, 0.0), "sl": Vector3(-1.5, 0.0, 0.18), "el": Vector3(-0.3, 0.0, 0.0), "torso": Vector3(0.25, 0.0, 0.0), "lunge": 0.3, "hl": Vector3(-0.6, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0), "hr": Vector3(0.3, 0.0, 0.0), "kr": Vector3(0.25, 0.0, 0.0)}], 
		[0.85, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.05, 0.0, 0.0), "lunge": 0.08, "kl": Vector3(0.2, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"grab": [[0.0, {}], 
		[0.35, {"sr": Vector3(-1.55, 0.0, -0.15), "er": Vector3(-0.6, 0.0, 0.0), "sl": Vector3(-1.55, 0.0, 0.15), "el": Vector3(-0.6, 0.0, 0.0), "torso": Vector3(0.25, 0.0, 0.0), "lunge": 0.3, "hl": Vector3(-0.5, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0), "kr": Vector3(0.25, 0.0, 0.0), "drop": 0.03}, "in"], 
		[0.7, {"sr": Vector3(-1.35, 0.0, -0.35), "er": Vector3(-1.25, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, 0.35), "el": Vector3(-1.25, 0.0, 0.0), "torso": Vector3(0.12, 0.0, 0.0), "lunge": 0.12, "kl": Vector3(0.25, 0.0, 0.0), "kr": Vector3(0.25, 0.0, 0.0)}], 
		[1.0, {"sr": Vector3(-1.35, 0.0, -0.35), "er": Vector3(-1.25, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, 0.35), "el": Vector3(-1.25, 0.0, 0.0), "torso": Vector3(0.1, 0.0, 0.0), "lunge": 0.08}]], 
	"throw": [[0.0, {"sr": Vector3(-1.35, 0.0, -0.35), "er": Vector3(-1.25, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, 0.35), "el": Vector3(-1.25, 0.0, 0.0), "torso": Vector3(0.1, 0.0, 0.0)}], 
		[0.3, {"sr": Vector3(-1.2, 0.0, 0.2), "er": Vector3(-1.4, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, 0.5), "el": Vector3(-1.0, 0.0, 0.0), "torso": Vector3(0.15, 0.55, 0.0), "hl": Vector3(-0.3, 0.0, 0.0), "kl": Vector3(0.55, 0.0, 0.0), "kr": Vector3(0.5, 0.0, 0.0), "drop": 0.08}], 
		[0.58, {"sr": Vector3(-0.6, 0.0, 0.6), "er": Vector3(-0.8, 0.0, 0.0), "sl": Vector3(-1.6, 0.0, -0.2), "el": Vector3(-0.5, 0.0, 0.0), "torso": Vector3(0.35, -0.9, 0.1), "hr": Vector3(-0.3, 0.0, 0.3), "kl": Vector3(0.5, 0.0, 0.0), "kr": Vector3(0.4, 0.0, 0.0), "drop": 0.08, "lunge": 0.15}, "in"], 
		[0.85, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.15, -0.4, 0.0), "kl": Vector3(0.3, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"sweep": [[0.0, {}], 
		[0.25, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-0.6, 0.0, -0.3), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.35, 0.4, 0.0), "hl": Vector3(-0.7, 0.0, 0.0), "kl": Vector3(1.35, 0.0, 0.0), "hr": Vector3(-0.4, 0.0, 0.6), "kr": Vector3(0.6, 0.0, 0.0), "drop": 0.22}], 
		[0.5, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-0.5, 0.0, -0.4), "el": Vector3(-1.2, 0.0, 0.0), "torso": Vector3(0.4, -0.7, 0.0), "hl": Vector3(-0.75, 0.0, 0.0), "kl": Vector3(1.45, 0.0, 0.0), "hr": Vector3(-0.5, 0.0, -0.4), "kr": Vector3(0.15, 0.0, 0.0), "drop": 0.26, "lunge": 0.1}, "in"], 
		[0.72, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.3, -0.8, 0.0), "hl": Vector3(-0.6, 0.0, 0.0), "kl": Vector3(1.2, 0.0, 0.0), "hr": Vector3(-0.3, 0.0, -0.2), "kr": Vector3(0.6, 0.0, 0.0), "drop": 0.2}], 
		[1.0, {}]], 
	"run_attack": [[0.0, {}], 
		[0.2, {"sr": Vector3(-0.7, 0.0, 0.15), "er": Vector3(-2.0, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.15, 0.4, 0.0), "hl": Vector3(-0.8, 0.0, 0.0), "kl": Vector3(0.35, 0.0, 0.0), "hr": Vector3(0.45, 0.0, 0.0), "kr": Vector3(1.2, 0.0, 0.0), "drop": 0.04}], 
		[0.42, {"sl": Vector3(-1.1, 0.0, 0.12), "el": Vector3(-2.4, 0.0, 0.0), "sr": Vector3(-1.6, 0.0, 0.0), "er": Vector3(-0.12, 0.0, 0.0), "torso": Vector3(0.38, -0.65, 0.05), "lunge": 0.42, "hl": Vector3(-0.9, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "hr": Vector3(0.5, 0.0, 0.0), "kr": Vector3(0.6, 0.0, 0.0), "head": Vector3(0.15, 0.0, 0.0), "drop": 0.05}, "in"], 
		[0.6, {"sl": Vector3(-1.1, 0.0, 0.12), "el": Vector3(-2.4, 0.0, 0.0), "sr": Vector3(-1.5, 0.0, 0.0), "er": Vector3(-0.3, 0.0, 0.0), "torso": Vector3(0.32, -0.6, 0.05), "lunge": 0.38, "hl": Vector3(-0.8, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "hr": Vector3(0.4, 0.0, 0.0), "kr": Vector3(0.5, 0.0, 0.0)}], 
		[0.85, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.1, -0.15, 0.0), "lunge": 0.1}, "out"], 
		[1.0, {}]], 
	"dodge_back": [[0.0, {}], 
		[0.25, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.3, 0.0, 0.0), "head": Vector3(-0.25, 0.0, 0.0), "hl": Vector3(0.35, 0.0, 0.0), "kl": Vector3(0.6, 0.0, 0.0), "hr": Vector3(-0.2, 0.0, 0.0), "kr": Vector3(0.5, 0.0, 0.0), "lunge": -0.18, "drop": 0.08}, "in"], 
		[0.6, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(-0.15, 0.0, 0.0), "hl": Vector3(0.2, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "kr": Vector3(0.45, 0.0, 0.0), "lunge": -0.1, "drop": 0.06}], 
		[1.0, {}]], 
	"dodge_side": [[0.0, {}], 
		[0.25, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.15, 0.2, 0.35), "head": Vector3(0.1, 0.0, 0.2), "hl": Vector3(-0.15, 0.0, -0.3), "kl": Vector3(0.75, 0.0, 0.0), "hr": Vector3(-0.1, 0.0, 0.15), "kr": Vector3(0.6, 0.0, 0.0), "drop": 0.14}, "in"], 
		[0.6, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.1, 0.1, 0.25), "hl": Vector3(-0.1, 0.0, -0.2), "kl": Vector3(0.6, 0.0, 0.0), "kr": Vector3(0.5, 0.0, 0.0), "drop": 0.1}], 
		[1.0, {}]], 
	"slip": [[0.0, {}], 
		[0.3, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.38, 0.25, 0.25), "head": Vector3(0.2, 0.0, 0.0), "kl": Vector3(0.85, 0.0, 0.0), "kr": Vector3(0.8, 0.0, 0.0), "hl": Vector3(-0.45, 0.0, 0.0), "hr": Vector3(-0.3, 0.0, 0.0), "drop": 0.18}, "in"], 
		[0.65, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "torso": Vector3(0.3, 0.1, 0.15), "kl": Vector3(0.7, 0.0, 0.0), "kr": Vector3(0.65, 0.0, 0.0), "hl": Vector3(-0.35, 0.0, 0.0), "hr": Vector3(-0.25, 0.0, 0.0), "drop": 0.14}], 
		[1.0, {}]], 
	"parry": [[0.0, {}], 
		[0.25, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.7, 0.0, -0.7), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(-0.05, 0.3, 0.0)}, "in"], 
		[0.5, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.2, 0.0, 0.45), "el": Vector3(-1.8, 0.0, 0.0), "torso": Vector3(0.05, 0.45, 0.0), "kl": Vector3(0.3, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0)}], 
		[1.0, {}]], 
	"hit_gut": [[0.0, {}], 
		[0.18, {"torso": Vector3(0.85, 0.0, 0.0), "head": Vector3(0.3, 0.0, 0.0), "sl": Vector3(-0.6, 0.0, 0.55), "el": Vector3(-2.0, 0.0, 0.0), "sr": Vector3(-0.6, 0.0, -0.55), "er": Vector3(-2.0, 0.0, 0.0), "kl": Vector3(0.7, 0.0, 0.0), "kr": Vector3(0.7, 0.0, 0.0), "hl": Vector3(-0.35, 0.0, 0.0), "hr": Vector3(-0.35, 0.0, 0.0), "drop": 0.12, "lunge": -0.1}, "in"], 
		[0.55, {"torso": Vector3(0.7, 0.0, 0.0), "head": Vector3(0.15, 0.0, 0.0), "sl": Vector3(-0.5, 0.0, 0.5), "el": Vector3(-2.0, 0.0, 0.0), "sr": Vector3(-0.5, 0.0, -0.5), "er": Vector3(-2.0, 0.0, 0.0), "kl": Vector3(0.6, 0.0, 0.0), "kr": Vector3(0.6, 0.0, 0.0), "hl": Vector3(-0.3, 0.0, 0.0), "hr": Vector3(-0.3, 0.0, 0.0), "drop": 0.1}], 
		[0.85, {"torso": Vector3(0.3, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0)}, "out"], 
		[1.0, {}]], 
	"hit_knockback": [[0.0, {}], 
		[0.12, {"torso": Vector3(-0.5, 0.15, 0.0), "head": Vector3(-0.6, 0.0, 0.0), "sl": Vector3(-0.5, 0.0, -0.9), "sr": Vector3(-0.6, 0.0, 0.9), "el": Vector3(-0.5, 0.0, 0.0), "er": Vector3(-0.5, 0.0, 0.0), "lunge": -0.25, "hr": Vector3(0.35, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0), "kl": Vector3(0.4, 0.0, 0.0)}, "in"], 
		[0.35, {"torso": Vector3(-0.3, 0.05, 0.0), "head": Vector3(-0.2, 0.0, 0.0), "sl": Vector3(-0.4, 0.0, -0.6), "sr": Vector3(-0.4, 0.0, 0.6), "lunge": -0.18, "hl": Vector3(0.4, 0.0, 0.0), "kl": Vector3(0.5, 0.0, 0.0), "hr": Vector3(-0.2, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0), "drop": 0.05}], 
		[0.6, {"torso": Vector3(0.0, 0.0, 0.0), "hr": Vector3(0.3, 0.0, 0.0), "kr": Vector3(0.5, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0), "lunge": -0.06, "drop": 0.04}], 
		[1.0, {}]], 
	"hit_leg": [[0.0, {}], 
		[0.2, {"torso": Vector3(0.25, 0.0, -0.2), "head": Vector3(0.15, 0.0, 0.0), "hl": Vector3(-0.6, 0.0, 0.0), "kl": Vector3(1.4, 0.0, 0.0), "kr": Vector3(0.4, 0.0, 0.0), "drop": 0.16, "sl": Vector3(-0.4, 0.0, -0.6), "el": Vector3(-0.8, 0.0, 0.0)}, "in"], 
		[0.6, {"torso": Vector3(0.15, 0.0, -0.1), "hl": Vector3(-0.4, 0.0, 0.0), "kl": Vector3(1.0, 0.0, 0.0), "kr": Vector3(0.35, 0.0, 0.0), "drop": 0.1}], 
		[1.0, {}]], 
	"hit_spin": [[0.0, {}], 
		[0.16, {"torso": Vector3(-0.1, 1.0, 0.15), "head": Vector3(0.0, 0.7, 0.0), "sl": Vector3(-0.4, 0.0, -0.9), "sr": Vector3(-0.7, 0.0, 0.6), "el": Vector3(-0.6, 0.0, 0.0), "er": Vector3(-0.9, 0.0, 0.0), "kl": Vector3(0.5, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0), "drop": 0.05}, "in"], 
		[0.5, {"torso": Vector3(0.15, 0.5, 0.1), "head": Vector3(0.15, 0.3, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "kr": Vector3(0.35, 0.0, 0.0), "drop": 0.06}], 
		[1.0, {}]], 
	"hit_wall": [[0.0, {}], 
		[0.1, {"torso": Vector3(-0.35, 0.0, 0.0), "head": Vector3(-0.5, 0.0, 0.0), "sl": Vector3(-0.2, 0.0, -1.0), "sr": Vector3(-0.2, 0.0, 1.0), "el": Vector3(-0.3, 0.0, 0.0), "er": Vector3(-0.3, 0.0, 0.0), "lunge": -0.2}, "in"], 
		[0.35, {"torso": Vector3(0.5, 0.0, 0.0), "head": Vector3(0.4, 0.0, 0.0), "sl": Vector3(-0.3, 0.0, -0.3), "sr": Vector3(-0.3, 0.0, 0.3), "kl": Vector3(0.8, 0.0, 0.0), "kr": Vector3(0.75, 0.0, 0.0), "hl": Vector3(-0.4, 0.0, 0.0), "hr": Vector3(-0.35, 0.0, 0.0), "drop": 0.15}, "out"], 
		[0.75, {"torso": Vector3(0.3, 0.0, 0.0), "kl": Vector3(0.5, 0.0, 0.0), "kr": Vector3(0.5, 0.0, 0.0), "hl": Vector3(-0.25, 0.0, 0.0), "hr": Vector3(-0.25, 0.0, 0.0), "drop": 0.08}], 
		[1.0, {}]], 
	"getup_back": [[0.0, {"hl": Vector3(-1.6, 0.0, -0.2), "hr": Vector3(-1.4, 0.0, 0.2), "kl": Vector3(2.3, 0.0, 0.0), "kr": Vector3(2.2, 0.0, 0.0), "torso": Vector3(0.3, 0.0, 0.0), "sl": Vector3(0.3, 0.0, -0.5), "sr": Vector3(0.3, 0.0, 0.5), "el": Vector3(-0.3, 0.0, 0.0), "er": Vector3(-0.3, 0.0, 0.0), "drop": 0.55}], 
		[0.35, {"hl": Vector3(-1.5, 0.0, -0.2), "hr": Vector3(-0.6, 0.0, 0.1), "kl": Vector3(2.1, 0.0, 0.0), "kr": Vector3(1.0, 0.0, 0.0), "torso": Vector3(0.55, 0.0, 0.0), "sl": Vector3(-0.4, 0.0, -0.4), "sr": Vector3(0.2, 0.0, 0.4), "el": Vector3(-0.4, 0.0, 0.0), "drop": 0.42}], 
		[0.65, {"hl": Vector3(-0.9, 0.0, 0.0), "hr": Vector3(-0.5, 0.0, 0.0), "kl": Vector3(1.3, 0.0, 0.0), "kr": Vector3(0.9, 0.0, 0.0), "torso": Vector3(0.45, 0.0, 0.0), "sl": Vector3(-0.9, 0.0, -0.2), "sr": Vector3(-0.6, 0.0, 0.2), "el": Vector3(-1.0, 0.0, 0.0), "er": Vector3(-1.0, 0.0, 0.0), "drop": 0.2}], 
		[0.88, {"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0), "sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0), "hl": Vector3(-0.3, 0.0, 0.0), "kl": Vector3(0.5, 0.0, 0.0), "kr": Vector3(0.4, 0.0, 0.0), "torso": Vector3(0.15, 0.0, 0.0), "drop": 0.05}, "out"], 
		[1.0, {}]], 
	"knife_overhead": [[0.0, {}], 
		[0.3, {"sr": Vector3(-2.8, 0.0, 0.2), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-1.2, 0.0, 0.3), "el": Vector3(-1.5, 0.0, 0.0), "torso": Vector3(-0.2, 0.25, 0.0), "head": Vector3(0.1, 0.0, 0.0), "kl": Vector3(0.25, 0.0, 0.0), "kr": Vector3(0.25, 0.0, 0.0)}], 
		[0.5, {"sr": Vector3(-0.9, 0.0, 0.0), "er": Vector3(-0.4, 0.0, 0.0), "sl": Vector3(-0.9, 0.0, 0.3), "el": Vector3(-1.8, 0.0, 0.0), "torso": Vector3(0.45, -0.35, 0.0), "lunge": 0.28, "hl": Vector3(-0.5, 0.0, 0.0), "kl": Vector3(0.45, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0), "drop": 0.05}, "in"], 
		[0.8, {"sr": Vector3(-0.9, 0.0, 0.0), "er": Vector3(-0.6, 0.0, 0.0), "torso": Vector3(0.3, -0.2, 0.0), "lunge": 0.15}, "out"], 
		[1.0, {}]], 
	"taunt": [[0.0, {}], 
		[0.2, {"sr": Vector3(-1.3, 0.0, 0.3), "er": Vector3(-0.6, 0.0, 0.0), "torso": Vector3(-0.1, 0.0, 0.0), "head": Vector3(-0.15, 0.0, 0.0)}], 
		[0.4, {"sr": Vector3(-1.4, 0.0, 0.3), "er": Vector3(-1.9, 0.0, 0.0), "torso": Vector3(-0.12, 0.0, 0.0), "head": Vector3(-0.15, 0.0, 0.0)}], 
		[0.6, {"sr": Vector3(-1.3, 0.0, 0.3), "er": Vector3(-0.6, 0.0, 0.0), "torso": Vector3(-0.1, 0.0, 0.0)}], 
		[0.8, {"sr": Vector3(-1.4, 0.0, 0.3), "er": Vector3(-1.9, 0.0, 0.0)}], 
		[1.0, {}]], 
	"pickup": [[0.0, {}], 
		[0.4, {"torso": Vector3(0.75, 0.0, 0.0), "head": Vector3(0.3, 0.0, 0.0), "sr": Vector3(-1.0, 0.0, 0.15), "er": Vector3(-0.2, 0.0, 0.0), "sl": Vector3(-0.3, 0.0, -0.2), "el": Vector3(-0.5, 0.0, 0.0), "hl": Vector3(-0.9, 0.0, 0.0), "hr": Vector3(-0.7, 0.0, 0.0), "kl": Vector3(1.4, 0.0, 0.0), "kr": Vector3(1.2, 0.0, 0.0), "drop": 0.3}], 
		[0.6, {"torso": Vector3(0.7, 0.0, 0.0), "sr": Vector3(-1.1, 0.0, 0.15), "er": Vector3(-0.9, 0.0, 0.0), "hl": Vector3(-0.9, 0.0, 0.0), "hr": Vector3(-0.7, 0.0, 0.0), "kl": Vector3(1.4, 0.0, 0.0), "kr": Vector3(1.2, 0.0, 0.0), "drop": 0.3}], 
		[1.0, {}]], 
	"hook": [[0.0, {}], 
		[0.06, {"torso": Vector3(-0.027, 0.15, -0.033), "sr": Vector3(-0.888, 0.0, -0.02), "er": Vector3(-2.343, 0.0, 0.091), "sl": Vector3(-0.89, 0.0, 0.108), "el": Vector3(-2.191, 0.0, 0.134), "hr": Vector3(-0.06, 0.0, 0.085), "kr": Vector3(0.126, 0.0, -0.015), "hl": Vector3(-0.056, 0.0, -0.027), "kl": Vector3(0.187, 0.0, -0.055), "head": Vector3(0.21, 0.0, 0.0), "lunge": 0.0}], 
		[0.119, {"torso": Vector3(-0.047, 0.297, -0.065), "sr": Vector3(-0.865, 0.0, 0.127), "er": Vector3(-2.214, 0.0, 0.124), "sl": Vector3(-0.869, 0.0, 0.089), "el": Vector3(-2.167, 0.0, 0.141), "hr": Vector3(-0.118, 0.0, 0.151), "kr": Vector3(0.262, 0.0, -0.018), "hl": Vector3(-0.13, 0.0, -0.06), "kl": Vector3(0.374, 0.0, -0.092), "head": Vector3(0.144, 0.0, 0.0), "lunge": -0.004}], 
		[0.177, {"torso": Vector3(-0.046, 0.443, -0.074), "sr": Vector3(-0.841, 0.0, 0.322), "er": Vector3(-2.036, 0.0, 0.135), "sl": Vector3(-0.87, 0.0, 0.067), "el": Vector3(-2.148, 0.0, 0.143), "hr": Vector3(-0.168, 0.0, 0.201), "kr": Vector3(0.397, 0.0, -0.013), "hl": Vector3(-0.24, 0.0, -0.111), "kl": Vector3(0.585, 0.0, -0.109), "head": Vector3(0.057, 0.0, 0.0), "lunge": -0.016}], 
		[0.236, {"torso": Vector3(-0.056, 0.491, -0.014), "sr": Vector3(-0.825, 0.0, 0.482), "er": Vector3(-1.873, 0.0, 0.122), "sl": Vector3(-0.864, 0.0, 0.036), "el": Vector3(-2.146, 0.0, 0.133), "hr": Vector3(-0.182, 0.0, 0.227), "kr": Vector3(0.488, 0.0, 0.005), "hl": Vector3(-0.345, 0.0, -0.146), "kl": Vector3(0.749, 0.0, -0.116), "head": Vector3(0.054, 0.0, 0.0), "lunge": -0.027}], 
		[0.295, {"torso": Vector3(-0.03, 0.3, 0.0), "sr": Vector3(-0.849, 0.0, 0.558), "er": Vector3(-1.832, 0.0, 0.077), "sl": Vector3(-0.873, 0.0, 0.029), "el": Vector3(-2.135, 0.0, 0.118), "hr": Vector3(-0.185, 0.0, 0.219), "kr": Vector3(0.498, 0.0, 0.023), "hl": Vector3(-0.368, 0.0, -0.16), "kl": Vector3(0.749, 0.0, -0.096), "head": Vector3(0.02, 0.0, 0.0), "lunge": -0.039}], 
		[0.353, {"torso": Vector3(-0.025, 0.156, 0.019), "sr": Vector3(-1.016, 0.0, 0.7), "er": Vector3(-1.699, 0.0, 0.032), "sl": Vector3(-0.863, 0.0, 0.027), "el": Vector3(-2.149, 0.0, 0.092), "hr": Vector3(-0.215, 0.0, 0.215), "kr": Vector3(0.534, 0.0, 0.032), "hl": Vector3(-0.368, 0.0, -0.16), "kl": Vector3(0.732, 0.0, -0.079), "head": Vector3(0.048, 0.0, 0.0), "lunge": -0.051}], 
		[0.412, {"torso": Vector3(0.019, -0.01, 0.028), "sr": Vector3(-1.234, 0.0, 0.903), "er": Vector3(-1.503, 0.0, -0.007), "sl": Vector3(-0.87, 0.0, 0.03), "el": Vector3(-2.151, 0.0, 0.082), "hr": Vector3(-0.249, 0.0, 0.212), "kr": Vector3(0.573, 0.0, 0.034), "hl": Vector3(-0.396, 0.0, -0.162), "kl": Vector3(0.753, 0.0, -0.072), "head": Vector3(0.0, 0.0, 0.0), "lunge": -0.063}], 
		[0.471, {"torso": Vector3(0.064, -0.143, 0.019), "sr": Vector3(-1.314, 0.0, 0.911), "er": Vector3(-1.446, 0.0, -0.048), "sl": Vector3(-0.87, 0.0, 0.046), "el": Vector3(-2.158, 0.0, 0.059), "hr": Vector3(-0.259, 0.0, 0.211), "kr": Vector3(0.586, 0.0, 0.043), "hl": Vector3(-0.433, 0.0, -0.168), "kl": Vector3(0.769, 0.0, -0.069), "head": Vector3(-0.002, 0.0, 0.0), "lunge": -0.075}], 
		[0.529, {"torso": Vector3(0.089, -0.28, 0.034), "sr": Vector3(-1.302, 0.0, 0.662), "er": Vector3(-1.561, 0.0, -0.078), "sl": Vector3(-0.866, 0.0, 0.054), "el": Vector3(-2.157, 0.0, 0.053), "hr": Vector3(-0.249, 0.0, 0.202), "kr": Vector3(0.58, 0.0, 0.052), "hl": Vector3(-0.445, 0.0, -0.165), "kl": Vector3(0.77, 0.0, -0.069), "head": Vector3(-0.002, 0.0, 0.0), "lunge": -0.076}], 
		[0.588, {"torso": Vector3(0.099, -0.366, 0.071), "sr": Vector3(-1.271, 0.0, 0.384), "er": Vector3(-1.692, 0.0, -0.102), "sl": Vector3(-0.846, 0.0, 0.055), "el": Vector3(-2.158, 0.0, 0.034), "hr": Vector3(-0.235, 0.0, 0.191), "kr": Vector3(0.575, 0.0, 0.064), "hl": Vector3(-0.469, 0.0, -0.178), "kl": Vector3(0.777, 0.0, -0.057), "head": Vector3(0.006, 0.0, 0.0), "lunge": -0.076}], 
		[0.647, {"torso": Vector3(0.114, -0.481, 0.111), "sr": Vector3(-1.241, 0.0, 0.311), "er": Vector3(-1.739, 0.0, -0.118), "sl": Vector3(-0.833, 0.0, 0.057), "el": Vector3(-2.151, 0.0, 0.025), "hr": Vector3(-0.239, 0.0, 0.184), "kr": Vector3(0.595, 0.0, 0.074), "hl": Vector3(-0.466, 0.0, -0.19), "kl": Vector3(0.765, 0.0, -0.051), "head": Vector3(0.019, 0.0, 0.0), "lunge": -0.072}], 
		[0.705, {"torso": Vector3(0.125, -0.55, 0.12), "sr": Vector3(-1.192, 0.0, 0.248), "er": Vector3(-1.817, 0.0, -0.124), "sl": Vector3(-0.815, 0.0, 0.061), "el": Vector3(-2.148, 0.0, 0.01), "hr": Vector3(-0.226, 0.0, 0.173), "kr": Vector3(0.586, 0.0, 0.077), "hl": Vector3(-0.466, 0.0, -0.19), "kl": Vector3(0.755, 0.0, -0.05), "head": Vector3(0.034, 0.0, 0.0), "lunge": -0.07}], 
		[0.764, {"torso": Vector3(0.128, -0.519, 0.113), "sr": Vector3(-1.13, 0.0, 0.156), "er": Vector3(-1.928, 0.0, -0.129), "sl": Vector3(-0.794, 0.0, 0.054), "el": Vector3(-2.164, 0.0, 0.005), "hr": Vector3(-0.191, 0.0, 0.162), "kr": Vector3(0.521, 0.0, 0.078), "hl": Vector3(-0.451, 0.0, -0.177), "kl": Vector3(0.722, 0.0, -0.048), "head": Vector3(0.048, 0.0, 0.0), "lunge": -0.066}], 
		[0.823, {"torso": Vector3(0.1, -0.39, 0.085), "sr": Vector3(-1.064, 0.0, 0.05), "er": Vector3(-2.076, 0.0, -0.126), "sl": Vector3(-0.772, 0.0, 0.051), "el": Vector3(-2.184, 0.0, -0.006), "hr": Vector3(-0.123, 0.0, 0.118), "kr": Vector3(0.361, 0.0, 0.066), "hl": Vector3(-0.335, 0.0, -0.123), "kl": Vector3(0.534, 0.0, -0.048), "head": Vector3(0.06, 0.0, 0.0), "lunge": -0.049}], 
		[0.881, {"torso": Vector3(0.082, -0.261, 0.057), "sr": Vector3(-1.011, 0.0, -0.043), "er": Vector3(-2.211, 0.0, -0.119), "sl": Vector3(-0.764, 0.0, 0.05), "el": Vector3(-2.199, 0.0, -0.013), "hr": Vector3(-0.081, 0.0, 0.083), "kr": Vector3(0.228, 0.0, 0.043), "hl": Vector3(-0.225, 0.0, -0.077), "kl": Vector3(0.364, 0.0, -0.035), "head": Vector3(0.056, 0.0, 0.0), "lunge": -0.035}], 
		[0.94, {"torso": Vector3(0.041, -0.132, 0.029), "sr": Vector3(-0.966, 0.0, -0.112), "er": Vector3(-2.314, 0.0, -0.109), "sl": Vector3(-0.752, 0.0, 0.06), "el": Vector3(-2.229, 0.0, -0.035), "hr": Vector3(-0.037, 0.0, 0.043), "kr": Vector3(0.11, 0.0, 0.023), "hl": Vector3(-0.118, 0.0, -0.034), "kl": Vector3(0.188, 0.0, -0.023), "head": Vector3(0.049, 0.0, 0.0), "lunge": -0.019}], 
		[1.0, {}]], 
	"uppercut": [[0.0, {}], 
		[0.06, {"torso": Vector3(0.024, 0.15, -0.033), "sr": Vector3(-0.757, 0.0, -0.045), "er": Vector3(-2.272, 0.0, 0.156), "sl": Vector3(-0.802, 0.0, 0.013), "el": Vector3(-2.454, 0.0, -0.167), "hr": Vector3(0.019, 0.0, 0.044), "kr": Vector3(0.167, 0.0, -0.045), "hl": Vector3(-0.164, 0.0, 0.01), "kl": Vector3(0.088, 0.0, -0.042), "head": Vector3(0.127, 0.0, 0.0), "lunge": 0.0}], 
		[0.119, {"torso": Vector3(0.064, 0.297, -0.065), "sr": Vector3(-0.625, 0.0, -0.004), "er": Vector3(-2.044, 0.0, 0.151), "sl": Vector3(-0.81, 0.0, 0.01), "el": Vector3(-2.47, 0.0, -0.167), "hr": Vector3(0.057, 0.0, 0.081), "kr": Vector3(0.33, 0.0, -0.088), "hl": Vector3(-0.34, 0.0, 0.016), "kl": Vector3(0.181, 0.0, -0.069), "head": Vector3(0.069, 0.0, 0.0), "lunge": 0.012}], 
		[0.177, {"torso": Vector3(0.091, 0.336, -0.097), "sr": Vector3(-0.457, 0.0, 0.051), "er": Vector3(-1.833, 0.0, 0.126), "sl": Vector3(-0.818, 0.0, 0.012), "el": Vector3(-2.489, 0.0, -0.154), "hr": Vector3(0.108, 0.0, 0.125), "kr": Vector3(0.522, 0.0, -0.14), "hl": Vector3(-0.539, 0.0, 0.028), "kl": Vector3(0.324, 0.0, -0.099), "head": Vector3(0.047, 0.0, 0.0), "lunge": 0.047}], 
		[0.236, {"torso": Vector3(0.113, 0.234, -0.12), "sr": Vector3(-0.298, 0.0, 0.091), "er": Vector3(-1.667, 0.0, 0.112), "sl": Vector3(-0.833, 0.0, 0.005), "el": Vector3(-2.482, 0.0, -0.137), "hr": Vector3(0.164, 0.0, 0.151), "kr": Vector3(0.705, 0.0, -0.148), "hl": Vector3(-0.754, 0.0, 0.03), "kl": Vector3(0.543, 0.0, -0.108), "head": Vector3(0.028, 0.0, 0.0), "lunge": 0.093}], 
		[0.295, {"torso": Vector3(0.098, 0.025, -0.085), "sr": Vector3(-0.19, 0.0, 0.116), "er": Vector3(-1.57, 0.0, 0.113), "sl": Vector3(-0.853, 0.0, -0.006), "el": Vector3(-2.458, 0.0, -0.132), "hr": Vector3(0.208, 0.0, 0.132), "kr": Vector3(0.739, 0.0, -0.107), "hl": Vector3(-0.792, 0.0, 0.024), "kl": Vector3(0.625, 0.0, -0.096), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.133}], 
		[0.353, {"torso": Vector3(0.093, -0.185, -0.028), "sr": Vector3(-0.2, 0.0, 0.118), "er": Vector3(-1.546, 0.0, 0.114), "sl": Vector3(-0.859, 0.0, -0.022), "el": Vector3(-2.452, 0.0, -0.126), "hr": Vector3(0.247, 0.0, 0.111), "kr": Vector3(0.728, 0.0, -0.057), "hl": Vector3(-0.808, 0.0, 0.007), "kl": Vector3(0.679, 0.0, -0.075), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.165}], 
		[0.412, {"torso": Vector3(0.078, -0.396, -0.015), "sr": Vector3(-0.567, 0.0, 0.049), "er": Vector3(-1.59, 0.0, 0.113), "sl": Vector3(-0.869, 0.0, -0.026), "el": Vector3(-2.45, 0.0, -0.137), "hr": Vector3(0.265, 0.0, 0.088), "kr": Vector3(0.718, 0.0, -0.012), "hl": Vector3(-0.792, 0.0, -0.01), "kl": Vector3(0.681, 0.0, -0.059), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.196}], 
		[0.471, {"torso": Vector3(0.068, -0.55, 0.028), "sr": Vector3(-1.004, 0.0, -0.028), "er": Vector3(-1.653, 0.0, 0.121), "sl": Vector3(-0.866, 0.0, -0.045), "el": Vector3(-2.432, 0.0, -0.16), "hr": Vector3(0.253, 0.0, 0.071), "kr": Vector3(0.716, 0.0, 0.012), "hl": Vector3(-0.761, 0.0, -0.01), "kl": Vector3(0.654, 0.0, -0.05), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.218}], 
		[0.529, {"torso": Vector3(0.083, -0.55, 0.013), "sr": Vector3(-1.137, 0.0, -0.007), "er": Vector3(-1.712, 0.0, 0.122), "sl": Vector3(-0.847, 0.0, -0.048), "el": Vector3(-2.415, 0.0, -0.201), "hr": Vector3(0.262, 0.0, 0.066), "kr": Vector3(0.692, 0.0, 0.004), "hl": Vector3(-0.715, 0.0, -0.01), "kl": Vector3(0.623, 0.0, -0.045), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.236}], 
		[0.588, {"torso": Vector3(0.108, -0.55, 0.013), "sr": Vector3(-1.294, 0.0, 0.027), "er": Vector3(-1.869, 0.0, 0.106), "sl": Vector3(-0.812, 0.0, -0.05), "el": Vector3(-2.389, 0.0, -0.261), "hr": Vector3(0.244, 0.0, 0.055), "kr": Vector3(0.673, 0.0, 0.012), "hl": Vector3(-0.708, 0.0, -0.015), "kl": Vector3(0.625, 0.0, -0.037), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.249}], 
		[0.647, {"torso": Vector3(0.113, -0.55, 0.013), "sr": Vector3(-1.411, 0.0, 0.058), "er": Vector3(-1.98, 0.0, 0.069), "sl": Vector3(-0.79, 0.0, -0.045), "el": Vector3(-2.247, 0.0, -0.314), "hr": Vector3(0.271, 0.0, 0.049), "kr": Vector3(0.632, 0.0, 0.014), "hl": Vector3(-0.669, 0.0, -0.021), "kl": Vector3(0.584, 0.0, -0.031), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.262}], 
		[0.705, {"torso": Vector3(0.128, -0.55, 0.027), "sr": Vector3(-1.419, 0.0, 0.08), "er": Vector3(-2.017, 0.0, 0.031), "sl": Vector3(-0.78, 0.0, -0.045), "el": Vector3(-2.002, 0.0, -0.304), "hr": Vector3(0.301, 0.0, 0.044), "kr": Vector3(0.579, 0.0, 0.015), "hl": Vector3(-0.654, 0.0, -0.038), "kl": Vector3(0.579, 0.0, -0.019), "head": Vector3(0.019, 0.0, 0.0), "lunge": 0.28}], 
		[0.764, {"torso": Vector3(0.102, -0.519, 0.064), "sr": Vector3(-1.364, 0.0, 0.078), "er": Vector3(-2.084, 0.0, 0.015), "sl": Vector3(-0.757, 0.0, -0.044), "el": Vector3(-1.885, 0.0, -0.258), "hr": Vector3(0.317, 0.0, 0.041), "kr": Vector3(0.5, 0.0, 0.023), "hl": Vector3(-0.603, 0.0, -0.047), "kl": Vector3(0.55, 0.0, -0.014), "head": Vector3(0.022, 0.0, 0.0), "lunge": 0.281}], 
		[0.823, {"torso": Vector3(0.07, -0.39, 0.059), "sr": Vector3(-1.279, 0.0, 0.068), "er": Vector3(-2.174, 0.0, 0.0), "sl": Vector3(-0.737, 0.0, -0.033), "el": Vector3(-1.84, 0.0, -0.194), "hr": Vector3(0.235, 0.0, 0.035), "kr": Vector3(0.365, 0.0, 0.015), "hl": Vector3(-0.475, 0.0, -0.039), "kl": Vector3(0.461, 0.0, -0.007), "head": Vector3(0.078, 0.0, 0.0), "lunge": 0.221}], 
		[0.881, {"torso": Vector3(0.037, -0.261, 0.045), "sr": Vector3(-1.178, 0.0, 0.054), "er": Vector3(-2.259, 0.0, 0.004), "sl": Vector3(-0.715, 0.0, -0.004), "el": Vector3(-1.84, 0.0, -0.167), "hr": Vector3(0.17, 0.0, 0.026), "kr": Vector3(0.232, 0.0, 0.011), "hl": Vector3(-0.325, 0.0, -0.023), "kl": Vector3(0.334, 0.0, -0.008), "head": Vector3(0.12, 0.0, 0.0), "lunge": 0.154}], 
		[0.94, {"torso": Vector3(0.02, -0.132, 0.029), "sr": Vector3(-1.089, 0.0, 0.044), "er": Vector3(-2.337, 0.0, 0.015), "sl": Vector3(-0.709, 0.0, 0.026), "el": Vector3(-1.857, 0.0, -0.16), "hr": Vector3(0.082, 0.0, 0.018), "kr": Vector3(0.125, 0.0, 0.001), "hl": Vector3(-0.172, 0.0, -0.01), "kl": Vector3(0.185, 0.0, -0.008), "head": Vector3(0.157, 0.0, 0.0), "lunge": 0.079}], 
		[1.0, {}]], 

	"body": [[0.0, {}], 
		[0.26, {"sr": Vector3(-0.55, 0, 0.7), "er": Vector3(-1.9, 0, 0), "sl": Vector3(-1.35, 0, 0.25), "el": Vector3(-2.25, 0, 0), "torso": Vector3(0.4, 0.45, 0), "kl": Vector3(0.75, 0, 0), "kr": Vector3(0.75, 0, 0), "hl": Vector3(-0.5, 0, 0), "hr": Vector3(-0.5, 0, 0), "head": Vector3(0.15, 0, 0)}], 
		[0.46, {"sr": Vector3(-1.05, 0, -0.35), "er": Vector3(-1.3, 0, 0), "sl": Vector3(-1.3, 0, 0.3), "el": Vector3(-2.35, 0, 0), "torso": Vector3(0.48, -0.62, 0), "lunge": 0.2, "kl": Vector3(0.7, 0, 0), "kr": Vector3(0.6, 0, 0), "hl": Vector3(-0.55, 0, 0), "hr": Vector3(-0.3, 0, 0), "head": Vector3(0.18, -0.1, 0)}, "in"], 
		[0.6, {"sr": Vector3(-1.0, 0, -0.5), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.42, -0.72, 0), "lunge": 0.16, "kl": Vector3(0.55, 0, 0), "kr": Vector3(0.5, 0, 0)}], 
		[0.84, {"sr": Vector3(-1.1, 0, 0.1), "er": Vector3(-2.0, 0, 0), "sl": Vector3(-1.35, 0, 0.25), "el": Vector3(-2.25, 0, 0), "torso": Vector3(0.15, -0.1, 0), "kl": Vector3(0.3, 0, 0), "kr": Vector3(0.3, 0, 0)}, "out"], 
		[1.0, {}]], 

	"haymaker": [[0.0, {}], 
		[0.38, {"sr": Vector3(-1.0, 0, 1.45), "er": Vector3(-1.15, 0, 0), "sl": Vector3(-1.45, 0, 0.2), "el": Vector3(-2.2, 0, 0), "torso": Vector3(-0.08, 1.05, 0), "kr": Vector3(0.5, 0, 0), "kl": Vector3(0.25, 0, 0), "hr": Vector3(0.15, 0, 0), "lunge": -0.08, "head": Vector3(0.05, 0.2, 0)}], 
		[0.58, {"sr": Vector3(-1.55, 0, -0.6), "er": Vector3(-1.05, 0, 0), "sl": Vector3(-1.1, 0, 0.4), "el": Vector3(-1.6, 0, 0), "torso": Vector3(0.25, -1.15, 0), "lunge": 0.34, "hl": Vector3(-0.45, 0, 0), "kl": Vector3(0.55, 0, 0), "hr": Vector3(0.25, 0, 0), "kr": Vector3(0.45, 0, 0), "head": Vector3(0.15, -0.25, 0)}, "in"], 
		[0.7, {"sr": Vector3(-1.3, 0, -1.05), "er": Vector3(-1.2, 0, 0), "torso": Vector3(0.22, -1.3, 0), "lunge": 0.28}], 
		[0.88, {"sr": Vector3(-1.0, 0, -0.2), "er": Vector3(-1.8, 0, 0), "sl": Vector3(-1.35, 0, 0.25), "el": Vector3(-2.25, 0, 0), "torso": Vector3(0.12, -0.4, 0), "lunge": 0.08}, "out"], 
		[1.0, {}]], 

	"cross": [[0.0, {}], 
		[0.06, {"torso": Vector3(0.033, 0.002, 0.011), "sr": Vector3(-1.028, 0.0, -0.059), "er": Vector3(-2.367, 0.0, -0.035), "sl": Vector3(-1.049, 0.0, 0.101), "el": Vector3(-2.466, 0.0, 0.125), "hr": Vector3(0.137, 0.0, 0.024), "kr": Vector3(0.0, 0.0, 0.008), "hl": Vector3(-0.171, 0.0, -0.008), "kl": Vector3(0.192, 0.0, -0.014), "head": Vector3(0.048, 0.0, 0.0), "lunge": 0.0}], 
		[0.123, {"torso": Vector3(0.066, -0.128, 0.013), "sr": Vector3(-1.071, 0.0, -0.017), "er": Vector3(-2.228, 0.0, -0.021), "sl": Vector3(-1.045, 0.0, 0.101), "el": Vector3(-2.47, 0.0, 0.133), "hr": Vector3(0.3, 0.0, 0.052), "kr": Vector3(0.0, 0.0, 0.018), "hl": Vector3(-0.351, 0.0, -0.026), "kl": Vector3(0.381, 0.0, -0.016), "head": Vector3(0.022, 0.0, 0.0), "lunge": 0.0}], 
		[0.186, {"torso": Vector3(0.083, -0.385, 0.02), "sr": Vector3(-1.122, 0.0, 0.028), "er": Vector3(-2.065, 0.0, -0.004), "sl": Vector3(-1.043, 0.0, 0.096), "el": Vector3(-2.469, 0.0, 0.152), "hr": Vector3(0.464, 0.0, 0.085), "kr": Vector3(0.001, 0.0, 0.025), "hl": Vector3(-0.55, 0.0, -0.054), "kl": Vector3(0.582, 0.0, -0.012), "head": Vector3(0.01, 0.0, 0.0), "lunge": 0.005}], 
		[0.249, {"torso": Vector3(0.096, -0.55, 0.005), "sr": Vector3(-1.174, 0.0, 0.054), "er": Vector3(-1.925, 0.0, -0.008), "sl": Vector3(-1.047, 0.0, 0.093), "el": Vector3(-2.469, 0.0, 0.165), "hr": Vector3(0.544, 0.0, 0.095), "kr": Vector3(0.019, 0.0, 0.039), "hl": Vector3(-0.664, 0.0, -0.072), "kl": Vector3(0.69, 0.0, -0.004), "head": Vector3(0.01, 0.0, 0.0), "lunge": 0.006}], 
		[0.311, {"torso": Vector3(0.096, -0.55, 0.005), "sr": Vector3(-1.385, 0.0, 0.039), "er": Vector3(-1.056, 0.0, 0.012), "sl": Vector3(-1.046, 0.0, 0.093), "el": Vector3(-2.461, 0.0, 0.168), "hr": Vector3(0.558, 0.0, 0.102), "kr": Vector3(0.0, 0.0, 0.029), "hl": Vector3(-0.675, 0.0, -0.082), "kl": Vector3(0.698, 0.0, 0.007), "head": Vector3(0.01, 0.0, 0.0), "lunge": 0.006}], 
		[0.374, {"torso": Vector3(0.115, -0.55, -0.016), "sr": Vector3(-1.597, 0.0, 0.02), "er": Vector3(-0.133, 0.0, 0.014), "sl": Vector3(-1.054, 0.0, 0.1), "el": Vector3(-2.46, 0.0, 0.156), "hr": Vector3(0.544, 0.0, 0.095), "kr": Vector3(0.0, 0.0, 0.032), "hl": Vector3(-0.653, 0.0, -0.082), "kl": Vector3(0.693, 0.0, -0.001), "head": Vector3(0.01, 0.0, 0.0), "lunge": -0.001}], 
		[0.437, {"torso": Vector3(0.096, -0.55, 0.005), "sr": Vector3(-1.523, 0.0, 0.002), "er": Vector3(-0.339, 0.0, 0.003), "sl": Vector3(-1.048, 0.0, 0.099), "el": Vector3(-2.464, 0.0, 0.154), "hr": Vector3(0.523, 0.0, 0.095), "kr": Vector3(0.017, 0.0, 0.024), "hl": Vector3(-0.63, 0.0, -0.065), "kl": Vector3(0.67, 0.0, -0.021), "head": Vector3(0.01, 0.0, 0.0), "lunge": -0.001}], 
		[0.5, {"torso": Vector3(0.098, -0.433, 0.024), "sr": Vector3(-1.407, 0.0, -0.025), "er": Vector3(-0.701, 0.0, -0.01), "sl": Vector3(-1.047, 0.0, 0.092), "el": Vector3(-2.461, 0.0, 0.145), "hr": Vector3(0.501, 0.0, 0.078), "kr": Vector3(0.017, 0.0, 0.026), "hl": Vector3(-0.616, 0.0, -0.048), "kl": Vector3(0.67, 0.0, -0.035), "head": Vector3(0.01, 0.0, 0.0), "lunge": -0.001}], 
		[0.563, {"torso": Vector3(0.077, -0.246, 0.026), "sr": Vector3(-1.355, 0.0, -0.043), "er": Vector3(-0.844, 0.0, -0.025), "sl": Vector3(-1.034, 0.0, 0.098), "el": Vector3(-2.463, 0.0, 0.134), "hr": Vector3(0.486, 0.0, 0.07), "kr": Vector3(0.0, 0.0, 0.031), "hl": Vector3(-0.584, 0.0, -0.03), "kl": Vector3(0.667, 0.0, -0.073), "head": Vector3(0.084, 0.0, 0.0), "lunge": -0.001}], 
		[0.626, {"torso": Vector3(0.077, -0.042, 0.026), "sr": Vector3(-1.308, 0.0, -0.054), "er": Vector3(-1.018, 0.0, -0.042), "sl": Vector3(-1.038, 0.0, 0.096), "el": Vector3(-2.46, 0.0, 0.116), "hr": Vector3(0.452, 0.0, 0.071), "kr": Vector3(0.0, 0.0, 0.024), "hl": Vector3(-0.54, 0.0, -0.013), "kl": Vector3(0.656, 0.0, -0.103), "head": Vector3(0.103, 0.0, 0.0), "lunge": -0.001}], 
		[0.689, {"torso": Vector3(0.098, 0.144, 0.024), "sr": Vector3(-1.253, 0.0, -0.061), "er": Vector3(-1.272, 0.0, -0.052), "sl": Vector3(-1.045, 0.0, 0.096), "el": Vector3(-2.458, 0.0, 0.108), "hr": Vector3(0.399, 0.0, 0.073), "kr": Vector3(0.035, 0.0, 0.032), "hl": Vector3(-0.499, 0.0, 0.003), "kl": Vector3(0.62, 0.0, -0.131), "head": Vector3(0.097, 0.0, 0.0), "lunge": -0.001}], 
		[0.751, {"torso": Vector3(0.118, 0.315, 0.022), "sr": Vector3(-1.19, 0.0, -0.064), "er": Vector3(-1.593, 0.0, -0.061), "sl": Vector3(-1.048, 0.0, 0.101), "el": Vector3(-2.459, 0.0, 0.092), "hr": Vector3(0.35, 0.0, 0.083), "kr": Vector3(0.091, 0.0, 0.026), "hl": Vector3(-0.488, 0.0, 0.012), "kl": Vector3(0.642, 0.0, -0.145), "head": Vector3(0.095, 0.0, 0.0), "lunge": -0.007}], 
		[0.814, {"torso": Vector3(0.091, 0.311, 0.002), "sr": Vector3(-1.126, 0.0, -0.067), "er": Vector3(-1.911, 0.0, -0.065), "sl": Vector3(-1.055, 0.0, 0.106), "el": Vector3(-2.465, 0.0, 0.09), "hr": Vector3(0.276, 0.0, 0.062), "kr": Vector3(0.039, 0.0, 0.019), "hl": Vector3(-0.379, 0.0, 0.017), "kl": Vector3(0.493, 0.0, -0.116), "head": Vector3(0.089, 0.0, 0.0), "lunge": 0.0}], 
		[0.877, {"torso": Vector3(0.057, 0.224, 0.002), "sr": Vector3(-1.07, 0.0, -0.069), "er": Vector3(-2.181, 0.0, -0.071), "sl": Vector3(-1.053, 0.0, 0.112), "el": Vector3(-2.465, 0.0, 0.088), "hr": Vector3(0.203, 0.0, 0.035), "kr": Vector3(0.0, 0.0, 0.013), "hl": Vector3(-0.257, 0.0, 0.011), "kl": Vector3(0.338, 0.0, -0.077), "head": Vector3(0.084, 0.0, 0.0), "lunge": 0.0}], 
		[0.94, {"torso": Vector3(0.028, 0.101, 0.001), "sr": Vector3(-1.033, 0.0, -0.073), "er": Vector3(-2.373, 0.0, -0.073), "sl": Vector3(-1.051, 0.0, 0.113), "el": Vector3(-2.456, 0.0, 0.093), "hr": Vector3(0.099, 0.0, 0.017), "kr": Vector3(0.005, 0.0, 0.006), "hl": Vector3(-0.131, 0.0, 0.003), "kl": Vector3(0.169, 0.0, -0.033), "head": Vector3(0.068, 0.0, 0.0), "lunge": 0.0}], 
		[1.0, {}]], 
	"slash": [[0.0, {}], 
		[0.05, {"sr": Vector3(-1.072, 0.0, 0.275), "er": Vector3(-1.343, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.144, 0.335, 0.001), "hl": Vector3(-0.298, 0.0, 0.0), "hr": Vector3(0.202, 0.0, 0.0), "kl": Vector3(0.444, 0.0, 0.0), "kr": Vector3(0.404, 0.0, 0.0), "head": Vector3(0.007, 0.02, 0.0), "lunge": 0.001}], 
		[0.1, {"sr": Vector3(-1.238, 0.0, 0.56), "er": Vector3(-1.328, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.11, 0.461, 0.004), "hl": Vector3(-0.297, 0.0, 0.0), "hr": Vector3(0.205, 0.0, -0.002), "kl": Vector3(0.428, 0.0, 0.0), "kr": Vector3(0.417, 0.0, 0.0), "head": Vector3(0.018, 0.065, 0.0), "lunge": 0.001}], 
		[0.15, {"sr": Vector3(-1.418, 0.0, 0.873), "er": Vector3(-1.312, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.072, 0.599, 0.001), "hl": Vector3(-0.293, 0.0, -0.001), "hr": Vector3(0.201, 0.0, -0.006), "kl": Vector3(0.411, 0.0, 0.0), "kr": Vector3(0.441, 0.0, 0.0), "head": Vector3(0.029, 0.114, 0.0), "lunge": 0.001}], 
		[0.2, {"sr": Vector3(-1.537, 0.0, 1.078), "er": Vector3(-1.301, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.047, 0.69, -0.003), "hl": Vector3(-0.291, 0.0, -0.001), "hr": Vector3(0.194, 0.0, -0.008), "kl": Vector3(0.402, 0.0, 0.0), "kr": Vector3(0.46, 0.0, 0.0), "head": Vector3(0.039, 0.147, 0.0), "lunge": 0.002}], 
		[0.25, {"sr": Vector3(-1.547, 0.0, 1.058), "er": Vector3(-1.276, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.043, 0.667, -0.003), "hl": Vector3(-0.287, 0.0, 0.0), "hr": Vector3(0.188, 0.0, -0.008), "kl": Vector3(0.411, 0.0, 0.0), "kr": Vector3(0.464, 0.0, 0.0), "head": Vector3(0.037, 0.142, 0.0), "lunge": 0.006}], 
		[0.3, {"sr": Vector3(-1.526, 0.0, 0.804), "er": Vector3(-1.132, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.06, 0.468, 0.003), "hl": Vector3(-0.275, 0.0, 0.004), "hr": Vector3(0.156, 0.0, -0.008), "kl": Vector3(0.406, 0.0, 0.0), "kr": Vector3(0.47, 0.0, 0.0), "head": Vector3(0.042, 0.094, 0.0), "lunge": 0.033}], 
		[0.35, {"sr": Vector3(-1.487, 0.0, 0.318), "er": Vector3(-0.856, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.095, 0.087, 0.007), "hl": Vector3(-0.28, 0.0, 0.006), "hr": Vector3(0.126, 0.0, -0.008), "kl": Vector3(0.435, 0.0, 0.0), "kr": Vector3(0.451, 0.0, 0.0), "head": Vector3(0.054, 0.002, 0.0), "lunge": 0.084}], 
		[0.4, {"sr": Vector3(-1.428, 0.0, -0.399), "er": Vector3(-0.449, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.152, -0.475, 0.011), "hl": Vector3(-0.274, 0.0, 0.007), "hr": Vector3(0.073, 0.0, -0.006), "kl": Vector3(0.449, 0.0, 0.0), "kr": Vector3(0.443, 0.0, 0.0), "head": Vector3(0.063, -0.134, 0.0), "lunge": 0.161}], 
		[0.45, {"sr": Vector3(-1.382, 0.0, -0.797), "er": Vector3(-0.274, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.182, -0.774, 0.019), "hl": Vector3(-0.272, 0.0, 0.007), "hr": Vector3(0.052, 0.0, -0.002), "kl": Vector3(0.459, 0.0, 0.0), "kr": Vector3(0.448, 0.0, 0.0), "head": Vector3(0.054, -0.176, 0.0), "lunge": 0.193}], 
		[0.5, {"sr": Vector3(-1.309, 0.0, -0.993), "er": Vector3(-0.371, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.173, -0.871, 0.02), "hl": Vector3(-0.279, 0.0, 0.005), "hr": Vector3(0.111, 0.0, 0.001), "kl": Vector3(0.461, 0.0, 0.0), "kr": Vector3(0.431, 0.0, 0.0), "head": Vector3(0.009, -0.079, 0.0), "lunge": 0.176}], 
		[0.55, {"sr": Vector3(-1.252, 0.0, -1.144), "er": Vector3(-0.447, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.179, -0.947, 0.017), "hl": Vector3(-0.285, 0.0, 0.006), "hr": Vector3(0.146, 0.0, -0.002), "kl": Vector3(0.472, 0.0, 0.0), "kr": Vector3(0.445, 0.0, 0.0), "head": Vector3(-0.039, -0.003, 0.0), "lunge": 0.16}], 
		[0.6, {"sr": Vector3(-1.207, 0.0, -0.88), "er": Vector3(-0.663, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.159, -0.737, 0.02), "hl": Vector3(-0.28, 0.0, 0.007), "hr": Vector3(0.146, 0.0, 0.0), "kl": Vector3(0.462, 0.0, 0.0), "kr": Vector3(0.453, 0.0, 0.0), "head": Vector3(-0.03, 0.0, 0.0), "lunge": 0.131}], 
		[0.65, {"sr": Vector3(-1.164, 0.0, -0.606), "er": Vector3(-0.879, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.138, -0.521, 0.019), "hl": Vector3(-0.276, 0.0, 0.006), "hr": Vector3(0.157, 0.0, 0.002), "kl": Vector3(0.457, 0.0, 0.0), "kr": Vector3(0.444, 0.0, 0.0), "head": Vector3(-0.017, 0.0, 0.0), "lunge": 0.101}], 
		[0.7, {"sr": Vector3(-1.132, 0.0, -0.402), "er": Vector3(-1.04, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.132, -0.36, 0.014), "hl": Vector3(-0.273, 0.0, 0.005), "hr": Vector3(0.157, 0.0, 0.004), "kl": Vector3(0.446, 0.0, 0.0), "kr": Vector3(0.443, 0.0, 0.0), "head": Vector3(-0.014, 0.0, 0.0), "lunge": 0.078}], 
		[0.75, {"sr": Vector3(-1.111, 0.0, -0.269), "er": Vector3(-1.146, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.112, -0.254, 0.012), "hl": Vector3(-0.271, 0.0, 0.006), "hr": Vector3(0.166, 0.0, 0.003), "kl": Vector3(0.442, 0.0, 0.0), "kr": Vector3(0.436, 0.0, 0.0), "head": Vector3(-0.005, 0.0, 0.0), "lunge": 0.064}], 
		[0.8, {"sr": Vector3(-1.101, 0.0, -0.206), "er": Vector3(-1.196, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.106, -0.204, 0.009), "hl": Vector3(-0.272, 0.0, 0.004), "hr": Vector3(0.175, 0.0, 0.002), "kl": Vector3(0.437, 0.0, 0.0), "kr": Vector3(0.427, 0.0, 0.0), "head": Vector3(0.01, 0.0, 0.0), "lunge": 0.055}], 
		[0.85, {"sr": Vector3(-1.093, 0.0, -0.174), "er": Vector3(-1.211, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.108, -0.164, 0.007), "hl": Vector3(-0.281, 0.0, 0.004), "hr": Vector3(0.182, 0.0, 0.001), "kl": Vector3(0.439, 0.0, 0.0), "kr": Vector3(0.418, 0.0, 0.0), "head": Vector3(0.013, 0.0, 0.0), "lunge": 0.049}], 
		[0.9, {"sr": Vector3(-1.058, 0.0, -0.054), "er": Vector3(-1.263, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.127, 0.0, 0.005), "hl": Vector3(-0.292, 0.0, 0.002), "hr": Vector3(0.192, 0.0, 0.002), "kl": Vector3(0.447, 0.0, 0.0), "kr": Vector3(0.406, 0.0, 0.0), "head": Vector3(0.007, 0.0, 0.0), "lunge": 0.031}], 
		[0.95, {"sr": Vector3(-1.019, 0.0, 0.084), "er": Vector3(-1.322, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.149, 0.189, 0.001), "hl": Vector3(-0.298, 0.0, 0.001), "hr": Vector3(0.198, 0.0, 0.001), "kl": Vector3(0.45, 0.0, 0.0), "kr": Vector3(0.402, 0.0, 0.0), "head": Vector3(0.003, 0.0, 0.0), "lunge": 0.01}], 
		[1.0, {}]], 
	"backslash": [[0.0, {}], 
		[0.05, {"sr": Vector3(-1.053, 0.0, -0.027), "er": Vector3(-1.383, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.151, 0.131, 0.003), "hl": Vector3(-0.298, 0.0, 0.001), "hr": Vector3(0.198, 0.0, 0.001), "kl": Vector3(0.444, 0.0, 0.0), "kr": Vector3(0.402, 0.0, 0.0), "head": Vector3(0.002, 0.0, 0.0), "lunge": 0.0}], 
		[0.1, {"sr": Vector3(-1.173, 0.0, -0.433), "er": Vector3(-1.458, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.135, -0.208, 0.006), "hl": Vector3(-0.301, 0.0, 0.004), "hr": Vector3(0.196, 0.0, 0.002), "kl": Vector3(0.438, 0.0, 0.0), "kr": Vector3(0.408, 0.0, 0.0), "head": Vector3(-0.001, 0.0, 0.0), "lunge": 0.0}], 
		[0.15, {"sr": Vector3(-1.304, 0.0, -0.877), "er": Vector3(-1.54, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.119, -0.58, 0.002), "hl": Vector3(-0.308, 0.0, 0.009), "hr": Vector3(0.192, 0.0, 0.003), "kl": Vector3(0.437, 0.0, 0.0), "kr": Vector3(0.416, 0.0, 0.0), "head": Vector3(-0.013, 0.0, 0.0), "lunge": 0.0}], 
		[0.2, {"sr": Vector3(-1.391, 0.0, -1.169), "er": Vector3(-1.594, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.1, -0.824, 0.005), "hl": Vector3(-0.322, 0.0, 0.013), "hr": Vector3(0.189, 0.0, 0.002), "kl": Vector3(0.448, 0.0, 0.0), "kr": Vector3(0.422, 0.0, 0.0), "head": Vector3(-0.014, 0.0, 0.0), "lunge": -0.001}], 
		[0.25, {"sr": Vector3(-1.402, 0.0, -1.152), "er": Vector3(-1.569, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.095, -0.819, 0.007), "hl": Vector3(-0.328, 0.0, 0.017), "hr": Vector3(0.175, 0.0, 0.0), "kl": Vector3(0.46, 0.0, 0.0), "kr": Vector3(0.436, 0.0, 0.0), "head": Vector3(-0.017, 0.004, 0.0), "lunge": 0.001}], 
		[0.3, {"sr": Vector3(-1.416, 0.0, -0.856), "er": Vector3(-1.376, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.077, -0.626, 0.01), "hl": Vector3(-0.354, 0.0, 0.018), "hr": Vector3(0.129, 0.0, -0.003), "kl": Vector3(0.498, 0.0, 0.0), "kr": Vector3(0.433, 0.0, 0.0), "head": Vector3(0.016, 0.032, 0.0), "lunge": 0.024}], 
		[0.35, {"sr": Vector3(-1.442, 0.0, -0.292), "er": Vector3(-1.009, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.081, -0.259, 0.005), "hl": Vector3(-0.374, 0.0, 0.018), "hr": Vector3(0.02, 0.0, -0.006), "kl": Vector3(0.526, 0.0, 0.0), "kr": Vector3(0.443, 0.0, 0.0), "head": Vector3(0.038, 0.084, 0.0), "lunge": 0.07}], 
		[0.4, {"sr": Vector3(-1.481, 0.0, 0.542), "er": Vector3(-0.466, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.087, 0.284, -0.001), "hl": Vector3(-0.391, 0.0, 0.019), "hr": Vector3(-0.13, 0.0, -0.01), "kl": Vector3(0.56, 0.0, 0.0), "kr": Vector3(0.439, 0.0, 0.0), "head": Vector3(0.086, 0.162, 0.0), "lunge": 0.136}], 
		[0.45, {"sr": Vector3(-1.482, 0.0, 0.991), "er": Vector3(-0.212, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.086, 0.568, -0.001), "hl": Vector3(-0.403, 0.0, 0.018), "hr": Vector3(-0.155, 0.0, -0.014), "kl": Vector3(0.574, 0.0, 0.0), "kr": Vector3(0.429, 0.0, 0.0), "head": Vector3(0.106, 0.176, 0.0), "lunge": 0.163}], 
		[0.5, {"sr": Vector3(-1.409, 0.0, 1.162), "er": Vector3(-0.261, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.081, 0.641, -0.01), "hl": Vector3(-0.407, 0.0, 0.015), "hr": Vector3(0.031, 0.0, -0.015), "kl": Vector3(0.571, 0.0, 0.0), "kr": Vector3(0.445, 0.0, 0.0), "head": Vector3(0.063, 0.079, 0.0), "lunge": 0.142}], 
		[0.55, {"sr": Vector3(-1.352, 0.0, 1.295), "er": Vector3(-0.299, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.08, 0.698, -0.004), "hl": Vector3(-0.4, 0.0, 0.013), "hr": Vector3(0.173, 0.0, -0.015), "kl": Vector3(0.566, 0.0, 0.0), "kr": Vector3(0.445, 0.0, 0.0), "head": Vector3(0.029, 0.003, 0.0), "lunge": 0.127}], 
		[0.6, {"sr": Vector3(-1.279, 0.0, 1.016), "er": Vector3(-0.527, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.085, 0.544, -0.002), "hl": Vector3(-0.398, 0.0, 0.01), "hr": Vector3(0.183, 0.0, -0.013), "kl": Vector3(0.564, 0.0, 0.0), "kr": Vector3(0.428, 0.0, 0.0), "head": Vector3(0.036, 0.0, 0.0), "lunge": 0.087}], 
		[0.65, {"sr": Vector3(-1.207, 0.0, 0.728), "er": Vector3(-0.758, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.097, 0.385, 0.0), "hl": Vector3(-0.388, 0.0, 0.009), "hr": Vector3(0.183, 0.0, -0.011), "kl": Vector3(0.55, 0.0, 0.0), "kr": Vector3(0.427, 0.0, 0.0), "head": Vector3(0.024, 0.0, 0.0), "lunge": 0.047}], 
		[0.7, {"sr": Vector3(-1.153, 0.0, 0.513), "er": Vector3(-0.93, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.1, 0.267, 0.004), "hl": Vector3(-0.377, 0.0, 0.004), "hr": Vector3(0.18, 0.0, -0.009), "kl": Vector3(0.533, 0.0, 0.0), "kr": Vector3(0.431, 0.0, 0.0), "head": Vector3(0.022, 0.0, 0.0), "lunge": 0.021}], 
		[0.75, {"sr": Vector3(-1.118, 0.0, 0.372), "er": Vector3(-1.042, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.099, 0.19, 0.005), "hl": Vector3(-0.369, 0.0, 0.004), "hr": Vector3(0.178, 0.0, -0.006), "kl": Vector3(0.529, 0.0, 0.0), "kr": Vector3(0.438, 0.0, 0.0), "head": Vector3(0.021, 0.0, 0.0), "lunge": 0.004}], 
		[0.8, {"sr": Vector3(-1.101, 0.0, 0.306), "er": Vector3(-1.095, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.097, 0.153, 0.004), "hl": Vector3(-0.352, 0.0, 0.001), "hr": Vector3(0.191, 0.0, -0.004), "kl": Vector3(0.506, 0.0, 0.0), "kr": Vector3(0.416, 0.0, 0.0), "head": Vector3(0.02, 0.0, 0.0), "lunge": -0.004}], 
		[0.85, {"sr": Vector3(-1.093, 0.0, 0.289), "er": Vector3(-1.119, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.101, 0.16, 0.003), "hl": Vector3(-0.334, 0.0, 0.001), "hr": Vector3(0.196, 0.0, -0.004), "kl": Vector3(0.486, 0.0, 0.0), "kr": Vector3(0.411, 0.0, 0.0), "head": Vector3(0.021, 0.0, 0.0), "lunge": -0.003}], 
		[0.9, {"sr": Vector3(-1.058, 0.0, 0.237), "er": Vector3(-1.204, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.122, 0.204, 0.003), "hl": Vector3(-0.319, 0.0, 0.0), "hr": Vector3(0.196, 0.0, -0.003), "kl": Vector3(0.47, 0.0, 0.0), "kr": Vector3(0.41, 0.0, 0.0), "head": Vector3(0.014, 0.0, 0.0), "lunge": -0.002}], 
		[0.95, {"sr": Vector3(-1.019, 0.0, 0.178), "er": Vector3(-1.303, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.149, 0.255, 0.003), "hl": Vector3(-0.307, 0.0, 0.0), "hr": Vector3(0.2, 0.0, -0.001), "kl": Vector3(0.457, 0.0, 0.0), "kr": Vector3(0.402, 0.0, 0.0), "head": Vector3(0.003, 0.0, 0.0), "lunge": -0.001}], 
		[1.0, {}]], 
	"thrust": [[0.0, {}], 
		[0.05, {"sr": Vector3(-0.922, 0.0, 0.167), "er": Vector3(-1.412, 0.0, 0.0), "sl": Vector3(-1.311, 0.0, 0.278), "el": Vector3(-1.866, 0.0, 0.0), "torso": Vector3(0.156, 0.293, 0.001), "hl": Vector3(-0.301, 0.0, 0.0), "hr": Vector3(0.201, 0.0, -0.002), "kl": Vector3(0.457, 0.0, 0.0), "kr": Vector3(0.412, 0.0, 0.0), "head": Vector3(0.001, 0.0, 0.0), "lunge": -0.001}], 
		[0.1, {"sr": Vector3(-0.737, 0.0, 0.206), "er": Vector3(-1.557, 0.0, 0.0), "sl": Vector3(-1.338, 0.0, 0.225), "el": Vector3(-1.668, 0.0, 0.0), "torso": Vector3(0.143, 0.325, 0.006), "hl": Vector3(-0.306, 0.0, 0.0), "hr": Vector3(0.197, 0.0, -0.005), "kl": Vector3(0.472, 0.0, 0.0), "kr": Vector3(0.448, 0.0, 0.0), "head": Vector3(0.001, 0.0, 0.0), "lunge": -0.002}], 
		[0.15, {"sr": Vector3(-0.521, 0.0, 0.253), "er": Vector3(-1.726, 0.0, 0.0), "sl": Vector3(-1.368, 0.0, 0.163), "el": Vector3(-1.437, 0.0, 0.0), "torso": Vector3(0.128, 0.362, 0.012), "hl": Vector3(-0.314, 0.0, 0.001), "hr": Vector3(0.189, 0.0, -0.007), "kl": Vector3(0.497, 0.0, 0.0), "kr": Vector3(0.485, 0.0, 0.0), "head": Vector3(0.005, 0.0, 0.0), "lunge": -0.005}], 
		[0.2, {"sr": Vector3(-0.352, 0.0, 0.289), "er": Vector3(-1.859, 0.0, 0.0), "sl": Vector3(-1.393, 0.0, 0.115), "el": Vector3(-1.256, 0.0, 0.0), "torso": Vector3(0.12, 0.391, 0.015), "hl": Vector3(-0.319, 0.0, 0.004), "hr": Vector3(0.177, 0.0, -0.01), "kl": Vector3(0.519, 0.0, 0.0), "kr": Vector3(0.521, 0.0, 0.0), "head": Vector3(-0.005, 0.0, 0.0), "lunge": -0.008}], 
		[0.25, {"sr": Vector3(-0.302, 0.0, 0.299), "er": Vector3(-1.895, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, 0.101), "el": Vector3(-1.201, 0.0, 0.0), "torso": Vector3(0.127, 0.398, 0.017), "hl": Vector3(-0.324, 0.0, 0.008), "hr": Vector3(0.168, 0.0, -0.011), "kl": Vector3(0.528, 0.0, 0.0), "kr": Vector3(0.53, 0.0, 0.0), "head": Vector3(-0.015, 0.0, 0.0), "lunge": -0.011}], 
		[0.3, {"sr": Vector3(-0.39, 0.0, 0.262), "er": Vector3(-1.736, 0.0, 0.0), "sl": Vector3(-1.387, 0.0, 0.123), "el": Vector3(-1.245, 0.0, 0.0), "torso": Vector3(0.146, 0.319, 0.019), "hl": Vector3(-0.342, 0.0, 0.009), "hr": Vector3(0.152, 0.0, -0.01), "kl": Vector3(0.544, 0.0, 0.0), "kr": Vector3(0.513, 0.0, 0.0), "head": Vector3(0.0, 0.0, 0.0), "lunge": 0.012}], 
		[0.35, {"sr": Vector3(-0.602, 0.0, 0.173), "er": Vector3(-1.349, 0.0, 0.0), "sl": Vector3(-1.355, 0.0, 0.176), "el": Vector3(-1.351, 0.0, 0.0), "torso": Vector3(0.195, 0.128, 0.026), "hl": Vector3(-0.375, 0.0, 0.016), "hr": Vector3(0.14, 0.0, -0.008), "kl": Vector3(0.568, 0.0, 0.0), "kr": Vector3(0.479, 0.0, 0.0), "head": Vector3(0.022, 0.0, 0.0), "lunge": 0.074}], 
		[0.4, {"sr": Vector3(-0.94, 0.0, 0.031), "er": Vector3(-0.735, 0.0, 0.0), "sl": Vector3(-1.304, 0.0, 0.26), "el": Vector3(-1.52, 0.0, 0.0), "torso": Vector3(0.282, -0.176, 0.028), "hl": Vector3(-0.425, 0.0, 0.02), "hr": Vector3(0.12, 0.0, -0.004), "kl": Vector3(0.593, 0.0, 0.0), "kr": Vector3(0.43, 0.0, 0.0), "head": Vector3(0.06, 0.0, 0.0), "lunge": 0.171}], 
		[0.45, {"sr": Vector3(-1.299, 0.0, -0.119), "er": Vector3(-0.081, 0.0, 0.0), "sl": Vector3(-1.251, 0.0, 0.349), "el": Vector3(-1.704, 0.0, 0.0), "torso": Vector3(0.374, -0.501, 0.024), "hl": Vector3(-0.482, 0.0, 0.022), "hr": Vector3(0.117, 0.0, 0.002), "kl": Vector3(0.625, 0.0, 0.0), "kr": Vector3(0.371, 0.0, 0.0), "head": Vector3(0.089, 0.0, 0.0), "lunge": 0.278}], 
		[0.5, {"sr": Vector3(-1.28, 0.0, -0.104), "er": Vector3(-0.108, 0.0, 0.0), "sl": Vector3(-1.27, 0.0, 0.33), "el": Vector3(-1.798, 0.0, 0.0), "torso": Vector3(0.387, -0.539, 0.026), "hl": Vector3(-0.411, 0.0, 0.025), "hr": Vector3(0.111, 0.0, 0.005), "kl": Vector3(0.569, 0.0, 0.0), "kr": Vector3(0.387, 0.0, 0.0), "head": Vector3(0.021, 0.0, 0.0), "lunge": 0.278}], 
		[0.55, {"sr": Vector3(-1.256, 0.0, -0.085), "er": Vector3(-0.142, 0.0, 0.0), "sl": Vector3(-1.294, 0.0, 0.306), "el": Vector3(-1.92, 0.0, 0.0), "torso": Vector3(0.382, -0.588, 0.027), "hl": Vector3(-0.342, 0.0, 0.024), "hr": Vector3(0.113, 0.0, 0.007), "kl": Vector3(0.53, 0.0, 0.0), "kr": Vector3(0.414, 0.0, 0.0), "head": Vector3(-0.043, 0.0, 0.0), "lunge": 0.281}], 
		[0.58, {"sr": Vector3(-1.25, 0.0, -0.08), "er": Vector3(-0.15, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.378, -0.6, 0.027), "hl": Vector3(-0.327, 0.0, 0.021), "hr": Vector3(0.121, 0.0, 0.008), "kl": Vector3(0.525, 0.0, 0.0), "kr": Vector3(0.416, 0.0, 0.0), "head": Vector3(-0.052, 0.0, 0.0), "lunge": 0.284}], 
		[0.6, {"sr": Vector3(-1.198, 0.0, -0.039), "er": Vector3(-0.32, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.351, -0.526, 0.023), "hl": Vector3(-0.325, 0.0, 0.02), "hr": Vector3(0.127, 0.0, 0.009), "kl": Vector3(0.52, 0.0, 0.0), "kr": Vector3(0.413, 0.0, 0.0), "head": Vector3(-0.061, 0.0, 0.0), "lunge": 0.25}], 
		[0.65, {"sr": Vector3(-1.087, 0.0, 0.05), "er": Vector3(-0.686, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.287, -0.367, 0.012), "hl": Vector3(-0.311, 0.0, 0.019), "hr": Vector3(0.14, 0.0, 0.008), "kl": Vector3(0.499, 0.0, 0.0), "kr": Vector3(0.413, 0.0, 0.0), "head": Vector3(-0.069, 0.0, 0.0), "lunge": 0.177}], 
		[0.7, {"sr": Vector3(-1.001, 0.0, 0.119), "er": Vector3(-0.967, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.24, -0.245, 0.009), "hl": Vector3(-0.3, 0.0, 0.015), "hr": Vector3(0.154, 0.0, 0.006), "kl": Vector3(0.482, 0.0, 0.0), "kr": Vector3(0.41, 0.0, 0.0), "head": Vector3(-0.074, 0.0, 0.0), "lunge": 0.122}], 
		[0.75, {"sr": Vector3(-0.942, 0.0, 0.166), "er": Vector3(-1.162, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.187, -0.16, 0.01), "hl": Vector3(-0.286, 0.0, 0.013), "hr": Vector3(0.16, 0.0, 0.007), "kl": Vector3(0.464, 0.0, 0.0), "kr": Vector3(0.411, 0.0, 0.0), "head": Vector3(-0.047, 0.0, 0.0), "lunge": 0.085}], 
		[0.8, {"sr": Vector3(-0.908, 0.0, 0.193), "er": Vector3(-1.273, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.159, -0.112, 0.008), "hl": Vector3(-0.286, 0.0, 0.009), "hr": Vector3(0.182, 0.0, 0.003), "kl": Vector3(0.456, 0.0, 0.0), "kr": Vector3(0.398, 0.0, 0.0), "head": Vector3(-0.04, 0.0, 0.0), "lunge": 0.064}], 
		[0.85, {"sr": Vector3(-0.901, 0.0, 0.199), "er": Vector3(-1.301, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.142, -0.096, 0.003), "hl": Vector3(-0.294, 0.0, 0.006), "hr": Vector3(0.188, 0.0, 0.004), "kl": Vector3(0.457, 0.0, 0.0), "kr": Vector3(0.398, 0.0, 0.0), "head": Vector3(-0.019, 0.0, 0.0), "lunge": 0.059}], 
		[0.9, {"sr": Vector3(-0.932, 0.0, 0.184), "er": Vector3(-1.316, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.144, 0.02, 0.003), "hl": Vector3(-0.295, 0.0, 0.003), "hr": Vector3(0.189, 0.0, 0.002), "kl": Vector3(0.453, 0.0, 0.0), "kr": Vector3(0.404, 0.0, 0.0), "head": Vector3(-0.011, 0.0, 0.0), "lunge": 0.041}], 
		[0.95, {"sr": Vector3(-0.977, 0.0, 0.162), "er": Vector3(-1.338, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.156, 0.192, 0.002), "hl": Vector3(-0.298, 0.0, 0.001), "hr": Vector3(0.195, 0.0, 0.0), "kl": Vector3(0.451, 0.0, 0.0), "kr": Vector3(0.403, 0.0, 0.0), "head": Vector3(-0.005, 0.0, 0.0), "lunge": 0.014}], 
		[1.0, {}]], 
	"lunge_stab": [[0.0, {}], 
		[0.05, {"sr": Vector3(-0.978, 0.0, 0.169), "er": Vector3(-1.375, 0.0, 0.0), "sl": Vector3(-1.311, 0.0, 0.278), "el": Vector3(-1.892, 0.0, 0.0), "torso": Vector3(0.176, 0.295, 0.01), "hl": Vector3(-0.324, 0.0, -0.002), "hr": Vector3(0.154, 0.0, 0.0), "kl": Vector3(0.488, 0.0, 0.0), "kr": Vector3(0.448, 0.0, 0.0), "head": Vector3(0.012, 0.0, 0.0), "lunge": -0.004}], 
		[0.1, {"sr": Vector3(-0.921, 0.0, 0.219), "er": Vector3(-1.439, 0.0, 0.0), "sl": Vector3(-1.34, 0.0, 0.221), "el": Vector3(-1.742, 0.0, 0.0), "torso": Vector3(0.219, 0.334, 0.035), "hl": Vector3(-0.385, 0.0, -0.009), "hr": Vector3(0.047, 0.0, -0.002), "kl": Vector3(0.576, 0.0, 0.0), "kr": Vector3(0.554, 0.0, 0.0), "head": Vector3(0.047, 0.0, 0.0), "lunge": -0.015}], 
		[0.15, {"sr": Vector3(-0.843, 0.0, 0.288), "er": Vector3(-1.527, 0.0, 0.0), "sl": Vector3(-1.379, 0.0, 0.143), "el": Vector3(-1.537, 0.0, 0.0), "torso": Vector3(0.282, 0.386, 0.066), "hl": Vector3(-0.472, 0.0, -0.016), "hr": Vector3(-0.085, 0.0, -0.004), "kl": Vector3(0.707, 0.0, 0.0), "kr": Vector3(0.68, 0.0, 0.0), "head": Vector3(0.089, 0.0, 0.0), "lunge": -0.032}], 
		[0.2, {"sr": Vector3(-0.757, 0.0, 0.362), "er": Vector3(-1.623, 0.0, 0.0), "sl": Vector3(-1.421, 0.0, 0.057), "el": Vector3(-1.313, 0.0, 0.0), "torso": Vector3(0.355, 0.444, 0.1), "hl": Vector3(-0.564, 0.0, -0.023), "hr": Vector3(-0.231, 0.0, -0.004), "kl": Vector3(0.852, 0.0, 0.0), "kr": Vector3(0.826, 0.0, 0.0), "head": Vector3(0.14, 0.0, 0.0), "lunge": -0.048}], 
		[0.25, {"sr": Vector3(-0.679, 0.0, 0.431), "er": Vector3(-1.711, 0.0, 0.0), "sl": Vector3(-1.46, 0.0, -0.021), "el": Vector3(-1.108, 0.0, 0.0), "torso": Vector3(0.42, 0.496, 0.1), "hl": Vector3(-0.641, 0.0, -0.027), "hr": Vector3(-0.372, 0.0, -0.008), "kl": Vector3(0.969, 0.0, 0.0), "kr": Vector3(0.96, 0.0, 0.0), "head": Vector3(0.18, 0.0, 0.0), "lunge": -0.064}], 
		[0.3, {"sr": Vector3(-0.622, 0.0, 0.481), "er": Vector3(-1.775, 0.0, 0.0), "sl": Vector3(-1.489, 0.0, -0.078), "el": Vector3(-0.958, 0.0, 0.0), "torso": Vector3(0.492, 0.535, 0.1), "hl": Vector3(-0.723, 0.0, -0.028), "hr": Vector3(-0.485, 0.0, -0.017), "kl": Vector3(1.083, 0.0, 0.0), "kr": Vector3(1.062, 0.0, 0.0), "head": Vector3(0.204, 0.0, 0.0), "lunge": -0.078}], 
		[0.35, {"sr": Vector3(-0.6, 0.0, 0.5), "er": Vector3(-1.8, 0.0, 0.0), "sl": Vector3(-1.5, 0.0, -0.1), "el": Vector3(-0.9, 0.0, 0.0), "torso": Vector3(0.533, 0.55, 0.1), "hl": Vector3(-0.759, 0.0, -0.021), "hr": Vector3(-0.542, 0.0, -0.017), "kl": Vector3(1.155, 0.0, 0.0), "kr": Vector3(1.105, 0.0, 0.0), "head": Vector3(0.216, 0.0, 0.0), "lunge": -0.086}], 
		[0.4, {"sr": Vector3(-0.656, 0.0, 0.463), "er": Vector3(-1.688, 0.0, 0.0), "sl": Vector3(-1.456, 0.0, -0.062), "el": Vector3(-0.869, 0.0, 0.0), "torso": Vector3(0.596, 0.478, 0.1), "hl": Vector3(-0.801, 0.0, -0.005), "hr": Vector3(-0.505, 0.0, -0.014), "kl": Vector3(1.199, 0.0, 0.0), "kr": Vector3(1.05, 0.0, 0.0), "head": Vector3(0.178, 0.0, 0.0), "lunge": -0.058}], 
		[0.45, {"sr": Vector3(-0.825, 0.0, 0.35), "er": Vector3(-1.35, 0.0, 0.0), "sl": Vector3(-1.325, 0.0, 0.05), "el": Vector3(-0.775, 0.0, 0.0), "torso": Vector3(0.639, 0.263, 0.1), "hl": Vector3(-0.855, 0.0, 0.006), "hr": Vector3(-0.38, 0.0, -0.007), "kl": Vector3(1.243, 0.0, 0.0), "kr": Vector3(0.93, 0.0, 0.0), "head": Vector3(0.143, 0.0, 0.0), "lunge": 0.038}], 
		[0.5, {"sr": Vector3(-1.106, 0.0, 0.163), "er": Vector3(-0.788, 0.0, 0.0), "sl": Vector3(-1.106, 0.0, 0.237), "el": Vector3(-0.619, 0.0, 0.0), "torso": Vector3(0.679, -0.097, 0.1), "hl": Vector3(-0.931, 0.0, 0.015), "hr": Vector3(-0.111, 0.0, 0.0), "kl": Vector3(1.263, 0.0, 0.0), "kr": Vector3(0.681, 0.0, 0.0), "head": Vector3(0.105, 0.0, 0.0), "lunge": 0.205}], 
		[0.55, {"sr": Vector3(-1.5, 0.0, -0.1), "er": Vector3(0.0, 0.0, 0.0), "sl": Vector3(-0.8, 0.0, 0.5), "el": Vector3(-0.4, 0.0, 0.0), "torso": Vector3(0.72, -0.6, 0.1), "hl": Vector3(-1.026, 0.0, 0.021), "hr": Vector3(0.245, 0.0, 0.007), "kl": Vector3(1.284, 0.0, 0.0), "kr": Vector3(0.393, 0.0, 0.0), "head": Vector3(0.049, 0.0, 0.0), "lunge": 0.445}], 
		[0.6, {"sr": Vector3(-1.487, 0.0, -0.087), "er": Vector3(-0.026, 0.0, 0.0), "sl": Vector3(-0.93, 0.0, 0.448), "el": Vector3(-0.802, 0.0, 0.0), "torso": Vector3(0.703, -0.613, 0.067), "hl": Vector3(-1.001, 0.0, 0.023), "hr": Vector3(0.208, 0.0, 0.012), "kl": Vector3(1.261, 0.0, 0.0), "kr": Vector3(0.388, 0.0, 0.0), "head": Vector3(0.031, 0.0, 0.0), "lunge": 0.441}], 
		[0.65, {"sr": Vector3(-1.463, 0.0, -0.063), "er": Vector3(-0.074, 0.0, 0.0), "sl": Vector3(-1.17, 0.0, 0.352), "el": Vector3(-1.548, 0.0, 0.0), "torso": Vector3(0.673, -0.637, 0.05), "hl": Vector3(-0.947, 0.0, 0.022), "hr": Vector3(0.115, 0.0, 0.014), "kl": Vector3(1.2, 0.0, 0.0), "kr": Vector3(0.444, 0.0, 0.0), "head": Vector3(-0.036, 0.0, 0.0), "lunge": 0.434}], 
		[0.7, {"sr": Vector3(-1.45, 0.0, -0.05), "er": Vector3(-0.1, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.625, -0.65, 0.014), "hl": Vector3(-0.902, 0.0, 0.024), "hr": Vector3(0.077, 0.0, 0.016), "kl": Vector3(1.154, 0.0, 0.0), "kr": Vector3(0.46, 0.0, 0.0), "head": Vector3(-0.058, 0.0, 0.0), "lunge": 0.435}], 
		[0.75, {"sr": Vector3(-1.253, 0.0, 0.059), "er": Vector3(-0.581, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.469, -0.431, 0.003), "hl": Vector3(-0.661, 0.0, 0.024), "hr": Vector3(0.106, 0.0, 0.015), "kl": Vector3(0.906, 0.0, 0.0), "kr": Vector3(0.446, 0.0, 0.0), "head": Vector3(-0.045, 0.0, 0.0), "lunge": 0.286}], 
		[0.8, {"sr": Vector3(-1.112, 0.0, 0.138), "er": Vector3(-0.925, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.346, -0.275, -0.005), "hl": Vector3(-0.492, 0.0, 0.021), "hr": Vector3(0.14, 0.0, 0.013), "kl": Vector3(0.725, 0.0, 0.0), "kr": Vector3(0.419, 0.0, 0.0), "head": Vector3(-0.032, 0.0, 0.0), "lunge": 0.181}], 
		[0.85, {"sr": Vector3(-1.028, 0.0, 0.184), "er": Vector3(-1.131, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.255, -0.181, -0.005), "hl": Vector3(-0.364, 0.0, 0.016), "hr": Vector3(0.161, 0.0, 0.007), "kl": Vector3(0.571, 0.0, 0.0), "kr": Vector3(0.41, 0.0, 0.0), "head": Vector3(-0.02, 0.0, 0.0), "lunge": 0.119}], 
		[0.9, {"sr": Vector3(-1.0, 0.0, 0.2), "er": Vector3(-1.2, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.193, -0.15, -0.009), "hl": Vector3(-0.319, 0.0, 0.01), "hr": Vector3(0.18, 0.0, 0.003), "kl": Vector3(0.499, 0.0, 0.0), "kr": Vector3(0.399, 0.0, 0.0), "head": Vector3(-0.01, 0.0, 0.0), "lunge": 0.099}], 
		[0.95, {"sr": Vector3(-1.0, 0.0, 0.175), "er": Vector3(-1.275, 0.0, 0.0), "sl": Vector3(-1.3, 0.0, 0.3), "el": Vector3(-1.95, 0.0, 0.0), "torso": Vector3(0.172, 0.065, -0.005), "hl": Vector3(-0.303, 0.0, 0.003), "hr": Vector3(0.197, 0.0, 0.001), "kl": Vector3(0.465, 0.0, 0.0), "kr": Vector3(0.397, 0.0, 0.0), "head": Vector3(-0.003, 0.0, 0.0), "lunge": 0.05}], 
		[1.0, {}]], 
	"hit_stagger": [[0.0, {}], 
		[0.14, {"torso": Vector3(-0.45, 0.25, 0.08), "head": Vector3(-0.55, 0.3, 0), "sl": Vector3(-0.3, 0, -0.8), "sr": Vector3(-0.5, 0, 0.7), "el": Vector3(-0.6, 0, 0), "er": Vector3(-0.5, 0, 0), "lunge": -0.2, "hl": Vector3(0.25, 0, 0), "kl": Vector3(0.5, 0, 0), "kr": Vector3(0.2, 0, 0)}, "in"], 
		[0.4, {"torso": Vector3(-0.2, 0.1, 0.04), "head": Vector3(-0.2, 0.1, 0), "lunge": -0.12, "hr": Vector3(0.2, 0, 0), "kr": Vector3(0.45, 0, 0), "kl": Vector3(0.3, 0, 0)}], 
		[0.7, {"torso": Vector3(0.15, 0, 0), "kl": Vector3(0.35, 0, 0), "kr": Vector3(0.35, 0, 0), "lunge": -0.04}, "out"], 
		[1.0, {}]], 
	"stab": [[0.0, {}], 
		[0.28, {"sr": Vector3(-0.45, 0, 0.38), "er": Vector3(-1.95, 0, 0), "sl": Vector3(-1.45, 0, 0.18), "el": Vector3(-0.45, 0, 0), "torso": Vector3(0.08, 0.32, 0)}], 
		[0.44, {"sr": Vector3(-1.48, 0, -0.14), "er": Vector3(-0.12, 0, 0), "sl": Vector3(-1.3, 0, 0.25), "el": Vector3(-0.7, 0, 0), "torso": Vector3(0.28, -0.42, 0), "lunge": 0.26, "hl": Vector3(-0.42, 0, 0), "kl": Vector3(0.42, 0, 0)}], 
		[0.6, {"sr": Vector3(-1.42, 0, -0.04), "er": Vector3(-0.22, 0, 0), "torso": Vector3(0.3, -0.62, 0), "lunge": 0.26}], 
		[0.8, {"sr": Vector3(-0.85, 0, 0.32), "er": Vector3(-1.55, 0, 0), "torso": Vector3(0.12, 0.05, 0), "lunge": 0.05}], 
		[1.0, {}]], 
	"takedown": [[0.0, {}], 
		[0.16, {"sl": Vector3(-1.75, 0, -0.55), "el": Vector3(-1.35, 0, 0), "sr": Vector3(-0.55, 0, 0.35), "er": Vector3(-1.7, 0, 0), "torso": Vector3(0.22, 0.15, 0), "lunge": 0.28}], 
		[0.32, {"sr": Vector3(-1.15, 0, -0.35), "er": Vector3(-0.3, 0, 0), "torso": Vector3(0.26, -0.2, 0), "lunge": 0.3}], 
		[0.46, {"sr": Vector3(-0.55, 0, 0.35), "er": Vector3(-1.7, 0, 0), "lunge": 0.3}], 
		[0.6, {"sr": Vector3(-1.15, 0, -0.35), "er": Vector3(-0.3, 0, 0), "torso": Vector3(0.26, -0.2, 0), "lunge": 0.3}], 
		[0.82, {"sl": Vector3(-1.2, 0, -0.3), "el": Vector3(-1.0, 0, 0), "sr": Vector3(-0.6, 0, 0.2), "er": Vector3(-1.2, 0, 0), "lunge": 0.15}], 
		[1.0, {}]], 
	"chop": [[0.0, {}], 
		[0.35, {"sr": Vector3(-2.5, 0, 0.25), "er": Vector3(-1.1, 0, 0), "sl": Vector3(-1.6, 0, -0.5), "el": Vector3(-1.2, 0, 0), "lunge": 0.25}], 
		[0.55, {"sr": Vector3(-1.25, 0, -0.25), "er": Vector3(-0.25, 0, 0), "torso": Vector3(0.3, -0.25, 0), "lunge": 0.3}], 
		[1.0, {}]], 
	"swing": [[0.0, {}], 
		[0.05, {"sr": Vector3(-2.183, 0.0, 0.565), "er": Vector3(-1.563, 0.0, 0.0), "sl": Vector3(-1.93, 0.0, -0.239), "el": Vector3(-1.585, 0.0, 0.0), "torso": Vector3(0.062, 0.415, 0.008), "hl": Vector3(-0.259, 0.0, -0.001), "hr": Vector3(0.156, 0.0, -0.005), "kl": Vector3(0.34, 0.0, 0.0), "kr": Vector3(0.432, 0.0, 0.0), "head": Vector3(-0.001, 0.011, 0.0), "lunge": -0.002}], 
		[0.1, {"sr": Vector3(-2.267, 0.0, 0.602), "er": Vector3(-1.47, 0.0, 0.0), "sl": Vector3(-2.004, 0.0, -0.211), "el": Vector3(-1.548, 0.0, 0.0), "torso": Vector3(0.066, 0.502, 0.029), "hl": Vector3(-0.277, 0.0, -0.001), "hr": Vector3(0.051, 0.0, -0.01), "kl": Vector3(0.34, 0.0, 0.0), "kr": Vector3(0.591, 0.0, 0.0), "head": Vector3(-0.004, 0.039, 0.0), "lunge": -0.007}], 
		[0.15, {"sr": Vector3(-2.375, 0.0, 0.65), "er": Vector3(-1.35, 0.0, 0.0), "sl": Vector3(-2.1, 0.0, -0.175), "el": Vector3(-1.5, 0.0, 0.0), "torso": Vector3(0.06, 0.615, 0.051), "hl": Vector3(-0.289, 0.0, -0.003), "hr": Vector3(-0.071, 0.0, -0.012), "kl": Vector3(0.318, 0.0, 0.0), "kr": Vector3(0.735, 0.0, 0.0), "head": Vector3(0.01, 0.075, 0.0), "lunge": -0.01}], 
		[0.2, {"sr": Vector3(-2.483, 0.0, 0.698), "er": Vector3(-1.23, 0.0, 0.0), "sl": Vector3(-2.196, 0.0, -0.139), "el": Vector3(-1.452, 0.0, 0.0), "torso": Vector3(0.053, 0.728, 0.074), "hl": Vector3(-0.3, 0.0, -0.004), "hr": Vector3(-0.146, 0.0, -0.013), "kl": Vector3(0.296, 0.0, 0.0), "kr": Vector3(0.792, 0.0, 0.0), "head": Vector3(0.024, 0.111, 0.0), "lunge": -0.012}], 
		[0.25, {"sr": Vector3(-2.567, 0.0, 0.735), "er": Vector3(-1.137, 0.0, 0.0), "sl": Vector3(-2.27, 0.0, -0.111), "el": Vector3(-1.415, 0.0, 0.0), "torso": Vector3(0.061, 0.815, 0.097), "hl": Vector3(-0.302, 0.0, -0.002), "hr": Vector3(-0.13, 0.0, -0.011), "kl": Vector3(0.275, 0.0, 0.0), "kr": Vector3(0.707, 0.0, 0.0), "head": Vector3(0.024, 0.139, 0.0), "lunge": -0.013}], 
		[0.3, {"sr": Vector3(-2.6, 0.0, 0.75), "er": Vector3(-1.1, 0.0, 0.0), "sl": Vector3(-2.3, 0.0, -0.1), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.053, 0.85, 0.1), "hl": Vector3(-0.296, 0.0, 0.002), "hr": Vector3(-0.05, 0.0, -0.007), "kl": Vector3(0.27, 0.0, 0.0), "kr": Vector3(0.537, 0.0, 0.0), "head": Vector3(0.051, 0.15, 0.0), "lunge": -0.007}], 
		[0.35, {"sr": Vector3(-2.528, 0.0, 0.666), "er": Vector3(-1.041, 0.0, 0.0), "sl": Vector3(-2.241, 0.0, -0.122), "el": Vector3(-1.337, 0.0, 0.0), "torso": Vector3(0.09, 0.753, 0.1), "hl": Vector3(-0.302, 0.0, 0.005), "hr": Vector3(0.028, 0.0, -0.004), "kl": Vector3(0.321, 0.0, 0.0), "kr": Vector3(0.425, 0.0, 0.0), "head": Vector3(0.024, 0.131, 0.0), "lunge": 0.012}], 
		[0.4, {"sr": Vector3(-2.312, 0.0, 0.412), "er": Vector3(-0.862, 0.0, 0.0), "sl": Vector3(-2.062, 0.0, -0.188), "el": Vector3(-1.15, 0.0, 0.0), "torso": Vector3(0.138, 0.462, 0.087), "hl": Vector3(-0.329, 0.0, 0.011), "hr": Vector3(0.072, 0.0, -0.006), "kl": Vector3(0.449, 0.0, 0.0), "kr": Vector3(0.42, 0.0, 0.0), "head": Vector3(0.01, 0.075, 0.0), "lunge": 0.059}], 
		[0.45, {"sr": Vector3(-1.953, 0.0, -0.009), "er": Vector3(-0.566, 0.0, 0.0), "sl": Vector3(-1.766, 0.0, -0.297), "el": Vector3(-0.837, 0.0, 0.0), "torso": Vector3(0.192, -0.022, 0.04), "hl": Vector3(-0.369, 0.0, 0.026), "hr": Vector3(0.099, 0.0, -0.002), "kl": Vector3(0.622, 0.0, 0.0), "kr": Vector3(0.423, 0.0, 0.0), "head": Vector3(-0.01, -0.019, 0.0), "lunge": 0.127}], 
		[0.5, {"sr": Vector3(-1.45, 0.0, -0.6), "er": Vector3(-0.15, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, -0.45), "el": Vector3(-0.4, 0.0, 0.0), "torso": Vector3(0.281, -0.7, 0.034), "hl": Vector3(-0.423, 0.0, 0.04), "hr": Vector3(0.159, 0.0, -0.003), "kl": Vector3(0.779, 0.0, 0.0), "kr": Vector3(0.409, 0.0, 0.0), "head": Vector3(-0.039, -0.15, 0.0), "lunge": 0.217}], 
		[0.55, {"sr": Vector3(-1.369, 0.0, -0.786), "er": Vector3(-0.196, 0.0, 0.0), "sl": Vector3(-1.257, 0.0, -0.578), "el": Vector3(-0.446, 0.0, 0.0), "torso": Vector3(0.257, -0.804, 0.057), "hl": Vector3(-0.408, 0.0, 0.056), "hr": Vector3(0.137, 0.0, -0.005), "kl": Vector3(0.733, 0.0, 0.0), "kr": Vector3(0.409, 0.0, 0.0), "head": Vector3(-0.06, -0.115, 0.0), "lunge": 0.199}], 
		[0.6, {"sr": Vector3(-1.211, 0.0, -1.147), "er": Vector3(-0.287, 0.0, 0.0), "sl": Vector3(-1.077, 0.0, -0.826), "el": Vector3(-0.537, 0.0, 0.0), "torso": Vector3(0.265, -1.008, 0.095), "hl": Vector3(-0.38, 0.0, 0.053), "hr": Vector3(0.125, 0.0, -0.01), "kl": Vector3(0.699, 0.0, 0.0), "kr": Vector3(0.401, 0.0, 0.0), "head": Vector3(-0.101, -0.047, 0.0), "lunge": 0.17}], 
		[0.65, {"sr": Vector3(-1.104, 0.0, -1.391), "er": Vector3(-0.348, 0.0, 0.0), "sl": Vector3(-0.954, 0.0, -0.994), "el": Vector3(-0.598, 0.0, 0.0), "torso": Vector3(0.316, -1.145, 0.1), "hl": Vector3(-0.308, 0.0, 0.044), "hr": Vector3(0.098, 0.0, -0.015), "kl": Vector3(0.588, 0.0, 0.0), "kr": Vector3(0.429, 0.0, 0.0), "head": Vector3(-0.125, -0.002, 0.0), "lunge": 0.153}], 
		[0.7, {"sr": Vector3(-1.331, 0.0, -0.871), "er": Vector3(-0.664, 0.0, 0.0), "sl": Vector3(-1.165, 0.0, -0.736), "el": Vector3(-0.864, 0.0, 0.0), "torso": Vector3(0.298, -0.836, 0.069), "hl": Vector3(-0.222, 0.0, 0.034), "hr": Vector3(0.099, 0.0, -0.014), "kl": Vector3(0.461, 0.0, 0.0), "kr": Vector3(0.444, 0.0, 0.0), "head": Vector3(-0.117, 0.0, 0.0), "lunge": 0.121}], 
		[0.75, {"sr": Vector3(-1.556, 0.0, -0.359), "er": Vector3(-0.968, 0.0, 0.0), "sl": Vector3(-1.373, 0.0, -0.479), "el": Vector3(-1.121, 0.0, 0.0), "torso": Vector3(0.245, -0.532, 0.045), "hl": Vector3(-0.2, 0.0, 0.027), "hr": Vector3(0.117, 0.0, -0.011), "kl": Vector3(0.398, 0.0, 0.0), "kr": Vector3(0.44, 0.0, 0.0), "head": Vector3(-0.105, 0.0, 0.0), "lunge": 0.089}], 
		[0.8, {"sr": Vector3(-1.707, 0.0, -0.012), "er": Vector3(-1.174, 0.0, 0.0), "sl": Vector3(-1.514, 0.0, -0.306), "el": Vector3(-1.294, 0.0, 0.0), "torso": Vector3(0.187, -0.326, 0.026), "hl": Vector3(-0.194, 0.0, 0.016), "hr": Vector3(0.144, 0.0, -0.004), "kl": Vector3(0.354, 0.0, 0.0), "kr": Vector3(0.417, 0.0, 0.0), "head": Vector3(-0.092, 0.0, 0.0), "lunge": 0.067}], 
		[0.85, {"sr": Vector3(-1.787, 0.0, 0.17), "er": Vector3(-1.282, 0.0, 0.0), "sl": Vector3(-1.588, 0.0, -0.215), "el": Vector3(-1.385, 0.0, 0.0), "torso": Vector3(0.135, -0.218, 0.013), "hl": Vector3(-0.188, 0.0, 0.006), "hr": Vector3(0.164, 0.0, -0.001), "kl": Vector3(0.309, 0.0, 0.0), "kr": Vector3(0.394, 0.0, 0.0), "head": Vector3(-0.076, 0.0, 0.0), "lunge": 0.056}], 
		[0.88, {"sr": Vector3(-1.8, 0.0, 0.2), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-1.6, 0.0, -0.2), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.112, -0.2, 0.008), "hl": Vector3(-0.21, 0.0, 0.004), "hr": Vector3(0.177, 0.0, 0.0), "kl": Vector3(0.321, 0.0, 0.0), "kr": Vector3(0.383, 0.0, 0.0), "head": Vector3(-0.063, 0.0, 0.0), "lunge": 0.054}], 
		[0.9, {"sr": Vector3(-1.826, 0.0, 0.226), "er": Vector3(-1.322, 0.0, 0.0), "sl": Vector3(-1.622, 0.0, -0.204), "el": Vector3(-1.415, 0.0, 0.0), "torso": Vector3(0.103, -0.157, 0.006), "hl": Vector3(-0.22, 0.0, 0.002), "hr": Vector3(0.185, 0.0, 0.001), "kl": Vector3(0.325, 0.0, 0.0), "kr": Vector3(0.375, 0.0, 0.0), "head": Vector3(-0.053, 0.0, 0.0), "lunge": 0.049}], 
		[0.95, {"sr": Vector3(-2.018, 0.0, 0.418), "er": Vector3(-1.487, 0.0, 0.0), "sl": Vector3(-1.787, 0.0, -0.231), "el": Vector3(-1.525, 0.0, 0.0), "torso": Vector3(0.077, 0.162, 0.003), "hl": Vector3(-0.243, 0.0, 0.0), "hr": Vector3(0.197, 0.0, 0.002), "kl": Vector3(0.336, 0.0, 0.0), "kr": Vector3(0.362, 0.0, 0.0), "head": Vector3(-0.013, 0.0, 0.0), "lunge": 0.02}], 
		[1.0, {}]], 
	"swing_back": [[0.0, {}], 
		[0.05, {"sr": Vector3(-2.102, 0.0, 0.413), "er": Vector3(-1.57, 0.0, 0.0), "sl": Vector3(-1.863, 0.0, -0.306), "el": Vector3(-1.57, 0.0, 0.0), "torso": Vector3(0.066, 0.285, -0.006), "hl": Vector3(-0.255, 0.0, 0.0), "hr": Vector3(0.196, 0.0, 0.001), "kl": Vector3(0.354, 0.0, 0.0), "kr": Vector3(0.357, 0.0, 0.0), "head": Vector3(0.006, -0.011, 0.0), "lunge": -0.002}], 
		[0.1, {"sr": Vector3(-1.981, 0.0, 0.07), "er": Vector3(-1.496, 0.0, 0.0), "sl": Vector3(-1.77, 0.0, -0.444), "el": Vector3(-1.496, 0.0, 0.0), "torso": Vector3(0.071, 0.048, -0.018), "hl": Vector3(-0.264, 0.0, 0.0), "hr": Vector3(0.188, 0.0, 0.003), "kl": Vector3(0.384, 0.0, 0.0), "kr": Vector3(0.352, 0.0, 0.0), "head": Vector3(0.026, -0.039, 0.0), "lunge": -0.003}], 
		[0.15, {"sr": Vector3(-1.825, 0.0, -0.375), "er": Vector3(-1.4, 0.0, 0.0), "sl": Vector3(-1.65, 0.0, -0.625), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.089, -0.26, -0.033), "hl": Vector3(-0.27, 0.0, -0.002), "hr": Vector3(0.187, 0.0, 0.009), "kl": Vector3(0.41, 0.0, 0.0), "kr": Vector3(0.334, 0.0, 0.0), "head": Vector3(0.043, -0.075, 0.0), "lunge": -0.006}], 
		[0.2, {"sr": Vector3(-1.669, 0.0, -0.82), "er": Vector3(-1.304, 0.0, 0.0), "sl": Vector3(-1.53, 0.0, -0.806), "el": Vector3(-1.304, 0.0, 0.0), "torso": Vector3(0.108, -0.568, -0.049), "hl": Vector3(-0.283, 0.0, -0.009), "hr": Vector3(0.179, 0.0, 0.013), "kl": Vector3(0.452, 0.0, 0.0), "kr": Vector3(0.327, 0.0, 0.0), "head": Vector3(0.06, -0.111, 0.0), "lunge": -0.007}], 
		[0.25, {"sr": Vector3(-1.548, 0.0, -1.163), "er": Vector3(-1.23, 0.0, 0.0), "sl": Vector3(-1.437, 0.0, -0.944), "el": Vector3(-1.23, 0.0, 0.0), "torso": Vector3(0.131, -0.805, -0.052), "hl": Vector3(-0.297, 0.0, -0.015), "hr": Vector3(0.164, 0.0, 0.02), "kl": Vector3(0.493, 0.0, 0.0), "kr": Vector3(0.342, 0.0, 0.0), "head": Vector3(0.063, -0.139, 0.0), "lunge": -0.009}], 
		[0.3, {"sr": Vector3(-1.5, 0.0, -1.3), "er": Vector3(-1.2, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, -1.0), "el": Vector3(-1.2, 0.0, 0.0), "torso": Vector3(0.158, -0.9, -0.06), "hl": Vector3(-0.323, 0.0, -0.017), "hr": Vector3(0.13, 0.0, 0.018), "kl": Vector3(0.529, 0.0, 0.0), "kr": Vector3(0.409, 0.0, 0.0), "head": Vector3(0.064, -0.15, 0.0), "lunge": -0.01}], 
		[0.35, {"sr": Vector3(-1.5, 0.0, -1.175), "er": Vector3(-1.137, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, -0.906), "el": Vector3(-1.156, 0.0, 0.0), "torso": Vector3(0.164, -0.806, -0.033), "hl": Vector3(-0.318, 0.0, -0.016), "hr": Vector3(0.055, 0.0, 0.009), "kl": Vector3(0.539, 0.0, 0.0), "kr": Vector3(0.531, 0.0, 0.0), "head": Vector3(0.056, -0.131, 0.0), "lunge": 0.0}], 
		[0.4, {"sr": Vector3(-1.5, 0.0, -0.8), "er": Vector3(-0.95, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, -0.625), "el": Vector3(-1.025, 0.0, 0.0), "torso": Vector3(0.141, -0.525, -0.001), "hl": Vector3(-0.248, 0.0, -0.023), "hr": Vector3(-0.071, 0.0, -0.006), "kl": Vector3(0.513, 0.0, 0.0), "kr": Vector3(0.669, 0.0, 0.0), "head": Vector3(0.05, -0.075, 0.0), "lunge": 0.033}], 
		[0.45, {"sr": Vector3(-1.5, 0.0, -0.175), "er": Vector3(-0.637, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, -0.156), "el": Vector3(-0.806, 0.0, 0.0), "torso": Vector3(0.102, -0.056, 0.004), "hl": Vector3(-0.086, 0.0, -0.028), "hr": Vector3(-0.224, 0.0, -0.028), "kl": Vector3(0.416, 0.0, 0.0), "kr": Vector3(0.751, 0.0, 0.0), "head": Vector3(0.032, 0.019, 0.0), "lunge": 0.086}], 
		[0.5, {"sr": Vector3(-1.5, 0.0, 0.7), "er": Vector3(-0.2, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, 0.5), "el": Vector3(-0.5, 0.0, 0.0), "torso": Vector3(0.083, 0.6, -0.035), "hl": Vector3(0.13, 0.0, -0.029), "hr": Vector3(-0.404, 0.0, -0.054), "kl": Vector3(0.339, 0.0, 0.0), "kr": Vector3(0.778, 0.0, 0.0), "head": Vector3(0.024, 0.15, 0.0), "lunge": 0.167}], 
		[0.55, {"sr": Vector3(-1.454, 0.0, 0.816), "er": Vector3(-0.223, 0.0, 0.0), "sl": Vector3(-1.354, 0.0, 0.593), "el": Vector3(-0.523, 0.0, 0.0), "torso": Vector3(0.085, 0.658, -0.076), "hl": Vector3(0.045, 0.0, -0.025), "hr": Vector3(-0.223, 0.0, -0.05), "kl": Vector3(0.347, 0.0, 0.0), "kr": Vector3(0.675, 0.0, 0.0), "head": Vector3(0.012, 0.115, 0.0), "lunge": 0.166}], 
		[0.6, {"sr": Vector3(-1.363, 0.0, 1.042), "er": Vector3(-0.268, 0.0, 0.0), "sl": Vector3(-1.263, 0.0, 0.773), "el": Vector3(-0.568, 0.0, 0.0), "torso": Vector3(0.151, 0.771, -0.089), "hl": Vector3(-0.147, 0.0, -0.017), "hr": Vector3(0.059, 0.0, -0.036), "kl": Vector3(0.383, 0.0, 0.0), "kr": Vector3(0.546, 0.0, 0.0), "head": Vector3(-0.018, 0.047, 0.0), "lunge": 0.152}], 
		[0.65, {"sr": Vector3(-1.302, 0.0, 1.194), "er": Vector3(-0.299, 0.0, 0.0), "sl": Vector3(-1.202, 0.0, 0.896), "el": Vector3(-0.599, 0.0, 0.0), "torso": Vector3(0.163, 0.847, -0.064), "hl": Vector3(-0.283, 0.0, -0.017), "hr": Vector3(0.275, 0.0, -0.026), "kl": Vector3(0.407, 0.0, 0.0), "kr": Vector3(0.427, 0.0, 0.0), "head": Vector3(-0.035, 0.002, 0.0), "lunge": 0.148}], 
		[0.7, {"sr": Vector3(-1.465, 0.0, 0.902), "er": Vector3(-0.631, 0.0, 0.0), "sl": Vector3(-1.332, 0.0, 0.602), "el": Vector3(-0.864, 0.0, 0.0), "torso": Vector3(0.159, 0.635, -0.035), "hl": Vector3(-0.292, 0.0, -0.025), "hr": Vector3(0.317, 0.0, -0.017), "kl": Vector3(0.407, 0.0, 0.0), "kr": Vector3(0.347, 0.0, 0.0), "head": Vector3(-0.029, 0.0, 0.0), "lunge": 0.105}], 
		[0.75, {"sr": Vector3(-1.625, 0.0, 0.614), "er": Vector3(-0.951, 0.0, 0.0), "sl": Vector3(-1.46, 0.0, 0.314), "el": Vector3(-1.121, 0.0, 0.0), "torso": Vector3(0.114, 0.427, -0.018), "hl": Vector3(-0.275, 0.0, -0.023), "hr": Vector3(0.295, 0.0, -0.01), "kl": Vector3(0.377, 0.0, 0.0), "kr": Vector3(0.33, 0.0, 0.0), "head": Vector3(-0.022, 0.0, 0.0), "lunge": 0.064}], 
		[0.8, {"sr": Vector3(-1.734, 0.0, 0.419), "er": Vector3(-1.168, 0.0, 0.0), "sl": Vector3(-1.547, 0.0, 0.119), "el": Vector3(-1.294, 0.0, 0.0), "torso": Vector3(0.091, 0.286, -0.003), "hl": Vector3(-0.253, 0.0, -0.015), "hr": Vector3(0.265, 0.0, -0.005), "kl": Vector3(0.356, 0.0, 0.0), "kr": Vector3(0.335, 0.0, 0.0), "head": Vector3(-0.015, 0.0, 0.0), "lunge": 0.032}], 
		[0.85, {"sr": Vector3(-1.791, 0.0, 0.317), "er": Vector3(-1.281, 0.0, 0.0), "sl": Vector3(-1.593, 0.0, 0.017), "el": Vector3(-1.385, 0.0, 0.0), "torso": Vector3(0.077, 0.212, 0.003), "hl": Vector3(-0.258, 0.0, -0.007), "hr": Vector3(0.25, 0.0, -0.004), "kl": Vector3(0.362, 0.0, 0.0), "kr": Vector3(0.337, 0.0, 0.0), "head": Vector3(-0.01, 0.0, 0.0), "lunge": 0.011}], 
		[0.88, {"sr": Vector3(-1.8, 0.0, 0.3), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-1.6, 0.0, 0.0), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.076, 0.2, 0.002), "hl": Vector3(-0.253, 0.0, -0.004), "hr": Vector3(0.234, 0.0, -0.003), "kl": Vector3(0.355, 0.0, 0.0), "kr": Vector3(0.347, 0.0, 0.0), "head": Vector3(-0.007, 0.0, 0.0), "lunge": 0.006}], 
		[0.9, {"sr": Vector3(-1.826, 0.0, 0.319), "er": Vector3(-1.322, 0.0, 0.0), "sl": Vector3(-1.622, 0.0, -0.019), "el": Vector3(-1.415, 0.0, 0.0), "torso": Vector3(0.073, 0.213, 0.003), "hl": Vector3(-0.251, 0.0, -0.002), "hr": Vector3(0.226, 0.0, -0.002), "kl": Vector3(0.351, 0.0, 0.0), "kr": Vector3(0.348, 0.0, 0.0), "head": Vector3(-0.005, 0.0, 0.0), "lunge": 0.004}], 
		[0.95, {"sr": Vector3(-2.018, 0.0, 0.456), "er": Vector3(-1.487, 0.0, 0.0), "sl": Vector3(-1.787, 0.0, -0.156), "el": Vector3(-1.525, 0.0, 0.0), "torso": Vector3(0.064, 0.312, 0.0), "hl": Vector3(-0.25, 0.0, 0.0), "hr": Vector3(0.21, 0.0, 0.0), "kl": Vector3(0.344, 0.0, 0.0), "kr": Vector3(0.356, 0.0, 0.0), "head": Vector3(-0.002, 0.0, 0.0), "lunge": 0.002}], 
		[1.0, {}]], 
	"bat_chop": [[0.0, {}], 
		[0.05, {"sr": Vector3(-2.202, 0.0, 0.524), "er": Vector3(-1.58, 0.0, 0.0), "sl": Vector3(-1.966, 0.0, -0.243), "el": Vector3(-1.58, 0.0, 0.0), "torso": Vector3(0.042, 0.362, 0.004), "hl": Vector3(-0.258, 0.0, -0.001), "hr": Vector3(0.193, 0.0, -0.001), "kl": Vector3(0.342, 0.0, 0.0), "kr": Vector3(0.365, 0.0, 0.0), "head": Vector3(-0.007, 0.0, 0.0), "lunge": -0.004}], 
		[0.1, {"sr": Vector3(-2.336, 0.0, 0.457), "er": Vector3(-1.53, 0.0, 0.0), "sl": Vector3(-2.132, 0.0, -0.227), "el": Vector3(-1.53, 0.0, 0.0), "torso": Vector3(0.004, 0.315, 0.017), "hl": Vector3(-0.265, 0.0, -0.002), "hr": Vector3(0.182, 0.0, -0.003), "kl": Vector3(0.334, 0.0, 0.0), "kr": Vector3(0.375, 0.0, 0.0), "head": Vector3(-0.025, 0.0, 0.0), "lunge": -0.016}], 
		[0.15, {"sr": Vector3(-2.513, 0.0, 0.369), "er": Vector3(-1.464, 0.0, 0.0), "sl": Vector3(-2.353, 0.0, -0.205), "el": Vector3(-1.464, 0.0, 0.0), "torso": Vector3(-0.053, 0.253, 0.032), "hl": Vector3(-0.28, 0.0, -0.006), "hr": Vector3(0.172, 0.0, -0.002), "kl": Vector3(0.326, 0.0, 0.0), "kr": Vector3(0.381, 0.0, 0.0), "head": Vector3(-0.049, 0.0, 0.0), "lunge": -0.029}], 
		[0.2, {"sr": Vector3(-2.697, 0.0, 0.277), "er": Vector3(-1.395, 0.0, 0.0), "sl": Vector3(-2.584, 0.0, -0.182), "el": Vector3(-1.395, 0.0, 0.0), "torso": Vector3(-0.104, 0.189, 0.047), "hl": Vector3(-0.28, 0.0, -0.012), "hr": Vector3(0.166, 0.0, 0.002), "kl": Vector3(0.299, 0.0, 0.0), "kr": Vector3(0.384, 0.0, 0.0), "head": Vector3(-0.079, 0.0, 0.0), "lunge": -0.043}], 
		[0.25, {"sr": Vector3(-2.852, 0.0, 0.199), "er": Vector3(-1.337, 0.0, 0.0), "sl": Vector3(-2.777, 0.0, -0.162), "el": Vector3(-1.337, 0.0, 0.0), "torso": Vector3(-0.137, 0.134, 0.06), "hl": Vector3(-0.298, 0.0, -0.016), "hr": Vector3(0.152, 0.0, 0.01), "kl": Vector3(0.303, 0.0, 0.0), "kr": Vector3(0.405, 0.0, 0.0), "head": Vector3(-0.113, 0.0, 0.0), "lunge": -0.055}], 
		[0.3, {"sr": Vector3(-2.941, 0.0, 0.154), "er": Vector3(-1.303, 0.0, 0.0), "sl": Vector3(-2.889, 0.0, -0.151), "el": Vector3(-1.303, 0.0, 0.0), "torso": Vector3(-0.154, 0.103, 0.059), "hl": Vector3(-0.325, 0.0, -0.023), "hr": Vector3(0.138, 0.0, 0.016), "kl": Vector3(0.338, 0.0, 0.0), "kr": Vector3(0.425, 0.0, 0.0), "head": Vector3(-0.122, 0.0, 0.0), "lunge": -0.062}], 
		[0.32, {"sr": Vector3(-2.95, 0.0, 0.15), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-2.9, 0.0, -0.15), "el": Vector3(-1.3, 0.0, 0.0), "torso": Vector3(-0.143, 0.1, 0.063), "hl": Vector3(-0.34, 0.0, -0.02), "hr": Vector3(0.126, 0.0, 0.017), "kl": Vector3(0.368, 0.0, 0.0), "kr": Vector3(0.436, 0.0, 0.0), "head": Vector3(-0.13, 0.0, 0.0), "lunge": -0.064}], 
		[0.35, {"sr": Vector3(-2.911, 0.0, 0.146), "er": Vector3(-1.275, 0.0, 0.0), "sl": Vector3(-2.861, 0.0, -0.144), "el": Vector3(-1.278, 0.0, 0.0), "torso": Vector3(-0.117, 0.094, 0.055), "hl": Vector3(-0.366, 0.0, -0.016), "hr": Vector3(0.107, 0.0, 0.015), "kl": Vector3(0.427, 0.0, 0.0), "kr": Vector3(0.456, 0.0, 0.0), "head": Vector3(-0.129, 0.0, 0.0), "lunge": -0.058}], 
		[0.4, {"sr": Vector3(-2.67, 0.0, 0.118), "er": Vector3(-1.124, 0.0, 0.0), "sl": Vector3(-2.62, 0.0, -0.11), "el": Vector3(-1.14, 0.0, 0.0), "torso": Vector3(-0.035, 0.06, 0.027), "hl": Vector3(-0.43, 0.0, 0.0), "hr": Vector3(0.1, 0.0, 0.017), "kl": Vector3(0.599, 0.0, 0.0), "kr": Vector3(0.478, 0.0, 0.0), "head": Vector3(-0.074, 0.0, 0.0), "lunge": -0.018}], 
		[0.45, {"sr": Vector3(-2.211, 0.0, 0.065), "er": Vector3(-0.835, 0.0, 0.0), "sl": Vector3(-2.161, 0.0, -0.044), "el": Vector3(-0.877, 0.0, 0.0), "torso": Vector3(0.084, -0.006, -0.003), "hl": Vector3(-0.482, 0.0, 0.017), "hr": Vector3(0.108, 0.0, 0.024), "kl": Vector3(0.759, 0.0, 0.0), "kr": Vector3(0.487, 0.0, 0.0), "head": Vector3(0.015, 0.0, 0.0), "lunge": 0.059}], 
		[0.5, {"sr": Vector3(-1.533, 0.0, -0.012), "er": Vector3(-0.409, 0.0, 0.0), "sl": Vector3(-1.483, 0.0, 0.052), "el": Vector3(-0.49, 0.0, 0.0), "torso": Vector3(0.286, -0.102, 0.012), "hl": Vector3(-0.517, 0.0, 0.04), "hr": Vector3(0.153, 0.0, 0.028), "kl": Vector3(0.885, 0.0, 0.0), "kr": Vector3(0.478, 0.0, 0.0), "head": Vector3(0.132, 0.0, 0.0), "lunge": 0.175}], 
		[0.52, {"sr": Vector3(-1.2, 0.0, -0.05), "er": Vector3(-0.2, 0.0, 0.0), "sl": Vector3(-1.15, 0.0, 0.1), "el": Vector3(-0.3, 0.0, 0.0), "torso": Vector3(0.398, -0.15, 0.03), "hl": Vector3(-0.524, 0.0, 0.049), "hr": Vector3(0.169, 0.0, 0.027), "kl": Vector3(0.929, 0.0, 0.0), "kr": Vector3(0.502, 0.0, 0.0), "head": Vector3(0.21, 0.0, 0.0), "lunge": 0.233}], 
		[0.55, {"sr": Vector3(-1.177, 0.0, -0.05), "er": Vector3(-0.208, 0.0, 0.0), "sl": Vector3(-1.127, 0.0, 0.1), "el": Vector3(-0.308, 0.0, 0.0), "torso": Vector3(0.395, -0.15, 0.057), "hl": Vector3(-0.486, 0.0, 0.055), "hr": Vector3(0.184, 0.0, 0.025), "kl": Vector3(0.891, 0.0, 0.0), "kr": Vector3(0.492, 0.0, 0.0), "head": Vector3(0.173, 0.0, 0.0), "lunge": 0.236}], 
		[0.6, {"sr": Vector3(-1.089, 0.0, -0.05), "er": Vector3(-0.237, 0.0, 0.0), "sl": Vector3(-1.039, 0.0, 0.1), "el": Vector3(-0.337, 0.0, 0.0), "torso": Vector3(0.469, -0.15, 0.09), "hl": Vector3(-0.429, 0.0, 0.045), "hr": Vector3(0.188, 0.0, 0.02), "kl": Vector3(0.811, 0.0, 0.0), "kr": Vector3(0.508, 0.0, 0.0), "head": Vector3(0.032, 0.0, 0.0), "lunge": 0.236}], 
		[0.65, {"sr": Vector3(-1.107, 0.0, -0.031), "er": Vector3(-0.329, 0.0, 0.0), "sl": Vector3(-1.045, 0.0, 0.085), "el": Vector3(-0.429, 0.0, 0.0), "torso": Vector3(0.516, -0.139, 0.081), "hl": Vector3(-0.365, 0.0, 0.031), "hr": Vector3(0.171, 0.0, 0.014), "kl": Vector3(0.706, 0.0, 0.0), "kr": Vector3(0.535, 0.0, 0.0), "head": Vector3(-0.027, 0.0, 0.0), "lunge": 0.224}], 
		[0.7, {"sr": Vector3(-1.356, 0.0, 0.052), "er": Vector3(-0.679, 0.0, 0.0), "sl": Vector3(-1.245, 0.0, 0.018), "el": Vector3(-0.779, 0.0, 0.0), "torso": Vector3(0.389, -0.089, 0.049), "hl": Vector3(-0.253, 0.0, 0.019), "hr": Vector3(0.162, 0.0, 0.017), "kl": Vector3(0.52, 0.0, 0.0), "kr": Vector3(0.502, 0.0, 0.0), "head": Vector3(-0.022, 0.0, 0.0), "lunge": 0.169}], 
		[0.75, {"sr": Vector3(-1.55, 0.0, 0.117), "er": Vector3(-0.951, 0.0, 0.0), "sl": Vector3(-1.4, 0.0, -0.033), "el": Vector3(-1.051, 0.0, 0.0), "torso": Vector3(0.278, -0.05, 0.029), "hl": Vector3(-0.211, 0.0, 0.011), "hr": Vector3(0.167, 0.0, 0.023), "kl": Vector3(0.406, 0.0, 0.0), "kr": Vector3(0.451, 0.0, 0.0), "head": Vector3(-0.017, 0.0, 0.0), "lunge": 0.123}], 
		[0.8, {"sr": Vector3(-1.689, 0.0, 0.163), "er": Vector3(-1.145, 0.0, 0.0), "sl": Vector3(-1.511, 0.0, -0.07), "el": Vector3(-1.245, 0.0, 0.0), "torso": Vector3(0.178, -0.022, 0.006), "hl": Vector3(-0.207, 0.0, 0.006), "hr": Vector3(0.19, 0.0, 0.018), "kl": Vector3(0.351, 0.0, 0.0), "kr": Vector3(0.393, 0.0, 0.0), "head": Vector3(-0.012, 0.0, 0.0), "lunge": 0.09}], 
		[0.85, {"sr": Vector3(-1.772, 0.0, 0.191), "er": Vector3(-1.261, 0.0, 0.0), "sl": Vector3(-1.578, 0.0, -0.093), "el": Vector3(-1.361, 0.0, 0.0), "torso": Vector3(0.12, -0.006, -0.001), "hl": Vector3(-0.213, 0.0, 0.003), "hr": Vector3(0.195, 0.0, 0.01), "kl": Vector3(0.326, 0.0, 0.0), "kr": Vector3(0.378, 0.0, 0.0), "head": Vector3(-0.007, 0.0, 0.0), "lunge": 0.066}], 
		[0.9, {"sr": Vector3(-1.8, 0.0, 0.2), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-1.6, 0.0, -0.1), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.102, 0.0, -0.001), "hl": Vector3(-0.228, 0.0, 0.003), "hr": Vector3(0.197, 0.0, 0.004), "kl": Vector3(0.331, 0.0, 0.0), "kr": Vector3(0.37, 0.0, 0.0), "head": Vector3(-0.004, 0.0, 0.0), "lunge": 0.054}], 
		[0.95, {"sr": Vector3(-1.975, 0.0, 0.375), "er": Vector3(-1.45, 0.0, 0.0), "sl": Vector3(-1.75, 0.0, -0.175), "el": Vector3(-1.5, 0.0, 0.0), "torso": Vector3(0.08, 0.19, -0.001), "hl": Vector3(-0.242, 0.0, 0.001), "hr": Vector3(0.2, 0.0, 0.0), "kl": Vector3(0.337, 0.0, 0.0), "kr": Vector3(0.364, 0.0, 0.0), "head": Vector3(-0.001, 0.0, 0.0), "lunge": 0.026}], 
		[1.0, {}]], 
	"bat_power": [[0.0, {}], 
		[0.05, {"sr": Vector3(-2.174, 0.0, 0.574), "er": Vector3(-1.574, 0.0, 0.0), "sl": Vector3(-1.921, 0.0, -0.226), "el": Vector3(-1.583, 0.0, 0.0), "torso": Vector3(0.054, 0.417, 0.01), "hl": Vector3(-0.256, 0.0, 0.0), "hr": Vector3(0.204, 0.0, -0.003), "kl": Vector3(0.344, 0.0, 0.0), "kr": Vector3(0.365, 0.0, 0.0), "head": Vector3(0.003, 0.013, 0.0), "lunge": -0.006}], 
		[0.1, {"sr": Vector3(-2.236, 0.0, 0.636), "er": Vector3(-1.506, 0.0, 0.0), "sl": Vector3(-1.978, 0.0, -0.164), "el": Vector3(-1.538, 0.0, 0.0), "torso": Vector3(0.055, 0.516, 0.028), "hl": Vector3(-0.273, 0.0, 0.001), "hr": Vector3(0.212, 0.0, -0.009), "kl": Vector3(0.348, 0.0, 0.0), "kr": Vector3(0.372, 0.0, 0.0), "head": Vector3(-0.008, 0.047, 0.0), "lunge": -0.024}], 
		[0.15, {"sr": Vector3(-2.324, 0.0, 0.724), "er": Vector3(-1.41, 0.0, 0.0), "sl": Vector3(-2.058, 0.0, -0.076), "el": Vector3(-1.473, 0.0, 0.0), "torso": Vector3(0.04, 0.655, 0.062), "hl": Vector3(-0.296, 0.0, 0.003), "hr": Vector3(0.214, 0.0, -0.018), "kl": Vector3(0.356, 0.0, 0.0), "kr": Vector3(0.399, 0.0, 0.0), "head": Vector3(0.001, 0.095, 0.0), "lunge": -0.046}], 
		[0.2, {"sr": Vector3(-2.425, 0.0, 0.825), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-2.15, 0.0, 0.025), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.042, 0.815, 0.092), "hl": Vector3(-0.33, 0.0, 0.006), "hr": Vector3(0.203, 0.0, -0.029), "kl": Vector3(0.377, 0.0, 0.0), "kr": Vector3(0.449, 0.0, 0.0), "head": Vector3(0.009, 0.15, 0.0), "lunge": -0.073}], 
		[0.25, {"sr": Vector3(-2.526, 0.0, 0.926), "er": Vector3(-1.19, 0.0, 0.0), "sl": Vector3(-2.242, 0.0, 0.126), "el": Vector3(-1.327, 0.0, 0.0), "torso": Vector3(0.063, 0.975, 0.1), "hl": Vector3(-0.378, 0.0, 0.007), "hr": Vector3(0.066, 0.0, -0.05), "kl": Vector3(0.414, 0.0, 0.0), "kr": Vector3(0.707, 0.0, 0.0), "head": Vector3(-0.011, 0.205, 0.0), "lunge": -0.104}], 
		[0.3, {"sr": Vector3(-2.614, 0.0, 1.014), "er": Vector3(-1.094, 0.0, 0.0), "sl": Vector3(-2.322, 0.0, 0.214), "el": Vector3(-1.262, 0.0, 0.0), "torso": Vector3(0.124, 1.114, 0.1), "hl": Vector3(-0.421, 0.0, 0.01), "hr": Vector3(-0.159, 0.0, -0.046), "kl": Vector3(0.454, 0.0, 0.0), "kr": Vector3(1.089, 0.0, 0.0), "head": Vector3(-0.047, 0.253, 0.0), "lunge": -0.134}], 
		[0.35, {"sr": Vector3(-2.676, 0.0, 1.076), "er": Vector3(-1.026, 0.0, 0.0), "sl": Vector3(-2.379, 0.0, 0.276), "el": Vector3(-1.217, 0.0, 0.0), "torso": Vector3(0.156, 1.213, 0.1), "hl": Vector3(-0.441, 0.0, 0.004), "hr": Vector3(-0.318, 0.0, -0.034), "kl": Vector3(0.448, 0.0, 0.0), "kr": Vector3(1.293, 0.0, 0.0), "head": Vector3(-0.039, 0.287, 0.0), "lunge": -0.15}], 
		[0.4, {"sr": Vector3(-2.7, 0.0, 1.1), "er": Vector3(-1.0, 0.0, 0.0), "sl": Vector3(-2.4, 0.0, 0.3), "el": Vector3(-1.2, 0.0, 0.0), "torso": Vector3(0.196, 1.25, 0.1), "hl": Vector3(-0.435, 0.0, 0.005), "hr": Vector3(-0.278, 0.0, -0.03), "kl": Vector3(0.428, 0.0, 0.0), "kr": Vector3(1.163, 0.0, 0.0), "head": Vector3(-0.065, 0.3, 0.0), "lunge": -0.156}], 
		[0.45, {"sr": Vector3(-2.622, 0.0, 0.991), "er": Vector3(-0.944, 0.0, 0.0), "sl": Vector3(-2.334, 0.0, 0.25), "el": Vector3(-1.147, 0.0, 0.0), "torso": Vector3(0.214, 1.109, 0.1), "hl": Vector3(-0.42, 0.0, 0.014), "hr": Vector3(-0.057, 0.0, -0.031), "kl": Vector3(0.423, 0.0, 0.0), "kr": Vector3(0.817, 0.0, 0.0), "head": Vector3(-0.017, 0.269, 0.0), "lunge": -0.12}], 
		[0.5, {"sr": Vector3(-2.388, 0.0, 0.663), "er": Vector3(-0.775, 0.0, 0.0), "sl": Vector3(-2.137, 0.0, 0.1), "el": Vector3(-0.987, 0.0, 0.0), "torso": Vector3(0.28, 0.688, 0.1), "hl": Vector3(-0.449, 0.0, 0.02), "hr": Vector3(0.092, 0.0, -0.029), "kl": Vector3(0.523, 0.0, 0.0), "kr": Vector3(0.631, 0.0, 0.0), "head": Vector3(-0.029, 0.175, 0.0), "lunge": -0.025}], 
		[0.55, {"sr": Vector3(-1.997, 0.0, 0.116), "er": Vector3(-0.494, 0.0, 0.0), "sl": Vector3(-1.809, 0.0, -0.15), "el": Vector3(-0.722, 0.0, 0.0), "torso": Vector3(0.307, -0.016, 0.1), "hl": Vector3(-0.496, 0.0, 0.036), "hr": Vector3(0.14, 0.0, -0.026), "kl": Vector3(0.696, 0.0, 0.0), "kr": Vector3(0.602, 0.0, 0.0), "head": Vector3(-0.019, 0.019, 0.0), "lunge": 0.124}], 
		[0.6, {"sr": Vector3(-1.45, 0.0, -0.65), "er": Vector3(-0.1, 0.0, 0.0), "sl": Vector3(-1.35, 0.0, -0.5), "el": Vector3(-0.35, 0.0, 0.0), "torso": Vector3(0.413, -1.0, 0.094), "hl": Vector3(-0.594, 0.0, 0.056), "hr": Vector3(0.203, 0.0, -0.019), "kl": Vector3(0.857, 0.0, 0.0), "kr": Vector3(0.535, 0.0, 0.0), "head": Vector3(-0.051, -0.2, 0.0), "lunge": 0.313}], 
		[0.65, {"sr": Vector3(-1.333, 0.0, -0.883), "er": Vector3(-0.152, 0.0, 0.0), "sl": Vector3(-1.233, 0.0, -0.669), "el": Vector3(-0.402, 0.0, 0.0), "torso": Vector3(0.398, -1.117, 0.1), "hl": Vector3(-0.549, 0.0, 0.075), "hr": Vector3(0.159, 0.0, -0.019), "kl": Vector3(0.776, 0.0, 0.0), "kr": Vector3(0.501, 0.0, 0.0), "head": Vector3(-0.081, -0.148, 0.0), "lunge": 0.294}], 
		[0.7, {"sr": Vector3(-1.117, 0.0, -1.317), "er": Vector3(-0.248, 0.0, 0.0), "sl": Vector3(-1.017, 0.0, -0.981), "el": Vector3(-0.498, 0.0, 0.0), "torso": Vector3(0.457, -1.333, 0.1), "hl": Vector3(-0.483, 0.0, 0.056), "hr": Vector3(0.082, 0.0, -0.024), "kl": Vector3(0.694, 0.0, 0.0), "kr": Vector3(0.485, 0.0, 0.0), "head": Vector3(-0.133, -0.052, 0.0), "lunge": 0.266}], 
		[0.75, {"sr": Vector3(-1.0, 0.0, -1.55), "er": Vector3(-0.3, 0.0, 0.0), "sl": Vector3(-0.9, 0.0, -1.15), "el": Vector3(-0.55, 0.0, 0.0), "torso": Vector3(0.442, -1.45, 0.075), "hl": Vector3(-0.363, 0.0, 0.032), "hr": Vector3(0.053, 0.0, -0.017), "kl": Vector3(0.535, 0.0, 0.0), "kr": Vector3(0.471, 0.0, 0.0), "head": Vector3(-0.154, 0.0, 0.0), "lunge": 0.261}], 
		[0.8, {"sr": Vector3(-1.401, 0.0, -0.722), "er": Vector3(-0.802, 0.0, 0.0), "sl": Vector3(-1.251, 0.0, -0.724), "el": Vector3(-0.976, 0.0, 0.0), "torso": Vector3(0.325, -0.898, 0.039), "hl": Vector3(-0.252, 0.0, 0.02), "hr": Vector3(0.086, 0.0, -0.01), "kl": Vector3(0.404, 0.0, 0.0), "kr": Vector3(0.457, 0.0, 0.0), "head": Vector3(-0.14, 0.0, 0.0), "lunge": 0.159}], 
		[0.85, {"sr": Vector3(-1.664, 0.0, -0.18), "er": Vector3(-1.13, 0.0, 0.0), "sl": Vector3(-1.481, 0.0, -0.444), "el": Vector3(-1.256, 0.0, 0.0), "torso": Vector3(0.216, -0.537, 0.021), "hl": Vector3(-0.184, 0.0, -0.001), "hr": Vector3(0.143, 0.0, -0.001), "kl": Vector3(0.302, 0.0, 0.0), "kr": Vector3(0.397, 0.0, 0.0), "head": Vector3(-0.12, 0.0, 0.0), "lunge": 0.094}], 
		[0.9, {"sr": Vector3(-1.789, 0.0, 0.077), "er": Vector3(-1.286, 0.0, 0.0), "sl": Vector3(-1.59, 0.0, -0.312), "el": Vector3(-1.388, 0.0, 0.0), "torso": Vector3(0.14, -0.365, 0.012), "hl": Vector3(-0.208, 0.0, -0.001), "hr": Vector3(0.18, 0.0, 0.002), "kl": Vector3(0.313, 0.0, 0.0), "kr": Vector3(0.367, 0.0, 0.0), "head": Vector3(-0.08, 0.0, 0.0), "lunge": 0.063}], 
		[0.92, {"sr": Vector3(-1.8, 0.0, 0.1), "er": Vector3(-1.3, 0.0, 0.0), "sl": Vector3(-1.6, 0.0, -0.3), "el": Vector3(-1.4, 0.0, 0.0), "torso": Vector3(0.126, -0.35, 0.009), "hl": Vector3(-0.222, 0.0, -0.002), "hr": Vector3(0.193, 0.0, 0.002), "kl": Vector3(0.321, 0.0, 0.0), "kr": Vector3(0.355, 0.0, 0.0), "head": Vector3(-0.049, 0.0, 0.0), "lunge": 0.061}], 
		[0.95, {"sr": Vector3(-1.911, 0.0, 0.242), "er": Vector3(-1.395, 0.0, 0.0), "sl": Vector3(-1.695, 0.0, -0.284), "el": Vector3(-1.463, 0.0, 0.0), "torso": Vector3(0.098, -0.119, 0.005), "hl": Vector3(-0.24, 0.0, -0.002), "hr": Vector3(0.201, 0.0, 0.003), "kl": Vector3(0.332, 0.0, 0.0), "kr": Vector3(0.352, 0.0, 0.0), "head": Vector3(-0.02, 0.0, 0.0), "lunge": 0.042}], 
		[1.0, {}]], 


	"recoil": [[0.0, {}], 
		[0.09, {"sr": Vector3(-0.2, 0, 0.0), "er": Vector3(-0.16, 0, 0), "sl": Vector3(-0.18, 0, 0), "el": Vector3(-0.1, 0, 0), "torso": Vector3(-0.03, 0, 0), "head": Vector3(-0.03, 0, 0), "lunge": -0.012}, "in"], 
		[0.38, {"sr": Vector3(-0.06, 0, 0.0), "er": Vector3(-0.05, 0, 0), "sl": Vector3(-0.05, 0, 0), "torso": Vector3(-0.01, 0, 0)}, "out"], 
		[1.0, {}, "out"]], 
	"recoil_big": [[0.0, {}], 
		[0.08, {"sr": Vector3(-0.48, 0, -0.04), "er": Vector3(-0.34, 0, 0), "sl": Vector3(-0.42, 0, 0.04), "el": Vector3(-0.28, 0, 0), "torso": Vector3(-0.09, 0.05, 0), "head": Vector3(-0.08, 0, 0), "lunge": -0.03}, "in"], 
		[0.3, {"sr": Vector3(-0.2, 0, -0.02), "er": Vector3(-0.14, 0, 0), "sl": Vector3(-0.17, 0, 0.02), "el": Vector3(-0.1, 0, 0), "torso": Vector3(-0.04, 0.02, 0), "head": Vector3(-0.03, 0, 0), "lunge": -0.012}, "out"], 
		[0.6, {"sr": Vector3(-0.05, 0, 0), "sl": Vector3(-0.04, 0, 0)}, "out"], 
		[1.0, {}, "out"]], 
	"recoil_shotgun": [[0.0, {}], 
		[0.07, {"sr": Vector3(-0.3, 0, 0.05), "er": Vector3(0.1, 0, 0), "sl": Vector3(-0.34, 0, -0.04), "el": Vector3(0.14, 0, 0), "torso": Vector3(-0.15, 0.1, 0), "head": Vector3(-0.1, 0.03, 0), "hl": Vector3(0.06, 0, 0), "kl": Vector3(-0.05, 0, 0), "lunge": -0.075}, "in"], 
		[0.32, {"sr": Vector3(-0.1, 0, 0.02), "sl": Vector3(-0.12, 0, 0), "torso": Vector3(-0.06, 0.04, 0), "head": Vector3(-0.03, 0, 0), "lunge": -0.03}, "out"], 
		[1.0, {}, "out"]], 
	"recoil_smg": [[0.0, {}], 
		[0.25, {"sr": Vector3(-0.09, 0, 0.015), "er": Vector3(-0.05, 0, 0), "sl": Vector3(-0.08, 0, 0), "torso": Vector3(-0.025, 0.012, 0), "lunge": -0.012}, "in"], 
		[1.0, {}, "out"]], 


	"reload": [[0.0, {}], 
		[0.1, {"sr": Vector3(-0.95, 0, 0.16), "er": Vector3(-1.55, 0, 0), "sl": Vector3(-0.72, 0, 0.3), "el": Vector3(-1.6, 0, 0), "torso": Vector3(0.1, 0.06, 0), "head": Vector3(0.28, 0.02, 0)}, "out"], 
		[0.18, {"sr": Vector3(-0.9, 0, 0.16), "er": Vector3(-1.62, 0, 0), "sl": Vector3(-0.42, 0, 0.26), "el": Vector3(-1.05, 0, 0), "torso": Vector3(0.1, 0.06, 0), "head": Vector3(0.3, 0.02, 0)}], 
		[0.32, {"sr": Vector3(-0.95, 0, 0.16), "er": Vector3(-1.55, 0, 0), "sl": Vector3(0.12, 0, 0.32), "el": Vector3(-0.85, 0, 0), "torso": Vector3(0.12, 0.12, 0), "head": Vector3(0.3, 0.06, 0)}, "out"], 
		[0.48, {"sr": Vector3(-0.95, 0, 0.16), "er": Vector3(-1.55, 0, 0), "sl": Vector3(-0.6, 0, 0.34), "el": Vector3(-1.75, 0, 0), "torso": Vector3(0.11, 0.08, 0), "head": Vector3(0.3, 0.03, 0)}], 
		[0.58, {"sr": Vector3(-0.98, 0, 0.16), "er": Vector3(-1.6, 0, 0), "sl": Vector3(-0.86, 0, 0.32), "el": Vector3(-1.56, 0, 0), "torso": Vector3(0.1, 0.06, 0), "head": Vector3(0.3, 0.02, 0)}, "in"], 
		[0.66, {"sr": Vector3(-0.96, 0, 0.16), "er": Vector3(-1.58, 0, 0), "sl": Vector3(-0.8, 0, 0.34), "el": Vector3(-1.5, 0, 0), "torso": Vector3(0.1, 0.06, 0), "head": Vector3(0.28, 0.02, 0)}, "out"], 
		[0.76, {"sr": Vector3(-1.08, 0, 0.12), "er": Vector3(-1.36, 0, 0), "sl": Vector3(-1.08, 0, 0.1), "el": Vector3(-1.95, 0, 0), "torso": Vector3(0.08, 0.04, 0), "head": Vector3(0.2, 0.0, 0)}], 
		[0.84, {"sr": Vector3(-1.12, 0, 0.12), "er": Vector3(-1.3, 0, 0), "sl": Vector3(-0.95, 0, 0.3), "el": Vector3(-1.62, 0, 0), "torso": Vector3(0.07, 0.03, 0), "head": Vector3(0.14, 0, 0)}, "in"], 
		[1.0, {}, "out"]], 
	"hit_head": [[0.0, {}], 
		[0.16, {"torso": Vector3(-0.32, 0.2, 0.05), "head": Vector3(-0.5, 0.35, 0), "sl": Vector3(-0.6, 0, -0.5), "sr": Vector3(-0.4, 0, 0.5), "el": Vector3(-0.9, 0, 0), "er": Vector3(-0.7, 0, 0), "lunge": -0.12, "kl": Vector3(0.3, 0, 0)}], 
		[0.45, {"torso": Vector3(-0.18, 0.1, 0), "head": Vector3(-0.2, 0.15, 0), "lunge": -0.06}], 
		[1.0, {}]], 
	"hit_body": [[0.0, {}], 
		[0.2, {"torso": Vector3(0.52, 0, 0), "head": Vector3(0.25, 0, 0), "sl": Vector3(-0.8, 0, 0.45), "el": Vector3(-1.7, 0, 0), "sr": Vector3(-0.8, 0, -0.45), "er": Vector3(-1.7, 0, 0), "kl": Vector3(0.45, 0, 0), "kr": Vector3(0.45, 0, 0), "lunge": -0.08}], 
		[0.5, {"torso": Vector3(0.3, 0, 0), "kl": Vector3(0.3, 0, 0), "kr": Vector3(0.3, 0, 0)}], 
		[1.0, {}]], 

	"eat": [[0.0, {}], 
		[0.12, {"sr": Vector3(-0.92, 0, 0.2), "er": Vector3(-2.55, 0, 0), "head": Vector3(0.2, 0, 0)}], 
		[0.24, {"sr": Vector3(-0.92, 0, 0.2), "er": Vector3(-2.6, 0, 0), "head": Vector3(0.24, 0, 0)}], 
		[0.36, {"sr": Vector3(-0.62, 0, 0.18), "er": Vector3(-1.95, 0, 0), "head": Vector3(0.0, 0.12, 0)}], 
		[0.5, {"sr": Vector3(-0.92, 0, 0.2), "er": Vector3(-2.58, 0, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.6, {"sr": Vector3(-0.92, 0, 0.2), "er": Vector3(-2.6, 0, 0), "head": Vector3(0.24, 0, 0)}], 
		[0.72, {"sr": Vector3(-0.6, 0, 0.18), "er": Vector3(-1.9, 0, 0), "head": Vector3(0.0, -0.12, 0)}], 
		[0.84, {"sr": Vector3(-0.92, 0, 0.2), "er": Vector3(-2.58, 0, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.93, {"sr": Vector3(-0.7, 0, 0.18), "er": Vector3(-2.0, 0, 0)}], 
		[1.0, {}]], 
	"drink": [[0.0, {}], 
		[0.16, {"sr": Vector3(-1.0, 0, 0.2), "er": Vector3(-2.5, 0, 0), "head": Vector3(-0.08, 0, 0)}], 
		[0.34, {"sr": Vector3(-1.28, 0, 0.2), "er": Vector3(-2.45, 0, 0), "head": Vector3(-0.45, 0, 0), "torso": Vector3(-0.08, 0, 0)}], 
		[0.74, {"sr": Vector3(-1.32, 0, 0.2), "er": Vector3(-2.42, 0, 0), "head": Vector3(-0.5, 0, 0), "torso": Vector3(-0.1, 0, 0)}], 
		[0.9, {"sr": Vector3(-0.6, 0, 0.15), "er": Vector3(-1.6, 0, 0), "head": Vector3(0.05, 0, 0)}], 
		[1.0, {}]], 
	"bandage": [[0.0, {}], 
		[0.14, {"sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.5, 0, 0), "sr": Vector3(-0.85, 0, -0.3), "er": Vector3(-1.7, 0, 0), "torso": Vector3(0.2, 0, 0), "head": Vector3(0.38, 0.15, 0)}], 
		[0.28, {"sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.5, 0, 0), "sr": Vector3(-1.1, 0, -0.12), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.2, 0, 0), "head": Vector3(0.38, 0.15, 0)}], 
		[0.42, {"sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.5, 0, 0), "sr": Vector3(-0.8, 0, -0.32), "er": Vector3(-1.75, 0, 0), "torso": Vector3(0.2, 0, 0), "head": Vector3(0.38, 0.15, 0)}], 
		[0.56, {"sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.5, 0, 0), "sr": Vector3(-1.1, 0, -0.12), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.2, 0, 0), "head": Vector3(0.38, 0.15, 0)}], 
		[0.7, {"sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.5, 0, 0), "sr": Vector3(-0.8, 0, -0.32), "er": Vector3(-1.75, 0, 0), "torso": Vector3(0.2, 0, 0), "head": Vector3(0.38, 0.15, 0)}], 
		[0.86, {"sl": Vector3(-0.9, 0, 0.45), "el": Vector3(-1.4, 0, 0), "sr": Vector3(-1.0, 0, -0.2), "er": Vector3(-1.2, 0, 0), "torso": Vector3(0.14, 0, 0), "head": Vector3(0.3, 0.1, 0)}], 
		[1.0, {}]], 
	"draw": [[0.0, {"sr": Vector3(0.3, 0, 0.28), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.04, -0.12, 0)}], 
		[0.4, {"sr": Vector3(-0.1, 0, 0.3), "er": Vector3(-1.7, 0, 0), "torso": Vector3(0.02, -0.06, 0)}], 
		[0.75, {"sr": Vector3(-0.9, 0, 0.1), "er": Vector3(-0.9, 0, 0)}], 
		[1.0, {}]], 
	"draw_back": [[0.0, {"sr": Vector3(-2.75, 0, 0.5), "er": Vector3(-2.2, 0, 0), "torso": Vector3(0.06, 0.3, 0), "head": Vector3(0.1, 0.2, 0)}], 
		[0.45, {"sr": Vector3(-2.0, 0, 0.4), "er": Vector3(-1.5, 0, 0), "torso": Vector3(0.04, 0.15, 0)}], 
		[0.8, {"sr": Vector3(-1.0, 0, 0.25), "er": Vector3(-1.2, 0, 0), "sl": Vector3(-1.1, 0, 0.5), "el": Vector3(-1.0, 0, 0)}], 
		[1.0, {}]], 
	"holster": [[0.0, {}], 
		[0.6, {"sr": Vector3(0.3, 0, 0.28), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.04, -0.12, 0)}], 
		[1.0, {"sr": Vector3(0.3, 0, 0.28), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.04, -0.12, 0)}]], 
	"pump": [[0.0, {}], 
		[0.22, {"sl": Vector3(0.28, 0, 0.0), "el": Vector3(-0.85, 0, 0), "sr": Vector3(-0.06, 0, 0), "torso": Vector3(0.02, 0.04, 0), "head": Vector3(0.04, 0, 0)}, "in"], 
		[0.45, {"sl": Vector3(0.3, 0, 0.0), "el": Vector3(-0.9, 0, 0), "sr": Vector3(-0.06, 0, 0), "torso": Vector3(0.02, 0.04, 0)}], 
		[0.7, {"sl": Vector3(-0.02, 0, 0), "el": Vector3(0.05, 0, 0)}, "in"], 
		[1.0, {}, "out"]], 
	"reload_rev": [[0.0, {}], 
		[0.12, {"sr": Vector3(-1.0, 0, 0.1), "er": Vector3(-1.9, 0, 0), "sl": Vector3(-0.9, 0, 0.4), "el": Vector3(-1.7, 0, 0), "torso": Vector3(0.1, 0, 0), "head": Vector3(0.25, 0, 0)}], 
		[0.22, {"sr": Vector3(-1.25, 0, 0.1), "er": Vector3(-2.2, 0, 0), "sl": Vector3(-0.9, 0, 0.4), "el": Vector3(-1.7, 0, 0), "torso": Vector3(0.06, 0, 0)}], 
		[0.32, {"sr": Vector3(-0.95, 0, 0.1), "er": Vector3(-1.7, 0, 0), "sl": Vector3(-0.2, 0, 0.3), "el": Vector3(-0.8, 0, 0), "torso": Vector3(0.12, 0, 0), "head": Vector3(0.3, 0, 0)}], 
		[0.46, {"sr": Vector3(-0.95, 0, 0.1), "er": Vector3(-1.7, 0, 0), "sl": Vector3(-0.85, 0, 0.42), "el": Vector3(-1.75, 0, 0), "head": Vector3(0.3, 0, 0)}], 
		[0.58, {"sr": Vector3(-0.95, 0, 0.1), "er": Vector3(-1.7, 0, 0), "sl": Vector3(-0.3, 0, 0.3), "el": Vector3(-0.9, 0, 0), "head": Vector3(0.3, 0, 0)}], 
		[0.72, {"sr": Vector3(-0.95, 0, 0.1), "er": Vector3(-1.7, 0, 0), "sl": Vector3(-0.85, 0, 0.42), "el": Vector3(-1.75, 0, 0), "head": Vector3(0.3, 0, 0)}], 
		[0.86, {"sr": Vector3(-1.15, 0, 0.3), "er": Vector3(-1.6, 0, 0), "sl": Vector3(-1.0, 0, 0.3), "el": Vector3(-1.6, 0, 0)}], 
		[1.0, {}]], 
	"reload_shell": [[0.0, {}], 
		[0.1, {"sr": Vector3(-0.85, 0, 0.3), "er": Vector3(-1.45, 0, 0), "sl": Vector3(-0.2, 0, 0.3), "el": Vector3(-0.8, 0, 0), "torso": Vector3(0.1, 0.25, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.24, {"sr": Vector3(-0.85, 0, 0.3), "er": Vector3(-1.45, 0, 0), "sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.4, 0, 0), "torso": Vector3(0.1, 0.25, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.36, {"sr": Vector3(-0.85, 0, 0.3), "er": Vector3(-1.45, 0, 0), "sl": Vector3(-0.2, 0, 0.3), "el": Vector3(-0.8, 0, 0), "torso": Vector3(0.1, 0.25, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.5, {"sr": Vector3(-0.85, 0, 0.3), "er": Vector3(-1.45, 0, 0), "sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.4, 0, 0), "torso": Vector3(0.1, 0.25, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.62, {"sr": Vector3(-0.85, 0, 0.3), "er": Vector3(-1.45, 0, 0), "sl": Vector3(-0.2, 0, 0.3), "el": Vector3(-0.8, 0, 0), "torso": Vector3(0.1, 0.25, 0), "head": Vector3(0.22, 0, 0)}], 
		[0.76, {"sr": Vector3(-0.85, 0, 0.3), "er": Vector3(-1.45, 0, 0), "sl": Vector3(-0.95, 0, 0.5), "el": Vector3(-1.4, 0, 0), "torso": Vector3(0.1, 0.25, 0)}], 
		[0.88, {"sr": Vector3(-1.2, 0, 0.35), "er": Vector3(-1.3, 0, 0), "sl": Vector3(-1.15, 0, 0.5), "el": Vector3(-1.0, 0, 0), "torso": Vector3(0.08, 0.38, 0)}], 
		[1.0, {}]], 
	"getup": [[0.0, {"hl": Vector3(-1.25, 0, 0), "hr": Vector3(-0.4, 0, 0), "kl": Vector3(1.9, 0, 0), "kr": Vector3(1.9, 0, 0), "torso": Vector3(0.7, 0, 0), "sl": Vector3(-0.9, 0, -0.2), "sr": Vector3(-0.7, 0, 0.2), "el": Vector3(-0.5, 0, 0), "er": Vector3(-0.6, 0, 0), "head": Vector3(0.3, 0, 0)}], 
		[0.45, {"hl": Vector3(-1.0, 0, 0), "hr": Vector3(-0.6, 0, 0), "kl": Vector3(1.5, 0, 0), "kr": Vector3(1.3, 0, 0), "torso": Vector3(0.5, 0, 0), "sl": Vector3(-0.6, 0, -0.2), "sr": Vector3(-0.9, 0, 0.1), "el": Vector3(-0.9, 0, 0), "er": Vector3(-1.2, 0, 0), "head": Vector3(0.1, 0, 0)}], 
		[0.78, {"hl": Vector3(-0.4, 0, 0), "hr": Vector3(-0.3, 0, 0), "kl": Vector3(0.7, 0, 0), "kr": Vector3(0.6, 0, 0), "torso": Vector3(0.25, 0, 0)}], 
		[1.0, {}]], 
	"hit_side": [[0.0, {}], 
		[0.18, {"torso": Vector3(-0.1, 0.55, 0.22), "head": Vector3(-0.15, 0.6, 0.15), "sl": Vector3(-0.3, 0, -0.7), "sr": Vector3(-0.5, 0, 0.6), "lunge": -0.06}], 
		[0.5, {"torso": Vector3(-0.05, 0.25, 0.1), "head": Vector3(0, 0.25, 0)}], 
		[1.0, {}]], 
}

const DEFAULT: = {
	"top": Color(0.2, 0.25, 0.5), "bottom": Color(0.15, 0.15, 0.2), "hair_col": Color(0.07, 0.05, 0.04), 
	"skin": Color(0.85, 0.66, 0.5), "gender": "m", "hair": "short", "beard": false, "stubble": false, "mole": false, 
	"height": 1.0, "build": 1.0, "age": "genc", "skirt": false, "accent": Color(0.6, 0.15, 0.15), 
	"style": "shirt", "skinny": false, "shoes": "sneaker", "nose": 1.0, "apron": false, 
	"child": false, "vest": false, "shield": false, 
}

static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}
const IRIS: = [Color(0.22, 0.12, 0.06), Color(0.16, 0.09, 0.05), Color(0.3, 0.2, 0.1), Color(0.25, 0.3, 0.15), Color(0.2, 0.32, 0.45)]

func setup(p_top: Color, p_bottom: Color, p_hair: Color, p_skin: Color = Color(0.85, 0.66, 0.5)) -> void :
	setup_appearance({"top": p_top, "bottom": p_bottom, "hair_col": p_hair, "skin": p_skin})

func setup_appearance(a: Dictionary) -> void :
	look = DEFAULT.duplicate()
	for k in a:
		look[k] = a[k]
	_build()
	_reapply_gloves()



var gloves: = ""
var _glove_nodes: Array = []
func set_gloves(k: String) -> void :
	if k == gloves:
		return
	gloves = k
	for n in _glove_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_glove_nodes.clear()
	for sd in _hand_rig:
		var rig: Dictionary = _hand_rig[sd]
		var hm: MeshInstance3D = rig["mesh"]
		hm.visible = k != "boks"
		if k == "":
			continue
		var am: ArrayMesh = ShopInteriors.glb_mesh("res://assets/models/dovus/%s_%s.glb" % ["eldiven" if k == "boks" else "sargi", sd])
		if am == null:
			hm.visible = true
			continue
		var root: Node = rig["skel"]
		while root != null and not String(root.name).begins_with("El_"):
			root = root.get_parent()
		if root == null:
			continue
		var mi: = MeshInstance3D.new()
		mi.name = "Eldiven"
		mi.mesh = am
		mi.visibility_range_end = HAND_RANGE + 8.0
		root.add_child(mi)
		_glove_nodes.append(mi)

func _reapply_gloves() -> void :
	if gloves != "":
		var g: = gloves
		gloves = ""
		_glove_nodes.clear()
		set_gloves(g)


func apply_outfit(changes: Dictionary) -> void :
	for k in changes:
		look[k] = changes[k]
	var p: = pose
	_build()
	pose = p
	_reapply_gloves()



static var _camo_tex: ImageTexture = null

## Türk ordusu tarzı dijital kamuflaj dokusu (bir kez üretilir).
static func camo_texture() -> ImageTexture:
	if _camo_tex != null:
		return _camo_tex
	var n: = 128
	var img: = Image.create(n, n, false, Image.FORMAT_RGB8)
	# Kling referansı: açık haki zemin, zeytin yeşili, kahverengi ve koyu lekeler (woodland)
	var base: = Color(0.52, 0.47, 0.33)
	var olive: = Color(0.33, 0.36, 0.2)
	var brown: = Color(0.36, 0.26, 0.16)
	var dark: = Color(0.12, 0.13, 0.09)
	var f1: = FastNoiseLite.new()
	f1.seed = 41
	f1.frequency = 0.035
	f1.fractal_octaves = 3
	var f2: = FastNoiseLite.new()
	f2.seed = 97
	f2.frequency = 0.045
	f2.fractal_octaves = 2
	var f3: = FastNoiseLite.new()
	f3.seed = 7
	f3.frequency = 0.06
	for y in n:
		for x in n:
			# döşenebilir doku için 4 köşeden karışım
			var u: = float(x) / n
			var v: = float(y) / n
			var a: = lerpf(lerpf(f1.get_noise_2d(x, y), f1.get_noise_2d(x - n, y), u), lerpf(f1.get_noise_2d(x, y - n), f1.get_noise_2d(x - n, y - n), u), v)
			var b2: = lerpf(lerpf(f2.get_noise_2d(x + 500, y), f2.get_noise_2d(x + 500 - n, y), u), lerpf(f2.get_noise_2d(x + 500, y - n), f2.get_noise_2d(x + 500 - n, y - n), u), v)
			var c3: = lerpf(lerpf(f3.get_noise_2d(x, y + 900), f3.get_noise_2d(x - n, y + 900), u), lerpf(f3.get_noise_2d(x, y + 900 - n), f3.get_noise_2d(x - n, y + 900 - n), u), v)
			var c: = base
			if a > 0.05:
				c = olive
			if b2 > 0.18:
				c = brown
			if c3 > 0.32:
				c = dark
			img.set_pixel(x, y, c)
	_camo_tex = ImageTexture.create_from_image(img)
	return _camo_tex

func _camo_mat(key: String) -> StandardMaterial3D:
	var ck: = "camo_" + key
	if not _mat_cache.has(ck):
		var m: = StandardMaterial3D.new()
		m.albedo_texture = camo_texture()
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(2.2, 2.2, 2.2)
		m.roughness = 0.92
		_mat_cache[ck] = m
	_mats[key] = _mat_cache[ck]
	return _mat_cache[ck]

## Kling üniforma referansı: taktik yelek (şarjör cepli), kargo cepleri, postal.
func _asker_techizat(sh_r: float, waist: float, yelek: bool) -> void :
	var cam: = _camo_mat("top")
	var olive: = _mat("yelek_ol", Color(0.24, 0.27, 0.15), "cloth")
	var strap: = _mat("yelek_kayis", Color(0.16, 0.18, 0.1), "cloth")
	var boot: = _mat("postal", Color(0.035, 0.035, 0.035), "gloss")
	if yelek:
		_add(_torso, _cyl(sh_r * 0.93 + 0.03, waist * 1.06 + 0.03, 0.34), Vector3(0, 0.3, 0), olive, Vector3.ZERO, Vector3(1, 1, 0.78))
		for k in 4:
			var x: = -0.105 + k * 0.07
			_add(_torso, _box(Vector3(0.06, 0.1, 0.035)), Vector3(x, 0.19, sh_r * 0.62 + 0.035), olive, Vector3.ZERO, Vector3.ONE, true)
			_add(_torso, _box(Vector3(0.062, 0.018, 0.04)), Vector3(x, 0.245, sh_r * 0.62 + 0.037), strap, Vector3.ZERO, Vector3.ONE, true)
		for sx in [-1.0, 1.0]:
			_add(_torso, _box(Vector3(0.06, 0.02, 0.22)), Vector3(sx * sh_r * 0.55, 0.49, 0.0), strap, Vector3(0, 0, sx * 0.3))
		_add(_torso, _box(Vector3(0.14, 0.08, 0.03)), Vector3(0, 0.33, sh_r * 0.62 + 0.03), olive, Vector3.ZERO, Vector3.ONE, true)
	# kargo cepleri
	for pair in [[_hip_l, -1.0], [_hip_r, 1.0]]:
		var hip: Node3D = pair[0]
		var sd: float = pair[1]
		_add(hip, _box(Vector3(0.035, 0.15, 0.12)), Vector3(sd * 0.082, -0.24, 0.0), cam, Vector3(0, 0, sd * 0.04))
		_add(hip, _box(Vector3(0.037, 0.03, 0.125)), Vector3(sd * 0.083, -0.17, 0.0), cam)
	# postallar (baldır alt kısmı)
	for kn in [_kn_l, _kn_r]:
		_add(kn, _cyl(0.058, 0.064, 0.17, 12), Vector3(0, -0.36, 0.005), boot)

## Subay hizmet üniforması: altın düğmeler, cep kapakları, madalya şeritleri, apolet, (general: kırmızı yaka).
func _subay_ceket(sh_r: float, waist: float, look: Dictionary) -> void :
	var gold: = _mat("altin", Color(0.85, 0.66, 0.2), "metal")
	var top: = _mat("subay_ust", look["top"], "cloth")
	var z: = sh_r * 0.62
	for k in 4:
		_add(_torso, _sph(0.011, -1, 8, 5), Vector3(0.0, 0.08 + k * 0.085, z + 0.025 - k * 0.002), gold, Vector3.ZERO, Vector3(1, 1, 0.6), true)
	for sx in [-1.0, 1.0]:
		_add(_torso, _box(Vector3(0.075, 0.065, 0.01)), Vector3(sx * 0.085, 0.36, z + 0.012), top, Vector3(-0.12, 0, 0), Vector3.ONE, true)
		_add(_torso, _box(Vector3(0.08, 0.025, 0.014)), Vector3(sx * 0.085, 0.395, z + 0.016), top, Vector3(-0.12, 0, 0), Vector3.ONE, true)
		_add(_torso, _sph(0.007, -1, 6, 4), Vector3(sx * 0.085, 0.395, z + 0.026), gold, Vector3.ZERO, Vector3.ONE, true)
		_add(_torso, _box(Vector3(0.085, 0.07, 0.012)), Vector3(sx * 0.1, 0.12, z + 0.0), top, Vector3(-0.05, 0, 0), Vector3.ONE, true)
	# madalya şeritleri (sol göğüs)
	var rc: = [Color(0.75, 0.05, 0.08), Color(0.1, 0.25, 0.6), Color(0.85, 0.7, 0.15), Color(0.1, 0.45, 0.2)]
	var nrib: = 2 + int(look.get("madalya", 1))
	for k in nrib:
		_add(_torso, _box(Vector3(0.024, 0.012, 0.006)), Vector3(0.065 + (k % 3) * 0.025, 0.44 + (k / 3) * 0.014, z + 0.02), _mat("serit_%d" % (k % 4), rc[k % 4], "cloth"), Vector3(-0.12, 0, 0), Vector3.ONE, true)
	if look.has("rutbe"):
		_rutbe_isaret(look["rutbe"], sh_r)
	if look.get("general", false):
		for sx in [-1.0, 1.0]:
			_add(_torso, _box(Vector3(0.03, 0.04, 0.008)), Vector3(sx * 0.05, 0.5, z + 0.03), _mat("kirmizi_ap", Color(0.6, 0.05, 0.06), "cloth"), Vector3(-0.4, 0, sx * 0.5), Vector3.ONE, true)

## Rütbe işareti: [tür, adet]. tür "serit" (er/onbaşı/çavuş: kol şeridi), "yildiz" (subay: omuz yıldızı),
## "astsubay" (omuzda kısa çubuk), "general" (altın yaprak + yıldız).
func _rutbe_isaret(r: Array, sh_r: float) -> void :
	var kind: String = str(r[0])
	var n: int = int(r[1])
	var gold: = _mat("altin", Color(0.85, 0.66, 0.2), "metal")
	var board: = _mat("apolet", Color(0.16, 0.19, 0.11), "cloth")
	for sx in [-1.0, 1.0]:
		var base: = Vector3(sx * sh_r * 0.72, 0.505, 0.0)
		if kind in ["yildiz", "astsubay", "general"]:
			_add(_torso, _box(Vector3(0.07, 0.012, 0.12)), base, board, Vector3(0, 0, sx * 0.25))
		for k in n:
			match kind:
				"serit":
					_add(_torso, _box(Vector3(0.05, 0.008, 0.012)), Vector3(sx * (sh_r + 0.035), 0.34 - k * 0.022, 0.03), gold, Vector3(0, 0, sx * 0.5), Vector3.ONE, true)
				"yildiz", "general":
					_add(_torso, _box(Vector3(0.022, 0.012, 0.022)), base + Vector3(0, 0.009, -0.035 + k * 0.03), gold, Vector3(0, 0.78, sx * 0.25), Vector3.ONE, true)
				"astsubay":
					_add(_torso, _box(Vector3(0.05, 0.012, 0.012)), base + Vector3(0, 0.009, -0.03 + k * 0.024), gold, Vector3(0, 0, sx * 0.25), Vector3.ONE, true)
		if kind == "general":
			_add(_torso, _box(Vector3(0.05, 0.013, 0.04)), base + Vector3(0, 0.01, 0.04), _mat("kirmizi_ap", Color(0.6, 0.05, 0.06), "cloth"), Vector3(0, 0, sx * 0.25))
	# yaka bayrağı
	_add(_torso, _box(Vector3(0.035, 0.024, 0.006)), Vector3(0.085, 0.42, sh_r * 0.62 + 0.004), _mat("bayrak_r", Color(0.75, 0.04, 0.06), "cloth"), Vector3.ZERO, Vector3.ONE, true)

func _mat(key: String, c: Color, kind: String = "cloth") -> StandardMaterial3D:
	var ck: = "%s_%s" % [kind, c.to_html()]
	if _mat_cache.has(ck):
		_mats[key] = _mat_cache[ck]
		return _mat_cache[ck]
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	match kind:
		"skin":
			m.roughness = 0.5
			m.subsurf_scatter_enabled = true
			m.subsurf_scatter_strength = 0.3
			m.subsurf_scatter_skin_mode = true
			m.rim_enabled = true
			m.rim = 0.25
			m.rim_tint = 0.6
			_detail(m, "skin_n", 16.0, 0.35)
			var sr: = Tex.file_tex("skin_r")
			if sr != null:
				m.roughness_texture = sr
				m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				m.roughness = 0.9
		"gloss":
			m.roughness = 0.16
			m.metallic = 0.12
			m.metallic_specular = 0.8
			m.clearcoat_enabled = true
			m.clearcoat = 0.7
			m.clearcoat_roughness = 0.1
		"metal":
			m.roughness = 0.25
			m.metallic = 0.9
		"leather":

			m.roughness = 0.42
			m.metallic_specular = 0.65
			m.clearcoat_enabled = true
			m.clearcoat = 0.35
			m.clearcoat_roughness = 0.35
		"hair":
			m.roughness = 0.6
			m.metallic_specular = 0.6
			m.anisotropy_enabled = true
			m.anisotropy = 0.5
		"denim":
			m.roughness = 0.95
			var da: = Tex.file_tex("denim_a")
			if da != null:
				m.albedo_texture = da
				m.uv1_triplanar = true
				m.uv1_scale = Vector3(9, 9, 9)
			_detail(m, "denim_n", 9.0, 0.6)
		"glass":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.05
			m.metallic_specular = 0.9
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"eye":
			m.roughness = 0.04
			m.metallic_specular = 1.0
			m.clearcoat_enabled = true
			m.clearcoat = 1.0
			m.clearcoat_roughness = 0.02
		_:
			m.roughness = 0.82
			_detail(m, "fabric_n", 12.0, 0.45)
	_mat_cache[ck] = m
	_mats[key] = m
	return m

static func _detail(m: StandardMaterial3D, tex: String, sc: float, strength: float) -> void :
	var n: = Tex.file_tex(tex)
	if n == null:
		return
	m.normal_enabled = true
	m.normal_texture = n
	m.normal_scale = strength
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(sc, sc, sc)

func _alpha_mat(key: String, tex: Texture2D, c: Color) -> StandardMaterial3D:
	var ck: = "alpha_%s_%s" % [key, c.to_html()]
	if _mat_cache.has(ck):
		_mats[key] = _mat_cache[ck]
		return _mat_cache[ck]
	var m: = StandardMaterial3D.new()
	_mat_cache[ck] = m
	m.albedo_texture = tex
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[key] = m
	return m


static func _soft_noise(n: int, cells: int, seed_v: int) -> PackedFloat32Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var g: = PackedFloat32Array()
	g.resize(cells * cells)
	for i in g.size():
		g[i] = rng.randf()
	var out: = PackedFloat32Array()
	out.resize(n * n)
	for y in n:
		for x in n:
			var fx: = float(x) / n * cells
			var fy: = float(y) / n * cells
			var x0: = int(fx) % cells
			var y0: = int(fy) % cells
			var x1: = (x0 + 1) % cells
			var y1: = (y0 + 1) % cells
			var tx: = fx - floorf(fx)
			var ty: = fy - floorf(fy)
			tx = tx * tx * (3.0 - 2.0 * tx)
			ty = ty * ty * (3.0 - 2.0 * ty)
			var a: = lerpf(g[y0 * cells + x0], g[y0 * cells + x1], tx)
			var b: = lerpf(g[y1 * cells + x0], g[y1 * cells + x1], tx)
			out[y * n + x] = lerpf(a, b, ty)
	return out


static func _fade_tex() -> Texture2D:
	if _tex_cache.has("fade"):
		return _tex_cache["fade"]
	var pre: = Tex.file_tex("hair_fade")
	if pre != null:
		_tex_cache["fade"] = pre
		return pre
	var n: = 256
	var nz: = _soft_noise(n, 96, 77)
	var nz2: = _soft_noise(n, 24, 78)
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var u: = float(x) / n
			var v: = float(y) / n
			var du: = minf(u, 1.0 - u)
			var a: = 1.0
			if v > 0.34:
				a = clampf(1.0 - (v - 0.34) / 0.3, 0.0, 1.0)
				a = a * a
			if du < 0.13 and v > 0.2:
				a = 0.0
			elif du < 0.18 and v > 0.3:
				a *= 0.45
			var grain: = 0.55 + 0.45 * nz[y * n + x] + 0.15 * (nz2[y * n + x] - 0.5)
			var alpha: = clampf(a * (0.75 + 0.6 * grain) - (1.0 - a) * 0.1, 0.0, 1.0)
			var shade: = 0.8 + 0.4 * nz[y * n + x]
			img.set_pixel(x, y, Color(shade, shade, shade, alpha))
	img.generate_mipmaps()
	var t: = ImageTexture.create_from_image(img)
	_tex_cache["fade"] = t
	return t


static func _stubble_tex() -> Texture2D:
	if _tex_cache.has("stubble"):
		return _tex_cache["stubble"]
	var pre: = Tex.file_tex("stubble")
	if pre != null:
		_tex_cache["stubble"] = pre
		return pre
	var n: = 256
	var nz: = _soft_noise(n, 128, 13)
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var v: = float(y) / n
			var u: = float(x) / n
			var du: = minf(u, 1.0 - u)
			var d: = 0.0
			if v > 0.46:
				d = clampf((v - 0.46) * 5.0, 0.0, 1.0) * 0.7
			if du > 0.3:
				d *= 0.35
			var alpha: = clampf(d * (0.45 + 0.8 * nz[y * n + x]), 0.0, 0.85)
			img.set_pixel(x, y, Color(1, 1, 1, alpha))
	img.generate_mipmaps()
	var t: = ImageTexture.create_from_image(img)
	_tex_cache["stubble"] = t
	return t



func _cakal_kiyafet(b: float) -> void :
	var D: = "res://assets/models/cakal/"
	var pc: Color = look["top"]
	var bc: Color = look["bottom"]
	var mp: = {"parka": _mat("parka", pc, "cloth"), "parka_koyu": _mat("parka_k", pc.darkened(0.32), "cloth"), 
		"fermuar": _mat("metal", Color(0.75, 0.75, 0.78), "metal"), "kurk": _mat("kurk", Color(0.42, 0.37, 0.3), "hair")}
	var mt: = {"pantolon": _mat("pant", bc, "denim"), "pantolon_koyu": _mat("pant_k", bc.darkened(0.3), "denim"), 
		"fermuar": mp["fermuar"]}
	var mb: = {"bot": _mat("bot", Color(0.16, 0.11, 0.07), "gloss"), "bot_taban": _mat("bot_taban", Color(0.05, 0.05, 0.05)), 
		"bagcik": _mat("bagcik", Color(0.08, 0.07, 0.06)), "fermuar": mp["fermuar"], "pantolon_koyu": mt["pantolon_koyu"]}
	var sb: = Vector3(b, 1.0, b)
	_add_glb(_torso, D + "cakal_parka.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	for sh in [_sh_l, _sh_r]:
		_add_glb(sh, D + "cakal_kol_ust.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	for el in [_el_l, _el_r]:
		_add_glb(el, D + "cakal_kol_alt.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	_add_glb(_hip_l, D + "cakal_uyluk_l.glb", Vector3.ZERO, Vector3.ZERO, mt, sb)
	_add_glb(_hip_r, D + "cakal_uyluk_r.glb", Vector3.ZERO, Vector3.ZERO, mt, sb)
	for kn in [_kn_l, _kn_r]:
		_add_glb(kn, D + "cakal_baldir.glb", Vector3.ZERO, Vector3.ZERO, mt, sb)
	if _an_l:
		_add_glb(_an_l, D + "cakal_bot_l.glb", Vector3.ZERO, Vector3.ZERO, mb)
	if _an_r:
		_add_glb(_an_r, D + "cakal_bot_r.glb", Vector3.ZERO, Vector3.ZERO, mb)


static var _ekose_tex: Dictionary = {}
func _ekose(c: Color) -> ImageTexture:
	var k: = c.to_html()
	if _ekose_tex.has(k):
		return _ekose_tex[k]
	var im: = Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var col: = c
			var bx: = (x % 32) < 8
			var by: = (y % 32) < 8
			if bx and by:
				col = c.darkened(0.7)
			elif bx or by:
				col = c.darkened(0.45)
			if x % 32 == 18 or y % 32 == 18:
				col = col.lerp(Color(0.95, 0.9, 0.8), 0.6)
			im.set_pixel(x, y, col)
	var t: = ImageTexture.create_from_image(im)
	_ekose_tex[k] = t
	return t

func _parca_mats(id: String) -> Dictionary:
	var it: Dictionary = Game.PARCALAR.get(id, {})
	var mm: = {"ten": _mat("skin", look["skin"], "skin")}
	for k in it.get("renk", {}):
		var c: Color = it["renk"][k]
		var kind: = "cloth"
		match k:
			"kot": kind = "denim"
			"deri": kind = "leather"
			"metal", "reflektif": kind = "metal"
			"saten": kind = "gloss"
			"kurk": kind = "hair"
			"taban", "bagcik": kind = "cloth"
		if k == "ekose":
			var em: = StandardMaterial3D.new()
			em.albedo_color = Color.WHITE
			em.albedo_texture = _ekose(c)
			em.uv1_triplanar = true
			em.uv1_scale = Vector3(6, 6, 6)
			em.roughness = 0.9
			mm[k] = em
		else:
			mm[k] = _mat("pc_%s_%s" % [id, k], c, kind)
	return mm


static var _yazi_mesh: Dictionary = {}
func _yazi(t: String, fs: int, px: float) -> TextMesh:
	var k: = "%s|%d|%f" % [t, fs, px]
	if not _yazi_mesh.has(k):
		var tm: = TextMesh.new()
		tm.text = t
		tm.font_size = fs
		tm.pixel_size = px
		tm.depth = 0.003
		tm.curve_step = 1.0
		tm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_yazi_mesh[k] = tm
	return _yazi_mesh[k]

func _forma_yazi(id: String, no: int, ad: String, b: float) -> void :
	var it: Dictionary = Game.PARCALAR.get(id, {})
	var nc: Color = it.get("renk", {}).get("numara", Color.WHITE)
	var m: = _mat("forma_no_" + nc.to_html(), nc, "cloth")
	var back_z: = -0.137 * b
	var ns: = str(no)

	_add(_torso, _yazi(ns, 64, 0.0029), Vector3(0, 0.27, back_z), m, Vector3(0, PI, 0))
	if ad != "":
		var px: = 0.00125 if ad.length() <= 8 else 0.00125 * 8.0 / float(ad.length())
		_add(_torso, _yazi(ad, 32, px), Vector3(0, 0.405, -0.137 * b), m, Vector3(-0.12, PI, 0))

	_add(_torso, _yazi(ns, 32, 0.0011), Vector3(0.088 * b, 0.36, 0.123 * b), m, Vector3(0, 0.3, 0))

func _parca_kiyafet(b: float) -> void :
	var D: = "res://assets/models/giyim/"
	var sb: = Vector3(b, 1.0, b)
	var u: String = look.get("parca_ust", "")
	if u != "":
		var mm: = _parca_mats(u)
		if u.begins_with("forma_"):
			mm["numara"] = null
		_add_glb(_torso, D + u + "_govde.glb", Vector3.ZERO, Vector3.ZERO, mm, sb)
		if u.begins_with("forma_") and look.has("forma_no"):
			_forma_yazi(u, int(look["forma_no"]), str(look.get("forma_ad", "")), b)
		for sh in [_sh_l, _sh_r]:
			_add_glb(sh, D + u + "_kolu.glb", Vector3.ZERO, Vector3.ZERO, mm, sb)
		if ResourceLoader.exists(D + u + "_kola.glb"):
			for el in [_el_l, _el_r]:
				_add_glb(el, D + u + "_kola.glb", Vector3.ZERO, Vector3.ZERO, mm, sb)
	var a: String = look.get("parca_alt", "")
	if a != "":
		var mm2: = _parca_mats(a)
		_add_glb(_hip_l, D + a + "_uyluk_l.glb", Vector3.ZERO, Vector3.ZERO, mm2, sb)
		_add_glb(_hip_r, D + a + "_uyluk_r.glb", Vector3.ZERO, Vector3.ZERO, mm2, sb)
		if ResourceLoader.exists(D + a + "_baldir.glb"):
			for kn in [_kn_l, _kn_r]:
				_add_glb(kn, D + a + "_baldir.glb", Vector3.ZERO, Vector3.ZERO, mm2, sb)
	var f: String = look.get("parca_ayak", "")
	if f != "":
		var mm3: = _parca_mats(f)
		if _an_l:
			_add_glb(_an_l, D + f + "_l.glb", Vector3.ZERO, Vector3.ZERO, mm3)
		if _an_r:
			_add_glb(_an_r, D + f + "_r.glb", Vector3.ZERO, Vector3.ZERO, mm3)



func _cakal_deri(b: float) -> void :
	var D: = "res://assets/models/cakal3/"
	var dc: Color = look["top"]
	var bc: Color = look["bottom"]
	var met: = _mat("metal", Color(0.75, 0.75, 0.78), "metal")
	var mp: = {"deri": _mat("deri", dc, "leather"), "deri_koyu": _mat("deri_k", dc.darkened(0.45), "leather"), 
		"gomlek": _mat("gomlek", look.get("gomlek_col", Color(0.32, 0.04, 0.06)), "cloth"), "metal": met, 
		"altin": _mat("gold", Color(0.95, 0.75, 0.25), "metal")}
	var mt: = {"kot": _mat("kot", bc, "denim"), "kot_koyu": _mat("kot_k", bc.darkened(0.35), "denim"), "metal": met}
	var mb: = {"bot": _mat("bot_s", Color(0.045, 0.045, 0.05), "cloth"), "bot_taban": _mat("bot_taban", Color(0.05, 0.05, 0.05)), 
		"bagcik": _mat("bagcik", Color(0.03, 0.03, 0.03)), "fermuar": met, "pantolon_koyu": mt["kot_koyu"]}
	var sb: = Vector3(b, 1.0, b)
	_add_glb(_torso, D + "cakal3_ceket.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	for sh in [_sh_l, _sh_r]:
		_add_glb(sh, D + "cakal3_kol_ust.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	for el in [_el_l, _el_r]:
		_add_glb(el, D + "cakal3_kol_alt.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	_add_glb(_hip_l, D + "cakal3_uyluk_l.glb", Vector3.ZERO, Vector3.ZERO, mt, sb)
	_add_glb(_hip_r, D + "cakal3_uyluk_r.glb", Vector3.ZERO, Vector3.ZERO, mt, sb)
	for kn in [_kn_l, _kn_r]:
		_add_glb(kn, D + "cakal3_baldir.glb", Vector3.ZERO, Vector3.ZERO, mt, sb)
	if _an_l:
		_add_glb(_an_l, "res://assets/models/cakal/cakal_bot_l.glb", Vector3.ZERO, Vector3.ZERO, mb)
	if _an_r:
		_add_glb(_an_r, "res://assets/models/cakal/cakal_bot_r.glb", Vector3.ZERO, Vector3.ZERO, mb)


func _balmis_kiyafet(b: float) -> void :
	var D: = "res://assets/models/balmis/"
	var mp: = {"palto": _mat("palto", Color(0.95, 0.94, 0.92), "cloth"), "palto_koyu": _mat("palto_k", Color(0.82, 0.8, 0.77), "cloth"), 
		"altin": _mat("gold", Color(0.95, 0.75, 0.25), "metal"), "stetoskop": _mat("stet", Color(0.08, 0.08, 0.09), "gloss")}
	var mc: = {"rugan": _mat("rugan", Color(0.03, 0.03, 0.035), "gloss"), "taban": _mat("taban_k", Color(0.6, 0.04, 0.06), "gloss"), 
		"altin": mp["altin"]}
	var sb: = Vector3(b, 1.0, b)
	_add_glb(_torso, D + "balmis_palto.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	for sh in [_sh_l, _sh_r]:
		_add_glb(sh, D + "balmis_kol_ust.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	for el in [_el_l, _el_r]:
		_add_glb(el, D + "balmis_kol_alt.glb", Vector3.ZERO, Vector3.ZERO, mp, sb)
	if _an_l:
		_add_glb(_an_l, D + "balmis_cizme_l.glb", Vector3.ZERO, Vector3.ZERO, mc)
	if _an_r:
		_add_glb(_an_r, D + "balmis_cizme_r.glb", Vector3.ZERO, Vector3.ZERO, mc)


static var _glb_parts: Dictionary = {}
func _add_glb(pivot: Node3D, path: String, pos: Vector3, rot: Vector3, matmap: Dictionary, scl: Vector3 = Vector3.ONE) -> void :
	if not _glb_parts.has(path):
		var parts: Array = []
		var am: ArrayMesh = ShopInteriors.glb_mesh(path) if ResourceLoader.exists(path) else null
		if am != null:
			for i in am.get_surface_count():
				var sm: = ArrayMesh.new()
				sm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, am.surface_get_arrays(i))
				var mt: Material = am.surface_get_material(i)
				parts.append([sm, mt.resource_name.get_slice(".", 0) if mt != null else "", mt])
		_glb_parts[path] = parts
	for pt in _glb_parts[path]:
		var mat: Material = matmap.get(pt[1], pt[2])
		if mat == null:
			continue
		_add(pivot, pt[0], pos, mat, rot, scl)

func _add(pivot: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, detail: bool = false) -> void :
	if not _buf.has(pivot):
		_buf[pivot] = {"base": {}, "detail": {}}
	var grp: Dictionary = _buf[pivot]["detail" if detail else "base"]
	var key: = mat.get_instance_id()
	if not grp.has(key):
		grp[key] = [mat, []]
	var b: = Basis.from_euler(rot).scaled(scl)
	grp[key][1].append([mesh, Transform3D(b, pos)])


static var all_models: Array = []
func _enter_tree() -> void :
	if not all_models.has(self):
		all_models.append(self)
func _exit_tree() -> void :
	all_models.erase(self)

func _flush() -> void :
	for pivot in _buf:
		for kind in ["base", "detail"]:
			var grp: Dictionary = _buf[pivot][kind]
			if grp.is_empty():
				continue

			var sig: Array = [kind]
			for key in grp:
				sig.append(key)
				for item in grp[key][1]:
					sig.append((item[0] as Resource).get_instance_id())
					sig.append(item[1])
			var sh: = sig.hash()
			var am: ArrayMesh = _merged.get(sh)
			if am == null:
				am = ArrayMesh.new()
				var mats: Array = []
				for key in grp:
					var st: = SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					for item in grp[key][1]:
						st.append_from(item[0], 0, item[1])
					st.commit(am)
					mats.append(grp[key][0])
				for i in mats.size():
					am.surface_set_material(i, mats[i])
				if _merged.size() < 4000:
					_merged[sh] = am
			var mi: = MeshInstance3D.new()
			mi.mesh = am
			if kind == "base":
				_base_meshes.append(mi)

				mi.visibility_range_end = FAR_RANGE
				mi.visibility_range_end_margin = 10.0
				mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			if kind == "detail":
				mi.visibility_range_end = DETAIL_RANGE
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pivot.add_child(mi)
	_buf.clear()




static var _prim: Dictionary = {}
static var _merged: Dictionary = {}




static func clear_caches() -> void :
	_prim.clear()
	_merged.clear()

func _cyl(rt: float, rb: float, h: float, seg: int = 14) -> CylinderMesh:
	var k: = "c%.4f|%.4f|%.4f|%d" % [rt, rb, h, seg]
	if _prim.has(k):
		return _prim[k]
	var c: = CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	_prim[k] = c
	return c

func _sph(r: float, h: float = -1.0, seg: int = 14, rings: int = 8) -> SphereMesh:
	var k: = "s%.4f|%.4f|%d|%d" % [r, h, seg, rings]
	if _prim.has(k):
		return _prim[k]
	var s: = SphereMesh.new()
	s.radius = r
	s.height = r * 2.0 if h < 0 else h
	s.radial_segments = seg
	s.rings = rings
	_prim[k] = s
	return s



func _lathe(profile: Array, seg: int = 16) -> ArrayMesh:
	var k: = "l%d|%s" % [seg, str(profile)]
	if _prim.has(k):
		return _prim[k]
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: = profile.size()
	var rings: Array = []
	for i in n:
		var pv: Vector2 = profile[i]
		var pa: Vector2 = profile[maxi(0, i - 1)]
		var pb: Vector2 = profile[mini(n - 1, i + 1)]
		var dy: = pb.x - pa.x
		var dr: = pb.y - pa.y
		var nrm2: = Vector2( - dy, dr).normalized()
		if nrm2.x < 0.0:
			nrm2 = - nrm2
		var ring: Array = []
		for j in seg + 1:
			var a: = TAU * j / seg
			var c: = cos(a)
			var sn: = sin(a)
			ring.append([Vector3(c * pv.y, pv.x, sn * pv.y), Vector3(c * nrm2.x, nrm2.y, sn * nrm2.x).normalized(), Vector2(float(j) / seg, float(i) / maxf(1.0, n - 1))])
		rings.append(ring)
	for i in n - 1:
		for j in seg:
			var a0: Array = rings[i][j]
			var a1: Array = rings[i][j + 1]
			var b0: Array = rings[i + 1][j]
			var b1: Array = rings[i + 1][j + 1]
			for v in [a0, b0, a1, a1, b0, b1]:
				st.set_normal(v[1])
				st.set_uv(v[2])
				st.add_vertex(v[0])

	for end in [0, n - 1]:
		var pv: Vector2 = profile[end]
		var up: = Vector3.UP if end == 0 else Vector3.DOWN
		for j in seg:
			var v0: Vector3 = rings[end][j][0]
			var v1: Vector3 = rings[end][j + 1][0]
			var cc: = Vector3(0, pv.x, 0)
			var tri: Array = [cc, v1, v0] if end == 0 else [cc, v0, v1]
			for v in tri:
				st.set_normal(up)
				st.set_uv(Vector2(0.5, 0.5))
				st.add_vertex(v)
	st.index()
	st.generate_tangents()
	var m: = st.commit()
	_prim[k] = m
	return m

func _box(s: Vector3) -> BoxMesh:
	var k: = "b%.4f|%.4f|%.4f" % [s.x, s.y, s.z]
	if _prim.has(k):
		return _prim[k]
	var b: = BoxMesh.new()
	b.size = s
	_prim[k] = b
	return b

func _cap(r: float, h: float) -> CapsuleMesh:
	var k: = "p%.4f|%.4f" % [r, h]
	if _prim.has(k):
		return _prim[k]
	var c: = CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 10
	c.rings = 3
	_prim[k] = c
	return c


func _build() -> void :
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_mats.clear()
	_buf.clear()
	_lids.clear()
	_uzi_face = null
	_base_meshes.clear()
	_shadows = true
	_imp = null
	_imp_on = false
	var female: bool = look["gender"] == "f"
	if female:
		for fk in ["beard", "stubble", "mustache", "goatee", "pala"]:
			if look.has(fk):
				look[fk] = false
	var b: float = look["build"]
	var style: String = look["style"]
	var skinny: bool = look["skinny"]
	var m_skin: = _mat("skin", look["skin"], "skin")
	var top_kind: = "gloss" if style == "puffer" else "cloth"
	var m_top: = _mat("top", look["top"], top_kind)
	var m_bot: = _mat("bottom", look["bottom"], "denim")
	if look.get("kamuflaj", false):
		m_top = _camo_mat("top")
		m_bot = _camo_mat("bottom")
	var m_hair: = _mat("hair", look["hair_col"], "hair")
	var m_acc: = _mat("accent", look["accent"])
	var m_dark: = _mat("dark", Color(0.05, 0.05, 0.06))
	var m_white: = _mat("white", Color(0.93, 0.93, 0.92))
	var m_metal: = _mat("metal", Color(0.75, 0.75, 0.78), "metal")
	scale = Vector3.ONE * float(look["height"])
	_base_hunch = 0.16 if look["age"] == "yasli" else 0.0


	var hip_x: = (0.085 if female else 0.095) * b
	_hip_x0 = hip_x
	_hip_l = Node3D.new();_hip_l.position = Vector3( - hip_x, 0.93, 0);add_child(_hip_l)
	_hip_r = Node3D.new();_hip_r.position = Vector3(hip_x, 0.93, 0);add_child(_hip_r)
	_kn_l = Node3D.new();_kn_l.position = Vector3(0, -0.45, 0);_hip_l.add_child(_kn_l)
	_kn_r = Node3D.new();_kn_r.position = Vector3(0, -0.45, 0);_hip_r.add_child(_kn_r)
	var th_t: = (0.074 if skinny else 0.088) * b
	var th_b: = 0.053 if skinny else 0.064
	var cf_t: = 0.05 if skinny else 0.058
	var cf_b: = 0.037 if skinny else 0.05
	var m_shoe: = _mat("shoe_up", look.get("shoe_col", Color(0.92, 0.92, 0.92)), "cloth")
	for pair in [[_hip_l, _kn_l], [_hip_r, _kn_r]]:
		var hip: Node3D = pair[0]
		var kn: Node3D = pair[1]

		var leg_m: Material = m_skin if look.get("gng_short", false) else m_bot
		_add(hip, _lathe([Vector2(0.02, th_t * 0.98), Vector2(-0.07, th_t * 1.04), Vector2(-0.18, th_t * 0.97), Vector2(-0.3, (th_t + th_b) * 0.5 * 1.02), Vector2(-0.4, th_b * 1.04), Vector2(-0.46, th_b * 0.98)]), Vector3.ZERO, m_bot, Vector3.ZERO, Vector3(1.0, 1.0, 0.94))
		_add(hip, _sph(th_b), Vector3(0, -0.45, 0.005), leg_m)
		_add(kn, _lathe([Vector2(0.0, cf_t * 0.96), Vector2(-0.07, cf_t * 1.06), Vector2(-0.15, cf_t * 1.04), Vector2(-0.26, (cf_t + cf_b) * 0.5), Vector2(-0.36, cf_b * 0.98), Vector2(-0.42, cf_b * 0.94)]), Vector3.ZERO, leg_m, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		if not look.get("gng_short", false) and not look["skirt"]:
			_add(kn, _cyl(cf_b * 1.22, cf_b * 1.32, 0.05, 14), Vector3(0, -0.385, 0.004), m_bot)

		var an: = Node3D.new()
		an.position = Vector3(0, -0.42, 0)
		kn.add_child(an)
		if kn == _kn_l:
			_an_l = an
		else:
			_an_r = an
		if look["shoes"] == "sneaker":

			_add(an, _box(Vector3(0.104, 0.032, 0.27)), Vector3(0, -0.047, 0.045), m_white)
			_add(an, _sph(0.052, 0.034, 12, 4), Vector3(0, -0.047, 0.165), m_white, Vector3.ZERO, Vector3(1.0, 1.0, 0.75))
			_add(an, _box(Vector3(0.094, 0.06, 0.2)), Vector3(0, -0.002, 0.03), m_shoe)
			_add(an, _sph(0.047, -1, 12, 6), Vector3(0, -0.012, 0.13), m_shoe, Vector3.ZERO, Vector3(1.0, 0.72, 1.15))
			_add(an, _box(Vector3(0.05, 0.03, 0.09)), Vector3(0, 0.035, 0.075), m_shoe, Vector3(-0.35, 0, 0))
			for li in 3:
				_add(an, _box(Vector3(0.05, 0.005, 0.008)), Vector3(0, 0.024 - li * 0.012, 0.05 + li * 0.022), m_white, Vector3(-0.35, 0, 0), Vector3.ONE, true)
			_add(an, _box(Vector3(0.1, 0.04, 0.04)), Vector3(0, 0.0, -0.075), m_shoe)
		elif look["shoes"] != "none":
			_add(an, _box(Vector3(0.096, 0.02, 0.262)), Vector3(0, -0.052, 0.04), _mat("sole", Color(0.08, 0.06, 0.05)))
			_add(an, _box(Vector3(0.09, 0.06, 0.2)), Vector3(0, -0.015, 0.025), m_dark)
			_add(an, _sph(0.045, -1, 12, 6), Vector3(0, -0.022, 0.125), m_dark, Vector3.ZERO, Vector3(1.0, 0.7, 1.25))

	var pel: = Node3D.new()
	pel.position = Vector3(0, 0.95, 0)
	add_child(pel)
	_pel = pel
	_add(pel, _cyl(0.145 * b, (0.16 if female else 0.15) * b, 0.17), Vector3.ZERO, m_bot, Vector3.ZERO, Vector3(1, 1, 0.68))

	_add(pel, _sph(0.146 * b, -1, 16, 8), Vector3(0, 0.04, 0), m_bot, Vector3.ZERO, Vector3(1.0, 0.62, 0.7))
	if not look["skirt"] and style not in ["coat", "riot"] and not look.has("parca_ust"):

		_add(pel, _cyl(0.149 * b, 0.149 * b, 0.032), Vector3(0, 0.07, 0), _mat("belt", Color(0.12, 0.08, 0.05), "gloss"), Vector3.ZERO, Vector3(1, 1, 0.7))
		_add(pel, _box(Vector3(0.04, 0.03, 0.008)), Vector3(0, 0.07, 0.149 * b * 0.7 + 0.004), m_metal, Vector3.ZERO, Vector3.ONE, true)
		for sx in [-0.06, 0.06]:
			_add(pel, _box(Vector3(0.07, 0.07, 0.006)), Vector3(sx * b, -0.02, -0.15 * b * 0.68 - 0.003), _mat("pocket", (look["bottom"] as Color).darkened(0.12), "denim"), Vector3.ZERO, Vector3.ONE, true)
	if look["skirt"]:
		_add(pel, _cyl(0.17 * b, 0.27 * b, 0.62), Vector3(0, -0.36, 0), m_bot, Vector3.ZERO, Vector3(1, 1, 0.8))


	_coat_hem = null
	_torso = Node3D.new()
	_torso.position = Vector3(0, 0.98, 0)
	add_child(_torso)
	var sh_r: = (0.165 if female else 0.19) * b * float(look.get("shoulders", 1.0))
	var waist: = (0.13 if female else 0.15) * b
	if b > 1.15:
		waist *= 1.12

	var chest_r: = lerpf(waist, sh_r, 0.8 if not female else 0.62)
	_add(_torso, _lathe([Vector2(0.535, sh_r * 0.42), Vector2(0.52, sh_r * 0.84), Vector2(0.48, sh_r * 0.99), Vector2(0.42, sh_r * 0.97), Vector2(0.33, chest_r), 
		Vector2(0.22, lerpf(waist, chest_r, 0.35)), Vector2(0.12, waist * (0.97 if not female else 0.93)), Vector2(0.03, waist * 1.0), Vector2(-0.02, waist * 1.03)], 18), Vector3.ZERO, m_top, Vector3.ZERO, Vector3(1, 1, 0.65))
	_add(_torso, _sph(0.066 * b), Vector3( - sh_r + 0.026, 0.475, 0), m_skin if style == "tank_top" else m_top, Vector3.ZERO, Vector3(1.0, 0.92, 0.95))
	_add(_torso, _sph(0.066 * b), Vector3(sh_r - 0.026, 0.475, 0), m_skin if style == "tank_top" else m_top, Vector3.ZERO, Vector3(1.0, 0.92, 0.95))
	if not female and style not in ["puffer", "riot", "coat"]:

		_add(_torso, _sph(0.08 * b, -1, 18, 10), Vector3(0, 0.4, sh_r * 0.2), m_top, Vector3.ZERO, Vector3(1.9, 0.75, 0.62))
	if true:

		var nk: = float(look.get("neck", 1.0))
		_add(_torso, _cyl(0.054 * nk * (0.92 if female else 1.0), 0.063 * nk * (0.92 if female else 1.0), 0.12), Vector3(0, 0.565, -0.004), m_skin)
		var trap_m: = m_skin if style == "tank_top" else m_top
		if style not in ["puffer", "riot"]:
			for side in [-1.0, 1.0]:
				_add(_torso, _cap(0.05 * b, sh_r * 1.05), Vector3(side * sh_r * 0.48, 0.505, -0.012), trap_m, Vector3(0, 0, side * (PI * 0.5 - 0.32)), Vector3(1.0, 1.0, 0.78))
		if not female and not look.has("ozel_bas"):
			_add(_torso, _sph(0.0085, -1, 8, 5), Vector3(0, 0.578, 0.054 * nk), m_skin, Vector3.ZERO, Vector3(1, 1.3, 0.7), true)
		if style not in ["puffer", "hoodie", "coat", "riot", "suit", "uniform", "tank_top"]:
			_add(_torso, _cyl(0.072, 0.08, 0.022, 16), Vector3(0, 0.53, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.82))

	var belly: = float(look.get("belly", 0.0))
	if belly > 0.01:
		_add(_torso, _sph(waist * (0.86 + 0.32 * belly), -1, 16, 10), Vector3(0, 0.14 + 0.02 * belly, 0.035 + 0.06 * belly), m_top, Vector3.ZERO, Vector3(1.0, 0.95, 0.62 + 0.35 * belly))
		_add(pel, _sph(0.15 * b * (0.9 + 0.25 * belly), -1, 14, 8), Vector3(0, 0.04, 0.03 + 0.04 * belly), m_bot, Vector3.ZERO, Vector3(1.0, 0.6, 0.75 + 0.2 * belly))

	if look.get("chain", false):
		var m_gold: = _mat("gold", Color(0.95, 0.75, 0.25), "metal")
		for k in 9:
			var a: = lerpf(-1.15, 1.15, k / 8.0)
			_add(_torso, _sph(0.011, -1, 6, 4), Vector3(sin(a) * 0.075, 0.535 - cos(a) * 0.07 + 0.07, 0.07 + cos(a) * 0.02 + 0.012 * belly), m_gold, Vector3.ZERO, Vector3.ONE, true)
	if female and style != "puffer":
		_add(_torso, _sph(0.066, -1, 20, 12), Vector3(0, 0.36, 0.058), m_top, Vector3.ZERO, Vector3(1.75, 0.92, 0.78))
	match style:
		"puffer":

			var bands: = 6
			for i in bands:
				var y0: = 0.0 + i * 0.09
				var t: = float(i) / (bands - 1)
				var r: = lerpf(waist * 1.02, sh_r * 0.97, clampf(t * 1.15, 0, 1)) + 0.026

				_add(_torso, _sph(r, 0.125, 18, 8), Vector3(0, y0 + 0.055, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.72))
			_add(_torso, _cyl(sh_r * 0.9, waist, 0.5, 14), Vector3(0, 0.27, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.66))
			_add(_torso, _cyl(0.085, 0.1, 0.09, 14), Vector3(0, 0.56, 0), m_top)
			var m_zip: = _mat("zip", (look["top"] as Color).darkened(0.5), "metal")
			_add(_torso, _box(Vector3(0.008, 0.5, 0.01)), Vector3(0, 0.29, sh_r * 0.72 + 0.022), m_zip, Vector3(-0.1, 0, 0), Vector3.ONE, true)
			_add(_torso, _box(Vector3(0.016, 0.03, 0.008)), Vector3(0, 0.5, sh_r * 0.7 + 0.03), m_metal, Vector3.ZERO, Vector3.ONE, true)
		"coat":
			_coat_hem = Node3D.new()
			_torso.add_child(_coat_hem)
			_add(_coat_hem, _cyl(waist * 1.12, waist * 1.35, 0.5), Vector3(0, -0.2, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.75))
			_add(_torso, _box(Vector3(0.16, 0.06, 0.05)), Vector3(0, 0.53, 0.09), m_top)
		"suit":
			_add(_torso, _box(Vector3(0.08, 0.26, 0.01)), Vector3(0, 0.39, sh_r * 0.62 + 0.005), m_white, Vector3(-0.12, 0, 0), Vector3.ONE, true)
			_add(_torso, _box(Vector3(0.03, 0.24, 0.012)), Vector3(0, 0.36, sh_r * 0.62 + 0.012), m_acc, Vector3(-0.12, 0, 0), Vector3.ONE, true)
			if look.get("subay", false):
				_subay_ceket(sh_r, waist, look)
		"uniform":
			_add(_torso, _box(Vector3(0.06, 0.04, 0.01)), Vector3(-0.08, 0.42, sh_r * 0.62 + 0.004), m_metal, Vector3.ZERO, Vector3.ONE, true)
			if look.has("rutbe"):
				_rutbe_isaret(look["rutbe"], sh_r)
			if look.get("kamuflaj", false):
				_asker_techizat(sh_r, waist, bool(look.get("yelek_takt", false)))
			_add(_torso, _cyl(waist * 1.06, waist * 1.06, 0.05), Vector3(0, -0.01, 0), m_dark, Vector3.ZERO, Vector3(1, 1, 0.7))
		"riot":

			var m_arm: = _mat("armor", (look["top"] as Color).darkened(0.35), "gloss")
			_add(_torso, _cyl(sh_r * 1.08, waist * 1.12, 0.46), Vector3(0, 0.27, 0), m_arm, Vector3.ZERO, Vector3(1, 1, 0.78))
			_add(_torso, _sph(0.095 * b), Vector3( - sh_r - 0.01, 0.49, 0), m_arm, Vector3.ZERO, Vector3(1.1, 0.8, 1.0))
			_add(_torso, _sph(0.095 * b), Vector3(sh_r + 0.01, 0.49, 0), m_arm, Vector3.ZERO, Vector3(1.1, 0.8, 1.0))
			_add(_torso, _cyl(waist * 1.1, waist * 1.1, 0.06), Vector3(0, -0.01, 0), m_dark, Vector3.ZERO, Vector3(1, 1, 0.75))
			_add(_torso, _box(Vector3(0.2, 0.05, 0.01)), Vector3(0, 0.36, sh_r * 0.78 + 0.02), m_white, Vector3.ZERO, Vector3.ONE, true)
	if look.get("vest", false):

		var m_vest: = _mat("vest", Color(0.85, 0.95, 0.1), "cloth")
		var m_refl: = _mat("refl", Color(0.92, 0.92, 0.95), "metal")
		_add(_torso, _cyl(sh_r * 0.98 + 0.012, waist * 1.04 + 0.012, 0.44), Vector3(0, 0.28, 0), m_vest, Vector3.ZERO, Vector3(1, 1, 0.66))
		for yy in [0.16, 0.3]:
			_add(_torso, _cyl(lerpf(waist, sh_r, yy) * 1.05 + 0.016, lerpf(waist, sh_r, yy) * 1.05 + 0.016, 0.03), Vector3(0, yy, 0), m_refl, Vector3.ZERO, Vector3(1, 1, 0.68))
	if look["apron"]:
		_add(_torso, _box(Vector3(0.3, 0.5, 0.02)), Vector3(0, 0.08, waist * 0.68 + 0.01), m_white)
	if style == "hoodie":
		_add(_torso, _sph(0.115, -1, 18, 10), Vector3(0, 0.55, -0.06), m_top, Vector3.ZERO, Vector3(1.35, 0.82, 0.65))
		_add(_torso, _box(Vector3(0.2, 0.1, 0.012)), Vector3(0, 0.12, sh_r * 0.67 + 0.01), m_top, Vector3.ZERO, Vector3.ONE, true)

		var m_cord: = _mat("cord", Color(0.92, 0.92, 0.9), "cloth")
		for sx in [-0.032, 0.032]:
			_add(_torso, _cyl(0.004, 0.004, 0.16, 6), Vector3(sx, 0.44, sh_r * 0.66 + 0.012), m_cord, Vector3(-0.15, 0, 0), Vector3.ONE, true)
			_add(_torso, _cyl(0.007, 0.007, 0.02, 6), Vector3(sx, 0.355, sh_r * 0.66 + 0.024), m_cord, Vector3.ZERO, Vector3.ONE, true)
		_add(_torso, _box(Vector3(0.2, 0.006, 0.004)), Vector3(0, 0.17, sh_r * 0.67 + 0.017), _mat("seam", (look["top"] as Color).darkened(0.3), "cloth"), Vector3.ZERO, Vector3.ONE, true)
		_add(_torso, _cyl(waist * 1.06, waist * 1.06, 0.05, 16), Vector3(0, -0.005, 0), _mat("rib", (look["top"] as Color).darkened(0.1), "cloth"), Vector3.ZERO, Vector3(1, 1, 0.7))
	if style == "shirt":

		var m_btn: = _mat("btn", (look["top"] as Color).lightened(0.4), "gloss")
		_add(_torso, _box(Vector3(0.028, 0.44, 0.006)), Vector3(0, 0.29, sh_r * 0.64 + 0.004), _mat("placket", (look["top"] as Color).darkened(0.08), "cloth"), Vector3(-0.1, 0, 0), Vector3.ONE, true)
		for k in 5:
			_add(_torso, _cyl(0.0065, 0.0065, 0.004, 8), Vector3(0, 0.08 + k * 0.095, sh_r * 0.64 + 0.008 - k * 0.006), m_btn, Vector3(PI * 0.5, 0, 0), Vector3.ONE, true)
		for sx in [-1.0, 1.0]:
			_add(_torso, _box(Vector3(0.055, 0.05, 0.006)), Vector3(sx * 0.034, 0.525, 0.072), m_top, Vector3(-0.35, 0, sx * 0.55), Vector3.ONE, true)
	if style == "suit":

		for sx in [-1.0, 1.0]:
			_add(_torso, _box(Vector3(0.05, 0.2, 0.008)), Vector3(sx * 0.06, 0.4, sh_r * 0.62 + 0.012), m_top, Vector3(-0.12, 0, sx * -0.32), Vector3.ONE, true)
		_add(_torso, _box(Vector3(0.035, 0.015, 0.006)), Vector3(-0.095, 0.43, sh_r * 0.62 + 0.016), m_white, Vector3.ZERO, Vector3.ONE, true)
	var gng_id: String = str(look.get("gng_code", ""))
	if gng_id == "gng_kan2":
		var splatter: = Sprite3D.new()
		splatter.texture = null
		splatter.pixel_size = 0.0002
		splatter.position = Vector3(0, 0.19, sh_r * 0.67 + 0.03)
		splatter.no_depth_test = false
		_torso.add_child(splatter)
		for sx in [-1.0, 1.0]:
			_add(_torso, _box(Vector3(0.029, 0.12, 0.018)), Vector3(sx * 0.11, 0.46, sh_r * 0.36), m_top, Vector3.ZERO, Vector3.ONE, true)
	elif gng_id != "":
		var mark: = Label3D.new()
		mark.text = "GHETTO\nNEED\nGANGSTAZ" if gng_id.begins_with("gng010") else "GHETTO\nNEED" if gng_id.begins_with("gng011") else "G" if gng_id == "gng012" else "GNG TECH" if gng_id.begins_with("gng015") else "G" if gng_id.begins_with("gng009") else "GNG"
		mark.font_size = 22 if mark.text.length() > 5 else 28
		mark.pixel_size = 0.0013
		mark.position = Vector3(0, 0.38, sh_r * 0.67 + 0.025)
		mark.modulate = Color(0.02, 0.72, 0.26) if gng_id.begins_with("gng010") else Color(0.98, 0.44, 0.04) if gng_id.begins_with("gng011") else Color(0.85, 0.18, 0.08) if gng_id == "gng012" else Color(0.08, 0.08, 0.08) if (look["top"] as Color).v > 0.5 else Color(0.96, 0.96, 0.96)
		mark.no_depth_test = false
		_torso.add_child(mark)


	_sh_base_y = 0.47
	_sh_l = Node3D.new();_sh_l.position = Vector3( - sh_r - 0.01, 0.47, 0);_torso.add_child(_sh_l)
	_sh_r = Node3D.new();_sh_r.position = Vector3(sh_r + 0.01, 0.47, 0);_torso.add_child(_sh_r)
	_el_l = Node3D.new();_el_l.position = Vector3(0, -0.29, 0);_sh_l.add_child(_el_l)
	_el_r = Node3D.new();_el_r.position = Vector3(0, -0.29, 0);_sh_r.add_child(_el_r)
	var sleeve: = m_skin if style in ["short_sleeve", "tank_top"] else m_top
	for pair in [[_sh_l, _el_l, -1.0], [_sh_r, _el_r, 1.0]]:
		var sh: Node3D = pair[0]
		var el: Node3D = pair[1]
		var side: float = pair[2]
		if style == "puffer":
			_add(sh, _cap(0.064 * b, 0.33), Vector3(0, -0.14, 0), m_top)
			for yy in [-0.06, -0.16, -0.25]:
				_add(sh, _sph(0.07 * b, 0.1, 12, 6), Vector3(0, yy, 0), m_top)
			_add(el, _cap(0.056 * b, 0.27), Vector3(0, -0.12, 0), m_top)
			for yy in [-0.06, -0.16]:
				_add(el, _sph(0.061 * b, 0.1, 12, 6), Vector3(0, yy, 0), m_top)
			_add(el, _cyl(0.045, 0.045, 0.04), Vector3(0, -0.25, 0), m_dark)
		else:
			if style == "short_sleeve":
				_add(sh, _cyl(0.056 * b, 0.05 * b, 0.15), Vector3(0, -0.075, 0), m_top)
				_add(sh, _cyl(0.052 * b, 0.044 * b, 0.15), Vector3(0, -0.225, 0), m_skin)
				_add(sh, _cyl(0.054 * b, 0.054 * b, 0.015), Vector3(0, -0.153, 0), m_top)
			elif style == "tank_top":
				_add(sh, _cyl(0.052 * b, 0.044 * b, 0.3), Vector3(0, -0.145, 0), m_skin)
			else:

				_add(sh, _lathe([Vector2(0.01, 0.05 * b), Vector2(-0.06, 0.054 * b), Vector2(-0.14, 0.052 * b), Vector2(-0.23, 0.046 * b), Vector2(-0.3, 0.043 * b)]), Vector3.ZERO, sleeve)
			var fore_m: Material = m_top if style in ["coat", "suit", "uniform", "shirt", "hoodie", "riot"] else m_skin
			_add(el, _lathe([Vector2(0.0, 0.042), Vector2(-0.05, 0.045), Vector2(-0.12, 0.041), Vector2(-0.2, 0.035), Vector2(-0.26, 0.032)]), Vector3.ZERO, fore_m, Vector3.ZERO, Vector3(1.0, 1.0, 0.9))
			if fore_m == m_top:
				_add(el, _cyl(0.04, 0.042, 0.035, 12), Vector3(0, -0.262, 0), _mat("cuff", (look["top"] as Color).darkened(0.12), "cloth"))
		_add(el, _sph(0.044), Vector3(0, 0.0, 0), sleeve)

		if HandRig.available():

			var hr_: = Node3D.new()
			hr_.rotation.y = - side * PI * 0.5
			el.add_child(hr_)
			var sd: = "l" if side < 0.0 else "r"
			_hand_rig[sd] = HandRig.attach(sd, hr_, m_skin, look["skin"])

			var hmi: MeshInstance3D = _hand_rig[sd]["mesh"]
			hmi.visibility_range_end = HAND_RANGE
			hmi.visibility_range_end_margin = 2.0
			var blob: = MeshInstance3D.new()
			blob.name = "SadeEl"
			blob.mesh = _sph(0.034, -1, 8, 5)
			blob.material_override = m_skin
			blob.position = Vector3(0, -0.302, 0)
			blob.scale = Vector3(0.62, 1.2, 0.95)
			blob.visibility_range_begin = HAND_RANGE
			blob.visibility_range_begin_margin = 2.0
			blob.visibility_range_end = 40.0
			blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			el.add_child(blob)
			continue
		_add(el, _sph(0.034, -1, 10, 6), Vector3(0, -0.302, 0), m_skin, Vector3.ZERO, Vector3(0.62, 1.2, 0.95))


		var hroot: = Node3D.new()
		hroot.rotation.y = - side * PI * 0.5
		el.add_child(hroot)
		_add(hroot, _box(Vector3(0.066, 0.058, 0.024)), Vector3(0, -0.322, 0.004), m_skin, Vector3.ZERO, Vector3.ONE, true)
		_add(hroot, _cap(0.0125, 0.066), Vector3(0, -0.352, 0.006), m_skin, Vector3(0, 0, PI * 0.5), Vector3(1, 1, 1.15), true)
		var fl: Array = []
		var fx_list: = [-0.0235, -0.0078, 0.0078, 0.0235]
		var f_scale: = [1.0, 1.1, 1.0, 0.8]
		for fi in 4:
			var fsc: float = f_scale[fi]
			var j1: = Node3D.new()
			j1.position = Vector3(fx_list[fi], -0.352, 0.004)
			hroot.add_child(j1)
			_add(j1, _cap(0.0105 * fsc, 0.034 * fsc), Vector3(0, -0.017 * fsc, 0), m_skin, Vector3.ZERO, Vector3.ONE, true)
			var j2: = Node3D.new()
			j2.position = Vector3(0, -0.034 * fsc, 0)
			j1.add_child(j2)
			_add(j2, _cap(0.0096 * fsc, 0.028 * fsc), Vector3(0, -0.014 * fsc, 0), m_skin, Vector3.ZERO, Vector3.ONE, true)
			var j3: = Node3D.new()
			j3.position = Vector3(0, -0.028 * fsc, 0)
			j2.add_child(j3)
			_add(j3, _cap(0.0086 * fsc, 0.024 * fsc), Vector3(0, -0.012 * fsc, 0), m_skin, Vector3.ZERO, Vector3.ONE, true)
			fl.append([j1, j2, j3])
		var tb: = Node3D.new()
		tb.position = Vector3(side * -0.03, -0.318, 0.016)
		tb.rotation = Vector3(0.5, 0, side * 0.55)
		hroot.add_child(tb)
		_add(tb, _cap(0.0115, 0.034), Vector3(0, -0.017, 0), m_skin, Vector3.ZERO, Vector3.ONE, true)
		var tb2: = Node3D.new()
		tb2.position = Vector3(0, -0.034, 0)
		tb.add_child(tb2)
		_add(tb2, _cap(0.0102, 0.028), Vector3(0, -0.014, 0), m_skin, Vector3.ZERO, Vector3.ONE, true)
		fl.append([tb, tb2, null])
		_hand_fingers["l" if side < 0.0 else "r"] = fl

	hand_r = Node3D.new()
	hand_r.position = Vector3(0, -0.33, 0.01)
	_el_r.add_child(hand_r)
	hand_l = Node3D.new()
	hand_l.position = Vector3(0, -0.33, 0.01)
	_el_l.add_child(hand_l)

	if look.get("tesbih", false):
		var m_bead: = _mat("bead", Color(0.12, 0.35, 0.3), "metal")
		_tesbih = Node3D.new()

		_tesbih.position = Vector3(0.026, -0.392, 0.004)
		_el_l.add_child(_tesbih)
		for k in 11:
			var a2: = k / 11.0 * TAU
			_add(_tesbih, _sph(0.0085, -1, 6, 4), Vector3(sin(a2) * 0.028, -0.004 - (1.0 - cos(a2)) * 0.042, 0.0), m_bead, Vector3.ZERO, Vector3.ONE, true)
		_add(_tesbih, _cyl(0.004, 0.004, 0.05, 6), Vector3(0, -0.115, 0.0), _mat("tassel", Color(0.9, 0.75, 0.3)), Vector3.ZERO, Vector3.ONE, true)
	if look.get("cane", false):
		var m_cane: = _mat("cane", Color(0.3, 0.17, 0.08), "cloth")
		_add(_el_r, _cyl(0.014, 0.012, 0.86, 8), Vector3(0, -0.76, 0.06), m_cane)
		_add(_el_r, _sph(0.026, -1, 8, 6), Vector3(0, -0.33, 0.06), _mat("gold", Color(0.95, 0.75, 0.25), "metal"))
	if look.get("shield", false):

		var m_sh: = _mat("shield", Color(0.7, 0.78, 0.85, 0.4), "glass")
		_add(_el_l, _box(Vector3(0.5, 0.85, 0.02)), Vector3(0.05, -0.2, 0.1), m_sh, Vector3(0, 0.25, 0))
		_add(_el_l, _box(Vector3(0.3, 0.06, 0.022)), Vector3(0.05, 0.0, 0.11), m_dark, Vector3(0, 0.25, 0), Vector3.ONE, true)

	if look.get("cakal_kiyafet", false):
		_cakal_kiyafet(b)
	if look.get("cakal_deri", false):
		_cakal_deri(b)
	if look.has("parca_ust") or look.has("parca_alt") or look.has("parca_ayak"):
		_parca_kiyafet(b)
	if look.get("balmis", false):
		_balmis_kiyafet(b)
	_head = Node3D.new()
	_head.position = Vector3(0, float(look.get("bas_y", 0.615)), 0)
	_head.scale = Vector3.ONE * (1.32 if look.get("child", false) else 1.08)
	_torso.add_child(_head)
	if false and look.get("portrait_sanayi", false):
		_build_uzi_head()
	else:
		var ozel_bas: String = look.get("ozel_bas", "")
		if ozel_bas != "":

			var sk: Color = look["skin"]
			var golge: = StandardMaterial3D.new()
			golge.albedo_color = Color((look["hair_col"] as Color).r, (look["hair_col"] as Color).g, (look["hair_col"] as Color).b, 0.3)
			golge.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			golge.roughness = 0.95
			_add_glb(_head, ozel_bas, Vector3.ZERO, Vector3.ZERO, {"ten": m_skin, 
				"yara": _mat("yara", sk.lerp(Color(0.85, 0.45, 0.45), 0.45), "skin"), "kirisik": _mat("kirisik", sk.darkened(0.35), "skin"), 
				"goz_alti": _mat("goz_alti", sk.darkened(0.22), "skin"), "kulak_ici": _mat("kulak_ici", sk.darkened(0.25), "skin"), "sakal_golge": golge, 
				"dudak": _mat("lip_s", look["lip_skin"], "skin") if look.has("lip_skin") else _mat("lip_r", look.get("lip_col", Color(0.72, 0.08, 0.16)), "gloss"), "goz_beyaz": _mat("eyew2", Color(0.96, 0.95, 0.93), "eye"), 
				"iris": _mat("iris2", look.get("iris_col", Color(0.36, 0.48, 0.24)), "eye"), "pupil": _mat("pupil", Color(0.01, 0.01, 0.01), "eye"), 
				"parlama": _mat("parlama", Color(1, 1, 1), "eye"), "burun_delik": _mat("nostril", (look["skin"] as Color).darkened(0.45), "skin"), 
				"agiz_ici": _mat("mouth", Color(0.16, 0.04, 0.04)), "kirpik": _mat("kirpik", Color(0.01, 0.01, 0.012)), 
				"kas": _mat("kas", Color(0.03, 0.025, 0.025), "hair")})
		else:
			var nose: float = look["nose"]
			_add(_head, _sph(0.105, 0.25, 16, 10), Vector3(0, 0.12, 0), m_skin, Vector3.ZERO, Vector3(0.88, 1.0, 0.98))
			_add(_head, _sph(0.085, -1, 14, 8), Vector3(0, 0.05, 0.025), m_skin, Vector3.ZERO, Vector3(0.86, 0.72, 0.92))
			_add(_head, _sph(0.03), Vector3(-0.093, 0.115, -0.005), m_skin, Vector3.ZERO, Vector3(0.45, 1.0, 0.7))
			_add(_head, _sph(0.03), Vector3(0.093, 0.115, -0.005), m_skin, Vector3.ZERO, Vector3(0.45, 1.0, 0.7))



			_add(_head, _cyl(0.01, 0.017 * nose, 0.07 * nose, 10), Vector3(0, 0.118, 0.096 + 0.014 * nose), m_skin, Vector3(-0.5, 0, 0), Vector3(0.9, 1, 1))
			_add(_head, _sph(0.0155 * nose, -1, 10, 6), Vector3(0, 0.086, 0.104 + 0.02 * nose), m_skin, Vector3.ZERO, Vector3(1.0, 0.85, 1.0))
			_add(_head, _sph(0.0105, -1, 8, 5), Vector3(-0.016, 0.084, 0.097 + 0.012 * nose), m_skin)
			_add(_head, _sph(0.0105, -1, 8, 5), Vector3(0.016, 0.084, 0.097 + 0.012 * nose), m_skin)

			var m_eyew: = _mat("eyew", Color(0.86, 0.84, 0.8), "eye")
			var ih: = absi(hash(str(look["skin"]) + str(look["hair_col"]) + str(look["top"])))
			var m_iris: = _mat("iris", IRIS[ih % IRIS.size()], "eye")
			var m_pupil: = _mat("pupil", Color(0.01, 0.01, 0.01), "eye")
			for sx in [-0.036, 0.036]:
				_add(_head, _sph(0.014, -1, 12, 8), Vector3(sx, 0.135, 0.086), m_eyew, Vector3.ZERO, Vector3(1.2, 0.72, 0.62), true)
				_add(_head, _sph(0.0074, -1, 12, 6), Vector3(sx, 0.1345, 0.0935), m_iris, Vector3.ZERO, Vector3(1, 1, 0.45), true)
				_add(_head, _sph(0.0034, -1, 8, 5), Vector3(sx, 0.1345, 0.097), m_pupil, Vector3.ZERO, Vector3(1, 1, 0.5), true)

				_add(_head, _sph(0.0155, -1, 12, 6), Vector3(sx, 0.1255, 0.0855), m_skin, Vector3.ZERO, Vector3(1.2, 0.45, 0.7), true)

				var lid: = Node3D.new()
				lid.position = Vector3(sx, 0.1485, 0.088)
				lid.scale = Vector3(1, 0.42, 1)
				_head.add_child(lid)
				_add(lid, _sph(0.0172, -1, 12, 6), Vector3(0, -0.0125, 0.001), m_skin, Vector3.ZERO, Vector3(1.22, 0.95, 0.72), true)
				_lids.append(lid)
				var sgn: = -1.0 if sx < 0 else 1.0
				if look.get("angry", false):

					_add(_head, _sph(0.013, -1, 10, 6), Vector3(sx - sgn * 0.009, 0.1495, 0.094), m_hair, Vector3(0, 0, sgn * 0.42), Vector3(1.55, 0.42, 0.55), true)
					_add(_head, _sph(0.011, -1, 10, 6), Vector3(sx + sgn * 0.011, 0.1545, 0.0905), m_hair, Vector3(0, 0, sgn * 0.12), Vector3(1.45, 0.36, 0.5), true)
				else:
					_add(_head, _sph(0.012, -1, 10, 6), Vector3(sx - sgn * 0.008, 0.1535, 0.0925), m_hair, Vector3(0, 0, sgn * -0.1), Vector3(1.5, 0.3, 0.5), true)
					_add(_head, _sph(0.01, -1, 10, 6), Vector3(sx + sgn * 0.011, 0.151, 0.0895), m_hair, Vector3(0, 0, sgn * -0.28), Vector3(1.45, 0.26, 0.45), true)
			if look.get("angry", false):

				var m_crease: = _mat("crease", (look["skin"] as Color).darkened(0.32), "skin")
				for gx in [-0.006, 0.006]:
					_add(_head, _box(Vector3(0.0022, 0.016, 0.002)), Vector3(gx, 0.152, 0.1005), m_crease, Vector3(0, 0, gx * 30.0), Vector3.ONE, true)
				for mx in [-1.0, 1.0]:
					_add(_head, _box(Vector3(0.008, 0.0022, 0.002)), Vector3(mx * 0.019, 0.0545, 0.0935), m_crease, Vector3(0, 0, mx * 0.55), Vector3.ONE, true)
				_lid_rest = 0.56
			var m_lip: = _mat("lip", (look["skin"] as Color).darkened(0.18).lerp(Color(0.62, 0.32, 0.3), 0.18), "skin")
			if look.has("lip_col"):
				m_lip = _mat("lip_r", look["lip_col"], "gloss")
			_add(_head, _sph(0.011, -1, 12, 6), Vector3(0, 0.0625, 0.0955), m_lip, Vector3.ZERO, Vector3(2.0, 0.3, 0.5), true)
			_add(_head, _box(Vector3(0.032, 0.011, 0.004)), Vector3(0, 0.0575, 0.094), _mat("mouth", Color(0.16, 0.04, 0.04)), Vector3.ZERO, Vector3.ONE, true)
			_jaw = Node3D.new()
			_jaw.position = Vector3(0, 0.056, 0.097)
			_head.add_child(_jaw)
			_add(_jaw, _sph(0.0105, -1, 12, 6), Vector3(0, 0.0005, -0.0015), m_lip, Vector3.ZERO, Vector3(1.8, 0.4, 0.55), true)
		if look["mole"]:
			_add(_head, _sph(0.0065, -1, 6, 4), Vector3(-0.04, 0.098, 0.092), m_dark, Vector3.ZERO, Vector3.ONE, true)

		if look.get("cakal_keci", false):

			var bp: = "res://assets/models/cakal3/cakal3_sakal.glb"
			if look.has("cakal_var"):
				bp = "res://assets/models/cakal4/cakal4_sakal_%d.glb" % int(look["cakal_var"])
			if ResourceLoader.exists(bp):
				_add_glb(_head, bp, Vector3.ZERO, Vector3.ZERO, {"sac": m_hair})
		elif look.get("beard_full", false):


			_add(_head, _sph(0.084, -1, 12, 8), Vector3(0, 0.046, 0.028), m_hair, Vector3.ZERO, Vector3(0.85, 0.7, 0.9))
			_add_glb(_head, "res://assets/models/cakal/cakal_sakal2.glb", Vector3.ZERO, Vector3.ZERO, {"sac": m_hair})
		elif look["beard"]:
			_add(_head, _sph(0.089, -1, 14, 8), Vector3(0, 0.045, 0.03), m_hair, Vector3.ZERO, Vector3(0.88, 0.72, 0.93))
			_add(_head, _box(Vector3(0.06, 0.014, 0.016)), Vector3(0, 0.07, 0.102), m_hair, Vector3.ZERO, Vector3.ONE, true)
		elif look.get("goatee", false):

			_add(_head, _box(Vector3(0.06, 0.014, 0.016)), Vector3(0, 0.07, 0.102), m_hair, Vector3.ZERO, Vector3.ONE, true)
			_add(_head, _sph(0.018, -1, 10, 6), Vector3(0, 0.034, 0.091), m_hair, Vector3.ZERO, Vector3(1.1, 1.2, 0.55), true)
		elif look.get("mustache", false):
			_add(_head, _box(Vector3(0.068, 0.016, 0.018)), Vector3(0, 0.071, 0.102), m_hair, Vector3.ZERO, Vector3.ONE, true)
			for sgn in [-1.0, 1.0]:
				_add(_head, _box(Vector3(0.014, 0.024, 0.014)), Vector3(sgn * 0.036, 0.06, 0.098), m_hair, Vector3.ZERO, Vector3.ONE, true)
		elif look["stubble"]:
			var sm: = _alpha_mat("stubble", _stubble_tex(), (look["hair_col"] as Color).lerp(look["skin"], 0.25))
			_add(_head, _sph(0.0865, -1, 16, 10), Vector3(0, 0.05, 0.025), sm, Vector3.ZERO, Vector3(0.87, 0.73, 0.93), true)

		if look.get("atki", false) and _torso:

			var ac: Color = look.get("atki_col", Color(0.2, 0.33, 0.17))
			var parka: bool = look.get("cakal_kiyafet", false)
			_add_glb(_torso, "res://assets/models/cakal/cakal_atki.glb", Vector3(0, 0.045, 0.006) if parka else Vector3.ZERO, Vector3.ZERO, 
				{"atki": _mat("atki", ac, "cloth"), "atki_bant": _mat("atki_bant", ac.darkened(0.35), "cloth")}, 
				Vector3(1.38, 1.0, 1.38) if parka else Vector3.ONE)
		if look.get("mask", false):

			var m_mask: = _mat("mask", Color(0.035, 0.035, 0.04), "cloth")
			_add(_head, _sph(0.116, 0.21, 18, 10), Vector3(0, 0.165, -0.004), m_mask, Vector3.ZERO, Vector3(0.94, 1.0, 1.02))
			_add(_head, _sph(0.097, -1, 16, 10), Vector3(0, 0.055, 0.022), m_mask, Vector3.ZERO, Vector3(0.95, 0.82, 1.0))
			_add(_head, _cyl(0.07, 0.075, 0.12, 14), Vector3(0, -0.03, 0.0), m_mask)
			for sgn2 in [-1.0, 1.0]:
				_add(_head, _sph(0.032, -1, 8, 6), Vector3(sgn2 * 0.098, 0.115, -0.005), m_mask, Vector3.ZERO, Vector3(0.5, 1.1, 0.8))

			_add(_head, _box(Vector3(0.026, 0.036, 0.024)), Vector3(0, 0.136, 0.096), m_mask)
			for sgn3 in [-1.0, 1.0]:
				_add(_head, _sph(0.03, -1, 10, 8), Vector3(sgn3 * 0.071, 0.134, 0.058), m_mask, Vector3.ZERO, Vector3(0.6, 0.9, 0.9))

				var ex: float = sgn3 * 0.036
				_add(_head, _sph(0.0175, -1, 12, 8), Vector3(ex, 0.134, 0.106), _mat("mask_hole", (look["skin"] as Color).darkened(0.12), "skin"), Vector3.ZERO, Vector3(1.4, 0.95, 0.25))
				_add(_head, _sph(0.0125, -1, 12, 8), Vector3(ex, 0.134, 0.109), _mat("eyew", Color(0.86, 0.84, 0.8), "eye"), Vector3.ZERO, Vector3(1.25, 0.78, 0.35))
				_add(_head, _sph(0.0072, -1, 10, 6), Vector3(ex, 0.1335, 0.1125), _mat("mask_iris", Color(0.22, 0.14, 0.08), "eye"), Vector3.ZERO, Vector3(1, 1, 0.4))
				_add(_head, _sph(0.0034, -1, 8, 5), Vector3(ex, 0.1335, 0.1145), _mat("pupil", Color(0.01, 0.01, 0.01), "eye"), Vector3.ZERO, Vector3(1, 1, 0.4))
			_add(_head, _sph(0.1, -1, 18, 10), Vector3(0, 0.085, 0.03), m_mask, Vector3.ZERO, Vector3(0.99, 0.42, 1.0))
			_add(_head, _sph(0.106, -1, 20, 8), Vector3(0, 0.107, 0.0), m_mask, Vector3.ZERO, Vector3(0.97, 0.13, 1.02))
			var nz: float = look.get("nose", 1.0)
			_add(_head, _cyl(0.0125, 0.02 * nz, 0.074 * nz, 10), Vector3(0, 0.118, 0.098 + 0.014 * nz), m_mask, Vector3(-0.5, 0, 0), Vector3(0.95, 1, 1))
			_add(_head, _sph(0.0185 * nz, -1, 10, 6), Vector3(0, 0.086, 0.105 + 0.02 * nz), m_mask, Vector3.ZERO, Vector3(1.05, 0.9, 1.0))
			for sgn4 in [-1.0, 1.0]:
				_add(_head, _sph(0.0128, -1, 8, 5), Vector3(sgn4 * 0.016, 0.084, 0.098 + 0.012 * nz), m_mask)

			_add(_head, _sph(0.022, -1, 12, 6), Vector3(0, 0.052, 0.112), _mat("mask_mouth", Color(0.16, 0.05, 0.05), "skin"), Vector3.ZERO, Vector3(1.2, 0.5, 0.3))
			_add(_head, _sph(0.016, -1, 10, 5), Vector3(0, 0.0525, 0.116), _mat("mask_lip", (look["skin"] as Color).darkened(0.25).lerp(Color(0.6, 0.25, 0.25), 0.35), "skin"), Vector3.ZERO, Vector3(1.3, 0.34, 0.3))

		if look.get("pala", false):
			_add(_head, _box(Vector3(0.09, 0.02, 0.022)), Vector3(0, 0.072, 0.103), m_hair, Vector3.ZERO, Vector3.ONE, true)
			for sgn in [-1.0, 1.0]:
				_add(_head, _box(Vector3(0.016, 0.05, 0.016)), Vector3(sgn * 0.047, 0.052, 0.098), m_hair, Vector3(0, 0, sgn * 0.18), Vector3.ONE, true)
		if look.get("scar", false):
			var m_scar: = _mat("scar", (look["skin"] as Color).darkened(0.35).lerp(Color(0.6, 0.2, 0.2), 0.3), "skin")
			_add(_head, _box(Vector3(0.006, 0.075, 0.006)), Vector3(0.058, 0.115, 0.088), m_scar, Vector3(0, 0, 0.35), Vector3.ONE, true)
		var gl: = str(look.get("glasses", ""))
		if gl != "":
			var lens: = _mat("lens_" + gl, Color(0.03, 0.03, 0.04) if gl == "sun" else Color(0.75, 0.85, 0.9, 0.35), "metal" if gl == "sun" else "glass")
			var frame: = _mat("frame", Color(0.05, 0.05, 0.05) if gl == "sun" else Color(0.7, 0.6, 0.35), "metal")
			for sgn in [-1.0, 1.0]:
				_add(_head, _box(Vector3(0.036, 0.024 if gl == "sun" else 0.022, 0.006)), Vector3(sgn * 0.036, 0.135, 0.1), lens, Vector3.ZERO, Vector3.ONE, true)
				_add(_head, _box(Vector3(0.004, 0.004, 0.09)), Vector3(sgn * 0.058, 0.14, 0.055), frame, Vector3.ZERO, Vector3.ONE, true)
			_add(_head, _box(Vector3(0.02, 0.004, 0.004)), Vector3(0, 0.14, 0.102), frame, Vector3.ZERO, Vector3.ONE, true)
		if look.get("balmis", false):

			if look.get("ozel_bas", "") == "":
				_add_glb(_head, "res://assets/models/balmis/balmis_makyaj.glb", Vector3.ZERO, Vector3.ZERO, 
					{"kirpik": _mat("kirpik", Color(0.01, 0.01, 0.012)), "kas": _mat("kas", Color(0.03, 0.025, 0.025), "hair")})
			var m_gold2: = _mat("gold", Color(0.95, 0.75, 0.25), "metal")
			for sgn in [-1.0, 1.0]:
				_add(_head, _sph(0.006, -1, 6, 4), Vector3(sgn * 0.097, 0.086, 0.0), m_gold2, Vector3.ZERO, Vector3.ONE, true)
				_add(_head, _sph(0.009, -1, 8, 6), Vector3(sgn * 0.098, 0.064, 0.0), m_gold2, Vector3.ZERO, Vector3(0.8, 1.6, 0.8), true)
		if look.get("earring", false):
			_add(_head, _sph(0.007, -1, 6, 4), Vector3(-0.097, 0.088, 0.0), _mat("gold", Color(0.95, 0.75, 0.25), "metal"), Vector3.ZERO, Vector3.ONE, true)
		match str(look["hair"]):
			"dense_curls":

				var side_fade: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.107, 0.19, 18, 10), Vector3(0, 0.135, -0.005), side_fade, Vector3.ZERO, Vector3(0.95, 1.0, 1.0))
				_add(_head, _sph(0.104, 0.1, 16, 8), Vector3(0, 0.215, -0.006), m_hair, Vector3.ZERO, Vector3(1.08, 0.8, 1.08))
				var curl_rng: = RandomNumberGenerator.new()
				curl_rng.seed = 82741
				for i in 56:
					var angle: = curl_rng.randf() * TAU
					var radius: = sqrt(curl_rng.randf()) * 0.103
					var px: = cos(angle) * radius
					var pz: = sin(angle) * radius - 0.004
					var py: = 0.235 + 0.072 * (1.0 - radius / 0.103) + curl_rng.randf_range(-0.008, 0.012)
					_add(_head, _sph(curl_rng.randf_range(0.024, 0.035), -1, 8, 5), Vector3(px, py, pz), m_hair)
			"fade":
				var fm: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), fm, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				var rng: = RandomNumberGenerator.new()
				rng.seed = int((look["hair_col"] as Color).r * 1000.0) + 7
				for i in 22:
					var ang: = rng.randf() * TAU
					var rad: = sqrt(rng.randf()) * 0.07
					var px: = cos(ang) * rad * 0.9
					var pz: = sin(ang) * rad - 0.005
					var py: = 0.12 + sqrt(maxf(0.0, 0.0145 - px * px - pz * pz)) * 0.98 + 0.005
					_add(_head, _sph(rng.randf_range(0.026, 0.034), -1, 8, 5), Vector3(px, py, pz), m_hair)
			"short":
				_add(_head, _sph(0.11, 0.15, 14, 6), Vector3(0, 0.18, -0.01), m_hair, Vector3.ZERO, Vector3(0.92, 1.0, 1.02))
			"long":

				_add(_head, _sph(0.114, 0.17, 18, 10), Vector3(0, 0.178, -0.012), m_hair, Vector3.ZERO, Vector3(0.95, 1.0, 1.04))
				_add(_head, _cap(0.09, 0.4), Vector3(0, 0.02, -0.07), m_hair, Vector3(0.12, 0, 0), Vector3(1.18, 1.0, 0.55))
				for sxh in [-1.0, 1.0]:
					_add(_head, _cap(0.034, 0.3), Vector3(sxh * 0.088, 0.05, -0.012), m_hair, Vector3(0.06, 0, sxh * 0.06), Vector3(0.55, 1.0, 1.7))
				_add(_head, _sph(0.06, -1, 14, 8), Vector3(0.012, 0.205, 0.075), m_hair, Vector3(-0.2, 0, -0.15), Vector3(1.55, 0.42, 0.6))
			"asker_kask":
				var kc: = _camo_mat("kask")
				_add(_head, _sph(0.138, 0.2, 18, 8), Vector3(0, 0.165, -0.008), kc, Vector3.ZERO, Vector3(0.97, 0.92, 1.06))
				_add(_head, _cyl(0.142, 0.15, 0.022, 18), Vector3(0, 0.12, -0.008), kc, Vector3.ZERO, Vector3(0.98, 1, 1.08))
				_add(_head, _box(Vector3(0.012, 0.09, 0.012)), Vector3(-0.115, 0.06, 0.02), m_dark)
				_add(_head, _box(Vector3(0.012, 0.09, 0.012)), Vector3(0.115, 0.06, 0.02), m_dark)
			"asker_bere":
				var bm: = _mat("asker_bere", look.get("bere_col", Color(0.12, 0.2, 0.1)), "cloth")
				var bf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), bf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				_add(_head, _sph(0.118, 0.1, 18, 6), Vector3(-0.02, 0.2, -0.005), bm, Vector3(0, 0, 0.18), Vector3(1.05, 0.62, 1.05))
				_add(_head, _cyl(0.113, 0.113, 0.02, 18), Vector3(0, 0.175, -0.005), _mat("dark", Color(0.05, 0.05, 0.06)), Vector3.ZERO, Vector3(0.95, 1, 1.05))
				_add(_head, _box(Vector3(0.025, 0.03, 0.006)), Vector3(0.06, 0.2, 0.1), m_metal, Vector3.ZERO, Vector3.ONE, true)
			"asker_kep":
				var km: = _mat("asker_kep", Color(0.2, 0.24, 0.14), "cloth")
				var band: Color = look.get("kep_band", Color(0.13, 0.16, 0.09))
				_add(_head, _cyl(0.119, 0.117, 0.03, 18), Vector3(0, 0.222, 0.002), _mat("kep_band_%s" % band.to_html(), band, "cloth"))
				if look.get("general", false):
					for gx in [-1.0, 1.0]:
						_add(_head, _box(Vector3(0.05, 0.012, 0.02)), Vector3(gx * 0.035, 0.206, 0.15), _mat("altin", Color(0.85, 0.66, 0.2), "metal"), Vector3(0.2, gx * 0.3, 0), Vector3.ONE, true)
				_add(_head, _sph(0.104, 0.12, 12, 5), Vector3(0, 0.1, -0.03), m_hair, Vector3.ZERO, Vector3(0.9, 1, 0.9))
				_add(_head, _cyl(0.118, 0.11, 0.07, 18), Vector3(0, 0.235, 0), km)
				_add(_head, _cyl(0.135, 0.135, 0.014, 18), Vector3(0, 0.272, 0.004), km)
				_add(_head, _box(Vector3(0.15, 0.01, 0.07)), Vector3(0, 0.205, 0.12), m_dark, Vector3(0.2, 0, 0))
				_add(_head, _box(Vector3(0.13, 0.012, 0.006)), Vector3(0, 0.218, 0.118), _mat("altin", Color(0.85, 0.66, 0.2), "metal"), Vector3.ZERO, Vector3.ONE, true)
				_add(_head, _box(Vector3(0.035, 0.035, 0.008)), Vector3(0, 0.248, 0.12), _mat("altin", Color(0.85, 0.66, 0.2), "metal"), Vector3.ZERO, Vector3.ONE, true)
			"cap":
				_add(_head, _sph(0.112, 0.13, 14, 6), Vector3(0, 0.2, -0.005), m_acc, Vector3.ZERO, Vector3(0.95, 1.0, 1.05))
				_add(_head, _box(Vector3(0.16, 0.012, 0.11)), Vector3(0, 0.2, 0.135), m_acc, Vector3(0.1, 0, 0))
				if look.get("stubble", false):
					var fm2: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
					_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), fm2, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
			"kasket":
				_add(_head, _cyl(0.118, 0.112, 0.055, 16), Vector3(0, 0.215, 0.012), m_acc, Vector3(0.12, 0, 0), Vector3(0.95, 1, 1.05))
				_add(_head, _box(Vector3(0.15, 0.012, 0.07)), Vector3(0, 0.2, 0.12), m_acc, Vector3(0.2, 0, 0))
				_add(_head, _sph(0.104, 0.12, 12, 5), Vector3(0, 0.1, -0.03), m_hair, Vector3.ZERO, Vector3(0.9, 1, 0.9))
			"takke":

				_add(_head, _sph(0.108, 0.1, 14, 5), Vector3(0, 0.2, -0.012), _mat("takke", Color(0.95, 0.95, 0.93), "cloth"), Vector3.ZERO, Vector3(0.97, 0.75, 0.97))
				_add(_head, _sph(0.104, 0.12, 12, 5), Vector3(0, 0.1, -0.03), m_hair, Vector3.ZERO, Vector3(0.9, 1, 0.9))
			"sarik":

				var m_sar: = _mat("sarik", Color(0.95, 0.94, 0.9), "cloth")
				_add(_head, _sph(0.1, 0.14, 14, 6), Vector3(0, 0.205, -0.01), _mat("kavuk", Color(0.55, 0.08, 0.08), "cloth"), Vector3.ZERO, Vector3(0.95, 1.0, 0.95))
				for k in 3:
					_add(_head, _cyl(0.126 - k * 0.012, 0.13 - k * 0.012, 0.042, 18), Vector3(0, 0.19 + k * 0.034, -0.008), m_sar, Vector3(0.06 * (k % 2), 0, 0.05 * ((k + 1) % 2)))
				_add(_head, _sph(0.104, 0.12, 12, 5), Vector3(0, 0.1, -0.03), m_hair, Vector3.ZERO, Vector3(0.9, 1, 0.9))
			"police_cap":
				_add(_head, _cyl(0.125, 0.11, 0.07, 16), Vector3(0, 0.24, 0), m_acc)
				_add(_head, _cyl(0.13, 0.13, 0.012, 16), Vector3(0, 0.275, 0), m_acc)
				_add(_head, _box(Vector3(0.15, 0.01, 0.07)), Vector3(0, 0.21, 0.12), m_dark, Vector3(0.2, 0, 0))
				_add(_head, _box(Vector3(0.03, 0.03, 0.01)), Vector3(0, 0.245, 0.122), m_metal, Vector3.ZERO, Vector3.ONE, true)
			"helmet":

				_add(_head, _sph(0.135, 0.2, 16, 8), Vector3(0, 0.16, -0.01), m_acc, Vector3.ZERO, Vector3(0.95, 1.0, 1.05))
				_add(_head, _cyl(0.137, 0.137, 0.03, 16), Vector3(0, 0.12, -0.01), m_dark, Vector3.ZERO, Vector3(0.95, 1, 1.05))
				var m_visor: = _mat("visor", Color(0.55, 0.65, 0.75, 0.35), "glass")
				_add(_head, _box(Vector3(0.22, 0.14, 0.012)), Vector3(0, 0.12, 0.135), m_visor, Vector3(-0.15, 0, 0))
				_add(_head, _box(Vector3(0.04, 0.025, 0.01)), Vector3(0, 0.2, 0.13), m_white, Vector3(-0.3, 0, 0), Vector3.ONE, true)
			"scarf":
				_add(_head, _sph(0.13, 0.29, 16, 9), Vector3(0, 0.12, -0.045), m_acc)
				_add(_head, _cyl(0.1, 0.13, 0.12, 14), Vector3(0, -0.01, -0.02), m_acc, Vector3.ZERO, Vector3(1, 1, 0.9))
			"balmis":

				var hb: StandardMaterial3D = _mat("hair_b", look["hair_col"], "hair").duplicate()
				hb.cull_mode = BaseMaterial3D.CULL_DISABLED
				_add_glb(_head, "res://assets/models/balmis/balmis_sac.glb", Vector3.ZERO, Vector3.ZERO, {"sac": hb})
			"cakal_sac":

				var hc: Color = look["hair_col"]
				var hk: StandardMaterial3D = _mat("sac_kisa", hc.lerp(look["skin"], 0.22), "hair").duplicate()
				hk.cull_mode = BaseMaterial3D.CULL_DISABLED
				hk.roughness = 0.9
				var hs: StandardMaterial3D = _mat("hair_c3", hc, "hair").duplicate()
				hs.cull_mode = BaseMaterial3D.CULL_DISABLED

				var sp: = "res://assets/models/cakal3/cakal3_sac.glb"
				if look.has("cakal_var"):
					sp = "res://assets/models/cakal4/cakal4_sac_%d.glb" % int(look["cakal_var"])
				_add_glb(_head, sp, Vector3.ZERO, Vector3.ZERO, {"sac": hs, "sac_kisa": hk})
			"cakal_bere":

				var bc: Color = look.get("bere_col", Color(0.17, 0.24, 0.13))
				var hf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), hf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				_add_glb(_head, "res://assets/models/cakal/cakal_bere.glb", Vector3(0, -0.022, -0.004), Vector3(-0.1, 0.0, 0.05), 
					{"bere": _mat("bere", bc, "cloth"), "sac": m_hair})

			"buzz":

				var bf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.107, 0.252, 20, 12), Vector3(0, 0.12, 0), bf, Vector3.ZERO, Vector3(0.91, 1.0, 1.0))
				var bzm: = _mat("buzz2", (look["hair_col"] as Color).lerp(look["skin"], 0.12), "hair")
				_add(_head, _sph(0.109, 0.17, 18, 8), Vector3(0, 0.155, -0.008), bzm, Vector3.ZERO, Vector3(0.93, 0.92, 1.03))
			"undercut":
				var uf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), uf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				_add(_head, _sph(0.085, 0.2, 14, 8), Vector3(0.012, 0.215, 0.005), m_hair, Vector3(0, 0, -0.18), Vector3(1.05, 0.55, 1.15))
				_add(_head, _sph(0.04, -1, 10, 6), Vector3(0.045, 0.235, 0.06), m_hair, Vector3(0, 0, -0.4), Vector3(1.6, 0.6, 1.1))
			"pompadour":
				var pf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), pf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				_add(_head, _sph(0.082, 0.22, 14, 8), Vector3(0, 0.22, -0.01), m_hair, Vector3.ZERO, Vector3(1.0, 0.6, 1.15))
				_add(_head, _sph(0.042, -1, 12, 8), Vector3(0, 0.232, 0.06), m_hair, Vector3(-0.3, 0, 0), Vector3(1.7, 0.75, 1.1))
			"slick":
				_add(_head, _sph(0.111, 0.16, 16, 8), Vector3(0, 0.175, -0.012), m_hair, Vector3.ZERO, Vector3(0.93, 0.92, 1.05))
				_add(_head, _sph(0.1, 0.2, 14, 6), Vector3(0, 0.17, -0.03), m_hair, Vector3(0.25, 0, 0), Vector3(0.95, 0.9, 1.05))
			"mohawk":
				var mf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.2, 18, 10), Vector3(0, 0.12, 0), mf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				for k in 6:
					_add(_head, _box(Vector3(0.034, 0.08 + (0.025 if k in [2, 3] else 0.0), 0.036)), Vector3(0, 0.275 - absf(k - 2.5) * 0.012, 0.075 - k * 0.034), m_hair, Vector3(-0.25 + k * 0.1, 0, 0))
			"topuz":
				_add(_head, _sph(0.11, 0.16, 14, 6), Vector3(0, 0.18, -0.012), m_hair, Vector3.ZERO, Vector3(0.93, 1.0, 1.02))
				_add(_head, _sph(0.042, -1, 12, 8), Vector3(0, 0.24, -0.09), m_hair)
			"afro":
				_add(_head, _sph(0.145, -1, 18, 12), Vector3(0, 0.235, -0.04), m_hair, Vector3.ZERO, Vector3(1.0, 0.78, 0.95))
			"kivircik":
				var kf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.2, 18, 10), Vector3(0, 0.125, 0), kf, Vector3.ZERO, Vector3(0.92, 1.0, 1.0))
				var kr: = RandomNumberGenerator.new()
				kr.seed = 5150
				for i in 34:
					var a2: = kr.randf() * TAU
					var r2: = sqrt(kr.randf()) * 0.085
					_add(_head, _sph(kr.randf_range(0.022, 0.03), -1, 8, 5), Vector3(cos(a2) * r2, 0.215 + 0.04 * (1.0 - r2 / 0.085), sin(a2) * r2 - 0.005), m_hair)
			_:
				pass
	if false and look.get("portrait_sanayi", false):
		_build_sanayi_portrait()
	_flush()
	if weapon_id != "":
		var w: = weapon_id
		weapon_id = ""
		set_weapon(w)

func _build_uzi_head() -> void :
	var skin: = _mat("uzi_skin", look["skin"], "skin")
	var recess: = _mat("uzi_recess", (look["skin"] as Color).darkened(0.32))
	var hair: = _mat("uzi_hair", Color(0.055, 0.041, 0.033))
	hair = hair.duplicate()
	hair.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add_uzi_head_surface()
	_jaw = null
	for side in [-1.0, 1.0]:

		_add(_head, _sph(0.026, -1, 24, 16), Vector3(side * 0.096, 0.125 + side * 0.001, -0.012), skin, Vector3(0, 0, side * 0.12), Vector3(0.4, 1.0, 0.53))
		_add(_head, _sph(0.014, -1, 20, 12), Vector3(side * 0.101, 0.126, -0.001), recess, Vector3.ZERO, Vector3(0.2, 0.88, 0.3), true)
		_add(_head, _sph(0.008, -1, 16, 10), Vector3(side * 0.099, 0.11, 0.001), skin, Vector3.ZERO, Vector3(0.44, 0.9, 0.5), true)

	var strands: = SurfaceTool.new()
	strands.begin(Mesh.PRIMITIVE_TRIANGLES)
	strands.set_material(hair)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 215042
	for n in 1800:
		var theta: = rng.randf_range(0.04, 1.39)
		var phi: = rng.randf_range( - PI, PI)
		var center: = Vector3(0.091 * sin(theta) * sin(phi), 0.174 + 0.086 * cos(theta), 0.083 * sin(theta) * cos(phi))
		var normal: = Vector3(center.x / 0.091, (center.y - 0.174) / 0.086, center.z / 0.083).normalized()
		var tangent: = normal.cross(Vector3.UP).normalized()
		if tangent.length() < 0.1:
			tangent = Vector3.RIGHT
		var bitangent: = normal.cross(tangent).normalized()
		var radius: = rng.randf_range(0.0015, 0.003)
		var phase: = rng.randf_range(0, TAU)
		var points: Array[Vector3] = []
		for k in 9:
			var t: = float(k) / 8.0
			var aa: = phase + t * 4.7
			points.append(center + tangent * cos(aa) * radius + bitangent * sin(aa) * radius + normal * (0.003 + sin(t * PI) * 0.002))
		for k in 8:
			var direction: = (points[k + 1] - points[k]).normalized()
			var axis: = direction.cross(normal).normalized() * 0.00035
			for v in [points[k] - axis, points[k] + axis, points[k + 1] - axis, points[k + 1] - axis, points[k] + axis, points[k + 1] + axis]:
				strands.set_normal(normal)
				strands.add_vertex(v)
	var curls: = MeshInstance3D.new()
	curls.name = "FineCurlyHair"
	curls.mesh = strands.commit()
	curls.visibility_range_end = 24.0
	_head.add_child(curls)

func _uzi_head_vertex(st: SurfaceTool, ring: Array, angle: float) -> void :
	var yy: float = ring[0]
	var rx: float = ring[1]
	var rz: float = ring[2]
	var center_z: float = ring[3] if ring.size() > 3 else 0.0
	var x: = rx * sin(angle)
	x += 0.0016 * exp( - pow((yy - 0.1) / 0.06, 2.0)) * maxf(0.0, cos(angle))
	var cs: = cos(angle)
	var z: = rz * cs + center_z - 0.004
	if cs > 0:
		var front: = smoothstep(0.2, 0.8, cs)
		var bridge: = exp( - pow(x / 0.01, 2.0) - pow((yy - 0.121) / 0.033, 2.0))
		var tip: = exp( - pow(x / 0.017, 2.0) - pow((yy - 0.092) / 0.014, 2.0))
		var wings: = exp( - pow((absf(x) - 0.014) / 0.007, 2.0) - pow((yy - 0.086) / 0.007, 2.0))
		var socket: = exp( - pow((absf(x) - 0.037) / 0.02, 2.0) - pow((yy - 0.14) / 0.011, 2.0))
		var brow: = exp( - pow((absf(x) - 0.037) / 0.027, 2.0) - pow((yy - 0.158) / 0.008, 2.0))
		var cheek: = exp( - pow((absf(x) - 0.063) / 0.021, 2.0) - pow((yy - 0.115) / 0.024, 2.0))
		var lip_width: = exp( - pow(x / 0.025, 4.0))
		var upper: = lip_width * exp( - pow((yy - 0.062) / 0.0045, 2.0))
		var lower: = lip_width * exp( - pow((yy - 0.051) / 0.005, 2.0))
		var seam: = lip_width * exp( - pow((yy - 0.057) / 0.0015, 2.0))
		var chin: = exp( - pow(x / 0.03, 2.0) - pow((yy - 0.022) / 0.015, 2.0))
		var face_side: = 1.0 + signf(x) * 0.035
		z += front * (bridge * 0.012 + tip * 0.02 + wings * 0.01 - socket * 0.006 * face_side + brow * 0.005 * face_side + cheek * 0.005 * face_side + upper * 0.008 + lower * 0.01 - seam * 0.002 + chin * 0.006)
	st.set_uv(Vector2((angle + PI) / TAU, (0.275 - yy) / 0.35))
	st.add_vertex(Vector3(x, yy, z))

func _uzi_smooth(a: float, b: float, c: float, d: float, t: float) -> float:
	var t2: = t * t
	var t3: = t2 * t
	return 0.5 * (2.0 * b + ( - a + c) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t2 + ( - a + 3.0 * b - 3.0 * c + d) * t3)

func _add_uzi_head_surface() -> void :
	var shader: = Shader.new()
	shader.code = "shader_type spatial;\r\nrender_mode cull_disabled;\r\nuniform vec4 skin_color : source_color;\r\nuniform vec4 hair_color : source_color;\r\nuniform sampler2D face_albedo : source_color, filter_linear_mipmap, repeat_disable;\r\nvarying vec3 p;\r\nvoid vertex() { p = VERTEX; }\r\nfloat span(float v,float a,float b,float c,float d) { return mix(c,d,smoothstep(a,b,v)); }\r\nvoid fragment() {\r\n float y=p.y; float v=0.0;\r\n if(y>0.193) { v=mix(0.13,0.0,clamp((y-0.193)/0.068,0.0,1.0)); }\r\n else if(y>0.163) { v=mix(0.25,0.13,(y-0.163)/0.030); }\r\n else if(y>0.140) { v=mix(0.338,0.25,(y-0.140)/0.023); }\r\n else if(y>0.092) { v=mix(0.50,0.338,(y-0.092)/0.048); }\r\n else if(y>0.056) { v=mix(0.65,0.50,(y-0.056)/0.036); }\r\n else if(y>0.010) { v=mix(0.86,0.65,(y-0.010)/0.046); }\r\n else { v=mix(1.0,0.86,clamp((y+0.075)/0.085,0.0,1.0)); }\r\n vec2 uv=vec2(0.5+p.x/mix(0.14,0.264,smoothstep(-0.005,0.015,y)),v);\r\n vec3 detail=texture(face_albedo,uv).rgb;\r\n float front=smoothstep(-0.015,0.040,p.z)*(1.0-smoothstep(0.083,0.105,abs(p.x)));\r\n float side_beard=(1.0-smoothstep(0.09,0.13,y))*smoothstep(-0.01,0.02,y);\r\n vec3 base=mix(skin_color.rgb,hair_color.rgb,side_beard*0.88);\r\n float scalp=smoothstep(0.168,0.195,y);\r\n base=mix(base,hair_color.rgb,scalp);\r\n ALBEDO=mix(base,detail,front);\r\n ROUGHNESS=mix(0.80,0.61,front); SPECULAR=0.22;\r\n}"


























	var material: = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("skin_color", look["skin"])
	material.set_shader_parameter("face_albedo", null)
	material.set_shader_parameter("hair_color", look["hair_col"])
	var rings: = [
		[-0.075, 0.052, 0.048, -0.017], [-0.025, 0.052, 0.05, -0.017], 
		[-0.005, 0.052, 0.06, -0.01], [0.01, 0.058, 0.072, 0.0], 
		[0.03, 0.068, 0.078, 0.0], [0.055, 0.08, 0.078], 
		[0.08, 0.085, 0.081], [0.105, 0.091, 0.085], [0.125, 0.094, 0.088], 
		[0.145, 0.093, 0.09], [0.17, 0.092, 0.087], [0.195, 0.09, 0.082], 
		[0.22, 0.079, 0.073], [0.24, 0.06, 0.057], [0.255, 0.033, 0.034], 
		[0.261, 0.005, 0.006]
	]
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	var smooth_rings: Array = []
	for i in rings.size() - 1:
		var previous: Array = rings[maxi(0, i - 1)]
		var current: Array = rings[i]
		var following: Array = rings[i + 1]
		var after: Array = rings[mini(rings.size() - 1, i + 2)]
		for step in 10:
			var t: = float(step) / 10.0
			var sy: = lerpf(float(current[0]), float(following[0]), t)
			var sr: = maxf(0.005, _uzi_smooth(float(previous[1]), float(current[1]), float(following[1]), float(after[1]), t))
			var sz: = maxf(0.005, _uzi_smooth(float(previous[2]), float(current[2]), float(following[2]), float(after[2]), t))
			var so: = _uzi_smooth(float(previous[3]) if previous.size() > 3 else 0.0, 
				float(current[3]) if current.size() > 3 else 0.0, 
				float(following[3]) if following.size() > 3 else 0.0, 
				float(after[3]) if after.size() > 3 else 0.0, t)
			smooth_rings.append([sy, sr, sz, so])
	smooth_rings.append(rings[-1])
	for row in smooth_rings.size() - 1:
		for col in 128:
			var a0: = - PI + float(col) * TAU / 128.0
			var a1: = - PI + float(col + 1) * TAU / 128.0
			_uzi_head_vertex(st, smooth_rings[row], a0)
			_uzi_head_vertex(st, smooth_rings[row + 1], a0)
			_uzi_head_vertex(st, smooth_rings[row], a1)
			_uzi_head_vertex(st, smooth_rings[row], a1)
			_uzi_head_vertex(st, smooth_rings[row + 1], a0)
			_uzi_head_vertex(st, smooth_rings[row + 1], a1)
	st.generate_normals()
	_uzi_face = MeshInstance3D.new()
	_uzi_face.mesh = st.commit()
	_uzi_face.visibility_range_end = FAR_RANGE
	_head.add_child(_uzi_face)

func _build_sanayi_portrait() -> void :


	var ink: = _mat("portrait_ink", Color(0.12, 0.15, 0.16), "cloth")
	for sx in [-1.0, 1.0]:
		var sh: = _sh_l if sx < 0.0 else _sh_r
		var el: = _el_l if sx < 0.0 else _el_r
		for i in 5:
			_add(sh, _sph(0.012, -1, 8, 5), Vector3(sx * 0.036, -0.19 - float(i) * 0.021, 0.032), ink, Vector3.ZERO, Vector3(0.5, 0.8, 0.16), true)
		for i in 7:
			var yy: = -0.035 - float(i) * 0.028
			_add(el, _box(Vector3(0.022, 0.009, 0.003)), Vector3(sx * 0.022, yy, 0.035), ink, Vector3(0, 0, sx * (0.2 if i % 2 == 0 else -0.23)), Vector3.ONE, true)


const KNIFE_GRIP: = Vector3(-0.03, -0.038, 0.0)
const BAT_GRIP: = Vector3(-0.035, -0.034, 0.0)

func set_weapon(id: String) -> void :
	if id == weapon_id or hand_r == null:
		return
	weapon_id = id
	for c in hand_r.get_children():
		if c == _phone_prop or c == _food_prop:
			continue
		hand_r.remove_child(c)
		c.queue_free()
	muzzle = null
	var muz: = Vector3.INF
	var wm: Dictionary = WeaponModels.get_model(id)
	if not wm.is_empty():
		var mi: = MeshInstance3D.new()
		mi.mesh = wm["mesh"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 45.0
		if wm["frame"] == "gun":


			var xf: = GUN_XF
			mi.transform = xf
			if wm["muzzle"] != Vector3.INF:
				muz = xf * (wm["muzzle"] as Vector3)
				mi.set_meta("muz", wm["muzzle"])
		elif id in ["sopa", "cop"] and HandRig.available():

			mi.transform = Transform3D(Basis(Vector3.RIGHT, - PI * 0.5), BAT_GRIP)
		elif id == "bicak":

			mi.transform = Transform3D(Basis(Vector3.RIGHT, - PI * 0.5), KNIFE_GRIP)
		hand_r.add_child(mi)
	if muz != Vector3.INF:
		muzzle = Marker3D.new()
		muzzle.position = muz
		hand_r.add_child(muzzle)



func _reload_props(u: float) -> void :
	if _act != "reload" or hand_l == null or weapon_id == "":
		if _mag_prop != null and _mag_prop.visible:
			_mag_prop.visible = false
		return
	if u < 0.05:
		_mag_dropped = false
	if not _mag_dropped and u >= 0.16:
		_mag_dropped = true
		_drop_mag()
	var show: = u >= 0.3 and u < 0.6
	if show and _mag_prop == null:
		_mag_prop = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.026, 0.11 if not (weapon_id in ["tarama", "piyade", "mpt55", "bora"]) else 0.2, 0.04)
		_mag_prop.mesh = bm
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.07, 0.07, 0.08)
		m.metallic = 0.6
		m.roughness = 0.4
		_mag_prop.material_override = m
		_mag_prop.position = Vector3(0, -0.03, 0.035)
		_mag_prop.rotation = Vector3(0.3, 0, 0)
		_mag_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hand_l.add_child(_mag_prop)
	if _mag_prop != null:
		_mag_prop.visible = show

func _drop_mag() -> void :
	if hand_r == null or not is_inside_tree() or global_position.distance_to(get_viewport().get_camera_3d().global_position if get_viewport().get_camera_3d() else global_position) > 25.0:
		return
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.026, 0.11 if not (weapon_id in ["tarama", "piyade", "mpt55", "bora"]) else 0.2, 0.04)
	mi.mesh = bm
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.07, 0.07, 0.08)
	m.metallic = 0.6
	m.roughness = 0.4
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	get_tree().current_scene.add_child(mi)
	var p0: = hand_r.global_position + Vector3(0, -0.08, 0)
	mi.global_position = p0
	var floor_y: = global_position.y + 0.015
	var tw: = mi.create_tween()
	tw.tween_property(mi, "global_position", Vector3(p0.x + randf_range(-0.08, 0.08), floor_y, p0.z + randf_range(-0.08, 0.08)), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(mi, "rotation", Vector3(PI * 0.5, randf() * TAU, 0), 0.32)
	tw.tween_interval(6.0)
	tw.tween_property(m, "albedo_color:a", 0.0, 1.0)
	tw.tween_callback(mi.queue_free)

func muzzle_pos() -> Vector3:
	if muzzle != null and is_instance_valid(muzzle) and muzzle.is_inside_tree():
		return muzzle.global_position
	return global_position + Vector3(0, 1.4, 0) + global_transform.basis.z * 0.5


var food_id: = ""
var _food_prop: Node3D = null
func set_food(id: String) -> void :
	if id == food_id or hand_r == null:
		return
	food_id = id
	if _food_prop != null and is_instance_valid(_food_prop):
		_food_prop.queue_free()
	_food_prop = null
	if id != "":
		_food_prop = FoodModels.build(id)
		if _food_prop != null:
			hand_r.add_child(_food_prop)

func set_colors(p_top: Color, p_bottom: Color, p_hair: Color) -> void :
	apply_outfit({"top": p_top, "bottom": p_bottom, "hair_col": p_hair})


var drive_steer: = 0.0

const NAMAZ_DROP: = {"namaz_secde": -0.4, "namaz_oturus": -0.52, "namaz_selam_r": -0.52, "namaz_selam_l": -0.52, "namaz_dua": -0.52}


func set_in_car(on: bool) -> void :
	if _kn_l:
		_kn_l.visible = not on
	if _kn_r:
		_kn_r.visible = not on





const CLIP_FILE: = "res://assets/anim/klipler.json"
static var _clips: Dictionary = {}
static var _clips_loaded: = false
var _hip_x0: = 0.095
var _clip: Dictionary = {}
var clip_name: = ""
var _clip_t: = 0.0
var _clip_w: = 0.0
var _clip_in: = 0.2
var _clip_out: = 0.25
var _clip_speed: = 1.0
var _clip_mirror: = false
var _clip_stop: = false
var _clip_base_pos: = Vector3.ZERO
var _clip_base_yaw: = 0.0
var _clip_s: Dictionary = {}
const CLIP_J: = ["hl", "hr", "kl", "kr", "al", "ar", "torso", "head", "sl", "sr", "el", "er"]
const CLIP_SWAP: = {"hl": "hr", "hr": "hl", "kl": "kr", "kr": "kl", "al": "ar", "ar": "al", "sl": "sr", "sr": "sl", "el": "er", "er": "el"}

static func load_clips() -> void :
	if _clips_loaded:
		return
	_clips_loaded = true
	if not FileAccess.file_exists(CLIP_FILE):
		return
	var js = JSON.parse_string(FileAccess.get_file_as_string(CLIP_FILE))
	if not (js is Dictionary):
		return
	var fps: float = float(js.get("fps", 30))
	for nm in (js["clips"] as Dictionary):
		var c: Dictionary = js["clips"][nm]
		var o: = {"fps": fps, "len": int(c["len"]), "loop": bool(c.get("loop", false)), "hold": bool(c.get("hold", false)), 
			"mask": c.get("mask", []), "root_motion": false}
		for k in CLIP_J + ["pel", "root"]:
			o[k] = PackedFloat32Array(c[k])
		var r: PackedFloat32Array = o["root"]
		var pl: PackedFloat32Array = o["pel"]
		var n: int = r.size() / 4
		for i in n:
			if absf(r[i * 4 + 3]) > 0.01 or Vector2(pl[i * 3], pl[i * 3 + 2]).length() > 0.08:
				o["root_motion"] = true
				break
		_clips[nm] = o

static func has_clip(nm: String) -> bool:
	load_clips()
	return _clips.has(nm)

static func clip_frames(nm: String) -> float:
	load_clips()
	return float(_clips[nm]["len"]) if _clips.has(nm) else 0.0

static func clip_length(nm: String) -> float:
	load_clips()
	if not _clips.has(nm):
		return 0.0
	return float(_clips[nm]["len"]) / float(_clips[nm]["fps"])


func play_clip(nm: String, mirror: bool = false, speed: float = 1.0, blend_in: float = 0.22, blend_out: float = 0.3) -> bool:
	load_clips()
	if not _clips.has(nm):
		return false
	var same: = not _clip.is_empty()
	_clip = _clips[nm]
	clip_name = nm
	_clip_t = 0.0
	_clip_speed = speed
	_clip_mirror = mirror
	_clip_in = maxf(0.001, blend_in)
	_clip_out = maxf(0.001, blend_out)
	_clip_stop = false
	if not same:
		_clip_w = 0.0
	_clip_base_pos = position
	_clip_base_yaw = rotation.y
	return true

func stop_clip(blend_out: float = 0.3) -> void :
	if _clip.is_empty():
		return
	_clip_out = maxf(0.001, blend_out)
	_clip_stop = true

func clip_clear() -> void :
	_clip = {}
	clip_name = ""
	_clip_w = 0.0
	_clip_s = {}
	position = Vector3(0.0, position.y, 0.0)

func clip_playing() -> bool:
	return not _clip.is_empty()

func clip_progress() -> float:
	if _clip.is_empty():
		return 1.0
	return clampf(_clip_t * float(_clip["fps"]) / float(_clip["len"]), 0.0, 1.0)



func clip_commit() -> Dictionary:
	var out: = {"pos": global_position, "yaw": rotation.y}
	if _clip.is_empty() or _clip_s.is_empty():
		return out
	var pel: Vector3 = _clip_s["pel"]
	var flat: = Vector3(pel.x, 0.0, pel.z)
	var wp: = global_transform * flat
	wp.y = get_parent().global_position.y if get_parent() is Node3D else wp.y
	out["pos"] = Vector3(wp.x, wp.y, wp.z)
	out["yaw"] = rotation.y
	_clip = {}
	clip_name = ""
	_clip_w = 0.0
	_clip_s = {}
	position = Vector3(_clip_base_pos.x * 0.0, position.y, _clip_base_pos.z * 0.0)
	return out

func _clip_advance(delta: float) -> float:
	if _clip.is_empty():
		return 0.0
	var fps: float = _clip["fps"]
	var L: float = float(_clip["len"]) / fps
	_clip_t += delta * _clip_speed
	var ended: = false
	if _clip_t >= L:
		if _clip["loop"]:
			_clip_t = fmod(_clip_t, L)
		else:
			_clip_t = L
			ended = not _clip["hold"]
	if _clip_stop:
		_clip_w = maxf(0.0, _clip_w - delta / _clip_out)
	else:
		_clip_w = minf(1.0, _clip_w + delta / _clip_in)
		if not _clip["loop"] and not _clip["hold"] and not _clip["root_motion"]:
			var left: = L - _clip_t
			_clip_w = minf(_clip_w, clampf(left / _clip_out, 0.0, 1.0))
	if (_clip_stop and _clip_w <= 0.0) or (ended and not _clip["root_motion"] and _clip_w <= 0.001):
		_clip = {}
		clip_name = ""
		_clip_s = {}
		return 0.0
	_clip_s = _clip_sample()
	return _clip_w

func _clip_sample() -> Dictionary:
	var fps: float = _clip["fps"]
	var n: int = int(_clip["len"])
	var f: = clampf(_clip_t * fps, 0.0, float(n))
	var i0: = int(floor(f))
	var i1: = mini(i0 + 1, n)
	var a: = f - float(i0)
	var out: = {}
	for k in CLIP_J:
		var src: String = CLIP_SWAP.get(k, k) if _clip_mirror else k
		var arr: PackedFloat32Array = _clip[src]
		var v0: = Vector3(arr[i0 * 3], arr[i0 * 3 + 1], arr[i0 * 3 + 2])
		var v1: = Vector3(arr[i1 * 3], arr[i1 * 3 + 1], arr[i1 * 3 + 2])
		var v: = v0.lerp(v1, a)
		if _clip_mirror:
			v = Vector3(v.x, - v.y, - v.z)
		out[k] = v
	var pa: PackedFloat32Array = _clip["pel"]
	var pv: = Vector3(pa[i0 * 3], pa[i0 * 3 + 1], pa[i0 * 3 + 2]).lerp(Vector3(pa[i1 * 3], pa[i1 * 3 + 1], pa[i1 * 3 + 2]), a)
	var ra: PackedFloat32Array = _clip["root"]
	var rv: = Vector4(ra[i0 * 4], ra[i0 * 4 + 1], ra[i0 * 4 + 2], ra[i0 * 4 + 3]).lerp(Vector4(ra[i1 * 4], ra[i1 * 4 + 1], ra[i1 * 4 + 2], ra[i1 * 4 + 3]), a)
	if _clip_mirror:
		pv.x = - pv.x
		rv.x = - rv.x
		rv.w = - rv.w
	out["pel"] = pv
	out["root"] = rv
	return out

func _clip_has(k: String) -> bool:
	var m: Array = _clip.get("mask", [])
	if m.is_empty():
		return true
	if _clip_mirror:
		return m.has(CLIP_SWAP.get(k, k))
	return m.has(k)

func set_pose(p: String, dur: float = -1.0) -> void :
	if mp_yerel:
		MP.yerel_eylem("p", p, dur)
	pose = p
	_pose_t = dur
	if p == "phone" or _phone_prop != null:
		_show_phone(p == "phone")


var _phone_prop: MeshInstance3D = null
func _show_phone(on: bool) -> void :
	if hand_r == null:
		return
	if _phone_prop == null:
		if not on:
			return
		_phone_prop = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.075, 0.15, 0.012)
		_phone_prop.mesh = bm
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.05, 0.05, 0.06)
		m.metallic = 0.4
		m.roughness = 0.3
		m.emission_enabled = true
		m.emission = Color(0.2, 0.35, 0.6)
		m.emission_energy_multiplier = 0.4
		_phone_prop.material_override = m
		_phone_prop.position = Vector3(0, -0.06, 0.03)
		if HandRig.available():

			_phone_prop.transform = Transform3D(Basis(Vector3.UP, - PI * 0.5), Vector3(-0.022, -0.04, -0.007))
		_phone_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hand_r.add_child(_phone_prop)
	_phone_prop.visible = on


func play_action(a: String, dur: float, start_u: float = 0.0, mirror: bool = false) -> void :
	if mp_yerel:
		MP.yerel_eylem("a", a, dur, start_u, mirror)
	if not ACTIONS.has(a) and not PunchAnims.has(a) and not (weapon_id == "bicak" and KnifeAnims.has(a)):
		return
	_act = a
	_act_dur = maxf(0.05, dur)
	_act_t = start_u * _act_dur
	_act_mirror = mirror

func action() -> String:
	return _act


func play_hit(from_dir: Vector3, heavy: bool) -> void :
	if mp_yerel:
		MP.yerel_eylem("h", from_dir, heavy)
	if knocked:
		return
	var local: = global_transform.basis.inverse() * from_dir
	_hit_local = local
	_hit_ms = Time.get_ticks_msec()
	var side: = local.x
	var a: = "hit_head" if (heavy or randf() < 0.45) else "hit_body"
	if absf(side) > 0.6 and randf() < 0.5:
		a = "hit_side"
	play_action(a, 0.42 if not heavy else 0.6, 0.0, side < 0.0)

func look_at_point(p: Variant) -> void :
	_look_target = p


func _animate_face(delta: float) -> void :
	_blink_t -= delta
	if _blink_t <= 0.0:
		_blink_t = randf_range(2.0, 5.5)
		_blink = 0.14
	var closed: = knocked
	if _blink > 0.0:
		_blink -= delta
		closed = true
	for lid in _lids:
		var n3: Node3D = lid
		n3.scale.y = lerpf(n3.scale.y, 1.0 if closed else _lid_rest, minf(1.0, delta * 30.0))
	if _jaw:
		var open: = 0.0
		if _talk_t > 0.0:
			_talk_t -= delta
			open = absf(sin(Time.get_ticks_msec() * 0.019)) * 0.009 + absf(sin(Time.get_ticks_msec() * 0.031)) * 0.004
		_jaw.position.y = lerpf(_jaw.position.y, 0.056 - open, minf(1.0, delta * 20.0))


var _lid_rest: = 0.42
var _imp: MeshInstance3D = null
var _imp_on: = false
var imp_frozen: = false
static var _imp_frame: = -1
static var _imp_budget: = 0


func can_impostor() -> bool:
	return not knocked and not crouch and _act == "" and pose in ["", "talk", "phone", "point", "guard", "whistle"]



func use_impostor(on: bool) -> void :
	if on == _imp_on:
		return
	if on and _imp == null:
		var f: = Engine.get_process_frames()
		if f != _imp_frame:
			_imp_frame = f
			_imp_budget = 0
		if _imp_budget >= 6:
			return
		_imp_budget += 1
		_build_impostor()
		if _imp == null:
			return
	_imp_on = on
	for mi in _base_meshes:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).visibility_range_end = IMP_RANGE if on else FAR_RANGE
	if _imp != null:
		_imp.visible = on


func prebuild_impostor() -> void :
	if _imp == null and can_impostor():
		_build_impostor()

func _build_impostor() -> void :
	var sts: = {}
	var order: Array = []
	for mi in _base_meshes:
		if not is_instance_valid(mi) or (mi as MeshInstance3D).mesh == null:
			continue
		var xf: = Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != self:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		if n == null:
			return
		var m: Mesh = (mi as MeshInstance3D).mesh
		for si in m.get_surface_count():
			var mat: Material = m.surface_get_material(si)
			if not sts.has(mat):
				var st: = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				sts[mat] = st
				order.append(mat)
			(sts[mat] as SurfaceTool).append_from(m, si, xf)
	if order.is_empty():
		return
	var am: = ArrayMesh.new()
	for mat in order:
		(sts[mat] as SurfaceTool).commit(am)
		am.surface_set_material(am.get_surface_count() - 1, mat)
	_imp = MeshInstance3D.new()
	_imp.mesh = am
	_imp.visibility_range_begin = IMP_RANGE
	_imp.visibility_range_end = FAR_RANGE
	_imp.visibility_range_end_margin = 10.0
	_imp.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	_imp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_imp.visible = false
	add_child(_imp)


func set_shadows(on: bool) -> void :
	if on == _shadows:
		return
	_shadows = on
	for mi in _base_meshes:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func talk(dur: float) -> void :
	_talk_t = maxf(_talk_t, dur)

func set_knocked(v: bool) -> void :
	knocked = v


func set_fall_hint(from_dir: Vector3) -> void :
	_hit_local = global_transform.basis.inverse() * from_dir
	_hit_ms = Time.get_ticks_msec()




var _down_t: = -1.0
var _down_var: = 0
var _down_rng: = 0.0
var _hit_local: = Vector3(0, 0, 1)
var _hit_ms: = -100000
var _amp_s: = 0.0
var _lean: = 0.0
var _last_yaw: = 0.0

func _start_fall() -> void :
	_down_t = 0.0
	_down_rng = randf()
	_act = ""
	var recent: = Time.get_ticks_msec() - _hit_ms < 1500
	if recent and absf(_hit_local.x) > absf(_hit_local.z) * 1.2:
		_down_var = 2 if _hit_local.x > 0.0 else 3
	elif recent and _hit_local.z < -0.2:
		_down_var = 1
	elif recent:
		_down_var = 0
	else:
		var r: = randf()
		_down_var = 0 if r < 0.55 else (1 if r < 0.8 else (2 if r < 0.9 else 3))


func snap_down() -> void :
	if _down_t < 0.0:
		_start_fall()
	_down_t = 5.0

func _animate_down(delta: float) -> void :
	_down_t += delta
	var t: = _down_t
	var buckle: = clampf(t / 0.2, 0.0, 1.0)
	var fall: = clampf((t - 0.14) / 0.42, 0.0, 1.0)
	var fe: = fall * fall
	var settle: = clampf((t - 0.56) / 0.55, 0.0, 1.0)
	var bounce: = sin(settle * PI) * (1.0 - settle) * 0.16
	var ang: = PI * 0.5 * fe - bounce
	var side: = _down_var >= 2
	var rest_y: = 0.24 if side else 0.17
	var tx: = 0.0
	var tz: = 0.0
	match _down_var:
		0: tx = - ang
		1: tx = ang
		2: tz = ang
		3: tz = - ang
	var kk: = minf(1.0, delta * 24.0)
	rotation.x = lerpf(rotation.x, tx, kk)
	rotation.z = lerpf(rotation.z, tz, kk)
	position.y = lerpf(position.y, lerpf(-0.14 * buckle, rest_y, fe) + bounce * 0.3, kk)
	var r: = _down_rng

	var A: Dictionary
	var F: Dictionary
	var R: Dictionary
	match _down_var:
		0:
			A = {"hl": Vector3(-0.35, 0, 0), "hr": Vector3(-0.2, 0, 0), "kl": Vector3(0.9, 0, 0), "kr": Vector3(0.7, 0, 0), "sl": Vector3(-0.5, 0, -0.5), "sr": Vector3(-0.3, 0, 0.6), "el": Vector3(-0.8, 0, 0), "er": Vector3(-0.6, 0, 0), "torso": Vector3(-0.28, 0.1, 0), "head": Vector3(-0.45, 0, 0)}
			F = {"hl": Vector3(-0.55, 0, 0), "hr": Vector3(0.1, 0, 0), "kl": Vector3(0.5, 0, 0), "kr": Vector3(0.9, 0, 0), "sl": Vector3(-1.6, 0, -0.5), "sr": Vector3(-1.4, 0, 0.6), "el": Vector3(-0.3, 0, 0), "er": Vector3(-0.3, 0, 0), "torso": Vector3(-0.12, 0, 0), "head": Vector3(0.3, 0, 0)}
			R = {"hl": Vector3(0.0, 0, -0.12), "hr": Vector3(-0.3 * r, 0, 0.16), "kl": Vector3(0.1 + 0.6 * r, 0, 0), "kr": Vector3(0.2 + 0.5 * (1.0 - r), 0, 0), "sl": Vector3(-0.3 - r * 0.5, 0, -0.6 - r * 0.5), "sr": Vector3(-0.3, 0, 0.6 + (1.0 - r) * 0.5), "el": Vector3(-0.2 - r * 0.9, 0, 0), "er": Vector3(-0.4, 0, 0), "torso": Vector3(0, (r - 0.5) * 0.3, 0), "head": Vector3(-0.1, (r - 0.5) * 1.4, 0)}
		1:
			A = {"hl": Vector3(-0.5, 0, 0), "hr": Vector3(-0.3, 0, 0), "kl": Vector3(1.0, 0, 0), "kr": Vector3(0.8, 0, 0), "sl": Vector3(-0.6, 0, -0.4), "sr": Vector3(-0.8, 0, 0.4), "el": Vector3(-0.9, 0, 0), "er": Vector3(-0.9, 0, 0), "torso": Vector3(0.42, 0, 0), "head": Vector3(0.3, 0, 0)}
			F = {"hl": Vector3(0.2, 0, 0), "hr": Vector3(0.1, 0, 0), "kl": Vector3(0.4, 0, 0), "kr": Vector3(0.2, 0, 0), "sl": Vector3(-1.9, 0, -0.3), "sr": Vector3(-2.1, 0, 0.3), "el": Vector3(-0.7, 0, 0), "er": Vector3(-0.5, 0, 0), "torso": Vector3(0.2, 0, 0), "head": Vector3(-0.3, 0, 0)}
			R = {"hl": Vector3(0.1, 0, -0.1), "hr": Vector3(0.05, 0, 0.2), "kl": Vector3(0.15, 0, 0), "kr": Vector3(0.5 * r, 0, 0), "sl": Vector3(-2.4, 0, -0.5), "sr": Vector3(-1.9 + r * 0.6, 0, 0.7), "el": Vector3(-1.2, 0, 0), "er": Vector3(-0.9, 0, 0), "torso": Vector3(0.05, 0, 0), "head": Vector3(-0.2, 1.1 if r > 0.5 else -1.1, 0)}
		_:
			var sg: = 1.0 if _down_var == 2 else -1.0
			A = {"hl": Vector3(-0.4, 0, 0), "hr": Vector3(-0.3, 0, 0), "kl": Vector3(0.9, 0, 0), "kr": Vector3(0.8, 0, 0), "sl": Vector3(-0.5, 0, -0.6), "sr": Vector3(-0.5, 0, 0.6), "el": Vector3(-0.8, 0, 0), "er": Vector3(-0.8, 0, 0), "torso": Vector3(0.1, 0, 0.2 * sg), "head": Vector3(0, 0, 0)}
			F = {"hl": Vector3(-0.6, 0, 0), "hr": Vector3(-0.3, 0, 0), "kl": Vector3(0.6, 0, 0), "kr": Vector3(0.9, 0, 0), "sl": Vector3(-0.8, 0, -1.2), "sr": Vector3(-0.6, 0, 0.9), "el": Vector3(-0.5, 0, 0), "er": Vector3(-0.5, 0, 0), "torso": Vector3(0.15, 0, 0.1 * sg), "head": Vector3(0.1, 0, 0)}
			R = {"hl": Vector3(-0.9 + r * 0.4, 0, 0), "hr": Vector3(-0.6, 0, 0), "kl": Vector3(1.3, 0, 0), "kr": Vector3(1.0 - r * 0.4, 0, 0), "sl": Vector3(-0.9, 0, 0.1), "sr": Vector3(-0.7, 0, -0.1), "el": Vector3(-1.4, 0, 0), "er": Vector3(-1.2 + r * 0.5, 0, 0), "torso": Vector3(0.35, 0, 0), "head": Vector3(0.25, 0, 0)}
	var se: = settle * settle * (3.0 - 2.0 * settle)
	var k: = minf(1.0, delta * 18.0)
	var nodes: = {"hl": _hip_l, "hr": _hip_r, "kl": _kn_l, "kr": _kn_r, "sl": _sh_l, "sr": _sh_r, "el": _el_l, "er": _el_r, "torso": _torso, "head": _head}
	for key in nodes:
		var n: Node3D = nodes[key]
		if n == null:
			continue
		var v: Vector3 = (A[key] as Vector3).lerp(F[key], fe).lerp(R[key], se)
		n.rotation = n.rotation.lerp(v, k)

func _approach(n: Node3D, target: Vector3, k: float) -> void :
	n.rotation = n.rotation.lerp(target, k)

var bed_lift: = 0.36
var bed_head_tilt: = 0.4
var bed_head_turn: = 0.0






const HAND_PROFILES: = {
	"relax": {"f": [[0.3, 0.34, 0.22], [0.36, 0.4, 0.26], [0.42, 0.46, 0.3], [0.5, 0.52, 0.34]], "t": [0.42, 0.47, 0.22], "sp": 0.035}, 

	"fist": {"f": [[1.38, 1.55, 1.05], [1.42, 1.58, 1.05], [1.45, 1.6, 1.05], [1.5, 1.6, 1.05]], "t": [0.02, 0.1, 0.95], "sp": 0.0}, 

	"trigger": {"f": [[0.62, 0.62, 0.3], [1.12, 1.28, 0.82], [1.16, 1.3, 0.84], [1.22, 1.32, 0.86]], "t": [0.18, 0.22, 0.42], "sp": 0.0}, 

	"trigger_safe": {"f": [[0.14, 0.08, 0.04], [1.12, 1.28, 0.82], [1.16, 1.3, 0.84], [1.22, 1.32, 0.86]], "t": [0.18, 0.22, 0.42], "sp": 0.0}, 

	"support": {"f": [[0.95, 1.05, 0.62], [1.0, 1.1, 0.66], [1.04, 1.12, 0.68], [1.1, 1.15, 0.7]], "t": [0.28, 0.3, 0.3], "sp": 0.0}, 

	"handguard": {"f": [[0.82, 0.9, 0.55], [0.88, 0.95, 0.58], [0.92, 0.98, 0.6], [0.98, 1.02, 0.62]], "t": [0.34, 0.36, 0.22], "sp": 0.01}, 

	"knife": {"f": [[1.25, 1.42, 0.92], [1.32, 1.48, 0.95], [1.36, 1.5, 0.96], [1.42, 1.52, 0.98]], "t": [0.12, 0.14, 0.7], "sp": 0.0}, 

	"bat": {"f": [[0.98, 1.12, 0.78], [1.04, 1.18, 0.82], [1.1, 1.22, 0.85], [1.18, 1.26, 0.88]], "t": [0.1, 0.18, 0.78], "sp": 0.0}, 

	"eat": {"f": [[0.58, 0.62, 0.38], [0.7, 0.76, 0.46], [0.78, 0.84, 0.5], [0.86, 0.9, 0.54]], "t": [0.36, 0.2, 0.3], "sp": 0.02}, 

	"drink": {"f": [[0.98, 1.02, 0.66], [1.02, 1.06, 0.7], [1.06, 1.1, 0.72], [1.12, 1.14, 0.76]], "t": [0.2, 0.18, 0.55], "sp": 0.0}, 

	"phone": {"f": [[0.7, 0.62, 0.32], [0.82, 0.7, 0.36], [0.9, 0.76, 0.4], [0.98, 0.82, 0.44]], "t": [0.58, 0.55, 0.08], "sp": 0.0}, 

	"wheel": {"f": [[0.98, 1.08, 0.68], [1.02, 1.12, 0.7], [1.06, 1.14, 0.72], [1.12, 1.16, 0.74]], "t": [0.26, 0.3, 0.38], "sp": 0.0}, 

	"tesbih": {"f": [[0.95, 1.05, 0.62], [1.08, 1.18, 0.7], [1.12, 1.2, 0.72], [1.18, 1.22, 0.74]], "t": [0.22, 0.24, 0.55], "sp": 0.0}, 
}
const FIST_ACTS: = ["punch", "jab", "cross", "hook", "uppercut", "upper2", "haymaker", "body", "heavy", "strike", "counter", "elbow", "parry", "shove"]
const BAT_ACTS: = ["swing", "swing_back", "bat_chop", "bat_power"]
const AIM_POSES: = ["aim", "crouch_aim", "aim2", "kor_atis"]
var _hand_cur: Dictionary = {}

func _gun_held() -> bool:
	return weapon_id != "" and weapon_id != "bicak" and weapon_id != "sopa"

func hand_profile(side: String) -> String:
	var unarmed: = weapon_id == ""
	if gloves == "boks" and unarmed and food_id == "":
		return "fist"
	if side == "r":
		if _phone_prop != null and is_instance_valid(_phone_prop) and _phone_prop.visible:
			return "phone"
		if food_id != "":
			var k: = str(FoodModels.kind(food_id))
			return "drink" if k == "drink" else "eat"
		if weapon_id == "bicak":
			return "knife"
		if weapon_id == "sopa":
			return "bat"
		if _gun_held():
			return "trigger" if (pose in AIM_POSES or _act.begins_with("recoil")) else "trigger_safe"
		if pose in ["drive", "drive_tesbih", "sit_bar"]:
			return "wheel"
		if _act in FIST_ACTS or pose in ["guard", "block", "punch", "punch_l", "windup"]:
			return "fist"
		if pose in ["sit_eat"]:
			return "eat"
		if pose in ["sit_cologne", "sit_hold"]:
			return "drink"
		return "relax"

	if _tesbih != null:
		return "tesbih"
	if pose in ["drive", "drive_tesbih", "sit_bar"]:
		return "wheel"
	if _gun_held():
		if _act == "reload" or _act.begins_with("reload"):
			return "support"
		if pose == "aim2" or (pose in ["aim", "crouch_aim"] and weapon_id in ["tarama", "piyade", "mpt55", "bora", "pompali"]):
			return "handguard"
		if pose in ["aim", "crouch_aim"]:
			return "support"
		return "relax"
	if weapon_id == "sopa" and (pose == "bat_guard" or _act in BAT_ACTS):
		return "bat"
	if weapon_id == "bicak" and (pose == "knife_guard" or _act in FIST_ACTS):
		return "fist"
	if unarmed and (_act in FIST_ACTS or pose in ["guard", "block", "punch", "punch_l", "windup"]):
		return "fist"
	return "relax"

func _update_hands(delta: float) -> void :
	if not _hand_rig.is_empty():
		_update_hand_rigs(delta)
		return
	if _hand_fingers.is_empty():
		return
	_hand_t += delta
	var tes: = _tesbih != null

	var fast: = _act in FIST_ACTS or _act in BAT_ACTS
	var kk: = minf(1.0, delta * (18.0 if fast else 9.0))
	for side in ["l", "r"]:
		var fl: Array = _hand_fingers.get(side, [])
		if fl.is_empty():
			continue
		var prof: Dictionary = HAND_PROFILES[hand_profile(side)]
		if not _hand_cur.has(side):
			_hand_cur[side] = {"f": (HAND_PROFILES["relax"]["f"] as Array).duplicate(true), "t": (HAND_PROFILES["relax"]["t"] as Array).duplicate(), "sp": 0.035}
		var cur: Dictionary = _hand_cur[side]
		var cf: Array = cur["f"]
		var tf: Array = prof["f"]
		for fi in 4:
			for j in 3:
				cf[fi][j] = lerpf(float(cf[fi][j]), float(tf[fi][j]), kk)
		for j in 3:
			cur["t"][j] = lerpf(float(cur["t"][j]), float(prof["t"][j]), kk)
		cur["sp"] = lerpf(float(cur["sp"]), float(prof["sp"]), kk)
		_grip[side] = clampf(float(cf[1][0]) / 1.4, 0.0, 1.0)
		var sgn: float = -1.0 if side == "l" else 1.0
		for fi in fl.size():
			var chain: Array = fl[fi]
			var extra: = 0.0
			if tes and side == "l":

				if fi == 4:
					extra = 0.22 * sin(_hand_t * 2.4)
				elif fi == 0:
					extra = 0.16 * sin(_hand_t * 2.4 + 1.6)
			if fi < 4:
				var spread: float = (fi - 1.5) * float(cur["sp"])
				(chain[0] as Node3D).rotation = Vector3( - float(cf[fi][0]) - extra, 0, spread)
				(chain[1] as Node3D).rotation = Vector3( - float(cf[fi][1]) - extra * 0.8, 0, 0)
				(chain[2] as Node3D).rotation = Vector3( - float(cf[fi][2]) - extra * 0.5, 0, 0)
			else:
				var th: Array = cur["t"]
				(chain[0] as Node3D).rotation = Vector3(float(th[0]) + extra * 0.4, 0, sgn * float(th[1]))
				(chain[1] as Node3D).rotation = Vector3( - float(th[2]) - extra, 0, 0)
	if _tesbih != null and _tesbih.is_inside_tree():

		var hx: Vector3 = _el_l.global_basis.x
		hx.y = 0.0
		if hx.length() < 0.01:
			hx = Vector3.RIGHT
		hx = hx.normalized()
		var zz: = hx.cross(Vector3.UP).normalized()
		var sc: Vector3 = _el_l.global_basis.get_scale()
		var sway: = 0.035 * sin(_hand_t * 1.7)
		_tesbih.global_basis = (Basis(hx, Vector3.UP, zz) * Basis(Vector3.RIGHT, sway)).scaled(sc)

		var flh: Array = _hand_fingers.get("l", [])
		if flh.size() > 1 and (flh[1] as Array).size() > 1 and flh[1][1] != null:
			var tip: Node3D = flh[1][1]
			_tesbih.global_position = tip.global_position


func _update_hand_rigs(delta: float) -> void :
	_hand_t += delta
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null and global_position.distance_squared_to(cam.global_position) > 900.0:
		return
	var fast: = _act in FIST_ACTS or _act in BAT_ACTS
	var kk: = minf(1.0, delta * (18.0 if fast else 9.0))
	var tes: = _tesbih != null
	for side in ["l", "r"]:
		if not _hand_rig.has(side):
			continue
		var rig: Dictionary = _hand_rig[side]
		var prof: = hand_profile(side)
		if not HandRig.has_pose(side, prof):
			prof = "relax"
		var wig: = {}
		if tes and side == "l":

			var bi: = HandRig.bone_index("l", "bas_2")
			var ii: = HandRig.bone_index("l", "isaret_1")
			if bi >= 0:
				wig[bi] = Quaternion(Vector3.RIGHT, 0.18 * sin(_hand_t * 2.4))
			if ii >= 0:
				wig[ii] = Quaternion(Vector3.RIGHT, 0.14 * sin(_hand_t * 2.4 + 1.6))
		HandRig.blend(rig, side, prof, kk, wig)
		_grip[side] = 0.9 if prof in ["fist", "knife", "bat", "trigger", "trigger_safe", "wheel"] else 0.3
	if _tesbih != null and _tesbih.is_inside_tree() and _hand_rig.has("l"):
		var hx: Vector3 = _el_l.global_basis.x
		hx.y = 0.0
		if hx.length() < 0.01:
			hx = Vector3.RIGHT
		hx = hx.normalized()
		var zz: = hx.cross(Vector3.UP).normalized()
		var sc: Vector3 = _el_l.global_basis.get_scale()
		var sway: = 0.035 * sin(_hand_t * 1.7)
		_tesbih.global_basis = (Basis(hx, Vector3.UP, zz) * Basis(Vector3.RIGHT, sway)).scaled(sc)
		var rl: Dictionary = _hand_rig["l"]
		if int(rl.get("mid2", -1)) >= 0:
			_tesbih.global_position = HandRig.bone_world(rl, int(rl["mid2"]))







var swimming: = false
var swim_speed: = 0.0
var _swim_ph: = 0.0
var _swim_w: = 0.0
var _swim_in: = 0.0
var ext_pose: = false

static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


static func _crawl_arm(a: float, side: float) -> Array:
	var sx: = 0.0
	var sz: = 0.0
	var ex: = 0.0
	var sy: = 0.0
	if a < 0.12:

		var t: = a / 0.12
		sx = - PI + 0.05
		sz = side * lerpf(0.05, 0.1, t)
		ex = -0.08
	elif a < 0.5:

		var t: = _ease((a - 0.12) / 0.38)
		sx = lerpf( - PI + 0.05, -0.15, t)
		sz = side * (0.1 + sin(t * PI) * 0.12)
		sy = - side * sin(t * PI) * 0.45
		ex = -0.08 - sin(t * PI) * 1.35
	elif a < 0.6:

		var t: = (a - 0.5) / 0.1
		sx = lerpf(-0.15, 0.25, t)
		sz = side * lerpf(0.22, 0.45, t)
		ex = lerpf(-0.1, -0.6, t)
	else:

		var t: = _ease((a - 0.6) / 0.4)
		sx = lerpf(0.25, PI - 0.05, t)
		sz = side * (0.45 + sin(t * PI) * 0.95 - t * 0.35)
		sy = side * sin(t * PI) * 0.7
		ex = lerpf(-0.6, -0.1, t) - sin(t * PI) * 1.55
	return [Vector3(sx, sy, sz), Vector3(ex, 0, 0)]

func _animate_swim(delta: float, k: float) -> void :
	var mv: = clampf(swim_speed / 5.0, 0.0, 1.0)
	_swim_w = move_toward(_swim_w, 1.0 if swim_speed > 0.45 else 0.0, delta * 1.6)
	var w: = _ease(_swim_w)
	_swim_in = minf(1.0, _swim_in + delta * 2.5)
	var rate: = lerpf(0.75, 1.3, mv)
	_swim_ph += delta * lerpf(0.7, rate, w)
	var ar: = fposmod(_swim_ph, 1.0)
	var al: = fposmod(_swim_ph + 0.5, 1.0)



	var pitch: = lerpf(0.03 + sin(_swim_ph * TAU * 0.7) * 0.025, 1.18 + sin(_swim_ph * TAU * 2.0) * 0.045, w)
	rotation.x = lerpf(rotation.x, pitch, minf(1.0, delta * 6.0))
	var tread_y: = -0.12 + sin(_swim_ph * TAU * 0.7) * 0.04
	var prone_y: = 1.2 - 0.93 * cos(rotation.x)
	var fwd: = Vector3(sin(rotation.y), 0, cos(rotation.y))
	var p: = - fwd * (0.93 * sin(rotation.x))
	position = position.lerp(Vector3(p.x, lerpf(tread_y, prone_y, w), p.z), minf(1.0, delta * 8.0))



	var crawl_f: = fposmod(_swim_ph, 2.0) * 36.0
	var tread_f: = fposmod(_swim_ph * 0.8, 1.0) * 48.0
	var qc: = _clip_pose_q("yuzme_kulac", crawl_f)
	var qt: = _clip_pose_q("yuzme_dur", tread_f)
	var b: = minf(1.0, _swim_in)
	if not qc.is_empty() and not qt.is_empty():
		var jm: = {"sl": _sh_l, "sr": _sh_r, "el": _el_l, "er": _el_r, "hl": _hip_l, "hr": _hip_r, "kl": _kn_l, "kr": _kn_r, 
			"al": _an_l, "ar": _an_r, "torso": _torso, "head": _head}
		for jk in jm:
			if jm[jk] == null:
				continue
			var q: Quaternion = (qt[jk] as Quaternion).slerp(qc[jk], w)
			_set_rot(jm[jk], q.get_euler(), b)
		_grip["l"] = lerpf(0.35, 0.15, w)
		_grip["r"] = lerpf(0.35, 0.15, w)
		return

	var r_arm: = _crawl_arm(ar, 1.0)
	var l_arm: = _crawl_arm(al, -1.0)
	var roll: = sin((ar + 0.18) * TAU) * 0.55
	var breathe: = int(floor(_swim_ph)) % 2 == 0 and ar > 0.55 and ar < 0.95
	var head_turn: = sin(clampf((ar - 0.55) / 0.4, 0.0, 1.0) * PI) * 1.05 if breathe else 0.0
	var kick: = sin(_swim_ph * TAU * 3.0)
	var c_hl: = Vector3(-0.08 + kick * 0.26, 0, -0.03)
	var c_hr: = Vector3(-0.08 - kick * 0.26, 0, 0.03)
	var c_kl: = Vector3(0.12 + maxf(0.0, - kick) * 0.45, 0, 0)
	var c_kr: = Vector3(0.12 + maxf(0.0, kick) * 0.45, 0, 0)

	var sc: = _swim_ph * TAU * 1.3
	var t_sr: = Vector3(-0.3 + sin(sc) * 0.12, sin(sc) * 0.5, 1.12)
	var t_sl: = Vector3(-0.3 + sin(sc) * 0.12, - sin(sc) * 0.5, -1.12)
	var t_e: = Vector3(-0.5, 0, 0)
	var eb: = _swim_ph * TAU * 1.1
	var t_hl: = Vector3(-0.45 + sin(eb) * 0.22, 0.3 * cos(eb), -0.22)
	var t_hr: = Vector3(-0.45 - sin(eb) * 0.22, -0.3 * cos(eb), 0.22)
	var t_kl: = Vector3(0.95 + cos(eb) * 0.3, 0, 0)
	var t_kr: = Vector3(0.95 - cos(eb) * 0.3, 0, 0)

	_set_rot(_sh_r, Vector3(lerp_angle(t_sr.x, r_arm[0].x, w), lerpf(t_sr.y, r_arm[0].y, w), lerpf(t_sr.z, r_arm[0].z, w)), b)
	_set_rot(_sh_l, Vector3(lerp_angle(t_sl.x, l_arm[0].x, w), lerpf(t_sl.y, l_arm[0].y, w), lerpf(t_sl.z, l_arm[0].z, w)), b)
	_set_rot(_el_r, t_e.lerp(r_arm[1], w), b)
	_set_rot(_el_l, t_e.lerp(l_arm[1], w), b)
	_set_rot(_hip_l, t_hl.lerp(c_hl, w), b)
	_set_rot(_hip_r, t_hr.lerp(c_hr, w), b)
	_set_rot(_kn_l, t_kl.lerp(c_kl, w), b)
	_set_rot(_kn_r, t_kr.lerp(c_kr, w), b)
	if _torso:
		_set_rot(_torso, Vector3(lerpf(0.05, -0.04, w), roll * w, 0.0), b)
	if _head:

		_set_rot(_head, Vector3(lerpf(-0.05, -0.35, w), head_turn * w, 0.0), b)
	_grip["l"] = lerpf(0.35, 0.15, w)
	_grip["r"] = lerpf(0.35, 0.15, w)


func _clip_pose_q(nm: String, f: float) -> Dictionary:
	load_clips()
	if not _clips.has(nm):
		return {}
	var c: Dictionary = _clips[nm]
	var n: int = int(c["len"])
	var i0: = int(floor(f)) % n
	var i1: = (i0 + 1) % n if c["loop"] else mini(i0 + 1, n)
	var a: float = f - floor(f)
	var out: = {}
	for k in CLIP_J:
		var arr: PackedFloat32Array = c[k]
		var q0: = Quaternion.from_euler(Vector3(arr[i0 * 3], arr[i0 * 3 + 1], arr[i0 * 3 + 2]))
		var q1: = Quaternion.from_euler(Vector3(arr[i1 * 3], arr[i1 * 3 + 1], arr[i1 * 3 + 2]))
		out[k] = q0.slerp(q1, a)
	return out

func _set_rot(n: Node3D, r: Vector3, b: float) -> void :
	if n == null:
		return
	if b >= 1.0:
		n.rotation = r
	else:
		n.rotation = Vector3(lerp_angle(n.rotation.x, r.x, b), lerp_angle(n.rotation.y, r.y, b), lerp_angle(n.rotation.z, r.z, b))




func pose_from_clip(nm: String, f: float, b: float = 1.0) -> Vector3:
	var q: = _clip_pose_q(nm, f)
	if q.is_empty():
		return Vector3.ZERO
	var jm: = {"sl": _sh_l, "sr": _sh_r, "el": _el_l, "er": _el_r, "hl": _hip_l, "hr": _hip_r, "kl": _kn_l, "kr": _kn_r, 
		"al": _an_l, "ar": _an_r, "torso": _torso, "head": _head}
	for jk in jm:
		var n: Node3D = jm[jk]
		if n == null:
			continue
		var cur: = Quaternion.from_euler(n.rotation)
		n.rotation = cur.slerp(q[jk], clampf(b, 0.0, 1.0)).get_euler()
	var c: Dictionary = _clips[nm]
	var r: PackedFloat32Array = c["root"]
	var n_: int = r.size() / 4
	var ff: = clampf(f, 0.0, float(n_ - 1))
	var i0: = int(floor(ff))
	var i1: = mini(i0 + 1, n_ - 1)
	var a: float = ff - float(i0)
	return Vector3(r[i0 * 4], r[i0 * 4 + 1], r[i0 * 4 + 2]).lerp(Vector3(r[i1 * 4], r[i1 * 4 + 1], r[i1 * 4 + 2]), a)

func apply_pose(d: Dictionary) -> void :
	var map: = {"sl": _sh_l, "sr": _sh_r, "el": _el_l, "er": _el_r, "hl": _hip_l, "hr": _hip_r, "kl": _kn_l, "kr": _kn_r, "torso": _torso, "head": _head}
	for key in map:
		if d.has(key) and map[key] != null:
			(map[key] as Node3D).rotation = d[key]
	if d.has("rx"):
		rotation.x = d["rx"]
	if d.has("py"):
		position = Vector3(0, d["py"], 0)
	if d.has("grip"):
		_grip["l"] = d["grip"]
		_grip["r"] = d["grip"]

func animate(speed: float, delta: float, airborne: bool = false) -> void :
	if _hip_l == null:
		return
	if _pose_t > 0.0:
		_pose_t -= delta
		if _pose_t <= 0.0:
			pose = ""
	var k: = minf(1.0, delta * 14.0)
	_animate_face(delta)
	_update_hands(delta)
	if ext_pose:
		return
	if swimming:
		_animate_swim(delta, k)
		return
	_swim_in = 0.0
	if pose == "bed":

		rotation.x = lerpf(rotation.x, - PI * 0.5, minf(1.0, delta * 7.0))
		position.y = lerpf(position.y, bed_lift, minf(1.0, delta * 7.0))
		_approach(_sh_l, Vector3(0.05, 0, -0.12), k)
		_approach(_sh_r, Vector3(0.05, 0, 0.12), k)
		_approach(_kn_l, Vector3.ZERO, k)
		_approach(_kn_r, Vector3.ZERO, k)
		if _hip_l:
			_approach(_hip_l, Vector3.ZERO, k)
			_approach(_hip_r, Vector3.ZERO, k)
		if _head:
			_head.rotation.x = lerpf(_head.rotation.x, bed_head_tilt, k)
			_head.rotation.y = lerpf(_head.rotation.y, bed_head_turn, k)
		var bw: = _clip_advance(delta)
		if bw > 0.0:
			var bj: = {"sl": _sh_l, "sr": _sh_r, "el": _el_l, "er": _el_r, "head": _head}
			for jk in bj:
				if _clip_has(jk) and bj[jk] != null:
					var jn: Node3D = bj[jk]
					var tv: Vector3 = _clip_s[jk]
					if jk == "head":
						tv = Vector3(bed_head_tilt + tv.x, bed_head_turn + tv.y, tv.z)
					jn.rotation = jn.rotation.lerp(tv, bw)
		return
	if knocked or pose == "down":
		if _down_t < 0.0:
			_start_fall()
		_animate_down(delta)
		return
	if _down_t >= 0.0:

		_down_t = -1.0
		play_action("getup_back" if _down_var == 0 else "getup", 0.9 if _down_var == 0 else 0.75)
	rotation.x = lerpf(rotation.x, 0.0, minf(1.0, delta * 6.0))
	rotation.z = lerpf(rotation.z, 0.0, minf(1.0, delta * 6.0))


	var hs: float = scale.y
	var seat: float = (0.46 - 0.93 * hs) if pose in ["sit", "sit_hold", "sit_bar", "sit_eat", "sit_cologne", "ride_tesbih", "drive_tesbih", "drive", "ride", "atli"] else float(NAMAZ_DROP.get(pose, 0.0)) * hs if pose.begins_with("namaz_") else (-0.52 * hs if crouch and cover_crouch else (-0.3 * hs if crouch else ((0.31 - 0.93 * hs) if pose == "floor" else 0.0)))
	if _act == "getup":

		var gu: = clampf(_act_t / _act_dur, 0.0, 1.0)
		seat = -0.5 * hs * (1.0 - gu * gu)
		_seat_drop = seat
		position.y = lerpf(position.y, seat, minf(1.0, delta * 14.0))
	_seat_drop = lerpf(_seat_drop, seat, k)
	position.y = lerpf(position.y, _seat_drop, minf(1.0, delta * 6.0))
	if _look_target != null and _head:
		var to: Vector3 = _look_target - global_position
		var ang: = wrapf(atan2(to.x, to.z) - global_rotation.y, - PI, PI)
		_head.rotation.y = lerpf(_head.rotation.y, clampf(ang, -1.1, 1.1), minf(1.0, delta * 6.0))
	elif _head:

		_glance_t -= delta
		if _glance_t <= 0.0:
			_glance_t = randf_range(2.5, 7.0)
			_glance = Vector2(randf_range(-0.7, 0.7), randf_range(-0.12, 0.1)) if randf() < 0.6 else Vector2.ZERO
		var g: = _glance if speed < 2.5 else Vector2(_glance.x * 0.3, 0.0)
		_head.rotation.y = lerpf(_head.rotation.y, g.x, minf(1.0, delta * 2.5))
		_head.rotation.x = lerpf(_head.rotation.x, g.y, minf(1.0, delta * 2.5))



	var run: = clampf((speed - 3.5) / 3.0, 0.0, 1.0)

	var stride: = lerpf(clampf(0.75 + 0.4 * speed, 0.9, 1.7), 2.6, run)
	var leg_len: = 0.9 * hs
	var amp_t: = asin(clampf(stride * 0.25 / maxf(leg_len, 0.3), 0.0, 0.85)) * clampf(speed / 0.9, 0.0, 1.0)
	_amp_s = lerpf(_amp_s, amp_t, minf(1.0, delta * 9.0))
	var amp: = _amp_s
	_phase += delta * ((speed / stride) * TAU if speed > 0.35 else 3.0)
	var s: = sin(_phase) * amp
	var c: = cos(_phase) * amp
	var sway: = sin(_phase) * amp * 0.06

	var hl: = Vector3(s * (1.0 + run * 0.25) - run * 0.1, 0, sway)
	var hr: = Vector3( - s * (1.0 + run * 0.25) - run * 0.1, 0, sway)
	var lift: = 1.3 + run * 0.7
	var kl: = Vector3(maxf(0.0, s) * lift + maxf(0.0, - c) * 0.5 + 0.04, 0, 0)
	var kr: = Vector3(maxf(0.0, - s) * lift + maxf(0.0, c) * 0.5 + 0.04, 0, 0)
	var sw: = 0.85 * (1.0 + run * 0.35)
	var sl: = Vector3( - s * sw, 0, -0.07 - run * 0.06)
	var sr: = Vector3(s * sw, 0, 0.07 + run * 0.06)
	var eb: = -0.18 - amp * 0.45 - run * 0.95
	var el: = Vector3(eb - maxf(0.0, s) * 0.55, 0, 0)
	var er: = Vector3(eb - maxf(0.0, - s) * 0.55, 0, 0)
	var yr: = wrapf(rotation.y - _last_yaw, - PI, PI) / maxf(delta, 0.001)
	_last_yaw = rotation.y
	_lean = lerpf(_lean, clampf( - yr * 0.03 * (amp / 0.7), -0.16, 0.16), minf(1.0, delta * 6.0))
	var torso: = Vector3(_base_hunch + amp * 0.06 + run * 0.2, s * 0.16, - sway * 0.6 + _lean)

	if amp < 0.02 and pose in ["", "talk"] and not crouch:
		_idle_t += delta
		var shift: = sin(_idle_t * 0.32)
		hl.z = shift * 0.035
		hr.z = shift * 0.035
		kl.x += maxf(0.0, shift) * 0.14
		kr.x += maxf(0.0, - shift) * 0.14
		torso.z -= shift * 0.03
		var isway: = sin(_idle_t * 0.9) * 0.03
		sl.x += isway
		sr.x -= isway
	else:
		_idle_t = 0.0
	if airborne:
		hl = Vector3(-0.6, 0, 0);hr = Vector3(0.25, 0, 0)
		kl = Vector3(0.9, 0, 0);kr = Vector3(0.4, 0, 0)
		sl = Vector3(-1.2, 0, -0.3);sr = Vector3(-1.2, 0, 0.3)
	if crouch and pose in ["", "talk"]:
		hl = Vector3(-0.85 + s * 0.6, 0, 0);hr = Vector3(-0.85 - s * 0.6, 0, 0)
		kl = Vector3(1.55 + maxf(0.0, s) * 0.4, 0, 0);kr = Vector3(1.55 + maxf(0.0, - s) * 0.4, 0, 0)
		torso = Vector3(0.38, 0, 0)
		sl = Vector3(-0.5, 0, -0.15);sr = Vector3(-0.5, 0, 0.15)
		el = Vector3(-1.1, 0, 0);er = Vector3(-1.1, 0, 0)
	if crouch and cover_crouch:

		hl = Vector3(-1.18, 0.06, -0.1);hr = Vector3(-1.08, -0.08, 0.1)
		kl = Vector3(2.15, 0, 0);kr = Vector3(2.0, 0, 0)
		torso = Vector3(0.48, 0.08, 0)
		sl = Vector3(-0.95, 0, -0.15);sr = Vector3(-0.8, 0, 0.12)
		el = Vector3(-1.65, 0, 0);er = Vector3(-1.5, 0, 0)
	match pose:
		"stab":
			sr = Vector3(-1.45, 0, -0.05);er = Vector3(-0.35, 0, 0)
			sl = Vector3(-0.9, 0, -0.3);el = Vector3(-1.7, 0, 0)
			torso = Vector3(0.22, -0.3, 0)
			hl = Vector3(-0.35, 0, 0);kl = Vector3(0.35, 0, 0)
		"swing_up":
			sr = Vector3(-2.6, 0, 0.6);er = Vector3(-1.0, 0, 0)
			sl = Vector3(-2.2, 0, -0.2);el = Vector3(-1.4, 0, 0)
			torso = Vector3(-0.05, 0.6, 0)
		"swing":
			sr = Vector3(-1.4, 0, -0.9);er = Vector3(-0.2, 0, 0)
			sl = Vector3(-1.2, 0, -0.6);el = Vector3(-0.6, 0, 0)
			torso = Vector3(0.15, -0.7, 0)
		"aim":

			sr = Vector3(-1.52, 0, -0.08);er = Vector3(-0.04, 0, 0)
			sl = Vector3(-1.44, 0, 0.42);el = Vector3(-0.42, 0, 0)
			torso = Vector3(0.09, 0.14, 0)
			if amp < 0.05 and not (crouch and cover_crouch):
				hl = Vector3(-0.16, 0, 0);hr = Vector3(0.12, 0, 0)
				kl = Vector3(0.2, 0, 0);kr = Vector3(0.16, 0, 0)
		"kor_atis":

			sr = Vector3(-2.55, 0, -0.05);er = Vector3(-0.35, 0, 0)
			sl = Vector3(-0.7, 0, 0.25);el = Vector3(-1.3, 0, 0)
			torso = Vector3(0.42, 0.12, 0)
		"crouch_aim":

			hl = Vector3(-1.2, 0.05, -0.06);hr = Vector3(-0.35, -0.05, 0.06)
			kl = Vector3(1.55, 0, 0);kr = Vector3(1.95, 0, 0)
			torso = Vector3(0.2, 0.16, 0)
			sr = Vector3(-1.5, 0, -0.08);er = Vector3(-0.05, 0, 0)
			sl = Vector3(-1.42, 0, 0.42);el = Vector3(-0.42, 0, 0)
		"aim2":


			sr = Vector3(-1.0, 0, 0.45);er = Vector3(-0.57, 0, 0)
			sl = Vector3(-1.42, 0, 0.42);el = Vector3(-0.3, 0, 0)
			torso = Vector3(0.08, 0.3, 0)
			if amp < 0.05:
				hl = Vector3(-0.14, 0, 0);hr = Vector3(0.14, 0, 0)
				kl = Vector3(0.22, 0, 0);kr = Vector3(0.12, 0, 0)
		"whistle":
			sr = Vector3(-0.9, 0, 0.2);er = Vector3(-2.6, 0, 0)
		"windup":
			sr = Vector3(-0.9, 0, 0.5);er = Vector3(-2.2, 0, 0)
			sl = Vector3(-1.1, 0, -0.2);el = Vector3(-1.9, 0, 0)
			torso = Vector3(0.05, 0.45, 0)
			kl = Vector3(0.25, 0, 0);kr = Vector3(0.25, 0, 0)
		"punch":
			sr = Vector3(-1.55, 0, -0.1);er = Vector3(-0.1, 0, 0)
			sl = Vector3(-1.1, 0, -0.2);el = Vector3(-1.9, 0, 0)
			torso = Vector3(0.15, -0.35, 0)
			hl = Vector3(-0.3, 0, 0);kl = Vector3(0.3, 0, 0)
		"punch_l":
			sl = Vector3(-1.55, 0, 0.1);el = Vector3(-0.1, 0, 0)
			sr = Vector3(-1.1, 0, 0.2);er = Vector3(-1.9, 0, 0)
			torso = Vector3(0.15, 0.35, 0)
			hr = Vector3(-0.3, 0, 0);kr = Vector3(0.3, 0, 0)
		"block":


			sl = Vector3(-1.2, 0.7, -0.1);el = Vector3(-2.1, 0, 0)
			sr = Vector3(-1.2, -0.7, 0.1);er = Vector3(-2.1, 0, 0)
			torso = Vector3(0.2, 0.16, 0)
			hl = Vector3(-0.2, 0, 0);hr = Vector3(0.14, 0, 0)
			kl = Vector3(0.42, 0, 0);kr = Vector3(0.36, 0, 0)
		"guard":

			var bnc: = sin(Time.get_ticks_msec() * 0.0072 + _bob_seed)


			sl = Vector3(-0.95, 0.4, 0.0);el = Vector3(-1.8, 0, 0)
			sr = Vector3(-0.6, -0.5, 0.0);er = Vector3(-2.35, 0, 0)
			torso = Vector3(0.12, 0.26, 0)
			if amp < 0.05:
				hl = Vector3(-0.28, 0, 0);hr = Vector3(0.18, 0, 0)
				kl = Vector3(0.36 + bnc * 0.05, 0, 0);kr = Vector3(0.32 + bnc * 0.05, 0, 0)
			else:
				kl.x += 0.15;kr.x += 0.15
		"bat_guard":

			var bnb: = sin(Time.get_ticks_msec() * 0.006 + _bob_seed)
			sr = Vector3(-2.15, 0, 0.55);er = Vector3(-1.6, 0, 0)
			sl = Vector3(-1.9, 0, -0.25);el = Vector3(-1.6, 0, 0)
			torso = Vector3(0.06, 0.38, 0)
			if amp < 0.05:
				hl = Vector3(-0.25, 0, 0);hr = Vector3(0.2, 0, 0)
				kl = Vector3(0.34 + bnb * 0.04, 0, 0);kr = Vector3(0.36 + bnb * 0.04, 0, 0)
			else:
				kl.x += 0.12;kr.x += 0.12
		"knife_guard":
			var bnk: = sin(Time.get_ticks_msec() * 0.0065 + _bob_seed)
			sr = Vector3(-1.0, 0, 0.15);er = Vector3(-1.35, 0, 0)
			sl = Vector3(-0.95, 0.35, 0.0);el = Vector3(-1.75, 0, 0)
			torso = Vector3(0.16, 0.28, 0)
			var kg: Dictionary = KnifeAnims.guard()
			if not kg.is_empty():
				sr = kg["sr"];er = kg["er"];sl = kg["sl"];el = kg["el"];torso = kg["torso"]
			if amp < 0.05:
				hl = Vector3(-0.3, 0, 0);hr = Vector3(0.2, 0, 0)
				kl = Vector3(0.45 + bnk * 0.04, 0, 0);kr = Vector3(0.4 + bnk * 0.04, 0, 0)
				if not kg.is_empty():
					hl = kg["hl"];hr = kg["hr"];kl = kg["kl"] + Vector3(bnk * 0.04, 0, 0);kr = kg["kr"] + Vector3(bnk * 0.04, 0, 0)
			else:
				kl.x += 0.18;kr.x += 0.18
		"stagger":
			torso = Vector3(-0.38, 0.2, 0)
			sl = Vector3(0.4, 0, -0.5);sr = Vector3(0.4, 0, 0.5)
			kl = Vector3(0.35, 0, 0)
		"phone":
			sr = Vector3(-0.6, 0, 0.25);er = Vector3(-2.5, 0, 0)
		"cup":

			sr = Vector3(-0.42, 0, 0.16);er = Vector3(-1.5, 0, 0)
		"talk":
			var g: = sin(Time.get_ticks_msec() * 0.006)
			sr = Vector3(-0.5 - g * 0.25, 0, 0.15);er = Vector3(-1.2 + g * 0.3, 0, 0)
		"point":
			sr = Vector3(-1.45, 0, 0.0);er = Vector3(0, 0, 0)
		"cower":
			torso = Vector3(0.5, 0, 0)
			sl = Vector3(-2.0, 0, 0.3);el = Vector3(-1.8, 0, 0)
			sr = Vector3(-2.0, 0, -0.3);er = Vector3(-1.8, 0, 0)
			hl = Vector3(-0.4, 0, 0);hr = Vector3(-0.4, 0, 0)
			kl = Vector3(0.8, 0, 0);kr = Vector3(0.8, 0, 0)
		"sit":
			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			sl = Vector3(-0.35, 0, -0.05);sr = Vector3(-0.35, 0, 0.05)
			el = Vector3(-0.9, 0, 0);er = Vector3(-0.9, 0, 0)
			torso = Vector3(-0.05, 0, 0)
		"hands_up":
			sl = Vector3(-2.9, 0, -0.2);sr = Vector3(-2.9, 0, 0.2)
			el = Vector3(-0.2, 0, 0);er = Vector3(-0.2, 0, 0)
		"cook":

			var w: = sin(Time.get_ticks_msec() * 0.004)
			sl = Vector3(-0.75 - w * 0.08, 0, -0.1);el = Vector3(-1.05, 0, 0)
			sr = Vector3(-0.8 + w * 0.12, 0, 0.1);er = Vector3(-1.0 - w * 0.15, 0, 0)
			torso = Vector3(0.18, 0, 0)
		"drive":

			hl = Vector3(-1.42, 0, -0.04);hr = Vector3(-1.42, 0, 0.04)
			kl = Vector3(0.9, 0, 0);kr = Vector3(0.95, 0, 0)
			var st: = clampf(drive_steer, -1.0, 1.0) * 0.32
			sl = Vector3(-1.2 - st, 0, 0.2);el = Vector3(-0.55 + absf(st) * 0.3, 0, 0)
			sr = Vector3(-1.2 + st, 0, -0.2);er = Vector3(-0.55 + absf(st) * 0.3, 0, 0)
			torso = Vector3(-0.08, 0, 0)
		"atli":

			hl = Vector3(-1.05, 0, -0.42);hr = Vector3(-1.05, 0, 0.42)
			kl = Vector3(0.75, 0, 0);kr = Vector3(0.75, 0, 0)
			sl = Vector3(-1.05, 0, 0.18);sr = Vector3(-1.05, 0, -0.18)
			el = Vector3(-1.02, 0, 0);er = Vector3(-1.02, 0, 0)
			torso = Vector3(0.06, 0, 0)
		"ride":

			hl = Vector3(-1.45, 0, -0.05);hr = Vector3(-1.45, 0, 0.05)
			kl = Vector3(0.95, 0, 0);kr = Vector3(0.9, 0, 0)
			sl = Vector3(-0.42, 0, -0.04);sr = Vector3(-0.42, 0, 0.04)
			el = Vector3(-0.75, 0, 0);er = Vector3(-0.75, 0, 0)
			torso = Vector3(-0.1, 0, 0)
		"drive_tesbih":

			hl = Vector3(-1.42, 0, -0.04);hr = Vector3(-1.42, 0, 0.04)
			kl = Vector3(0.9, 0, 0);kr = Vector3(0.95, 0, 0)
			sl = Vector3(-0.8, 0, -0.2);el = Vector3(-1.8, 0, 0)
			sr = Vector3(-1.2, 0, -0.2);er = Vector3(-0.55, 0, 0)
			torso = Vector3(-0.08, 0, 0)
		"reach":

			sr = Vector3(-0.95, 0, -0.18);er = Vector3(-0.55, 0, 0)
			torso = Vector3(0.12, 0, 0)
		"ride_tesbih":

			hl = Vector3(-1.45, 0, -0.05);hr = Vector3(-1.45, 0, 0.05)
			kl = Vector3(0.95, 0, 0);kr = Vector3(0.9, 0, 0)
			sl = Vector3(-0.85, 0, -0.18);el = Vector3(-1.75, 0, 0)
			sr = Vector3(-0.42, 0, -0.04);er = Vector3(-0.75, 0, 0)
			torso = Vector3(-0.1, 0, 0)
		"sit_eat":

			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			var ea: = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0021)
			sl = Vector3(-0.5, 0, 0.1);el = Vector3(-1.45, 0, 0)
			sr = Vector3(-1.1 - ea * 0.5, 0, -0.1);er = Vector3(-1.6 - ea * 0.5, 0, 0)
			torso = Vector3(0.1, 0, 0)
		"sit_cologne":

			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			var cp: = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0017)
			sl = Vector3(-0.75, 0, 0.2);el = Vector3(-1.35, 0, 0)
			sr = Vector3(-0.8 - cp * 0.35, 0, -0.18);er = Vector3(-1.4 - cp * 0.3, 0, 0)
			torso = Vector3(0.06, 0, 0)
		"sit_bar":

			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			sl = Vector3(-0.55, 0, -0.12);sr = Vector3(-0.55, 0, 0.12)
			el = Vector3(-1.02, 0, 0);er = Vector3(-1.02, 0, 0)
			torso = Vector3(0.1, 0, 0)
		"sit_hold":

			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			sl = Vector3(-0.55, 0, 0.12);sr = Vector3(-0.55, 0, -0.12)
			el = Vector3(-1.5, 0, 0);er = Vector3(-1.5, 0, 0)
			torso = Vector3(0.08, 0, 0)

		"namaz_tekbir":
			sl = Vector3(-0.45, 0, 0.12);sr = Vector3(-0.45, 0, -0.12)
			el = Vector3(-2.45, 0, 0);er = Vector3(-2.45, 0, 0)
		"namaz_kiyam":

			sl = Vector3(0.12, 0.85, 0.06);sr = Vector3(0.1, -0.95, -0.06)
			el = Vector3(-1.55, 0, 0);er = Vector3(-1.6, 0, 0)
		"namaz_ruku":
			torso = Vector3(1.42, 0, 0)
			hl = Vector3(0.12, 0, 0);hr = Vector3(0.12, 0, 0)
			sl = Vector3(-1.08, 0, 0.1);sr = Vector3(-1.08, 0, -0.1)
			el = Vector3(-0.08, 0, 0);er = Vector3(-0.08, 0, 0)
		"namaz_kavme":
			sl = Vector3(0.0, 0, 0.04);sr = Vector3(0.0, 0, -0.04)
		"namaz_secde":
			torso = Vector3(2.25, 0, 0)
			hl = Vector3(-0.22, 0, -0.06);hr = Vector3(-0.22, 0, 0.06)
			kl = Vector3(1.8, 0, 0);kr = Vector3(1.8, 0, 0)
			sl = Vector3(-2.55, 0, 0.18);sr = Vector3(-2.55, 0, -0.18)
			el = Vector3(-0.55, 0, 0);er = Vector3(-0.55, 0, 0)
		"namaz_oturus", "namaz_selam_r", "namaz_selam_l":
			hl = Vector3(-0.85, 0, -0.04);hr = Vector3(-0.85, 0, 0.04)
			kl = Vector3(2.42, 0, 0);kr = Vector3(2.42, 0, 0)
			sl = Vector3(-0.62, 0, 0.05);sr = Vector3(-0.62, 0, -0.05)
			el = Vector3(-0.55, 0, 0);er = Vector3(-0.55, 0, 0)
		"namaz_dua":
			hl = Vector3(-0.85, 0, -0.04);hr = Vector3(-0.85, 0, 0.04)
			kl = Vector3(2.42, 0, 0);kr = Vector3(2.42, 0, 0)
			sl = Vector3(-0.95, 0, 0.12);sr = Vector3(-0.95, 0, -0.12)
			el = Vector3(-1.05, 0, 0);er = Vector3(-1.05, 0, 0)
		"floor":

			hl = Vector3(-1.45, 0, -0.5);hr = Vector3(-1.45, 0, 0.5)
			kl = Vector3(2.2, 0, 0);kr = Vector3(2.2, 0, 0)
			sl = Vector3(-0.6, 0, 0.1);sr = Vector3(-0.6, 0, -0.1)
			el = Vector3(-1.2, 0, 0);er = Vector3(-1.2, 0, 0)
			torso = Vector3(0.2, 0, 0)


	if pose == "" and not airborne and not (crouch and cover_crouch):
		if weapon_id in ["pompali", "tarama", "piyade", "mpt55", "bora"]:


			sr = Vector3(-0.38 + s * 0.05, 0, 0.16);er = Vector3(-1.02, 0, 0)
			sl = Vector3(-0.9 + s * 0.05, 0, 0.45);el = Vector3(-0.9, 0, 0)
			torso.y += 0.12
		elif weapon_id in ["tabanca", "altipatlar"]:
			sr = Vector3(s * 0.3 - 0.1, 0, 0.1);er = Vector3(-0.3 - amp * 0.3, 0, 0)
		elif weapon_id == "sopa":
			sr = Vector3(s * 0.35 - 0.1, 0, 0.14);er = Vector3(-0.55, 0, 0)
		elif weapon_id == "bicak":
			sr = Vector3(s * 0.4 - 0.05, 0, 0.1);er = Vector3(-0.7, 0, 0)
		elif food_id != "":
			sr = Vector3(-0.38 + s * 0.08, 0, 0.12);er = Vector3(-1.3, 0, 0)
	if pose in ["aim", "aim2"]:
		sr.x -= aim_pitch
		sl.x -= aim_pitch

	_peek_s = lerpf(_peek_s, peek_lean, minf(1.0, delta * 9.0))
	if absf(_peek_s) > 0.01:
		torso.z -= _peek_s * 0.5
		torso.y += _peek_s * 0.12
		hl.z += _peek_s * 0.1
		hr.z += _peek_s * 0.1
	var lunge: = 0.0
	var act_drop: = 0.0
	var head_rx: = 0.0
	var head_ry: = 0.0
	if _act != "":
		_act_t += delta
		var u: = _act_t / _act_dur
		if u >= 1.0:
			_act = ""
		else:
			var j: = {"sl": sl, "sr": sr, "el": el, "er": er, "hl": hl, "hr": hr, "kl": kl, "kr": kr, "torso": torso, 
				"lunge": 0.0, "head": Vector3.ZERO, "drop": 0.0}
			var r: = _sample_action(_act, u, j)
			sl = r["sl"];sr = r["sr"];el = r["el"];er = r["er"]
			hl = r["hl"];hr = r["hr"];kl = r["kl"];kr = r["kr"];torso = r["torso"]
			lunge = r["lunge"]
			act_drop = float(r["drop"])
			head_rx = (r["head"] as Vector3).x
			head_ry = (r["head"] as Vector3).y
			k = minf(1.0, delta * (48.0 if _act in MELEE_ACTS or _act in ADDITIVE_ACTS else 30.0))
			_reload_props(u)
	_torso.position.z = lerpf(_torso.position.z, lunge, minf(1.0, delta * 22.0))
	_drop = lerpf(_drop, act_drop, minf(1.0, delta * 18.0))
	if _pel:
		_pel.position.y = 0.95 - _drop
	_hip_l.position.y = 0.93 - _drop
	_hip_r.position.y = 0.93 - _drop

	if _pel:
		_pel.position.z = _torso.position.z
	_hip_l.position.z = _torso.position.z
	_hip_r.position.z = _torso.position.z
	if _head and pose in ["namaz_selam_r", "namaz_selam_l", "namaz_secde", "namaz_ruku", "namaz_kiyam"]:
		var hy: = 1.15 if pose == "namaz_selam_r" else (-1.15 if pose == "namaz_selam_l" else 0.0)
		var hx: = 0.25 if pose in ["namaz_kiyam"] else (-0.35 if pose == "namaz_secde" else 0.0)
		_head.rotation.y = lerpf(_head.rotation.y, hy, minf(1.0, delta * 6.0))
		_head.rotation.x = lerpf(_head.rotation.x, hx, minf(1.0, delta * 6.0))
	if _head and (_act != "" and (head_rx != 0.0 or head_ry != 0.0)):
		_head.rotation.x = lerpf(_head.rotation.x, head_rx, minf(1.0, delta * 30.0))
		_head.rotation.y = lerpf(_head.rotation.y, head_ry, minf(1.0, delta * 30.0))
	var cw: = _clip_advance(delta)
	if cw > 0.0:
		var cs: = _clip_s
		if _clip_has("hl"): hl = hl.lerp(cs["hl"], cw)
		if _clip_has("hr"): hr = hr.lerp(cs["hr"], cw)
		if _clip_has("kl"): kl = kl.lerp(cs["kl"], cw)
		if _clip_has("kr"): kr = kr.lerp(cs["kr"], cw)
		if _clip_has("sl"): sl = sl.lerp(cs["sl"], cw)
		if _clip_has("sr"): sr = sr.lerp(cs["sr"], cw)
		if _clip_has("el"): el = el.lerp(cs["el"], cw)
		if _clip_has("er"): er = er.lerp(cs["er"], cw)
		if _clip_has("torso"): torso = torso.lerp(cs["torso"], cw)
		if _head and _clip_has("head"):
			_head.rotation = _head.rotation.lerp(cs["head"], cw)
		k = lerpf(k, 1.0, cw)
	_approach(_hip_l, hl, k)
	_approach(_hip_r, hr, k)
	_approach(_kn_l, kl, k)
	_approach(_kn_r, kr, k)
	_approach(_sh_l, sl, k)
	_approach(_sh_r, sr, k)
	_approach(_el_l, el, k)
	_approach(_el_r, er, k)
	_approach(_torso, torso, k)
	if _coat_hem and is_instance_valid(_coat_hem):

		var hx2: = (_hip_l.rotation.x + _hip_r.rotation.x) * 0.5
		_coat_hem.rotation = Vector3( - _torso.rotation.x + hx2 * 0.85, 0.0, - _torso.rotation.z)

	if _an_l:
		var al: = Vector3( - (_hip_l.rotation.x + _kn_l.rotation.x) * 0.9 + maxf(0.0, - s) * 0.35, 0, 0)
		var ar: = Vector3( - (_hip_r.rotation.x + _kn_r.rotation.x) * 0.9 + maxf(0.0, s) * 0.35, 0, 0)
		_approach(_an_l, al, k)
		_approach(_an_r, ar, k)
		if cw > 0.0:
			_an_l.rotation = _an_l.rotation.lerp(_clip_s["al"], cw)
			_an_r.rotation = _an_r.rotation.lerp(_clip_s["ar"], cw)

	_breath += delta * (1.5 + amp * 2.5 + run * 2.0)
	var br: = sin(_breath)
	_sh_l.position.y = _sh_base_y + br * 0.005
	_sh_r.position.y = _sh_base_y + br * 0.005
	var bob: = absf(cos(_phase)) * 0.035 * amp * (1.0 + run * 0.6)
	if amp < 0.02:
		bob = br * 0.004
	_torso.position.y = 0.98 + bob - _drop
	if cw > 0.0:

		var po: Vector3 = (_clip_s["pel"] as Vector3) * cw
		if _pel:
			_pel.position = Vector3(po.x, 0.95 - _drop + po.y, _torso.position.z + po.z)
		_hip_l.position = Vector3( - _hip_x0 + po.x, 0.93 - _drop + po.y, _torso.position.z + po.z)
		_hip_r.position = Vector3(_hip_x0 + po.x, 0.93 - _drop + po.y, _torso.position.z + po.z)
		_torso.position = Vector3(po.x, _torso.position.y + po.y, _torso.position.z + po.z)

		var rv: Vector4 = _clip_s["root"]
		var ro: = Vector3(rv.x, rv.y, rv.z).rotated(Vector3.UP, _clip_base_yaw) * cw
		position = Vector3(_clip_base_pos.x + ro.x, lerpf(position.y, _clip_base_pos.y * 0.0 + ro.y, cw), _clip_base_pos.z + ro.z)
		if _clip["root_motion"]:
			rotation.y = _clip_base_yaw + rv.w * cw
	elif _pel and _pel.position.x != 0.0:
		_pel.position.x = 0.0
		_hip_l.position.x = - _hip_x0
		_hip_r.position.x = _hip_x0
		_torso.position.x = 0.0
	_left_support_ik(delta)






const SUPPORT_PT: = {"tarama": Vector3(0.0, -0.035, 0.058), "piyade": Vector3(0.0, 0.03, 0.3), "mpt55": Vector3(0.0, 0.035, 0.27), "bora": Vector3(0.0, 0.02, 0.3), "pompali": Vector3(0.0, 0.03, 0.2)}
const GUN_XF: = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.026, -0.03, -0.004))
var _ik_w: = 0.0

func _arm_ik(sh: Node3D, el: Node3D, hand: Node3D, target: Vector3, pole: Vector3, extra: float, w: float) -> void :
	var par: Node3D = sh.get_parent()
	var t: = par.global_transform.affine_inverse() * target - sh.position
	var a: = absf(el.position.y)
	var b: = absf(hand.position.y) + extra
	var dist: = clampf(t.length(), absf(a - b) + 0.01, a + b - 0.002)
	var cos_e: = clampf((a * a + b * b - dist * dist) / (2.0 * a * b), -1.0, 1.0)
	var th: = PI - acos(cos_e)
	var h: = Vector3(0, - a - b * cos(th), b * sin(th))
	var q: = Quaternion(h.normalized(), t.normalized())
	var e: = q * Vector3(0, - a, 0)
	var ax: = t.normalized()
	var pl: = (par.global_transform.basis.inverse() * pole).normalized()
	var e_p: = e - ax * e.dot(ax)
	var p_p: = pl - ax * pl.dot(ax)
	if e_p.length() > 0.001 and p_p.length() > 0.001:
		q = Quaternion(ax, e_p.signed_angle_to(p_p, ax)) * q
	var sr: = Basis(q).get_euler()
	var er: = Vector3( - th, 0, 0)
	sh.rotation = sh.rotation.lerp(sr, w) if w < 1.0 else sr
	el.rotation = el.rotation.lerp(er, w) if w < 1.0 else er

func _left_support_ik(delta: float) -> void :
	var gun: MeshInstance3D = null
	if hand_r != null:
		for c in hand_r.get_children():
			if c is MeshInstance3D and c != _phone_prop and c != _food_prop:
				gun = c
				break
	var aimp: = pose in ["aim", "aim2", "crouch_aim"]
	var want: = SUPPORT_PT.has(weapon_id) and gun != null and _sh_l != null and _act == "" and (pose == "" or aimp) and _clip.is_empty() and visible
	_ik_w = move_toward(_ik_w, 1.0 if want else 0.0, delta * 6.0)
	if gun == null:
		return
	if _ik_w <= 0.001:
		if gun.transform != GUN_XF and SUPPORT_PT.has(weapon_id):
			gun.transform = GUN_XF
			if muzzle != null and gun.has_meta("muz"):
				muzzle.position = GUN_XF * (gun.get_meta("muz") as Vector3)
		return
	var gb: = global_transform.basis.orthonormalized()
	var fwd: = gb.z
	var up: = gb.y
	var rgt: = gb.x
	var sc: = (_sh_l.global_position + _sh_r.global_position) * 0.5
	# Kling referansı: boşta "low ready" (tüfek gövde önünde çapraz, namlu öne-aşağı-sola),
	# nişanda dipçik omuzda, yanak dipçikte.
	var long_gun: bool = weapon_id in ["piyade", "mpt55", "bora", "pompali"]
	var pitch: = aim_pitch if aimp else (-0.78 if long_gun else -0.3)
	var flat: = fwd
	if not aimp and long_gun:
		flat = (fwd * cos(0.32) - rgt * sin(0.32)).normalized()
	var dir: = (flat * cos(pitch) + up * sin(pitch)).normalized()

	var g: Vector3
	# dipçik boyu (silah ağının arka ucu) -> dipçik omuz cebine oturur
	var stock: = 0.3
	if long_gun and gun.mesh != null:
		stock = clampf(- gun.mesh.get_aabb().position.z, 0.2, 0.6)
	if aimp:
		if long_gun:
			var butt: = sc + rgt * 0.13 - up * 0.03 + fwd * 0.04
			g = butt + dir * stock
		else:
			g = sc + dir * 0.4 + rgt * 0.07 - up * 0.14
		if pose == "crouch_aim":
			g -= up * 0.02
	elif long_gun:
		var butt2: = sc + rgt * 0.12 - up * 0.1 + fwd * 0.08
		g = butt2 + dir * stock
	else:
		g = sc + fwd * 0.3 + rgt * 0.11 - up * 0.4
	_arm_ik(_sh_r, _el_r, hand_r, g, rgt * 0.7 - up + fwd * -0.1, 0.04, _ik_w)

	var hb: = hand_r.global_basis.orthonormalized()
	var dl: = (hb.inverse() * dir).normalized()
	var bl: = (GUN_XF.basis * Vector3(0, 0, 1)).normalized()
	var q: = Quaternion(bl, dl)
	var ul: = q * (GUN_XF.basis * Vector3(0, 1, 0))
	var wup: = (hb.inverse() * up).normalized()
	var u_p: = ul - dl * ul.dot(dl)
	var w_p: = wup - dl * wup.dot(dl)
	if u_p.length() > 0.001 and w_p.length() > 0.001:
		q = Quaternion(dl, u_p.signed_angle_to(w_p, dl)) * q
	var full: = Transform3D(Basis(q) * GUN_XF.basis, GUN_XF.origin)
	gun.transform = GUN_XF.interpolate_with(full, _ik_w)
	if muzzle != null and gun.has_meta("muz"):
		muzzle.position = gun.transform * (gun.get_meta("muz") as Vector3)

	var pt: Vector3 = SUPPORT_PT.get(weapon_id, Vector3.ZERO)
	var target: = gun.global_transform * (pt + Vector3(-0.03, -0.01, 0.0))
	_arm_ik(_sh_l, _el_l, hand_l, target, - rgt * 0.7 - up + fwd * -0.1, 0.04, _ik_w)




func _sample_action(a: String, u: float, base: Dictionary) -> Dictionary:

	var keys: Array = KnifeAnims.keys(a) if (weapon_id == "bicak" and KnifeAnims.has(a)) else (PunchAnims.keys()[a] if PunchAnims.has(a) else ACTIONS[a])
	var i: = 0
	while i < keys.size() - 2 and u > float(keys[i + 1][0]):
		i += 1
	var k0: Array = keys[i]
	var k1: Array = keys[i + 1]
	var span: float = maxf(0.0001, float(k1[0]) - float(k0[0]))
	var f: = clampf((u - float(k0[0])) / span, 0.0, 1.0)

	var ease_k: String = str(k1[2]) if k1.size() > 2 else ""
	if ease_k == "lin":
		pass
	elif ease_k == "in":
		f = f * f
	elif ease_k == "out":
		f = 1.0 - (1.0 - f) * (1.0 - f)
	else:
		f = f * f * (3.0 - 2.0 * f)
	var out: = base.duplicate()
	if a in ADDITIVE_ACTS:
		var zero: = {"sl": Vector3.ZERO, "sr": Vector3.ZERO, "el": Vector3.ZERO, "er": Vector3.ZERO, "hl": Vector3.ZERO, "hr": Vector3.ZERO, 
			"kl": Vector3.ZERO, "kr": Vector3.ZERO, "torso": Vector3.ZERO, "lunge": 0.0, "head": Vector3.ZERO, "drop": 0.0}
		for key in base:
			var d0: Variant = _key_val(k0[1], key, zero)
			var d1: Variant = _key_val(k1[1], key, zero)
			if d0 is Vector3:
				out[key] = (base[key] as Vector3) + (d0 as Vector3).lerp(d1, f)
			else:
				out[key] = float(base[key]) + lerpf(float(d0), float(d1), f)
		return out
	for key in base:
		var a0: Variant = _key_val(k0[1], key, base)
		var a1: Variant = _key_val(k1[1], key, base)
		if a0 is Vector3:
			out[key] = (a0 as Vector3).lerp(a1, f)
		else:
			out[key] = lerpf(float(a0), float(a1), f)
	return out

func _key_val(frame: Dictionary, key: String, base: Dictionary) -> Variant:
	var src: = key
	if _act_mirror:

		var swap: = {"sl": "sr", "sr": "sl", "el": "er", "er": "el", "hl": "hr", "hr": "hl", "kl": "kr", "kr": "kl"}
		src = swap.get(key, key)
		if frame.has(src):
			var v: Variant = frame[src]
			if v is Vector3:
				return Vector3(v.x, - v.y, - v.z)
			return v
		return base[key]
	if frame.has(src):
		return frame[src]
	return base[key]
