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
# Classic and blast multiply every point by this
var boost = 1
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
	var before = score
	for c in cells(shape_id):
		var p = at + c
		grid[p.y][p.x] = color
	score += 10 * cells(shape_id).size()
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
	score += 200 * last_blasts
	lines_cleared += lines
	if lines > 0:
		combo += 1
		energy = mini(energy + 20 * lines, 100)
		score += mult * (100 * lines * lines + 50 * (combo - 1))
	else:
		combo = 0
	score += (score - before) * (boost - 1)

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

# Classic mode: very easy at first, harder as the score grows.
# Every new set of three can be placed completely (in the right order).
const EASY = [0, 1, 2, 3, 4, 7, 10, 11, 12, 13]
const HARD_AT = 50000.0

func classic_pieces():
	var level = clampf((score / boost - 3000) / HARD_AT, 0.0, 1.0)
	var board = 0
	for y in SIZE:
		for x in SIZE:
			if grid[y][x] != -1:
				board |= 1 << (y * SIZE + x)
	for attempt in 40:
		var ids = []
		for i in 3:
			if randf() < level:
				ids.append(randi() % SHAPES.size())
			else:
				ids.append(EASY[randi() % EASY.size()])
		# Early on, hand out a piece that completes a line when there is one
		if attempt < 20 and randf() > level:
			var helper = line_maker(board)
			if helper >= 0:
				ids[randi() % 3] = helper
		if solvable(board, ids, [2000]):
			return as_pieces(ids)
	return as_pieces([0, 0, 0])

func as_pieces(ids):
	return ids.map(func(id): return {"shape": id, "color": randi() % 5})

func masks(shape_id):
	var out = []
	var wide = SHAPES[shape_id][0].length()
	var tall = SHAPES[shape_id].size()
	var base = 0
	for c in cells(shape_id):
		base |= 1 << (c.y * SIZE + c.x)
	for y in SIZE - tall + 1:
		for x in SIZE - wide + 1:
			out.append(base << (y * SIZE + x))
	return out

# The board after placing, with full rows and columns removed
func cleared(board):
	var gone = 0
	for i in SIZE:
		var row = 0xFF << (i * SIZE)
		var col = 0x0101010101010101 << i
		if board & row == row:
			gone |= row
		if board & col == col:
			gone |= col
	return board & ~gone

func line_maker(board):
	var order = EASY.duplicate()
	order.shuffle()
	for id in order:
		for m in masks(id):
			if board & m == 0 and cleared(board | m) != board | m:
				return id
	return -1

# Tries every order and position; "budget" keeps a crowded board from stalling the game
func solvable(board, ids, budget):
	if ids.is_empty():
		return true
	for i in ids.size():
		var rest = ids.duplicate()
		rest.remove_at(i)
		for m in masks(ids[i]):
			if board & m != 0:
				continue
			budget[0] -= 1
			if budget[0] < 0:
				return false
			if solvable(cleared(board | m), rest, budget):
				return true
	return false
