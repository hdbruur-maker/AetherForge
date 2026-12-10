# AetherForge

A Godot 4 starter for a top-down 2D action-roguelike, written in GDScript.
The playable prototype generates connected rooms, spawns a player, and loads
JSON movement mods. Art uses simple procedural shapes so no external assets or
plugins are needed. Combat, enemies, loot, progression, and saves are future work.

## Setup

1. Install **Godot 4.3 or newer, standard edition**; .NET is not required.
2. In the project manager, choose **Import** and select this folder's
   `project.godot` (the Godot project root is `AetherForge/`).
3. Open the project and press **F6** to run the open main scene, or **F5** to run
   the configured main scene. No manual node or input setup is required.
4. Move with **WASD or arrow keys**, **Space** to dash, and **R** to generate a
   new dungeon. Godot's **F8** stops a running editor session.

With a Godot executable on your PATH, run from this directory:

```sh
godot --editor --path .
godot --path .
```

For an import and a short startup check on a machine without a display:

```sh
godot --headless --path . --editor --import
godot --headless --path . --quit-after 120
```

## Structure and architecture

```text
AetherForge/
├── project.godot
├── scenes/
│   ├── main.tscn                 # Composition, dungeon, player, HUD
│   └── player.tscn               # CharacterBody2D, collision, camera
├── scripts/
│   ├── core/
│   │   ├── game.gd               # Startup, mods, run creation, input
│   │   └── player.gd             # Movement and state transitions
│   ├── generation/
│   │   ├── dungeon_generator.gd  # Seeded, scene-independent layout data
│   │   └── dungeon_view.gd       # Draw layout and build wall collision
│   └── modding/
│       └── mod_loader.gd         # JSON parsing and validation
└── data/
    └── mods/
        └── fleetfoot.json
```

`game.gd` is the composition root. It applies validated mod settings, requests
a layout, builds its view, and resets the player at the first room's center.
There are no autoloads or third-party dependencies.

`DungeonGenerator` uses its own `RandomNumberGenerator`. The same seed produces
the same layout under the same Godot version and generator implementation.
Set `dungeon_seed` on the main scene's root to a nonzero integer to reproduce a
run; zero chooses a random startup seed. R always chooses a new random seed.
The generator tries up to 160 placements for 12 non-overlapping rectangular
rooms on a 70 × 44 grid. It may return fewer rooms. L-shaped corridors link
each accepted room to the previous one, keeping all floor cells connected.
The returned dictionary contains the seed, grid size, rooms, floor-cell set,
and spawn cell. Coordinates are in tiles until the view converts them to pixels.

`DungeonView` draws floors and walls and creates shared-shape wall colliders
at 24 pixels per cell. Walls include diagonal neighbors to close corners.
This simple adapter is suitable for a small prototype; replace it with
TileMapLayer-based rendering and batched collision for larger maps. Physics
layer 1 is the world; layer 2 is the player, which collides with the world.

`Player` updates in `_physics_process`, normalizes directional input through
`Input.get_vector`, and calls `move_and_slide`. Its explicit enum state machine
has IDLE, RUN, and DASH states and emits `state_changed` for animation or audio.
Normal movement accelerates and brakes; dashes lock the last facing direction,
have a duration and cooldown, and end on wall contact. Dashes do not yet grant
invulnerability. `reset_at` clears velocity and timers between runs.

## JSON mods

The bundled `data/mods/fleetfoot.json` is active by default. It raises movement
speed from 190 to 220 pixels/second and reduces dash cooldown from 0.5 to 0.4
seconds. Remove that file or move it outside the mods directory to try defaults.

Mods are data only. They cannot load scripts, resources, or arbitrary properties.
Each file needs `schema_version: 1`, nonempty string `id`, `name`, and `version`,
and a `player` object containing supported numeric overrides. `description` is
optional metadata. Unsupported player keys, out-of-range values, malformed
documents, and duplicate IDs within a directory reject the entire mod with a
warning; loading continues with the next file.

| Player key | Accepted range | Units |
| --- | --- | --- |
| `move_speed` | 50–400 | pixels/second |
| `acceleration` | 100–4000 | pixels/second² |
| `dash_speed` | 100–900 | pixels/second |
| `dash_duration` | 0.05–0.5 | seconds |
| `dash_cooldown` | 0.2–3.0 | seconds |

Files load in filename order from `res://data/mods`, then from `user://mods`.
Later files override earlier values per setting. User mods take precedence
over bundled mods; IDs are scoped to each directory. Loading is nonrecursive
and occurs at startup. In the editor, use **Project → Open User Data Folder**
to locate the writable user directory; create JSON files in its `mods` folder
and restart the game. The HUD lists accepted mod IDs.

When exporting, install Godot's export templates, create an export preset, and
add `data/mods/*.json` to **Filters to export non-resource files/folders** so the
bundled mod is included in the PCK. Export into `exports/` or `build/`.
The `.gitignore` excludes those outputs and Godot's generated `.godot/` cache;
commit scenes, scripts, source assets, and any Godot-generated `.uid` sidecars.
