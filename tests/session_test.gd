extends "res://tests/test_case.gd"


func test_nothing_moves_until_the_first_arrow() -> void:
	var session := Session.new(Vector2i(10, 10))
	var body := session.dragon.body.duplicate()
	session.tick()
	session.tick()
	assert_eq(session.dragon.body, body)
	assert_eq(session.score, 0)


func test_the_first_arrow_starts_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.checker_food = Vector2i(1, 1)
	session.turn(Vector2i.RIGHT)  # the same direction, so Dragon ignores it but Session starts
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_a_wall_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.checker_food = Vector2i(1, 1)
	session.turn(Vector2i.RIGHT)
	for i in 4:
		session.tick()
	assert_true(session.over)


func test_biting_the_body_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.checker_food = Vector2i(1, 1)
	# A hook whose fourth cell, not its tail, sits above the head.
	session.dragon.body = [
		Vector2i(5, 5), Vector2i(4, 5), Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)
	]
	session.dragon.heading = Vector2i.UP
	session.turn(Vector2i.UP)  # the first arrow, ignored by Dragon as a repeat
	session.tick()
	assert_true(session.over)


func test_chasing_the_tail_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.checker_food = Vector2i(1, 1)
	session.turn(Vector2i.RIGHT)
	session.tick()
	session.turn(Vector2i.DOWN)
	session.tick()
	session.turn(Vector2i.LEFT)
	session.tick()
	session.turn(Vector2i.UP)
	session.tick()
	assert_true(not session.over)
	assert_eq(session.dragon.body[0], Vector2i(5, 5))


func test_a_finished_run_stops_moving() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.checker_food = Vector2i(1, 1)
	session.turn(Vector2i.RIGHT)
	for i in 4:
		session.tick()
	var body := session.dragon.body.duplicate()
	session.tick()
	assert_eq(session.dragon.body, body)


func test_restart_puts_everything_back() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.checker_food = Vector2i(1, 1)
	session.turn(Vector2i.RIGHT)
	for i in 4:
		session.tick()
	assert_true(session.over)
	session.restart()
	assert_true(not session.over)
	assert_true(not session.started)
	assert_eq(session.score, 0)
	assert_eq(session.dragon.body.size(), 4)
	var body := session.dragon.body.duplicate()
	session.tick()
	assert_eq(session.dragon.body, body)  # still waiting for an arrow


func test_eating_food_grows_the_body_by_one() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.turn(Vector2i.RIGHT)
	var length := session.dragon.body.size()
	session.checker_food = session.dragon.body[0] + session.dragon.heading
	session.tick()
	assert_eq(session.dragon.body.size(), length + 1)


func test_food_beside_the_path_is_not_eaten() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.turn(Vector2i.RIGHT)
	var length := session.dragon.body.size()
	session.checker_food = session.dragon.body[0] + Vector2i.UP
	session.tick()
	assert_eq(session.dragon.body.size(), length)
	assert_eq(session.score, 0)


func test_new_food_never_appears_on_the_body() -> void:
	var session := Session.new(Vector2i(80, 80))
	session.turn(Vector2i.RIGHT)
	for bite in 30:
		session.checker_food = session.dragon.body[0] + session.dragon.heading
		session.tick()
		assert_true(session.checker_food not in session.dragon.body)
		assert_true(not session.board.is_solid(session.checker_food))


func test_score_counts_what_was_eaten() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.turn(Vector2i.RIGHT)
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
