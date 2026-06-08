@tool
extends EditorPlugin

var dock: EditorDock

func _enable_plugin() -> void:
	pass
	


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	var dock_scene := preload("res://addons/spatial_fx/editor_dock/dock.tscn").instantiate()
	
	dock = EditorDock.new()
	dock.add_child(dock_scene)
	
	dock.title = "SpatialFX"
	dock.default_slot = EditorDock.DOCK_SLOT_LEFT_UL
	dock.available_layouts = EditorDock.DOCK_LAYOUT_VERTICAL
	
	add_dock(dock)


func _exit_tree() -> void:
	remove_dock(dock)
	dock.queue_free()
