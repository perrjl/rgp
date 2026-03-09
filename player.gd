extends CharacterBody2D
signal hit
signal update_position(pos: Vector2, vel: Vector2)

enum PlayerState {ON_GROUND, IN_AIR}

@export var base_speed = 100
@export var ground_speed_cef = 4
@export var air_speed_cef = 0.5
@export var jump_speed_cef = 10.0
var screen_size # Size of the game window.
var state: PlayerState = PlayerState.IN_AIR
var delay = 0

func _ready():
	screen_size = get_viewport_rect().size
	#hide()

func _process(delta: float):
	if is_multiplayer_authority():
		if state == PlayerState.ON_GROUND:
			var added_velocity = Vector2.ZERO
			var input: bool = false
			velocity.x /= 2
			
			if Input.is_action_pressed("move_right"):
				added_velocity.x += ground_speed_cef
			if Input.is_action_pressed("move_left"):
				added_velocity.x -= ground_speed_cef
			added_velocity.x *= base_speed
			
			velocity += added_velocity
			if added_velocity == Vector2.ZERO:
				velocity.x /= 2
				if abs(velocity.x) < 0.1:
					velocity.x = 0
			
			if Input.is_action_pressed("move_up"):
				velocity.y -= jump_speed_cef * base_speed
				state = PlayerState.IN_AIR
			
		elif state == PlayerState.IN_AIR:
			# Note: here we want to modify the existing velocity to keep momentum
			if Input.is_action_pressed("move_right"):
				velocity.x += air_speed_cef * base_speed
			if Input.is_action_pressed("move_left"):
				velocity.x -= air_speed_cef * base_speed
		
		#if Input.is_anything_pressed():
			#print_debug(name, " ", is_multiplayer_authority())
		velocity = velocity.clamp(Vector2(-400,-800), Vector2(400, 800))
	
		var collision_info: KinematicCollision2D = move_and_collide(velocity * delta)
		if collision_info:
			#print_debug(collision_info.get_normal())
			if collision_info.get_normal().normalized() == Vector2.UP:
				state = PlayerState.ON_GROUND
				velocity.y = 0
			else:
				velocity = velocity.bounce(collision_info.get_normal())
		else:
			velocity.y -= Global.GRAVITY * base_speed * delta;
		#print_debug(velocity, state)
		update_position.emit(position, velocity)
	
	if velocity.length() > 0:
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
	
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_v = false
		# See the note below about the following boolean assignment.
		$AnimatedSprite2D.flip_h = velocity.x < 0
	elif velocity.y != 0:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.flip_v = (state != PlayerState.ON_GROUND) && (velocity.y > 0)


func _on_body_entered(body: Node2D):
	# Check what type of  body we are interacting with and change collision behavior based on that
	if body is Platform:
		pass
		#print_debug("You touched a platform")
		#if state == PlayerState.IN_AIR:
			#state == P
	elif body is Mob:
		hide() # Player disappears after being hit.
		hit.emit()
		# Must be deferred as we can't change physics properties on a physics callback.
		$CollisionShape2D.set_deferred("disabled", true)

func start(pos: Vector2):
	position = pos
	show()
	$CollisionShape2D.disabled = false
