@tool
class_name ContentCellarAudioStream
extends AudioStream
## An audio stream backed by a cellar key. Assign it to any AudioStreamPlayer: when the player
## starts, the key resolves to that language's stream and plays through the player as normal.

const Resolver := preload("cellar_resolver.gd")

## A stack key whose values are audio streams.
@export var key: String = ""


func _instantiate_playback() -> AudioStreamPlayback:
	var stream := _resolve()
	return stream.instantiate_playback() if stream != null else null


func _can_instantiate_playback() -> bool:
	return _resolve() != null


func _get_length() -> float:
	var stream := _resolve()
	return stream.get_length() if stream != null else 0.0


func _is_monophonic() -> bool:
	var stream := _resolve()
	return stream.is_monophonic() if stream != null else true


func _has_loop() -> bool:
	var stream := _resolve()
	return stream.has_loop() if stream != null else false


func _resolve() -> AudioStream:
	var value: Variant = Resolver.get_value(key)
	if value is AudioStream and not value is ContentCellarAudioStream:
		return value as AudioStream
	return null
