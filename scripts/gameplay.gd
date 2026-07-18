class_name Gameplay
extends Control

signal exit_to_menu_requested

enum SessionState {
	READY,
	RUNNING,
	PAUSED,
	GAME_OVER,
}

const RUNNER_OBJECT_SCENE := preload("res://scenes/runner_object.tscn")

@export var starting_fuel := 100.0
@export var fuel_drain_per_second := 4.2
@export var fuel_pickup_amount := 28.0
@export var pothole_damage := 22.0
@export var rival_damage := 16.0
@export var base_world_speed := 510.0
@export var maximum_world_speed := 880.0
@export var distance_scale := 0.026
@export var initial_spawn_interval := 1.28
@export var minimum_spawn_interval := 0.72

@onready var road: RoadView = %Road
@onready var object_layer: Node2D = %ObjectLayer
@onready var player: PlayerCar = %Player
@onready var fuel_bar: ProgressBar = %FuelBar
@onready var fuel_label: Label = %FuelLabel
@onready var distance_label: Label = %DistanceLabel
@onready var points_label: Label = %PointsLabel
@onready var speed_label: Label = %SpeedLabel
@onready var feedback_label: Label = %FeedbackLabel
@onready var pause_button: Button = %PauseButton
@onready var controls: MarginContainer = %Controls
@onready var pause_overlay: ColorRect = %PauseOverlay
@onready var result_overlay: ColorRect = %ResultOverlay
@onready var pause_panel: PanelContainer = %PausePanel
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_distance: Label = %ResultDistance
@onready var result_points: Label = %ResultPoints
@onready var result_record: Label = %ResultRecord

var state := SessionState.READY
var fuel := 100.0
var distance_m := 0.0
var bonus_points := 0
var run_points := 0
var current_speed := 0.0
var spawn_time_left := 0.0
var feedback_time_left := 0.0
var touch_start_position := Vector2.ZERO
var touch_start_time_ms := 0
var touch_tracking := false
var active_objects: Array[RunnerObject] = []
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rng.randomize()
	_style_interface()
	_connect_interface()
	resized.connect(_on_view_resized)
	player.area_entered.connect(_on_player_area_entered)
	call_deferred("_begin_run")


func _style_interface() -> void:
	UIStyle.style_progress(fuel_bar)
	UIStyle.style_round_button(pause_button)
	UIStyle.style_round_button(%LeftButton)
	UIStyle.style_round_button(%RightButton)
	UIStyle.style_panel(pause_panel)
	UIStyle.style_panel(result_panel)
	UIStyle.style_button(%ResumeButton, true)
	UIStyle.style_button(%PauseRestartButton)
	UIStyle.style_button(%PauseMenuButton)
	UIStyle.style_button(%ResultRestartButton, true)
	UIStyle.style_button(%ResultMenuButton)


func _connect_interface() -> void:
	pause_button.pressed.connect(_toggle_pause)
	%LeftButton.pressed.connect(_move_left)
	%RightButton.pressed.connect(_move_right)
	%ResumeButton.pressed.connect(_resume_run)
	%PauseRestartButton.pressed.connect(_begin_run)
	%PauseMenuButton.pressed.connect(_go_to_menu)
	%ResultRestartButton.pressed.connect(_begin_run)
	%ResultMenuButton.pressed.connect(_go_to_menu)


func _begin_run() -> void:
	_clear_objects()
	state = SessionState.READY
	fuel = starting_fuel
	distance_m = 0.0
	bonus_points = 0
	run_points = 0
	current_speed = base_world_speed
	spawn_time_left = 0.8
	feedback_time_left = 0.0
	pause_overlay.visible = false
	result_overlay.visible = false
	controls.visible = true
	pause_button.visible = true
	_update_layout()
	player.reset_to_center()
	player.set_process(true)
	road.scroll_offset = 0.0
	road.set_world_speed(current_speed)
	_show_feedback("ПОЕХАЛИ!", UIStyle.YELLOW)
	state = SessionState.RUNNING
	_update_hud()


func _process(delta: float) -> void:
	_update_feedback(delta)
	if state != SessionState.RUNNING:
		return

	current_speed = minf(maximum_world_speed, base_world_speed + distance_m * 0.17)
	road.set_world_speed(current_speed)
	for road_object: RunnerObject in active_objects:
		if is_instance_valid(road_object):
			road_object.movement_speed = current_speed

	fuel = maxf(fuel - fuel_drain_per_second * delta, 0.0)
	distance_m += current_speed * distance_scale * delta
	run_points = int(distance_m * 0.55) + bonus_points
	spawn_time_left -= delta
	if spawn_time_left <= 0.0:
		_spawn_road_object()

	_update_hud()
	if fuel <= 0.0:
		_finish_run()


func _spawn_road_object() -> void:
	var lane_index := rng.randi_range(0, 2)
	var object_kind := _choose_object_kind()
	var road_object := RUNNER_OBJECT_SCENE.instantiate() as RunnerObject
	object_layer.add_child(road_object)
	road_object.setup(object_kind, lane_index, current_speed, size.y)
	road_object.position = Vector2(road.get_lane_center(lane_index), -140.0)
	road_object.left_screen.connect(_on_object_left_screen)
	active_objects.append(road_object)

	var difficulty := clampf(distance_m / 1900.0, 0.0, 1.0)
	var base_interval := lerpf(initial_spawn_interval, minimum_spawn_interval, difficulty)
	spawn_time_left = base_interval * rng.randf_range(0.88, 1.16)


func _choose_object_kind() -> int:
	var fuel_chance := 0.62 if fuel < 35.0 else 0.34
	var roll := rng.randf()
	if roll < fuel_chance:
		return RunnerObject.Kind.FUEL
	if roll < fuel_chance + 0.40:
		return RunnerObject.Kind.POTHOLE
	return RunnerObject.Kind.RIVAL


func _on_player_area_entered(area: Area2D) -> void:
	if state != SessionState.RUNNING or not (area is RunnerObject):
		return
	var road_object := area as RunnerObject
	if road_object.consumed:
		return

	active_objects.erase(road_object)
	match road_object.kind:
		RunnerObject.Kind.FUEL:
			fuel = minf(starting_fuel, fuel + fuel_pickup_amount)
			bonus_points += 25
			player.show_pickup()
			_show_feedback("+ ТОПЛИВО", UIStyle.YELLOW)
		RunnerObject.Kind.POTHOLE:
			fuel = maxf(fuel - pothole_damage, 0.0)
			player.show_hit()
			_show_feedback("ЯМА  −%d" % roundi(pothole_damage), UIStyle.RED)
		RunnerObject.Kind.RIVAL:
			fuel = maxf(fuel - rival_damage, 0.0)
			bonus_points += 10
			player.show_hit()
			_show_feedback("СТОЛКНОВЕНИЕ  +10", UIStyle.RED)
	road_object.collect()
	_update_hud()


func _on_object_left_screen(road_object: RunnerObject) -> void:
	active_objects.erase(road_object)


func _finish_run() -> void:
	if state == SessionState.GAME_OVER:
		return
	state = SessionState.GAME_OVER
	road.set_world_speed(0.0)
	_set_objects_speed(0.0)
	player.set_process(false)
	controls.visible = false
	pause_button.visible = false
	var is_record := SaveManager.register_run(distance_m, run_points)
	result_distance.text = "ДИСТАНЦИЯ  %.2f км" % (distance_m / 1000.0)
	result_points.text = "ОЧКИ ЗАЕЗДА  %d" % run_points
	result_record.text = "НОВЫЙ РЕКОРД!" if is_record else "РЕКОРД  %.2f км" % (SaveManager.get_best_distance_m() / 1000.0)
	result_overlay.visible = true
	%ResultRestartButton.grab_focus()


func _toggle_pause() -> void:
	if state == SessionState.RUNNING:
		_pause_run()
	elif state == SessionState.PAUSED:
		_resume_run()


func _pause_run() -> void:
	if state != SessionState.RUNNING:
		return
	state = SessionState.PAUSED
	road.set_world_speed(0.0)
	_set_objects_speed(0.0)
	player.set_process(false)
	pause_overlay.visible = true
	%ResumeButton.grab_focus()
	SaveManager.save_data()


func _resume_run() -> void:
	if state != SessionState.PAUSED:
		return
	%ResumeButton.release_focus()
	pause_overlay.visible = false
	state = SessionState.RUNNING
	road.set_world_speed(current_speed)
	_set_objects_speed(current_speed)
	player.set_process(true)


func _go_to_menu() -> void:
	SaveManager.save_data()
	exit_to_menu_requested.emit()


func _move_left() -> void:
	if state == SessionState.RUNNING:
		player.move_lane(-1)


func _move_right() -> void:
	if state == SessionState.RUNNING:
		player.move_lane(1)


func _set_objects_speed(speed: float) -> void:
	for road_object: RunnerObject in active_objects:
		if is_instance_valid(road_object):
			road_object.movement_speed = speed


func _clear_objects() -> void:
	for road_object: RunnerObject in active_objects:
		if is_instance_valid(road_object):
			road_object.queue_free()
	active_objects.clear()
	for child: Node in object_layer.get_children():
		child.queue_free()


func _update_layout() -> void:
	if not is_instance_valid(road) or size.x <= 0.0 or size.y <= 0.0:
		return
	var lane_positions := road.get_lane_centers()
	player.configure(lane_positions, size.y * 0.78)
	for road_object: RunnerObject in active_objects:
		if is_instance_valid(road_object):
			road_object.position.x = road.get_lane_center(road_object.lane_index)
			road_object.viewport_height = size.y


func _on_view_resized() -> void:
	call_deferred("_update_layout")


func _update_hud() -> void:
	fuel_bar.value = fuel
	fuel_label.text = "ТОПЛИВО  %d%%" % ceili(fuel)
	distance_label.text = "%.2f км" % (distance_m / 1000.0)
	points_label.text = "%d очк." % run_points
	speed_label.text = "%d км/ч" % roundi(72.0 + (current_speed - base_world_speed) * 0.12)


func _show_feedback(text: String, color: Color) -> void:
	feedback_label.text = text
	feedback_label.modulate = color
	feedback_label.visible = true
	feedback_time_left = 0.85


func _update_feedback(delta: float) -> void:
	if feedback_time_left <= 0.0:
		return
	feedback_time_left = maxf(feedback_time_left - delta, 0.0)
	feedback_label.modulate.a = clampf(feedback_time_left / 0.25, 0.0, 1.0)
	if feedback_time_left <= 0.0:
		feedback_label.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		if state == SessionState.GAME_OVER:
			_go_to_menu()
		else:
			_toggle_pause()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("restart"):
		_begin_run()
		get_viewport().set_input_as_handled()
		return

	if state != SessionState.RUNNING:
		return

	if event.is_action_pressed("lane_left") or event.is_action_pressed("ui_left"):
		_move_left()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("lane_right") or event.is_action_pressed("ui_right"):
		_move_right()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenTouch:
		_handle_screen_touch(event as InputEventScreenTouch)


func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		touch_tracking = true
		touch_start_position = event.position
		touch_start_time_ms = Time.get_ticks_msec()
		return
	if not touch_tracking:
		return
	touch_tracking = false
	var drag := event.position - touch_start_position
	var elapsed_ms := Time.get_ticks_msec() - touch_start_time_ms
	if absf(drag.x) >= 72.0 and absf(drag.x) > absf(drag.y) and elapsed_ms <= 480:
		player.move_lane(-1 if drag.x < 0.0 else 1)
	else:
		_move_from_pointer(event.position)


func _move_from_pointer(pointer_position: Vector2) -> void:
	if pointer_position.x < size.x * 0.5:
		_move_left()
	else:
		_move_right()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == SessionState.RUNNING:
		call_deferred("_pause_run")
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if state == SessionState.RUNNING:
			_pause_run()
		elif state == SessionState.PAUSED or state == SessionState.GAME_OVER:
			_go_to_menu()
