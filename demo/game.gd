extends Node2D
## Demo only: a stand-in for your game. A character paces back and forth and a
## clock counts up, so you can see both freeze when you pause and start over when
## you restart.

const SPEED := 70.0

@onready var walker: AnimatedSprite2D = $Walker
@onready var clock: Label = $HUD/Clock

var elapsed := 0.0
var _dir := 1.0
var _walking := false


func _ready() -> void:
	walker.play(&"idle")


func _process(delta: float) -> void:
	elapsed += delta
	clock.text = "Time %.1f" % elapsed
	var previous_x := walker.position.x
	walker.position.x += _dir * SPEED * delta
	if walker.position.x > 560.0:
		_dir = -1.0
	elif walker.position.x < 80.0:
		_dir = 1.0
	walker.flip_h = _dir > 0.0   # the sprite faces left
	_set_walking(not is_equal_approx(walker.position.x, previous_x))


func _set_walking(is_walking: bool) -> void:
	if _walking == is_walking:
		return
	_walking = is_walking
	walker.play(&"walk" if _walking else &"idle")
