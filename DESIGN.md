# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Our creature is a chain of red checker pieces sliding across a 32 x 32 grid gameboard where it eats scattered blueberries. Playing should feel brisk, tactile, and tense as you steer and grow the chain without crashing or biting your own body.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| Levels in text files | Language | Three checker board maps live as text in levels/, one character per cell, with a legend mapping characters to tile kinds, and adding a fourth needs no code. A parser test loads every level, and a test checks that each level's starting checkered-snake and the cell ahead of it are open floor. |
| Sound as code | Content | `tools/build_sfx.py` synthesizes a checker rattle for red checker snake on each turn, a chime for item/food collection and a checkers-falling SFX on crash. `Session` emits signals (`turned`, `ate`, `crashed`), and `app/` (such as `main.gd`) listens to play each sound so `core/` stays decoupled from audio, a run ends on crashing into a wall/obstacle or biting its own body. |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor`, `wall` or `obstacle` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| obstacle | a black checker lying on the board, solid, so hitting it ends the run | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| checker | what the game pieces look like, based on real life checker pieces | `build_head`, `build_straight`, `build_tail` in `tools/build_art.py` |
| voxel | one small cube in the layer art a piece is built from | `voxels()` in `tools/build_art.py` |
| resolution | how many voxels span one cell edge. | `VOXELS`, `CHECKER_RESOLUTION`, the `resolution` argument of `voxels()` |
| square | one floor cell, drawn as a single flat quad with no thickness | `square()` in `tools/build_art.py` |
| checkered | the floor tint that alternates white and black, cell by cell | `WHITE_SQUARE`, `BLACK_SQUARE`, `checkered` in `app/stage.gd` |
| food | what the dragon eats: it's a blueberry | `Session.checker_food`, `Session.FOOD_REACH`, `build_food` in `tools/build_art.py` |
| score | how many pieces of food the dragon has eaten | `Session.score` |
| started | run is waiting to start by arrow key input | `Session.started`, `Session.turn()` |
| over | the run ended because the head hit a wall or an obstacle or the checkered-snake's body | `Session.over`, `Session.tick()` |
| restart | restarts the game, resetting score to 0 | `Session.restart()` |
| best | the highest score the player reached, restarts on game window reset | `best` in `app/main.gd` |
| signal | an event emitted by `Session` (`turned`, `ate`, `crashed`) when a game rule milestone happens | `turned`, `ate`, `crashed` in `core/session.gd` |
| tap | one short chip sound used on a turn or chained for a crash | `tap()` in `tools/build_sfx.py` |
| sfx | folder holding the generated `.wav` sound effect files | `sfx/` |
| level | a board described as text | `Level` in `core/level.gd` |
| legend | mapping from single characters in a level file to tile kinds | `Level.LEGEND` |
| level index | index of the currently active level file in `Level.paths()` | `Session.level_index` |

## Where things live

* **Rules live in `core/**`, as plain `RefCounted` scripts with no nodes, so test run them headless:
  * `session.gd`: one run, food, score, crashing, and which level is loaded
  * `dragon.gd` : movement and the turn queue
  * `board.gd`: which tile kind is in each cell and what each kind means (`Board.TILES`)
  * `level.gd`: turns a text file into a `Board`
  * `kit.gd`: which piece goes in each body cell, and how far to rotate it
* **Drawing lives in `app/`:**
  * `main.gd`: the engine adapter, keeps the clock, passes keys in, draws the checkerd-snake and food, plays sounds
  * `stage.gd`: sky, sun, and one `MultiMesh` per tile kind
* **Content is made by scripts in `tools/`:** `build_art.py` writes `art/dragon_kit.glb`, and `bui;d_sfx.py` writes `sfx/*.wav`. Levels are plain text in `levels/`.
* **How an event gets from rules to the screen:**
  1. An arrow key reaches `main.gd`'s `_unhandle_input()`, which calls `Session.turn()`.
  2. Every `TICK_SECONDS`, `main.gd`'s `_process()` calls `Session.tick()`, then redraws from the state the session holds (`dragon.body`, `checker_food`, `score,`, `over`).
  3. When a rule fires, `Session` emits `turned`, `ate`, or `crashed`. `main.gd` connected each one to an `AudioStreamPlayer` in `_build_sounds()`, so the sound plays without `core/` knowing audio exits.
* **`deno task boundary`** fails if a `core/` script reaches for nodes, input, or the screen, which keeps this split honest.

## Adding a tile kind

Our black checker `obstacle` was added this way, follow the same steps with your own name.

1. **Rule:** add a row to `Board.TILES` in `core/board.gd`, such as `"obstacle"`: {"solid": true}. Rules only ask `is_solid()`, so nothing else in `core/` changes.
2. **Level character:** add a character to `Level.LEGEND` in `core/level.gd`, such as `"x": "obstacle"`.
3. **Model:** in `tools/build_art.py`, add a material to `make_materials()` if you need a new color, write a `build_<kind>(bm)` builder, and add it to the `TILES` registry under the same name as in `Board.TILES`. Run `deno task art`.
4. **Use it:** put the new character in a file in `levels/`.
5. **Check it:** `deno task kit` shows the new piece by name, and `deno task test` checks every level still loads and starts clear.

`app/stage.gd` needs no change: it draws each kind with the mesh of the same name, and draws the checkerboard floor under any kind that isn't `floor` or `wall`, so a piece that doesn't fill its cell still sits on the board.

## Patterns, and what they bought us

_Each pattern you used on purpose, where it is, and what it made easier (or harder).
Where a SOLID principle explains why it helped (for example, open/closed: a new tile
kind or powerup is added, not edited in), say which one._

| Type Object | `Board.TILES` | Rules ask what a tile kind means (`solid`), never which kind it is, so the obstacle was a new row, not new `if's. **Open/closed.** |
| Data-driven content |`levels/*.txt`,`Level.LEGEND` | A new level is a new text file; `Level` and `Session` don't change. **Open/closed.** |
| Observer | `Session` signals, connected in `main.gd` | Sound was added without editing any rule. `core/` depends on nothing in `app/`. **Dependency inversion.** |
| Command |`Dragon._turns` | Two quick key presses inside one tick both apply, on successive ticks, instead of one being lost. |

The cost: a rule can't put anything on screen directly. It has to change state that `main.gd` reads, or emit a signal that `main.gd` listens for.

## Sound as code

* **What it does:** Generates three sound effects (`turn`, `eat`, and `crash`) by script rather than by hand so audio stays repeatable and easy to tune.
* **Where it lives:** `tools/build_sfx.py`, run with `uv run tools/build_sfx.py`.
* **How to add a sound:** Add and emit a signal in `core/session.gd`, add a `save()` line in `tools/build_sfx.py`, and connect the signal to an `AudioStreamPlayer` in `app/main.gd`.
* **Pattern:** Uses the observer pattern: `Session` announces gameplay events without knowing anything about audio, applying dependency inversion so `core/` never depends on `app/`.

## Levels in text files

* **What it does:** Stores three checker board maps as text files with different wall/obstacle layouts. After a crash, Space or Enter replays the same level and N moves to the next one (wrapping back to the first), N also switches levels before the first move.
* **Where it lives:**
  * the level files: `levels/`
  * the parser and legend: `core/level.gd` (`Level.LEGEND`, `Level.parse()`, `Level.paths()`, `Level.load_level()`)
  * where Session switches boards: `core/session.gd` (`Session.level_index`, `Session.use_level()`)
  * where the game switches levels and redraws walls: `app/main.gd` (`_ready()`, `_unhandled_input()`, `_restart()`, `_build_board()`)
  * the tests: `tests/level_test.gd`
* **Legend:** `#` is `"wall"`, and `.` is `"floor"`, and `x` is `"obstacle"`.
* **How to add a level:** Create a new `.txt` file in `levels/`: a rectangle of `#` and `.` characters, with the checker-snake's starting cells (the middle of the board, facing right) and the cell ahead of them open floor. No code changes needed, `deno task test` checks it.
* **Pattern:** Uses a small text grid data language where each character stands for a tile kind, adding levels requires no edits to `Level` or `Session`, following the open/closed principle.

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

**A core kept apart from the framework, guarded by a boundary gate**.

* **The problem:** when game rules live inside the code that draws and reads input, you can only test a ruleby running the whole game and playing until it happens. Rendering changes break rules, and rule changes break rendering.
* **The practice:** keep every rule in a plain core that knows nothing about the screen or input. A thin adapter feeds it input, reads its state to draw, and listens for its events. A check fails the build if the core starts reaching for the framework. This is the split we used in our TypeScript demos.
* **The mechanism:** in Godot, `core/` scripts extend `RedCounted` instead of `Node`, so they run with no scene tree. `tests/run_test.gd` runs them through `godot --headless`. Events cross the boundary as GDScript `signal`s, which `app/main.gd` connects to. `scripts/check-boundary.ts` is the gate.
  * **What got easier:** signals are built into the language, so we didn't need to write an event emitter.
  * **What got harder:** Godot exits 0 even when a script fails to parse, so `scripts/godot.ts` has to watch the output to fail CI.
  * **What we gave up:** GDScript's `class_name` makes every class global with no import lines, so the gate can't trace imports the way it did in TypeScript. It scans the text for engine words instead, which is simpler but less complete.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Blender exports emission strength | [Blender glTF manual: Emissive](https://docs.blender.org/manual/en/5.2/addons/import_export/scene_gltf2.html#emissive) | The exported GLB contains Ember's emission strength of 3. |
| Non-resource files such as `.txt` levels are left out of exports unless listed in the include filter | [Godot docs: Expoting project, Resource options](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html#resource-options) | `export_presets.cfg` sets `include_filter="levels/*.txt"`, and the deployed web build loads all three levels. |
