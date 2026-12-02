extends "res://tests/test_case.gd"


func test_every_level_loads() -> void:
	assert_true(Level.paths().size() >= 3)
	for path in Level.paths():
		assert_true(Level.load_level(path) != null)


## Playable: the whole starting dragon and the cell it moves into first are open floor
func test_every_level_start_is_clear() -> void:
	for path in Level.paths():
		var board: Board = Level.load_level(path)
		var dragon := Dragon.new(board.size)
		for cell in dragon.body + [dragon.next_cell()]:
			assert_true(not board.is_solid(cell))
