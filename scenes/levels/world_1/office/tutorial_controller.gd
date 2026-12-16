extends Node
## Records evidence independently of presentation order. Each task completes once.
signal task_completed(id: String)
signal tasks_changed
signal exit_unlocked
const TASKS = ["left", "right", "jump", "obstacle", "desk", "blueprint", "exit"]
const CASE_LEFT := 390.0
const CASE_RIGHT := 410.0
const CASE_PLAYER_Y := 491.0
var completed: Array[String] = []
var left_distance := 0.0
var right_distance := 0.0
var approach_side := 0
var reached_case_top := false
var ready_emitted := false

func record(id: String) -> void:
	if id not in TASKS or id in completed:
		return
	completed.append(id)
	task_completed.emit(id)
	tasks_changed.emit()
	if can_exit() and not ready_emitted:
		ready_emitted = true
		exit_unlocked.emit()

func observe_motion(from: Vector2, to: Vector2, grounded: bool, commanded_jump: bool) -> void:
	var dx := to.x - from.x
	# Reject teleports and accumulate only real grounded, directional displacement.
	if absf(dx) < 8 and grounded:
		left_distance += maxf(-dx, 0)
		right_distance += maxf(dx, 0)
	if left_distance >= 32: record("left")
	if right_distance >= 32: record("right")
	if commanded_jump and not grounded and to.y < from.y:
		record("jump")
		if from.x < CASE_LEFT:
			approach_side = -1
			reached_case_top = false
		elif from.x > CASE_RIGHT:
			approach_side = 1
			reached_case_top = false
	if approach_side != 0:
		if to.x >= CASE_LEFT and to.x <= CASE_RIGHT and to.y <= CASE_PLAYER_Y + 0.1:
			reached_case_top = true
		if reached_case_top and ((approach_side < 0 and to.x > CASE_RIGHT + 6.0)
				or (approach_side > 0 and to.x < CASE_LEFT - 6.0)):
			record("obstacle")
		if grounded and to.y > CASE_PLAYER_Y + 8.0:
			approach_side = 0
			reached_case_top = false

func interacted(id: String) -> void:
	if id in ["desk", "blueprint"]: record(id)

func can_exit() -> bool:
	for id in TASKS.slice(0, 6):
		if id not in completed: return false
	return true

func active_task() -> String:
	for id in TASKS:
		if id not in completed: return id
	return "exit"
