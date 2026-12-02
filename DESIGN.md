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
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| checker | what the game pieces look like, based on real life checker pieces | `build_head`, `build_straight`, `build_tail` in `tools/build_art.py` |
| voxel | one small cube in the layer art a piece is built from | `voxels()` in `tools/build_art.py` |
| resolution | how many voxels span one cell edge. | `VOXELS`, `CHECKER_RESOLUTION`, the `resolution` argument of `voxels()` |
| square | one floor cell, drawn as a single flat quad with no thickness | `square()` in `tools/build_art.py` |
| checkered | the floor tint that alternates white and black, cell by cell | `WHITE_SQUARE`, `BLACK_SQUARE`, `checkered` in `app/stage.gd` |
| food | what the dragon eats: it's a blueberry | `Session.checker_food`, `Session.FOOD_REACH`, `build_food` in `tools/build_art.py` |
| score | how many pieces of food the dragon has eaten | `Session.score` |
| started | run is waiting to start by arrow key input | `Session.started`, `Session.turn()` |
| over | the run ended because the head hit a wall or the dragon's body | `Session.over`, `Session.tick()` |
| restart | restarts the game, resetting score to 0 | `Session.restart()` |
| best | the highest score the player reached, restarts on game window reset | `best` in `app/main.gd` |
| signal | an event emitted by `Session` (`turned`, `ate`, `crashed`) when a game rule milestone happens | `turned`, `ate`, `crashed` in `core/session.gd` |
| tap | one short chip sound used on a turn or chained for a crash | `tap()` in `tools/build_sfx.py` |
| sfx | folder holding the generated `.wav` sound effect files | `sfx/` |
| level | a board described as text | `Level` in `core/level.gd` |
| legend | mapping from single characters in a level file to tile kinds | `Level.LEGEND` |
| level index | index of the currently active level file in `Level.paths()` | `Session.level_index` |

## Where things live

_Where do the rules live, where does drawing happen, and how does an event get from
one to the other in your project?_

## Adding a tile kind

_The steps a teammate would follow, naming your actual files._

## Patterns, and what they bought us

_Each pattern you used on purpose, where it is, and what it made easier (or harder).
Where a SOLID principle explains why it helped (for example, open/closed: a new tile
kind or powerup is added, not edited in), say which one._

## Sound as code

* **What it does:** Generates three sound effects (`turn`, `eat`, and `crash`) by script rather than by hand so audio stays repeatable and easy to tune.
* **Where it lives:** `tools/build_sfx.py`, run with `uv run tools/build_sfx.py`.
* **How to add a sound:** Add and emit a signal in `core/session.gd`, add a `save()` line in `tools/build_sfx.py`, and connect the signal to an `AudioStreamPlayer` in `app/main.gd`.
* **Pattern:** Uses the observer pattern-`Session` announces gameplay events without knowing anything about audio, applying dependency inversion so `core/` never depends on `app/`.

## Levels in text files

* **What it does:** Stores three checker board maps as text files with different wall/obstacle layouts, and cycles to the next level (wrapping back to the first) each time the player restarts after a run ends.
* **Where it lives:**
  * the level files: `levels/`
  * the parseer and legend: `core/level.gd` (`Level.LEGEND`, `Level.parse()`, `Level.paths()`, `Level.load_level()`)
  * where Session switches boards: `core/session.gd` (`Session.level_index`, `Session.use_level()`)
  * where the game advances levels and redraws walls: `app/main.gd` (`_ready()`, `_restart()`, `_build_board()`, `_build_stage()`)
  * the tests: `tests/level_test.gd`
* **Legend:** `#` is `"wall"`, and `.` is `"floor"`.
* **How to add a level:** Create a new `.txt` file in `levels/`: a rectangle of `#` and `.` characters, with the checker-snake's starting cells (the middle of the board, facing right) and the cell ahead of them open floor. No code changes needed, `deno task test` checks it.
* **Pattern:** Uses a small text grid data language where each character stands for a tile kind, adding levels requires no edits to `Level` or `Session`, following the open/closed principle.

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

- _**The problem:** what goes wrong without it, in any engine or language._
- _**The practice:** what we do about it, the same here as in our TypeScript Demos._
- _**The mechanism:** how Godot, GDScript, or Blender does it, and what changed from
  TypeScript (what got easier, what got harder, what we had to give up)._

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Blender exports emission strength | [Blender glTF manual: Emissive](https://docs.blender.org/manual/en/5.2/addons/import_export/scene_gltf2.html#emissive) | The exported GLB contains Ember's emission strength of 3. |
