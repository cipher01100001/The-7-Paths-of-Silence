extends Node
## Demo only: plays menu music on the Music bus and generates a click on the SFX
## bus when any button is pressed or a slider is let go.

var _menu_music: AudioStreamMP3 = preload("res://assets/music/Mellow Loop - Strings.mp3")
const RATE := 22050

var _music := AudioStreamPlayer.new()
var _click := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_menu_music.loop = true
	_music.stream = _menu_music
	_music.bus = &"Music"
	add_child(_music)
	_music.play()
	_click.stream = _make_click()
	_click.bus = &"SFX"
	add_child(_click)
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_click.play):
		node.pressed.connect(_click.play)
	elif node is Slider:
		node.drag_ended.connect(func(_changed: bool) -> void: _click.play())


# A short square-wave blip.
func _make_click() -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	var count := int(RATE * 0.05)
	for i in count:
		var t := float(i) / RATE
		var square := 1.0 if fmod(t * 660.0, 1.0) < 0.5 else -1.0
		samples.append(square * 0.2 * (1.0 - float(i) / count))
	return _to_wav(samples)


func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav
