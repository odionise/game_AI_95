class_name RunnerObject
extends Area2D

signal left_screen(object: RunnerObject)

enum Kind {
	FUEL,
	POTHOLE,
	RIVAL,
}

var kind := Kind.FUEL
var lane_index := 1
var movement_speed := 0.0
var viewport_height := 1280.0
var consumed := false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true
	queue_redraw()


func setup(object_kind: int, object_lane: int, speed: float, screen_height: float) -> void:
	kind = object_kind
	lane_index = object_lane
	movement_speed = speed
	viewport_height = screen_height
	var shape := RectangleShape2D.new()
	match kind:
		Kind.FUEL:
			shape.size = Vector2(48.0, 58.0)
		Kind.POTHOLE:
			shape.size = Vector2(78.0, 42.0)
		Kind.RIVAL:
			shape.size = Vector2(62.0, 102.0)
	collision_shape.shape = shape
	queue_redraw()


func collect() -> void:
	if consumed:
		return
	consumed = true
	set_deferred("monitorable", false)
	queue_free()


func _process(delta: float) -> void:
	position.y += movement_speed * delta
	if position.y > viewport_height + 150.0:
		left_screen.emit(self)
		queue_free()


func _draw() -> void:
	match kind:
		Kind.FUEL:
			_draw_fuel()
		Kind.POTHOLE:
			_draw_pothole()
		Kind.RIVAL:
			_draw_rival()


func _draw_fuel() -> void:
	draw_rect(Rect2(-25.0, -29.0, 50.0, 62.0), Color("14242a66"))
	draw_rect(Rect2(-22.0, -31.0, 44.0, 58.0), Color("ffc93c"))
	draw_rect(Rect2(-22.0, -31.0, 44.0, 58.0), Color("6d4c16"), false, 4.0)
	draw_rect(Rect2(5.0, -40.0, 14.0, 12.0), Color("25373d"))
	draw_rect(Rect2(-12.0, -18.0, 24.0, 32.0), Color("fff4bb"))
	draw_string(ThemeDB.fallback_font, Vector2(-9.0, 7.0), "95", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 15, Color("7b5517"))


func _draw_pothole() -> void:
	var outer := PackedVector2Array([
		Vector2(-43.0, -8.0), Vector2(-29.0, -21.0), Vector2(-4.0, -25.0),
		Vector2(24.0, -19.0), Vector2(43.0, -4.0), Vector2(31.0, 18.0),
		Vector2(4.0, 24.0), Vector2(-25.0, 17.0),
	])
	draw_colored_polygon(outer, Color("0b1519"))
	draw_polyline(outer, Color("53636a"), 5.0, true)
	draw_circle(Vector2(-9.0, -3.0), 9.0, Color("17252a"))
	draw_circle(Vector2(18.0, 7.0), 6.0, Color("17252a"))


func _draw_rival() -> void:
	draw_rect(Rect2(-36.0, -53.0, 72.0, 112.0), Color("07191d55"))
	draw_rect(Rect2(-39.0, -31.0, 10.0, 24.0), Color("131c20"))
	draw_rect(Rect2(29.0, -31.0, 10.0, 24.0), Color("131c20"))
	draw_rect(Rect2(-39.0, 25.0, 10.0, 24.0), Color("131c20"))
	draw_rect(Rect2(29.0, 25.0, 10.0, 24.0), Color("131c20"))
	draw_rect(Rect2(-31.0, -55.0, 62.0, 108.0), Color("e75b52"))
	draw_rect(Rect2(-23.0, -30.0, 46.0, 29.0), Color("b9d9df"))
	draw_rect(Rect2(-23.0, 8.0, 46.0, 25.0), Color("7c2627"))
	draw_circle(Vector2(-20.0, -46.0), 5.0, Color("fff0a8"))
	draw_circle(Vector2(20.0, -46.0), 5.0, Color("fff0a8"))
