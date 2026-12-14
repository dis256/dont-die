extends Area2D
@onready var event_ui = get_parent().get_node("CanvasLayer")
signal checkpoint_activated(position: Vector2)

var activated: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body is CharacterBody2D and not activated:
		activated = true
		event_ui.show_event("Checkpoint reached")
		print("Checkpoint reached")
		checkpoint_activated.emit(global_position)
	
