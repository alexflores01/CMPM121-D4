## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(32, 32)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var food_piece := MeshInstance3D.new()
var score_label := Label.new()
var end_backdrop := ColorRect.new()  # dims the board so the end text reads
var end_label := Label.new()
var best := 0  # highest score this session
var camera := Camera3D.new()
var turn_sound := AudioStreamPlayer.new()
var eat_sound := AudioStreamPlayer.new()
var crash_sound := AudioStreamPlayer.new()
var stage: Stage
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	food_piece.mesh = meshes["food"]
	add_child(food_piece)
	session.use_level(0)
	_build_stage()
	_build_hud()
	_build_sounds()
	_draw_dragon()
	_draw_food()


## Input arrives as events, so even a tap shorter than one frame is never missed.
## After a crash, game listens for enter or space. Arrow key inputs are ignored
func _unhandled_input(event: InputEvent) -> void:
	# N switches to the next level, only while waiting to start or after a crash
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_N:
		if session.over or not session.started:
			_restart(1)
		return
	if session.over:
		if event.is_action_pressed("ui_accept"):
			_restart()
		return
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS and not session.over:
		_clock -= TICK_SECONDS
		session.tick()
		_draw_dragon()
		_draw_food()
	if session.over:
		_finish()
	food_piece.rotate_y(1.5 * delta)
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	_build_board()
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


func _build_board() -> void:
	if stage != null:
		stage.queue_free()
	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)


func _build_sounds() -> void:
	turn_sound.stream = load("res://sfx/turn.wav")
	eat_sound.stream = load("res://sfx/eat.wav")
	crash_sound.stream = load("res://sfx/crash.wav")

	add_child(turn_sound)
	add_child(eat_sound)
	add_child(crash_sound)

	session.turned.connect(turn_sound.play)
	session.ate.connect(eat_sound.play)
	session.crashed.connect(crash_sound.play)


## Score text at top
func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	score_label.position = Vector2(24, 16)
	score_label.add_theme_font_size_override("font_size", 28)
	score_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	score_label.add_theme_constant_override("shadow_offset_x", 2)
	score_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(score_label)
	end_backdrop.color = Color(0, 0, 0, 0.6)
	end_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	end_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	end_backdrop.visible = false
	layer.add_child(end_backdrop)
	end_label.visible = false
	end_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	end_label.add_theme_font_size_override("font_size", 44)
	end_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	end_label.add_theme_constant_override("shadow_offset_x", 3)
	end_label.add_theme_constant_override("shadow_offset_y", 3)
	layer.add_child(end_label)


## The run ended: remember the best score and put up the end screen.
func _finish() -> void:
	if end_label.visible:
		return
	best = maxi(best, session.score)
	end_label.text = (
		(
			"Red checkers lose.\n\nLevel: %d    Eaten: %d    Best: %d\n\n"
			% [session.level_index + 1, session.score, best]
		)
		+ "Space or Enter to try again, N for next level"
	)
	end_label.visible = true
	end_backdrop.visible = true
	score_label.visible = false


## Space or Enter after a crash. Leads to a fresh run.
func _restart(step := 0) -> void:
	session.use_level(session.level_index + step)
	_build_board()
	end_label.visible = false
	end_backdrop.visible = false
	score_label.visible = true
	_clock = 0.0
	_draw_dragon()
	_draw_food()
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.look_at(camera.position - CAMERA_OFFSET)


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


## Food
func _draw_food() -> void:
	food_piece.position = _center(session.checker_food) + Vector3(0, 0.2, 0)
	score_label.text = "Level: %d    Eaten: %d" % [session.level_index + 1, session.score]
	if not session.started:
		score_label.text += "   (Press N for next level)"


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
