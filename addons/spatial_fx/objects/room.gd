@tool
extends Area3D
class_name AcousticRoom

## The Acoustic Preset assigned to this room
@export var room_preset: String

func _ready() -> void:
	add_to_group("acoustic_rooms")
	
	if not Engine.is_editor_hint():
		if room_preset == "":
			push_warning("Room is not assigned to a room preset! This room will be ignored.")

func _validate_property(property: Dictionary) -> void:
	if property.name == "room_preset":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = _generate_preset_enum_string()

static func _generate_preset_enum_string() -> String:
	var options: PackedStringArray = []
	
	var default_path := "res://addons/spatial_fx/default_presets/"
	_scan_directory_for_presets(default_path, "", options)
	
	var custom_path := "res://spatial_fx/custom_presets/"
	_scan_directory_for_presets(custom_path, "", options)
	
	if options.is_empty():
		return "None Available:none"
		
	return ",".join(options)

static func _scan_directory_for_presets(path: String, prefix: String, options_array: PackedStringArray) -> void:
	var dir := DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var folder_name := dir.get_next()
		
		while folder_name != "":
			# Ensure it is a directory and not a hidden folder (like .godot)
			if dir.current_is_dir() and not folder_name.begins_with("."):
				var string_value: String
				
				if prefix == "":
					string_value = folder_name
				else:
					string_value = prefix + "_" + folder_name
				 
				options_array.append( string_value)
				
			folder_name = dir.get_next()
