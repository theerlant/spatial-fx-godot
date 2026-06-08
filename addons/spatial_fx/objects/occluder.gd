## Define Audio Occluder properties. Must be a child of CollisionObject3D
extends Node3D
class_name AcousticOccluder

## How much sound this object blocks. Higher value reduce volume if the sound passes through this object.
@export_range(0, 1, 0.05) var occlusion_factor: float = 0.5
var collider: CollisionObject3D

func _ready() -> void:
	add_to_group("acoustic_occluders")
	
	var parent := get_parent()
	if not parent is CollisionObject3D:
		queue_free()
	
	collider = parent

## Cast a plane and find the intersection point between a line segment.
## Returns Vector3 position if intersection is found, otherwise returns null.
func intersect_segment(from: Vector3, to: Vector3) -> Variant:
	var plane := Plane(-global_basis.z)
	var intersection_point = plane.intersects_segment(from, to)
	return intersection_point
