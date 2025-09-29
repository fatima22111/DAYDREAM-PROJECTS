extends CharacterBody2D

# Movement variables
@export var speed: float = 200.0
@export var jump_force: float = -500.0   # was -400.0 → stronger jump
@export var gravity: float = 1200.0      # was 900.0 → faster fall

# Combat variables
@export var attack_cooldown: float = 0.5
var can_attack: bool = true
var is_guarding: bool = false

# State tracking
enum State { IDLE, RUN, ATTACK, GUARD }
var state: State = State.IDLE

# Animation player
@onready var anim: AnimationPlayer = $AnimationPlayer

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Reset state to idle by default
	state = State.IDLE

	# Guarding
	if Input.is_action_pressed("guard"):
		state = State.GUARD
		is_guarding = true
		velocity.x = move_toward(velocity.x, 0, speed) # slow down movement
	else:
		is_guarding = false

	# Attack (only if not guarding)
	if Input.is_action_just_pressed("attack") and can_attack and not is_guarding:
		state = State.ATTACK
		can_attack = false
		anim.play("attack")
		$Timer.start(attack_cooldown)

	# Movement (only if not attacking or guarding)
	if state != State.ATTACK and not is_guarding:
		var dir = Input.get_axis("ui_left", "ui_right")
		if dir != 0:
			velocity.x = dir * speed
			state = State.RUN
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	# Jumping
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_guarding:
		velocity.y = jump_force

	# Play animations based on state (only if not overridden by attack)
	if state == State.IDLE and anim.current_animation != "attack":
		anim.play("idle")
	elif state == State.RUN and anim.current_animation != "attack":
		anim.play("run")
	elif state == State.GUARD:
		anim.play("guard")

	# Apply movement
	move_and_slide()

# Reset attack availability
func _on_Timer_timeout() -> void:
	can_attack = true
