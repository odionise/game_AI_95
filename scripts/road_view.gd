class_name RoadView
extends Control

@export_range(0.55, 0.9, 0.01) var road_width_ratio := 0.76
@export var lane_dash_length := 54.0
@export var lane_gap_length := 42.0

var world_speed := 0.0
var scroll_offset := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()


func _process(delta: float) -> void:
	if world_speed <= 0.0:
		return
	scroll_offset = fmod(scroll_offset + world_speed * delta, lane_dash_length + lane_gap_length)
	queue_redraw()


func set_world_speed(value: float) -> void:
	world_speed = maxf(value, 0.0)


func get_road_rect() -> Rect2:
	var available_width := maxf(size.x - 72.0, 0.0)
	var minimum_width := minf(360.0, available_width)
	var road_width := clampf(size.x * road_width_ratio, minimum_width, available_width)
	return Rect2(Vector2((size.x - road_width) * 0.5, 0.0), Vector2(road_width, size.y))


func get_lane_center(lane_index: int) -> float:
	var road_rect := get_road_rect()
	var lane_width := road_rect.size.x / 3.0
	return road_rect.position.x + lane_width * (float(clampi(lane_index, 0, 2)) + 0.5)


func get_lane_centers() -> PackedFloat32Array:
	return PackedFloat32Array([
		get_lane_center(0),
		get_lane_center(1),
		get_lane_center(2),
	])


func _draw() -> void:
	if size.x <= 24.0 or size.y <= 0.0:
		return
	var road_rect := get_road_rect()
	var grass_color := Color("315d49")
	var grass_dark := Color("254b3a")
	var asphalt := Color("26343a")
	var shoulder := Color("d7d7c8")

	draw_rect(Rect2(Vector2.ZERO, size), grass_color)
	draw_rect(Rect2(Vector2.ZERO, Vector2(road_rect.position.x - 18.0, size.y)), grass_dark)
	draw_rect(
		Rect2(Vector2(road_rect.end.x + 18.0, 0.0), Vector2(size.x - road_rect.end.x - 18.0, size.y)),
		grass_dark
	)
	draw_rect(Rect2(Vector2(road_rect.position.x - 18.0, 0.0), Vector2(18.0, size.y)), shoulder)
	draw_rect(Rect2(Vector2(road_rect.end.x, 0.0), Vector2(18.0, size.y)), shoulder)
	draw_rect(road_rect, asphalt)

	var edge_offset := fmod(scroll_offset * 0.75, 64.0)
	var edge_y := -64.0 + edge_offset
	while edge_y < size.y:
		draw_rect(Rect2(Vector2(road_rect.position.x - 18.0, edge_y), Vector2(18.0, 34.0)), Color("e85d4f"))
		draw_rect(Rect2(Vector2(road_rect.end.x, edge_y), Vector2(18.0, 34.0)), Color("e85d4f"))
		edge_y += 64.0

	var lane_width := road_rect.size.x / 3.0
	for lane_separator in range(1, 3):
		var x := road_rect.position.x + lane_width * float(lane_separator)
		var dash_y := -lane_dash_length + scroll_offset
		while dash_y < size.y:
			draw_rect(
				Rect2(Vector2(x - 3.5, dash_y), Vector2(7.0, lane_dash_length)),
				Color("f7f0c6b8")
			)
			dash_y += lane_dash_length + lane_gap_length

	for marker_index in range(11):
		var marker_y := fmod(float(marker_index) * 137.0 + scroll_offset * 0.36, size.y + 160.0) - 80.0
		var left_x := road_rect.position.x - 52.0 - float(marker_index % 2) * 20.0
		var right_x := road_rect.end.x + 52.0 + float((marker_index + 1) % 2) * 20.0
		draw_circle(Vector2(left_x, marker_y), 13.0, Color("6d9f58"))
		draw_circle(Vector2(right_x, marker_y + 48.0), 11.0, Color("6d9f58"))
