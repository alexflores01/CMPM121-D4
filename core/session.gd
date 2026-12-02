## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, crashing) belong here,
## so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

signal turned
signal ate
signal crashed

const SEED := 123  # fixed, so every run and every test places food the same way
const FOOD_REACH := 6  # distance in cells from the head new food may appear, so it stays in view

var board: Board
var dragon: Dragon
var checker_food := Vector2i.ZERO  # the one piece of food on the board
var score := 0  # pieces of food eaten this run
var started := false  # the run waits for the first arrow, so a slow load cannot crash it
var over := false  # the head hit a wall or the body; nothing moves until a restart
var rng := RandomNumberGenerator.new()
var level_index := -1  # no level loaded: the plain bordered board, used by tests


func _init(grid_size: Vector2i) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	rng.seed = SEED
	_place_food()


## An arrow key. The first one starts the run, even when Dragon ignores it as a repeat of
## the current heading, which is exactly what pressing right at the start sends.
func turn(direction: Vector2i) -> void:
	if over:
		return
	started = true
	dragon.turn(direction)
	turned.emit()


## One step of the rules. Nothing happens before the first arrow or after a crash.
func tick() -> void:
	if not started or over:
		return
	var next := dragon.next_cell()
	var eats := next == checker_food
	# The tail cell is safe only on ticks where the tail moves: eating holds it in place.
	var occupied: Array[Vector2i] = dragon.body.duplicate()
	if not eats:
		occupied.pop_back()
	if board.is_solid(next) or next in occupied:
		over = true
		crashed.emit()
		return
	dragon.tick(eats)
	if eats:
		score += 1
		ate.emit()
		_place_food()


## A fresh run on the same board: new dragon, score back to zero, food replaced.
func restart() -> void:
	dragon = Dragon.new(board.size)
	score = 0
	started = false
	over = false
	rng.seed = SEED
	_place_food()


func use_level(index: int) -> void:
	var level_paths := Level.paths()
	if level_paths.is_empty():
		return
	level_index = posmod(index, level_paths.size())
	var loaded := Level.load_level(level_paths[level_index])
	if loaded != null:
		board = loaded
	restart()


## Put the food on a random free cell: open floor, not under the dragon, and near enough
## to the head that the camera shows it. The seeded generator makes the choice repeatable,
## so a test can know where the food will land.
func _place_food() -> void:
	var near: Array[Vector2i] = []
	var anywhere: Array[Vector2i] = []
	var head := dragon.body[0]
	for cell: Vector2i in board.tiles:
		if board.is_solid(cell) or cell in dragon.body:
			continue
		anywhere.append(cell)
		if maxi(absi(cell.x - head.x), absi(cell.y - head.y)) <= FOOD_REACH:
			near.append(cell)
	var choices := near if not near.is_empty() else anywhere
	if choices.is_empty():
		return  # a full board has nowhere to put it; the food stays where it was
	checker_food = choices[rng.randi_range(0, choices.size() - 1)]
