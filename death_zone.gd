extends Area2D
@onready var event_ui = get_parent().get_node("CanvasLayer")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.respawn()
		event_ui.show_event("YOU DIED")
