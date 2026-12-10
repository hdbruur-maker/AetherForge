extends Node2D
## Composition root: load content, generate a run, then place the player.

@export var dungeon_seed: int = 0 ## Zero chooses a random seed on startup.

@onready var dungeon: DungeonView = $Dungeon
@onready var player: Player = $Player
@onready var instructions: Label = $HUD/Instructions

var _seed_rng := RandomNumberGenerator.new()
var _loaded_mods: Array[String] = []


func _ready() -> void:
	_seed_rng.randomize()
	var loader := ModLoader.new()
	var overrides := loader.load_directory("res://data/mods")
	_loaded_mods.append_array(loader.loaded_ids)
	# user:// remains writable when the game is exported.
	DirAccess.make_dir_recursive_absolute("user://mods")
	var user_overrides := loader.load_directory("user://mods")
	_loaded_mods.append_array(loader.loaded_ids)
	overrides.merge(user_overrides, true)
	for stat in overrides:
		player.set(stat, float(overrides[stat]))
	start_run(dungeon_seed if dungeon_seed != 0 else _seed_rng.randi_range(1, 2147483647))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("regenerate") and not event.is_echo():
		start_run(_seed_rng.randi_range(1, 2147483647))


func start_run(seed_value: int) -> void:
	var layout := DungeonGenerator.new().generate(seed_value)
	dungeon.build(layout)
	player.reset_at(dungeon.cell_to_world(layout["spawn_cell"]))
	instructions.text = (
		"AetherForge | Seed: %d | Rooms: %d\n" % [seed_value, layout["rooms"].size()]
		+ "WASD / Arrows: move   Space: dash   R: new dungeon\n"
		+ "Mods: " + (", ".join(_loaded_mods) if not _loaded_mods.is_empty() else "none")
	)
