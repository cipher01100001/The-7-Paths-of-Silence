extends Node2D
## A controllable character and clock. The character moves horizontally and
## jumps vertically while the clock keeps running.

const SPEED := 120.0
const JUMP_SPEED := 260.0
const GRAVITY := 700.0
const LEFT_BOUND := 96.0
const RIGHT_BOUND := 544.0
const FLOOR_Y := 240.0

@onready var walker: AnimatedSprite2D = $Walker
@onready var clock: Label = $HUD/Clock

var elapsed := 0.0
var _jump_velocity := 0.0
var _is_jumping := false
var _current_animation := &""


func _ready() -> void:
	_set_animation(&"idle")


func _process(delta: float) -> void:
	elapsed += delta
	clock.text = "Time %.1f" % elapsed

	var horizontal_direction := Input.get_axis(&"move_left", &"move_right")

	if horizontal_direction != 0.0:
		walker.flip_h = horizontal_direction < 0.0

	if Input.is_action_just_pressed(&"jump") and not _is_jumping:
		_is_jumping = true
		_jump_velocity = -JUMP_SPEED
		_set_animation(&"jump")

	if _is_jumping:
		_jump_velocity += GRAVITY * delta
		walker.position.y += _jump_velocity * delta

		if _jump_velocity > 0.0 and _current_animation != &"fall_loop":
			_set_animation(&"fall_loop")

		if walker.position.y >= FLOOR_Y:
			walker.position.y = FLOOR_Y
			_is_jumping = false
			_jump_velocity = 0.0

	if not _is_jumping:
		walker.position.x += horizontal_direction * SPEED * delta
		walker.position.x = clampf(walker.position.x, LEFT_BOUND, RIGHT_BOUND)
		walker.position.y = FLOOR_Y
	else:
		walker.position.x += horizontal_direction * SPEED * delta
		walker.position.x = clampf(walker.position.x, LEFT_BOUND, RIGHT_BOUND)

	if not _is_jumping:
		_set_animation(&"walk" if horizontal_direction != 0.0 else &"idle")


func _set_animation(animation_name: StringName) -> void:
	if _current_animation == animation_name:
		return
	_current_animation = animation_name
	walker.play(animation_name)
