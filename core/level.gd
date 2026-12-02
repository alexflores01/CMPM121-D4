## levels as text, one character per cell, mapped to tile kinds by LEGEND.
## Every .txt in levels/ is a level, so adding one needs no code.
class_name Level
extends RefCounted

const LEGEND := {
	"#": "wall",
	".": "floor",
	"x": "obstacle",
}
const FOLDER := "res://levels"


## every level file, sorted by name, so 01.txt comes first
static func paths() -> Array[String]:
	var result: Array[String] = []
	for file_name in DirAccess.get_files_at(FOLDER):
		if file_name.ends_with(".txt"):
			result.append(FOLDER.path_join(file_name))
	result.sort()
	return result


static func load_level(path: String) -> Board:
	return parse(FileAccess.get_file_as_string(path))


static func parse(text: String) -> Board:
	var lines := text.strip_edges().split("\n")
	var board := Board.new()
	board.size = Vector2i(lines[0].strip_edges().length(), lines.size())
	for y in lines.size():
		var line := lines[y].strip_edges()
		for x in line.length():
			if line[x] not in LEGEND:
				push_error("Unknown level character '%s' at (%d, %d)" % [line[x], x, y])
				return null
			board.tiles[Vector2i(x, y)] = LEGEND[line[x]]
	return board
