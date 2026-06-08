@tool
extends Tree

var no_presets_node: Label

func _enter_tree() -> void:
	AudioServer.bus_layout_changed.connect(_rebuild_tree)
	AudioServer.bus_renamed.connect(_on_bus_rename)

func _exit_tree() -> void:
	if AudioServer.bus_layout_changed.is_connected(_rebuild_tree):
		AudioServer.bus_layout_changed.disconnect(_rebuild_tree)
	
	if AudioServer.bus_renamed.is_connected(_rebuild_tree):
		AudioServer.bus_renamed.disconnect(_on_bus_rename)

func _ready() -> void:
	no_presets_node = $Label
	
	_rebuild_tree()

func _on_bus_rename(_index: int, _old: StringName, _new: StringName):
	_rebuild_tree()

func _rebuild_tree() -> void:
	clear()
	
	var root_item := create_item()
	hide_root = true
	
	print("Looking for AudioBus matching...")
	
	var bus_count := AudioServer.bus_count
	
	for bus_id in range(0, bus_count):
		var bus_name := AudioServer.get_bus_name(bus_id)
		if not bus_name.begins_with("FX_"):
			continue
		
		print("Found A matching AudioBus: %s" % bus_name)
			
		var bus_tree_item := create_item()
		var bus_name_clean: String = bus_name.erase(0, 3).to_lower()
		bus_tree_item.set_text(0, bus_name_clean)
		
		# Get bus effects
		var fx_count := AudioServer.get_bus_effect_count(bus_id)
		if fx_count == 0:
			var no_effect_tree_item := create_item(bus_tree_item)
			no_effect_tree_item.set_text(0, "NO EFFECTS")
		for fx_id in range(0, fx_count):
			var fx_instance := AudioServer.get_bus_effect(bus_id, fx_id)

			var effect_tree_item := create_item(bus_tree_item)
			effect_tree_item.set_text(0, fx_instance.resource_name)
			
	no_presets_node.visible = root_item.get_child_count() == 0
