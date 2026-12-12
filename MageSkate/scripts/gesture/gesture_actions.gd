extends Node


func _on_gesture_recognized(gesture_name: String, score: float) -> void:
	match gesture_name:
		"lightning_bolt":
			print(">>> LIGHTNING BOLT cast! (score %.2f)" % score)
		"circle":
			print(">>> CIRCLE cast! (score %.2f)" % score)
		_:
			print(">>> Recognized '%s' but no action is mapped to it" % gesture_name)


func _on_gesture_failed() -> void:
	print(">>> Gesture not recognized")
