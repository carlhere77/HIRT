class_name DemoGate
extends RefCounted

## v0.94.1: demoda yalnız ilk mahallenin 5 dükkânı açık; geri kalan bütün dükkânlar "Tam sürümde"
const OPEN_SHOPS: = ["bakkal", "berber", "carsi_firin", "cay", "giyim"]
const LOCKED_SHOPS: = ["emlak", "kuyumcu", "spor", "gng", "cicekci", "terzi", "ayakkabi", "sigorta", "zuccaciye", "bufe", "nalbur", "kirtasiye", "telefoncu", "doviz",
	"kahve", "kebap", "kasap", "firin", "eczane", "market", "ybakkal", "yberber"]
const LOCKED_RETAIL: = ["cicekci", "terzi", "ayakkabi", "sigorta", "zuccaciye", "bufe", "nalbur", "kirtasiye", "telefoncu", "doviz"]

static func enabled() -> bool:
	return OS.has_feature("demo") or bool(ProjectSettings.get_setting("application/config/demo_preview", false))

static func locked_shop(kind: String) -> bool:
	return enabled() and not (kind in OPEN_SHOPS)

## v0.94.1: demoda Sahilkent (Yeni Doğu Bölgesi), deniz, Deliler Hastanesi ve lunapark yok
static func no_sahilkent() -> bool:
	return enabled()

static func message(title: String) -> String:
	return title + " — Tam sürümde"

static func mark(interaction: Interactable) -> void :
	var marker: = Node3D.new()
	marker.name = "DemoMarker"
	interaction.add_child(marker)
	var glow: = StandardMaterial3D.new()
	glow.albedo_color = Color(0.17, 0.95, 0.28)
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.emission_enabled = true
	glow.emission = Color(0.15, 1.0, 0.25)
	glow.emission_energy_multiplier = 2.0
	var ring: = TorusMesh.new()
	ring.inner_radius = 0.48
	ring.outer_radius = 0.58
	ring.rings = 24
	ring.ring_segments = 8
	var ground: = MeshInstance3D.new()
	ground.mesh = ring
	ground.material_override = glow
	ground.position.y = -0.91
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.add_child(ground)
	var diamond_mesh: = BoxMesh.new()
	diamond_mesh.size = Vector3(0.3, 0.3, 0.3)
	var diamond: = MeshInstance3D.new()
	diamond.mesh = diamond_mesh
	diamond.material_override = glow
	diamond.position.y = 1.15
	diamond.rotation.z = PI * 0.25
	diamond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.add_child(diamond)
