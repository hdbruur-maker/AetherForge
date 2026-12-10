class_name DungeonGenerator
extends RefCounted
## Pure layout generation: no nodes, rendering, or global RNG state.
## Rooms are Rect2i values in tile coordinates; floor cells include corridors.

const MAP_SIZE := Vector2i(70, 44)
const MIN_ROOM_SIZE := 6
const MAX_ROOM_SIZE := 12
const TARGET_ROOMS := 12
const MAX_ATTEMPTS := 160


func generate(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var rooms: Array[Rect2i] = []
	var floor_cells: Dictionary = {}
	for _attempt in range(MAX_ATTEMPTS):
		if rooms.size() >= TARGET_ROOMS:
			break
		var size := Vector2i(
			rng.randi_range(MIN_ROOM_SIZE, MAX_ROOM_SIZE),
			rng.randi_range(MIN_ROOM_SIZE, MAX_ROOM_SIZE)
		)
		var origin := Vector2i(
			rng.randi_range(2, MAP_SIZE.x - size.x - 2),
			rng.randi_range(2, MAP_SIZE.y - size.y - 2)
		)
		var room := Rect2i(origin, size)
		var overlaps := false
		for existing in rooms:
			if room.grow(1).intersects(existing):
				overlaps = true
				break
		if overlaps:
			continue
		for y in range(room.position.y, room.end.y):
			for x in range(room.position.x, room.end.x):
				floor_cells[Vector2i(x, y)] = true
		if not rooms.is_empty():
			_carve_corridor(floor_cells, rooms.back().get_center(), room.get_center(), rng)
		rooms.append(room)

	# Fixed valid dimensions guarantee the first placement succeeds.
	return {
		"seed": seed_value,
		"size": MAP_SIZE,
		"rooms": rooms,
		"floor_cells": floor_cells,
		"spawn_cell": rooms[0].get_center(),
	}


func _carve_corridor(cells: Dictionary, start: Vector2i, end: Vector2i,
		rng: RandomNumberGenerator) -> void:
	var cell := start
	var horizontal_first := rng.randf() < 0.5
	while cell != end:
		cells[cell] = true
		if (horizontal_first and cell.x != end.x) or cell.y == end.y:
			cell.x += 1 if end.x > cell.x else -1
		else:
			cell.y += 1 if end.y > cell.y else -1
	cells[end] = true
