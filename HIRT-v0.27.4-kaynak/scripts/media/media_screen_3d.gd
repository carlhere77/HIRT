class_name MediaScreen3D
extends Node3D
## v0.62.0: bir televizyonun ya da araç ekranının 3D yüzeyi.
## Kapalıyken gizlidir (dünyadaki eski ekran görünür). Açıkken üç durum:
##   "standby": siyah ekran ve kısa yazı (video gösterilmezken — ör. araç hareket hâlinde),
##   "video":   gömülü tarayıcının (resmî YouTube oynatıcısı) dokusu, olduğu gibi; önüne hiçbir şey çizilmez.

var size: = Vector2(1.0, 0.5625)
var _quad: MeshInstance3D
var _mat: StandardMaterial3D
var _msg: Label3D
var state: = "off"

## center: ekran yüzeyinin merkezi, normal: ekranın baktığı yön, offset: mevcut ekranın ne kadar önüne konacağı
static func create(parent: Node3D, center: Vector3, normal: Vector3, p_size: Vector2, offset: float = 0.012) -> MediaScreen3D:
	var s: = MediaScreen3D.new()
	s.name = "MedyaEkrani"
	s.size = p_size
	parent.add_child(s)
	var n: = normal.normalized()
	s.position = center + n * offset
	# yerel +Z ekranın baktığı yöne dönsün (QuadMesh +Z'ye bakar)
	var up: = Vector3.UP if absf(n.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
	s.basis = Basis.looking_at(-n, up)
	s._build()
	return s

func _build() -> void:
	_quad = MeshInstance3D.new()
	var q: = QuadMesh.new()
	q.size = size
	_quad.mesh = q
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.albedo_color = Color(0, 0, 0)
	_quad.material_override = _mat
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_quad)
	_msg = Label3D.new()
	_msg.pixel_size = size.y / 420.0
	_msg.font_size = 32
	_msg.outline_size = 0
	_msg.modulate = Color(0.85, 0.88, 0.95)
	_msg.position.z = 0.002
	_msg.width = 600.0
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quad.add_child(_msg)
	visible = false

func show_off() -> void:
	state = "off"
	visible = false
	_mat.albedo_texture = null

func show_standby(text: String) -> void:
	state = "standby"
	visible = true
	_mat.albedo_texture = null
	_mat.albedo_color = Color(0.01, 0.012, 0.02)
	_msg.text = text
	_msg.visible = true

## Resmî oynatıcının dokusu ekranda; yazı gizlenir (oynatıcının önünde hiçbir öğe olmasın)
func show_video(tex: Texture2D) -> void:
	state = "video"
	visible = true
	_msg.visible = false
	_mat.albedo_color = Color(1, 1, 1)
	_mat.albedo_texture = tex

## Kamera ekranı görüyor mu: görüş alanında, bakan yüzü kameraya dönük ve arada duvar yok
func is_seen_by(cam: Camera3D) -> bool:
	if cam == null or not is_inside_tree() or not visible:
		return false
	var c: = global_position
	if not cam.is_position_in_frustum(c):
		return false
	var to_cam: = cam.global_position - c
	if to_cam.dot(global_basis.z) <= 0.0:
		return false
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(cam.global_position, c + global_basis.z * 0.05)
	q.collision_mask = 1
	var hit: = space.intersect_ray(q)
	return hit.is_empty()
