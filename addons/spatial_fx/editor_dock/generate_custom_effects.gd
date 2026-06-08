@tool
extends Control

func _ready() -> void:
	var button := Button.new()
	button.text = "Generate Presets"
	button.pressed.connect(_generate_presets)
	add_child(button)
	
func _generate_presets() -> void:
	var root_dir := "res://spatial_fx"
	var presets_dir := root_dir + "/custom_presets"
	
	if not DirAccess.dir_exists_absolute(presets_dir):
		if !(_create_dir(root_dir)) || !(_create_dir(presets_dir)):
			_generic_error()
			return
	
	print("Starting presets generation")
	
	var bus_count: int = AudioServer.bus_count
	
	for bus_id in range(0, bus_count):
		var bus_name := AudioServer.get_bus_name(bus_id)
		if not bus_name.begins_with("FX_"):
			continue
			
		var bus_name_clean: String = bus_name.erase(0, 3).to_lower()
		
		var preset_path := presets_dir + "/" + bus_name_clean
		if !(_create_dir(preset_path)):
			_generic_error()
			return
			
		var effect_count := AudioServer.get_bus_effect_count(bus_id)
		
		print("Generating preset: %s, with %d effect(s)" % [bus_name_clean, effect_count])
		
		for effect_id in range(0, effect_count):
			var effect := AudioServer.get_bus_effect(bus_id, effect_id)
			
			# FIX: Skip if the effect slot is null, empty, or uninitialized
			if not is_instance_valid(effect) or effect == null:
				continue
				
			# Fallback if a real effect exists but simply doesn't have a custom name
			var effect_name := effect.resource_name
			if effect_name.is_empty():
				effect_name = effect.get_class()
				
			# Safe path assembly without manual string manipulation bugs
			var file_name := "%d_%s.res" % [effect_id, effect_name]
			var full_path := preset_path.path_join(file_name)
			
			var error := ResourceSaver.save(effect, full_path)
			
			# Safe print layout using simple array formatting
			print("Saving effect: %s/%s" % [bus_name_clean, file_name])
	
			if error != OK:
				push_error("Failed to save %s. Error code: %d" % [file_name, error])

		# AudioServer.remove_bus(bus_id)


func _create_dir(path: String) -> bool:
	var error := DirAccess.make_dir_absolute(path)
	
	if error == OK || error == ERR_ALREADY_EXISTS:
		return true
	else:
		push_error("Failed to create directory: %s. Error code: %d" % [path, error])
		return false

func _generic_error():
	push_error("Cannot generate presets due to errors")
