class_name DungeonView
extends Node2D
## Placeholder rendering and collision for a generated layout.
## Replace this adapter with TileMapLayer scenes when art is available.

const TILE_SIZE := 24
const FLOOR_COLOR := Color("202d40")
const WALL_COLOR := Color("485b73")

var floor_cells: Dictionary = {}
var wall_cells: Dictionary = {}
var _walls: StaticBody2D


func build(layout: Dictionary) -> void:
	floor_cells = layout["floor_cells"]
	wall_cells.clear()
	if is_instance_valid(_walls):
		# Detach immediately so a regenerated run cannot hit the previous walls.
		remove_child(_walls)
		_walls.queue_free()
	_walls = StaticBody2D.new()
	_walls.name = "Walls"
	_walls.collision_layer = 1
	_walls.collision_mask = 0
	add_child(_walls)
	for cell: Vector2i in floor_cells:
		for y in range(-1, 2):
			for x in range(-1, 2):
				var neighbor := cell + Vector2i(x, y)
				if not floor_cells.has(neighbor):
					wall_cells[neighbor] = true
	var shape := RectangleShape2D.new()
	shape.size = Vector2.ONE * TILE_SIZE
	for cell: Vector2i in wall_cells:
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.position = cell_to_world(cell)
		_walls.add_child(collider)
	queue_redraw()


func cell_to_world(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE


func _draw() -> void:
	for cell: Vector2i in floor_cells:
		draw_rect(Rect2(Vector2(cell) * TILE_SIZE, Vector2.ONE * TILE_SIZE), FLOOR_COLOR)
	for cell: Vector2i in wall_cells:
		draw_rect(Rect2(Vector2(cell) * TILE_SIZE, Vector2.ONE * TILE_SIZE), WALL_COLOR)
