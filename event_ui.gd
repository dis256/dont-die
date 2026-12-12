extends CanvasLayer

@onready var event_label: Label = $EventLabel
var message_timer: float = 0.0

func show_event(message: String) -> void:
	event_label.text = message
	event_label.visible = true
	message_timer = 2.0
	
func _process(delta: float) -> void:
	if message_timer > 0:
		message_timer -= delta
		
		if message_timer <= 0:
			event_label.visible = false 
	
