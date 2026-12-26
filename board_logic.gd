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

func reset():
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

func place(shape_id, at, color):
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
	for y in rows:
		grid[y].fill(-1)
	for x in cols:
		for y in SIZE:
			grid[y][x] = -1
	var lines = rows.size() + cols.size()
	if lines > 0:
		combo += 1
		energy = mini(energy + 20 * lines, 100)
		score += 10 * lines * lines + 5 * (combo - 1)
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
				removed[Vector2i(x, y)] = grid[y][x]
				grid[y][x] = -1
	if not removed.is_empty():
		energy -= cost
	return removed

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
