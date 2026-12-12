extends CharacterBody2D

@onready var event_ui = get_parent().get_node("CanvasLayer")

var speed: float = 200.0
var jump_velocity: float = -350.0
var gravity: float = 980.0

var normal_speed: float = 200.0
var normal_jump_velocity: float = -350.0
var normal_gravity: float = 980.0

var event_timer: float = 0.0
var event_interval: float = 11.0

var event_duration: float = 5.0
var event_active: bool = false
var event_time_left: float = 0.0

func _ready() -> void:
	randomize()

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	var direction = Input.get_axis("move_left", "move_right")
	
	if direction != 0:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed*10*delta)
	
	if event_active:
		event_time_left -= delta
		
		if event_time_left <= 0:
			reset_stats()
			event_active = false
			print("back to normal")
			event_ui.show_event("BACK TO NORMAL!")
	
	else:
		event_timer += delta
		
		if event_timer >= event_interval:
			event_timer = 0.0
			activate_random_event()
	
	move_and_slide()

func reset_stats():
	speed = normal_speed
	gravity = normal_gravity
	jump_velocity = normal_jump_velocity

func activate_random_event() -> void:
	reset_stats()
	
	event_active = true
	event_time_left = event_duration
	
	var event = randi_range(1,3)
	
	match event:
		1: 
			speed = normal_speed *2
			print("super speed")
			event_ui.show_event("SUPER SPEED")
		2:
			jump_velocity = normal_jump_velocity * 2
			print("mega jump")
			event_ui.show_event("MEGA JUMP")
		3:
			gravity = normal_gravity * 0.01
			jump_velocity = normal_jump_velocity * 0.4
			print("low gravity")
			event_ui.show_event("LOW GRAVITY")
