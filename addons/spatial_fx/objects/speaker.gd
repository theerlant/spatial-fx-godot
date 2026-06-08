extends AudioStreamPlayer3D
class_name AcousticSpeaker

enum SoundPriority { LOW, MEDIUM, HIGH }

## Priority controls how the system calculate and plays audio.
## High priority sounds will be more realistic but can cause performance issue
## if used a lot at once.
## 
## [code]Low[/code]: Low focus and small sound source. eg: footsteps, clicks, thuds. 
## [code]Medium[/code]: Larger sound source. eg: speeches, televisions.
## [code]High[/code]: Loud sound source. eg: alarms, explosions, gunshots, sound system.
@export var priority: SoundPriority = SoundPriority.MEDIUM

## If true, this audio source never moves. Might improve performance if this sounds used a lot.
@export var is_static: bool = false

func play(from_position: float = 0.0):
	if AcousticManager.instance:
		AcousticManager.instance.play_acoustic_sound(self, from_position)
	else:
		super.play(from_position)
		
func stop():
	if AcousticManager.instance:
		AcousticManager.instance.stop_sound(self)
	else:
		super.stop()
