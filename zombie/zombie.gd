extends CharacterBody3D

@export var speed = 2.0

var animation_player: AnimationPlayer

var timer = 0.0
var move_duration = 2.0
var idle_duration = 3.0
var is_moving = false

func _ready():
	var zombie_node = get_node_or_null("zombie")
	if zombie_node:
		animation_player = zombie_node.get_node_or_null("AnimationPlayer")
	
	if animation_player:
		var idle_anim = animation_player.get_animation("zombie_idle/Idle")
		var run_anim = animation_player. get_animation("zombie_run/Run")
		
		if idle_anim: 
			idle_anim.loop_mode = Animation.LOOP_LINEAR
		if run_anim:
			run_anim. loop_mode = Animation.LOOP_LINEAR
		
		animation_player.play("zombie_idle/Idle")
	
	pick_new_state()

func _physics_process(delta):
	timer -= delta
	if timer <= 0:
		pick_new_state()

	if not is_on_floor():
		velocity.y -= 9.8 * delta

	if is_moving:
		move_and_slide()
	else:
		velocity.x = 0
		velocity.z = 0
		move_and_slide()

func pick_new_state():
	is_moving = not is_moving

	if is_moving:
		timer = randf_range(1.0, move_duration)
		var random_direction = Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0)).normalized()
		velocity = random_direction * speed
		look_at(global_position + random_direction)
		
		if animation_player:
			animation_player.play("zombie_run/Run")
	else:
		timer = randf_range(1.0, idle_duration)
		velocity = Vector3.ZERO
		
		if animation_player:
			animation_player. play("zombie_idle/Idle")

func reset():
	# reset zombie state din pool
	timer = 0.0
	is_moving = false
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	
	if animation_player: 
		animation_player.play("zombie_idle/Idle")
	
	pick_new_state()
