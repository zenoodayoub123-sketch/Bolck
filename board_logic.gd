extends RefCounted

const SIZE = 8
const SHAPES = [
	["#"], ["##"], ["#", "#"], ["###"], ["#", "#", "#"], ["####"], ["#", "#", "#", "#"],
	["##", "##"], ["###", "###", "###"], ["###", "###"],
	["#.", "##"], [".#", "##"], ["##", "#."], ["##", ".#"],
	["#..", "###"], ["..#", "###"], ["###", ".#."], [".#.", "###"],
	["##.", ".##"], [".##", "##."]
]

var grid = []
var score = 0
var combo = 0
var energy = 0
var ice = {}
var crystals = {}
var lines_cleared = 0
var last_lines = 0
var bombs = {}
var last_blasts = 0

# Fills the board for an adventure level
func load_level(level):
	for cell in level.get("ice", []) + level.get("crystals", []):
		grid[cell.y][cell.x] = (cell.x + cell.y) % 5
	for cell in level.get("ice", []):
		ice[cell] = true
	for cell in level.get("crystals", []):
		crystals[cell] = true

# Hits one filled cell: ice cracks first, otherwise the block goes
func hit(p, removed):
	if grid[p.y][p.x] == -1:
		return
	removed[p] = grid[p.y][p.x]
	if ice.has(p):
		ice.erase(p)
	else:
		grid[p.y][p.x] = -1
		crystals.erase(p)
		if bombs.has(p):
			explode(p, removed)

# A bomb takes its eight neighbours with it; bombs among them go off too
func explode(at, removed):
	bombs.erase(at)
	last_blasts += 1
	for y in range(maxi(at.y - 1, 0), mini(at.y + 2, SIZE)):
		for x in range(maxi(at.x - 1, 0), mini(at.x + 2, SIZE)):
			hit(Vector2i(x, y), removed)

func reset():
	bombs = {}
	last_blasts = 0
	ice = {}
	crystals = {}
	lines_cleared = 0
	last_lines = 0
	energy = 0
	score = 0
	combo = 0
	grid = []
	for y in SIZE:
		var row = []
		row.resize(SIZE)
		row.fill(-1)
		grid.append(row)

func cells(shape_id):
	var out = []
	var shape = SHAPES[shape_id]
	for y in shape.size():
		for x in shape[y].length():
			if shape[y][x] == "#":
				out.append(Vector2i(x, y))
	return out

func can_place(shape_id, at):
	for c in cells(shape_id):
		var p = at + c
		if p.x < 0 or p.y < 0 or p.x >= SIZE or p.y >= SIZE:
			return false
		if grid[p.y][p.x] != -1:
			return false
	return true

func fits_anywhere(shape_id):
	for y in SIZE:
		for x in SIZE:
			if can_place(shape_id, Vector2i(x, y)):
				return true
	return false

func place(shape_id, at, color, mult = 1):
	last_blasts = 0
	for c in cells(shape_id):
		var p = at + c
		grid[p.y][p.x] = color
	score += cells(shape_id).size()
	energy = mini(energy + 2, 100)
	var rows = []
	var cols = []
	for i in SIZE:
		if not grid[i].has(-1):
			rows.append(i)
		var full = true
		for y in SIZE:
			if grid[y][i] == -1:
				full = false
		if full:
			cols.append(i)
	# A cell where a row and a column cross is hit once
	var targets = {}
	for y in rows:
		for x in SIZE:
			targets[Vector2i(x, y)] = true
	for x in cols:
		for y in SIZE:
			targets[Vector2i(x, y)] = true
	for p in targets:
		hit(p, {})
	var lines = rows.size() + cols.size()
	last_lines = lines
	score += 20 * last_blasts
	lines_cleared += lines
	if lines > 0:
		combo += 1
		energy = mini(energy + 20 * lines, 100)
		score += mult * (10 * lines * lines + 5 * (combo - 1))
	else:
		combo = 0

# Clears a square around "at" (radius 0 = one cell); returns the removed cells
func blast(at, radius, cost):
	var removed = {}
	if energy < cost:
		return removed
	for y in range(at.y - radius, at.y + radius + 1):
		for x in range(at.x - radius, at.x + radius + 1):
			if x >= 0 and y >= 0 and x < SIZE and y < SIZE and grid[y][x] != -1:
				hit(Vector2i(x, y), removed)
	if not removed.is_empty():
		energy -= cost
	return removed

# Clears the whole row and column through "at"; returns the removed cells
func lightning(at, cost):
	var removed = {}
	if energy < cost or at.x < 0 or at.y < 0 or at.x >= SIZE or at.y >= SIZE:
		return removed
	for i in SIZE:
		for p in [Vector2i(i, at.y), Vector2i(at.x, i)]:
			if grid[p.y][p.x] != -1 and not removed.has(p):
				hit(p, removed)
	if not removed.is_empty():
		energy -= cost
	return removed

# Replaces the pieces still waiting; used slots stay empty
func shuffle(pieces, cost):
	if energy < cost:
		return false
	energy -= cost
	var fits = false
	for attempt in 50:
		for i in 3:
			if pieces[i] != null:
				pieces[i] = {"shape": randi() % SHAPES.size(), "color": randi() % 5}
				fits = fits or fits_anywhere(pieces[i].shape)
		if fits:
			return true
	for p in pieces:
		if p != null:
			p.shape = 0
			break
	return true

# Three new pieces; retries so that at least one of them fits
func new_pieces():
	var out = []
	for attempt in 50:
		out = []
		for i in 3:
			out.append({"shape": randi() % SHAPES.size(), "color": randi() % 5})
		for p in out:
			if fits_anywhere(p.shape):
				return out
	out[0].shape = 0
	return out
