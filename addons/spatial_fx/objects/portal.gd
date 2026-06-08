@tool
extends Node3D
class_name AcousticPortal

@export var room_a: AcousticRoom
@export var room_b: AcousticRoom
@export var size: Vector2 = Vector2(1, 2):
	set(value):
		size = value
		_draw_lines()
		
@export_range(0, 1, 0.1) var open_state: float
@export var show_portal: bool = true:
	set(value):
		show_portal = value
		_draw_lines()

var _mesh_instance: MeshInstance3D
var _mat: StandardMaterial3D

func _ready() -> void:
	add_to_group("acoustic_portals")
	if show_portal:
		_draw_lines()

func _ensure_mesh_instance() -> void:
	if is_instance_valid(_mesh_instance):
		return
		
	# If the script hot-reloaded, the variable is null but the node still exists.
	# We search through internal nodes (true) to reclaim it.
	for child in get_children(true):
		if child.name == "__AcousticPortalVisual__":
			_mesh_instance = child as MeshInstance3D
			return
			
	# If it genuinely does not exist yet, generate it fresh
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "__AcousticPortalVisual__"
	add_child(_mesh_instance, false, Node.INTERNAL_MODE_FRONT)

func _draw_lines() -> void:
	# If hidden or zeroed out, safely wipe the mesh data
	if not show_portal or size.x == 0 or size.y == 0:
		if is_instance_valid(_mesh_instance):
			_mesh_instance.mesh = null
		for child in get_children(true):
			if child.name == "__AcousticPortalVisual__":
				(child as MeshInstance3D).mesh = null
		return

	# Dynamically hook or generate our visual child node
	_ensure_mesh_instance()
	
	var half_x := size.x / 2
	var half_y := size.y / 2
	
	var left_top := Vector3(-half_x, half_y, 0)
	var right_top := Vector3(half_x, half_y, 0)
	var left_bot := Vector3(-half_x, -half_y, 0)
	var right_bot := Vector3(half_x, -half_y, 0)
	
	var local_points := PackedVector3Array([
		left_top, right_top,
		right_top, right_bot,
		right_bot, left_bot,
		left_bot, left_top
	])
	
	if not _mat:
		_mat = StandardMaterial3D.new()
		_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat.albedo_color = Color.BLUE
		
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = local_points
	
	var arr_mesh = ArrayMesh.new()
	arr_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	
	_mesh_instance.mesh = arr_mesh
	_mesh_instance.material_override = _mat
	_mesh_instance.visible = true
