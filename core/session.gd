## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted
const SEED := 123  # fixed, so every run and every test places food the same way
const FOOD_REACH := 6  # distance in cells from the head new food may appear, so it stays in view

var board: Board
var dragon: Dragon
var checker_food := Vector2i.ZERO  # the one piece of food on the board
var score := 0  # pieces of food eaten this run
var rng := RandomNumberGenerator.new()


func _init(grid_size: Vector2i) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	rng.seed = SEED
	_place_food()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	var eats := dragon.next_cell() == checker_food
	dragon.tick(eats)  # eating holds the tail back, so the body gains one segment
	if eats:
		score += 1
		_place_food()


## Place food on random free cell near checker head so camera can see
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
		return  # full board has nowhere to put it so food stays where it was
	checker_food = choices[rng.randi_range(0, choices.size() - 1)]
