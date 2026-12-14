extends CharacterBody2D

@onready var event_ui = get_parent().get_node("CanvasLayer")
@onready var camera = $Camera2D
var speed: float = 200.0
var jump_velocity: float = -350.0
var gravity: float = 980.0

var normal_speed: float = 200.0
var normal_jump_velocity: float = -350.0
var normal_gravity: float = 980.0

var event_timer: float = 0.0
var event_interval: float = 4.0

var event_duration: float = 9.0
var event_cooldown: float = 11.0
var active_events: Dictionary = {}

var respawn_position: Vector2
var starting_position: Vector2

var inverted_controls: bool = false
var auto_run: bool = false
var screen_shake: bool = false

func _ready() -> void:
	randomize()
	starting_position = global_position
	respawn_position = starting_position

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	var direction = Input.get_axis("move_left", "move_right")
	
	if auto_run:
		direction = 1
	elif inverted_controls:
		direction *= -1
	
	if direction!= 0:
		$Sprite2D.play("run")
		$Sprite2D.flip_h = direction < 0
	else:
		$Sprite2D.play("idle")
	
	if direction != 0:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed*10*delta)
	
	for event_id in active_events.keys():
		active_events[event_id] -= delta
		
		if active_events[event_id] <= 0:
			active_events.erase(event_id)
			apply_active_events()

	event_timer += delta
	
	if event_timer >= event_interval:
		event_timer = 0.0
		activate_random_event()
	
	move_and_slide()
	
	if screen_shake:
		camera.offset = Vector2(randf_range(-12,12), randf_range(-12,12))
	else:
		camera.offset = Vector2.ZERO
	
func reset_stats():
	speed = normal_speed
	gravity = normal_gravity
	jump_velocity = normal_jump_velocity
	inverted_controls = false
	auto_run = false
	screen_shake = false
	active_events.clear()
	
func activate_random_event() -> void:
	
	var available_events = []
	for i in range(1,7):
		if not active_events.has(i):
			available_events.append(i)
	
	if available_events.is_empty():
		return
	var event = available_events.pick_random()
	active_events[event] = event_duration
	apply_active_events()
	
	
	
	match event:
		1: 
			print("super speed")
			event_ui.show_event("SUPER SPEED")
		2:
			print("mega jump")
			event_ui.show_event("MEGA JUMP")
		3:
			print("low gravity")
			event_ui.show_event("LOW GRAVITY")
		4:
			event_ui.show_event("INVERTED CONTROLS")
		5:
			event_ui.show_event("AUTO RUN")
		6:
			event_ui.show_event("SCREEN SHAKE")

func respawn():
	$Sprite2D.play("death")
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	await $Sprite2D.animation_finished
	
	global_position = respawn_position
	velocity = Vector2.ZERO
	reset_stats()
	event_timer = 0.0
	active_events.clear()
	
	$Sprite2D.play("idle")
	set_physics_process(true)
	
	event_ui.show_event("respawned")


func _on_checkpoint_checkpoint_activated(position: Vector2) -> void:
	activate_checkpoint(position)
	
func activate_checkpoint(new_position: Vector2) -> void:
	respawn_position = new_position
	print("respawn saved")


func _on_checkpoint_2_checkpoint_activated(position: Vector2) -> void:
	activate_checkpoint(position)

func win():
	set_physics_process(false)
	velocity = Vector2.ZERO
	event_ui.show_event("level complete")
	
	await get_tree().create_timer(3.0).timeout
	respawn_position = starting_position
	respawn()

func apply_active_events() -> void:
	speed = normal_speed
	gravity = normal_gravity
	jump_velocity = normal_jump_velocity
	inverted_controls = false
	auto_run = false
	screen_shake = false
	for event_id in active_events.keys():
		match event_id:
			1:
				speed = normal_speed * 2
			2:
				jump_velocity = normal_jump_velocity *2
			3:
				gravity = normal_gravity * 0.1
				jump_velocity = normal_jump_velocity * 0.4
			4:
				inverted_controls = true
			5:
				auto_run = true
			6:
				screen_shake = true
