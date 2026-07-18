class_name PlayerCar
extends Area2D

signal lane_changed(lane_index: int)

@export var lane_change_speed := 980.0

var lane_index := 1
var lane_positions := PackedFloat32Array()
var target_x := 0.0
var base_y := 0.0
var flash_time := 0.0
var flash_color := Color.WHITE


func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	monitoring = true
	monitorable = true
	queue_redraw()


func configure(new_lane_positions: PackedFloat32Array, new_base_y: float) -> void:
	lane_positions = new_lane_positions
	base_y = new_base_y
	if lane_positions.is_empty():
		return
	lane_index = clampi(lane_index, 0, lane_positions.size() - 1)
	target_x = lane_positions[lane_index]
	position = Vector2(target_x, base_y)


func reset_to_center() -> void:
	lane_index = 1
	if lane_positions.size() >= 3:
		target_x = lane_positions[lane_index]
		position = Vector2(target_x, base_y)
	rotation = 0.0


func move_lane(direction: int) -> void:
	if direction == 0 or lane_positions.is_empty():
		return
	var next_lane := clampi(lane_index + signi(direction), 0, lane_positions.size() - 1)
	if next_lane == lane_index:
		return
	lane_index = next_lane
	target_x = lane_positions[lane_index]
	lane_changed.emit(lane_index)


func show_hit() -> void:
	flash_color = Color("ff6b5f")
	flash_time = 0.24


func show_pickup() -> void:
	flash_color = Color("ffe36e")
	flash_time = 0.22


func _process(delta: float) -> void:
	position.x = move_toward(position.x, target_x, lane_change_speed * delta)
	position.y = base_y
	var lane_delta := target_x - position.x
	rotation = lerpf(rotation, clampf(lane_delta * 0.0015, -0.12, 0.12), 10.0 * delta)
	if flash_time > 0.0:
		flash_time = maxf(flash_time - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	var body_color := flash_color if flash_time > 0.0 else Color("14b89a")
	var outline := Color("0d3036")

	draw_rect(Rect2(-37.0, -50.0, 74.0, 108.0), Color("07191d66"))
	draw_rect(Rect2(-42.0, -34.0, 12.0, 28.0), outline)
	draw_rect(Rect2(30.0, -34.0, 12.0, 28.0), outline)
	draw_rect(Rect2(-42.0, 23.0, 12.0, 28.0), outline)
	draw_rect(Rect2(30.0, 23.0, 12.0, 28.0), outline)

	var body_points := PackedVector2Array([
		Vector2(-31.0, -55.0),
		Vector2(31.0, -55.0),
		Vector2(38.0, -35.0),
		Vector2(38.0, 48.0),
		Vector2(27.0, 58.0),
		Vector2(-27.0, 58.0),
		Vector2(-38.0, 48.0),
		Vector2(-38.0, -35.0),
	])
	draw_colored_polygon(body_points, body_color)
	draw_polyline(body_points, outline, 4.0, true)
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-24.0, -31.0),
			Vector2(24.0, -31.0),
			Vector2(28.0, -4.0),
			Vector2(-28.0, -4.0),
		]),
		Color("bde9e4")
	)
	draw_rect(Rect2(-27.0, 5.0, 54.0, 25.0), Color("0d7470"))
	draw_rect(Rect2(-26.0, 39.0, 52.0, 5.0), Color("ffd34e"))
	draw_circle(Vector2(-23.0, -45.0), 6.0, Color("fff0a8"))
	draw_circle(Vector2(23.0, -45.0), 6.0, Color("fff0a8"))
	draw_circle(Vector2(0.0, 18.0), 9.0, Color("ffc93c"))
	draw_string(ThemeDB.fallback_font, Vector2(-5.0, 23.0), "95", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, outline)
