extends Node2D

const Logic = preload("res://board_logic.gd")
const CELL = 80.0
const ORIGIN = Vector2(40, 220)
const SLOT_Y = 1040.0
const LIFT = 160.0
const COLORS = [Color("ff5c7a"), Color("ffb020"), Color("2ed6a1"), Color("3da9fc"), Color("a66cff")]
const SAVE = "user://best.save"

var logic = Logic.new()
var pieces = []
var drag = -1
var pointer = Vector2.ZERO
var best = 0
var over = false

func _ready():
	randomize()
	if FileAccess.file_exists(SAVE):
		best = FileAccess.open(SAVE, FileAccess.READ).get_32()
	restart()

func restart():
	logic.reset()
	pieces = logic.new_pieces()
	over = false
	drag = -1
	queue_redraw()

func target_cell(shape_id):
	var extent = Vector2.ZERO
	for c in logic.cells(shape_id):
		extent = extent.max(Vector2(c) + Vector2.ONE)
	var top_left = pointer - Vector2(0, LIFT) - extent * CELL / 2.0
	return Vector2i(((top_left - ORIGIN) / CELL).round())

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pointer = get_global_mouse_position()
		if event.pressed:
			if over:
				restart()
				return
			if abs(pointer.y - SLOT_Y) < 150:
				var i = clampi(int(pointer.x / 240.0), 0, 2)
				if pieces[i] != null:
					drag = i
		elif drag >= 0:
			drop()
		queue_redraw()
	elif event is InputEventMouseMotion and drag >= 0:
		pointer = get_global_mouse_position()
		queue_redraw()

func drop():
	var p = pieces[drag]
	var at = target_cell(p.shape)
	if logic.can_place(p.shape, at):
		logic.place(p.shape, at, p.color)
		pieces[drag] = null
		if pieces.count(null) == 3:
			pieces = logic.new_pieces()
		if logic.score > best:
			best = logic.score
			FileAccess.open(SAVE, FileAccess.WRITE).store_32(best)
		over = true
		for q in pieces:
			if q != null and logic.fits_anywhere(q.shape):
				over = false
	drag = -1

func cube(pos, size, color):
	var gap = size * 0.04
	var r = Rect2(pos + Vector2(gap, gap), Vector2(size - gap * 2, size - gap * 2))
	draw_rect(r, color.darkened(0.35))
	draw_rect(Rect2(r.position, r.size * Vector2(1, 0.86)), color.lightened(0.25))
	draw_rect(r.grow(-size * 0.12), color)

func text(value, y, size, color = Color.WHITE):
	draw_string(ThemeDB.fallback_font, Vector2(0, y), value, HORIZONTAL_ALIGNMENT_CENTER, 720, size, color)

func _draw():
	draw_rect(Rect2(0, 0, 720, 1280), Color("14162b"))
	text("BLOCKVERSE", 70, 48, Color("3da9fc"))
	text(str(logic.score), 140, 64)
	text("BEST " + str(best), 185, 28, Color("9aa0c3"))
	for y in logic.SIZE:
		for x in logic.SIZE:
			var pos = ORIGIN + Vector2(x, y) * CELL
			var v = logic.grid[y][x]
			if v == -1:
				draw_rect(Rect2(pos + Vector2(3, 3), Vector2(74, 74)), Color("232645"))
			else:
				cube(pos, CELL, COLORS[v])
	for i in 3:
		var p = pieces[i]
		if p == null or i == drag:
			continue
		var extent = Vector2.ZERO
		for c in logic.cells(p.shape):
			extent = extent.max(Vector2(c) + Vector2.ONE)
		var start = Vector2(120 + 240 * i, SLOT_Y) - extent * 20.0
		for c in logic.cells(p.shape):
			cube(start + Vector2(c) * 40.0, 40.0, COLORS[p.color])
	if drag >= 0:
		var p = pieces[drag]
		var at = target_cell(p.shape)
		var ok = logic.can_place(p.shape, at)
		var extent = Vector2.ZERO
		for c in logic.cells(p.shape):
			extent = extent.max(Vector2(c) + Vector2.ONE)
		for c in logic.cells(p.shape):
			if ok:
				draw_rect(Rect2(ORIGIN + Vector2(at + c) * CELL, Vector2(CELL, CELL)), Color(1, 1, 1, 0.25))
			cube(pointer - Vector2(0, LIFT) - extent * CELL / 2.0 + Vector2(c) * CELL, CELL, COLORS[p.color])
	if over:
		draw_rect(Rect2(0, 0, 720, 1280), Color(0, 0, 0, 0.7))
		text("GAME OVER", 580, 72)
		text("SCORE " + str(logic.score), 660, 40)
		text("TAP TO PLAY AGAIN", 740, 30, Color("ffb020"))
