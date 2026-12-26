extends Node3D

const Logic = preload("res://board_logic.gd")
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

var camera = Camera3D.new()
var stage = Node3D.new()
var box = BoxMesh.new()
var materials = {}
var score_label
var best_label
var over_label
var energy_label
var buttons = []
var mode = -1
const ABILITIES = [{"name": "HAMMER", "cost": 30, "radius": 0}, {"name": "BOMB", "cost": 60, "radius": 1}]

func _ready():
	randomize()
	if FileAccess.file_exists(SAVE):
		best = FileAccess.open(SAVE, FileAccess.READ).get_32()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("14162b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.35
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	add_child(sun)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = 9.0
	var angle = deg_to_rad(65)
	camera.position = Vector3(4, 0, 5.38) + Vector3(0, sin(angle), cos(angle)) * 20
	camera.rotation_degrees.x = -65
	add_child(camera)
	add_child(stage)
	var hud = CanvasLayer.new()
	add_child(hud)
	label(hud, "BLOCKVERSE", 30, 48, Color("3da9fc"))
	score_label = label(hud, "", 90, 64)
	best_label = label(hud, "", 170, 28, Color("9aa0c3"))
	over_label = label(hud, "", 500, 54, Color("ffb020"))
	energy_label = label(hud, "", 1125, 26, Color("a66cff"))
	for i in 2:
		var b = label(hud, "", 1185, 32)
		b.position.x = 60 + 320 * i
		b.size = Vector2(280, 70)
		buttons.append(b)
	restart()

func check_over():
	over = logic.energy < ABILITIES[0].cost
	for q in pieces:
		if q != null and logic.fits_anywhere(q.shape):
			over = false

func use_ability():
	var p = to_world(pointer, 0.6)
	var a = ABILITIES[mode]
	var removed = logic.blast(Vector2i(floori(p.x), floori(p.z)), a.radius, a.cost)
	if removed.is_empty():
		return
	for cell in removed:
		burst(cell, COLORS[removed[cell]])
	beep(180, 0.3)
	mode = -1
	check_over()

func label(parent, value, y, size, color = Color.WHITE):
	var l = Label.new()
	l.text = value
	l.position = Vector2(0, y)
	l.size.x = 720
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Color("14162b"))
	parent.add_child(l)
	return l

func restart():
	logic.reset()
	pieces = logic.new_pieces()
	over = false
	drag = -1
	mode = -1
	refresh()

func material(color):
	if not materials.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.35
		materials[color] = m
	return materials[color]

func block(parent, pos, size, color):
	var node = MeshInstance3D.new()
	node.mesh = box
	node.material_override = material(color)
	node.scale = size
	node.position = pos
	parent.add_child(node)
	return node

func cube(pos, s, color):
	var holder = Node3D.new()
	holder.position = pos
	stage.add_child(holder)
	block(holder, Vector3(0, 0.25, 0) * s, Vector3(0.92, 0.5, 0.92) * s, color)
	block(holder, Vector3(0, 0.55, 0) * s, Vector3(0.74, 0.1, 0.74) * s, color.lightened(0.25))
	return holder

# Screen point to a point on a horizontal plane (0 = board, 0.6 = top of a cube)
func to_world(screen, height = 0.0):
	return Plane(Vector3.UP, height).intersects_ray(camera.project_ray_origin(screen), camera.project_ray_normal(screen))

func extent(shape_id):
	var e = Vector2.ZERO
	for c in logic.cells(shape_id):
		e = e.max(Vector2(c) + Vector2.ONE)
	return e

func drag_corner(shape_id):
	var e = extent(shape_id)
	return to_world(pointer - Vector2(0, LIFT)) - Vector3(e.x, 0, e.y) / 2.0

func target_cell(shape_id):
	var p = drag_corner(shape_id)
	return Vector2i(Vector2(p.x, p.z).round())

func refresh():
	for n in stage.get_children():
		n.queue_free()
	for y in logic.SIZE:
		for x in logic.SIZE:
			block(stage, Vector3(x + 0.5, -0.1, y + 0.5), Vector3(1.0, 0.2, 1.0), Color("191c38"))
			if logic.grid[y][x] != -1:
				cube(Vector3(x + 0.5, 0, y + 0.5), 1.0, COLORS[logic.grid[y][x]])
	# Raised walls between cells, so every empty cell reads as a 3D socket
	for i in logic.SIZE + 1:
		block(stage, Vector3(i, 0.12, logic.SIZE / 2.0), Vector3(0.08, 0.24, logic.SIZE + 0.08), Color("454c8f"))
		block(stage, Vector3(logic.SIZE / 2.0, 0.12, i), Vector3(logic.SIZE + 0.08, 0.24, 0.08), Color("454c8f"))
	for i in 3:
		var p = pieces[i]
		if p == null or i == drag:
			continue
		var e = extent(p.shape)
		var start = to_world(Vector2(120 + 240 * i, SLOT_Y)) - Vector3(e.x, 0, e.y) * 0.25
		for c in logic.cells(p.shape):
			cube(start + Vector3(c.x + 0.5, 0, c.y + 0.5) * 0.5, 0.5, COLORS[p.color])
	if drag >= 0:
		var p = pieces[drag]
		var at = target_cell(p.shape)
		var ok = logic.can_place(p.shape, at)
		var corner = drag_corner(p.shape)
		for c in logic.cells(p.shape):
			if ok:
				block(stage, Vector3(at.x + c.x + 0.5, 0.03, at.y + c.y + 0.5), Vector3(0.9, 0.06, 0.9), COLORS[p.color].lightened(0.5))
			cube(corner + Vector3(c.x + 0.5, 1.0, c.y + 0.5), 1.0, COLORS[p.color])
	score_label.text = str(logic.score)
	best_label.text = "BEST " + str(best)
	energy_label.text = "PRISM ENERGY " + str(logic.energy) + " / 100"
	for i in 2:
		var a = ABILITIES[i]
		buttons[i].text = ("> " if mode == i else "") + a.name + "  " + str(a.cost)
		buttons[i].modulate.a = 1.0 if logic.energy >= a.cost else 0.35
	over_label.text = "GAME OVER\nTAP TO PLAY AGAIN" if over else ""

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pointer = event.position
		if event.pressed:
			if over:
				restart()
				return
			if pointer.y > 1160:
				var b = 0 if pointer.x < 360 else 1
				mode = b if mode != b and logic.energy >= ABILITIES[b].cost else -1
			elif mode >= 0 and pointer.y < 880:
				use_ability()
			elif abs(pointer.y - SLOT_Y) < 110:
				var i = clampi(int(pointer.x / 240.0), 0, 2)
				if pieces[i] != null:
					drag = i
					mode = -1
		elif drag >= 0:
			drop()
		refresh()
	elif event is InputEventMouseMotion and drag >= 0:
		pointer = event.position
		refresh()

func drop():
	var slot = drag
	var p = pieces[slot]
	var at = target_cell(p.shape)
	drag = -1
	if not logic.can_place(p.shape, at):
		return
	var filled = {}
	for y in logic.SIZE:
		for x in logic.SIZE:
			if logic.grid[y][x] != -1:
				filled[Vector2i(x, y)] = logic.grid[y][x]
	for c in logic.cells(p.shape):
		filled[at + c] = p.color
	logic.place(p.shape, at, p.color)
	var cleared = false
	for cell in filled:
		if logic.grid[cell.y][cell.x] == -1:
			cleared = true
			burst(cell, COLORS[filled[cell]])
	beep(880 if cleared else 330, 0.25 if cleared else 0.08)
	pieces[slot] = null
	if pieces.count(null) == 3:
		pieces = logic.new_pieces()
	if logic.score > best:
		best = logic.score
		FileAccess.open(SAVE, FileAccess.WRITE).store_32(best)
	check_over()

func burst(cell, color):
	var node = block(self, Vector3(cell.x + 0.5, 0.4, cell.y + 0.5), Vector3.ONE * 0.8, color.lightened(0.4))
	var t = create_tween().set_parallel()
	t.tween_property(node, "position:y", 2.0, 0.4)
	t.tween_property(node, "rotation:y", PI, 0.4)
	t.tween_property(node, "scale", Vector3.ZERO, 0.4).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(node.queue_free)

func beep(freq, seconds):
	var rate = 22050
	var count = int(rate * seconds)
	var data = PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var fade = 1.0 - float(i) / count
		data.encode_s16(i * 2, int(sin(TAU * freq * i / rate) * fade * 9000))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	var player = AudioStreamPlayer.new()
	player.stream = wav
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
