extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_eating_food_grows_the_body_by_one() -> void:
	var session := Session.new(Vector2i(10, 10))
	var length := session.dragon.body.size()
	session.checker_food = session.dragon.body[0] + session.dragon.heading
	session.tick()
	assert_eq(session.dragon.body.size(), length + 1)


func test_food_beside_the_path_is_not_eaten() -> void:
	var session := Session.new(Vector2i(10, 10))
	var length := session.dragon.body.size()
	session.checker_food = session.dragon.body[0] + Vector2i.UP
	session.tick()
	assert_eq(session.dragon.body.size(), length)
	assert_eq(session.score, 0)


func test_new_food_never_appears_on_the_body() -> void:
	var session := Session.new(Vector2i(80, 80))
	for bite in 30:
		session.checker_food = session.dragon.body[0] + session.dragon.heading
		session.tick()
		assert_true(session.checker_food not in session.dragon.body)
		assert_true(not session.board.is_solid(session.checker_food))


func test_score_counts_what_was_eaten() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_eq(session.score, 0)
	for i in 3:
		session.checker_food = session.dragon.body[0] + session.dragon.heading
		session.tick()
	assert_eq(session.score, 3)


func test_food_starts_on_open_floor_off_the_body() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(not session.board.is_solid(session.checker_food))
	assert_true(session.checker_food not in session.dragon.body)


func test_the_seed_places_food_the_same_way_every_run() -> void:
	var first := Session.new(Vector2i(10, 10))
	var second := Session.new(Vector2i(10, 10))
	assert_eq(first.checker_food, second.checker_food)
