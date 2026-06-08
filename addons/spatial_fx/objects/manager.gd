## The root node required to handle all SpatialFX audio calculations.
## This Node must be placed on top of the tree to make sure it's properly
## setup for all SpatialFX requirements.
extends Node
class_name AcousticManager

## BUS MANAGER CLASS
class AcousticBusManager extends Node:
	var audio_busses: Dictionary[String, int]
	
	func _ready() -> void:
		# Find all used presets
		var presets := _get_preset_list()
			
		for preset in presets:
			var path: String = _get_preset_dir(preset)
			var effects: Array[AudioEffect] = _get_effects_on_dir(path)
			
			# Generate the AudioBus and Effects
			var bus_index := _generate_bus(preset)
			_populate_bus_effect(bus_index, effects)
			audio_busses.set(preset, bus_index)

	func _get_preset_list() -> Array[String]:
		var used_presets: Dictionary[String, bool]
		for node in get_tree().get_nodes_in_group("acoustic_rooms"):
			if not node is AcousticRoom:
				continue
			
			var room := node as AcousticRoom
			
			if room.room_preset == "":
				continue
			
			used_presets[room.room_preset] = true
			
		return used_presets.keys()

	func _get_preset_dir(preset: String) -> String:
		if preset.begins_with("custom_"):
			var preset_name_clean: String = preset.trim_prefix("custom_")
			return "res://spatial_fx".path_join(preset_name_clean)
		else:
			return "res://addons/spatial_fx/default_presets".path_join(preset)

	func _get_effects_on_dir(path: String) -> Array[AudioEffect]:
		var effects: Array[AudioEffect]
		
		var files := DirAccess.get_files_at(path)
		for file_name in files:
			# Allow both standard resources AND exported remaps to pass
			if not (file_name.ends_with(".res") or file_name.ends_with(".res.remap")):
				continue
				
			var clean_path := path.path_join(file_name)
			
			if clean_path.ends_with(".remap"):
				clean_path = clean_path.trim_suffix(".remap")
					
			var res := ResourceLoader.load(clean_path)
			if res is AudioEffect:
				effects.append(res)
		return effects
	
	func _generate_bus(preset: String) -> int:
		var bus_name := "FX_%s" % preset.to_upper()
			
		AudioServer.add_bus()
		var bus_index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_index, bus_name)
		
		return bus_index

	func _populate_bus_effect(bus_index: int, effects: Array[AudioEffect]) -> void:
		for effect in effects:
			AudioServer.add_bus_effect(bus_index, effect)


## PORTAL MANAGER CLASS
class AcousticPortalManager extends Node:
	var _network: Dictionary[AcousticRoom, Array] = {}

	func _ready() -> void:
		for portal in get_tree().get_nodes_in_group("acoustic_portals"):
			portal = portal as AcousticPortal
			if portal and portal.room_a and portal.room_b:
				_add_portal_to_room(portal, portal.room_a)
				_add_portal_to_room(portal, portal.room_b)
				

	func _add_portal_to_room(portal: AcousticPortal, room: AcousticRoom):
		if not _network.has(room):
			_network[room] = []
		if not _network[room].has(portal):
			_network[room].append(portal)
			
	func get_portals_for_room(room: AcousticRoom) -> Array[AcousticPortal]:
		return _network.get(room, [])

	func get_opposite_room(portal: AcousticPortal, room: AcousticRoom) -> AcousticRoom:
		return portal.room_b if room == portal.room_a else portal.room_a


## AUDIO MANAGER CLASS
class AcousticAudioManager extends Node:
	pass

## ROOT MANAGER

static var instance: AcousticManager

@export_custom(PROPERTY_HINT_LAYERS_3D_PHYSICS, "Audio Object Layer")
var audio_object_layer: int = (1 << 24)

@export_group("Configurations")
## Only plays audio that are inside the [code]search_radius[/code] from the listener.
## Lower value improve performance if there's often multiple source playing together at close range.
@export_range(1.0, 500.0, 1.0, "prefer_slider", "suffix:m") var search_radius: float = 100.0
@export_range(8, 128, 1, "prefer_slider") var max_players_pool: int = 24

# Children Manager
var bus_manager: AcousticBusManager
var portal_manager: AcousticPortalManager
var audio_manager: AcousticAudioManager
	
func _enter_tree() -> void:
	if instance:
		queue_free()
	else:
		instance = self

func _ready() -> void:
	if not instance == self:
		queue_free()
	
	bus_manager = AcousticBusManager.new()
	add_child(bus_manager)
	
	portal_manager = AcousticPortalManager.new()
	add_child(portal_manager)
	
	for room in get_tree().get_nodes_in_group("acoustic_rooms"):
		if room is AcousticRoom:
			room = room as AcousticRoom
			room.collision_layer = audio_object_layer
			room.collision_mask = 0
			
	for occluder in get_tree().get_nodes_in_group("acoustic_occluders"):
		if occluder is AcousticOccluder:
			occluder = occluder as AcousticOccluder
			occluder.collider.collision_layer = occluder.collider.collision_layer | audio_object_layer

func _exit_tree() -> void:
	if instance == self:
		instance = null
