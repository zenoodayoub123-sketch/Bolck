extends Node3D

const Logic = preload("res://board_logic.gd")
const SLOT_Y = 1040.0
const LIFT = 160.0
const COLORS = [Color("ff5c7a"), Color("ffb020"), Color("2ed6a1"), Color("3da9fc"), Color("a66cff"), Color("ffffff")]
const RAINBOW_COLOR = 5
const SAVE = "user://best.save"
const SETTINGS = "user://settings.cfg"
# One mark per colour (x, z, width, depth), so colours are not the only clue
const MARKS = [
	[[0.0, 0.0, 0.22, 0.22]],
	[[0.0, 0.0, 0.44, 0.12]],
	[[0.0, 0.0, 0.12, 0.44]],
	[[0.0, 0.0, 0.44, 0.12], [0.0, 0.0, 0.12, 0.44]],
	[[-0.13, -0.13, 0.16, 0.16], [0.13, 0.13, 0.16, 0.16]]
]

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
var energy_label
var buttons = []
var mode = -1
var sound_on = true
var music_on = true
var motion_on = true
var music = AudioStreamPlayer.new()
var menu = CanvasLayer.new()
var screen = ""
var start_best = 0
enum {HAMMER, BOMB, LIGHTNING, SHUFFLE, RAINBOW}
const ABILITIES = [
	{"name": "HAMMER", "cost": 30},
	{"name": "BOMB", "cost": 60},
	{"name": "LIGHTNING", "cost": 80},
	{"name": "SHUFFLE", "cost": 40},
	{"name": "RAINBOW", "cost": 70}
]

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
	energy_label = label(hud, "", 1125, 26, Color("a66cff"))
	for i in ABILITIES.size():
		var top = i < 3
		var width = 240 if top else 360
		var b = label(hud, "", 1168 if top else 1224, 28)
		b.position.x = width * (i if top else i - 3)
		b.size = Vector2(width, 50)
		buttons.append(b)
	var pause_label = label(hud, "PAUSE", 100, 26, Color("9aa0c3"))
	pause_label.position.x = 20
	pause_label.size = Vector2(160, 50)
	menu.layer = 2
	add_child(menu)
	load_settings()
	music.stream = make_music()
	add_child(music)
	restart()
	show_screen("home")

# Full-screen menus: "home", "pause", "over"; "" goes back to the board
func show_screen(which):
	screen = which
	for n in menu.get_children():
		n.queue_free()
	if which == "":
		return
	var shade = ColorRect.new()
	shade.color = Color(0.08, 0.09, 0.17, 0.95)
	shade.size = Vector2(720, 1280)
	menu.add_child(shade)
	if which == "home":
		label(menu, "BLOCKVERSE", 200, 84, Color("3da9fc"))
		label(menu, "BEST " + str(best), 330, 32, Color("9aa0c3"))
		button("CONTINUE" if logic.score > 0 and not over else "PLAY", 450, play)
		toggle_buttons(600)
	elif which == "pause":
		label(menu, "PAUSED", 220, 64)
		button("RESUME", 380, show_screen.bind(""))
		button("NEW GAME", 500, new_game)
		toggle_buttons(640)
		button("HOME", 1030, show_screen.bind("home"))
	else:
		label(menu, "GAME OVER", 220, 72, Color("ffb020"))
		label(menu, str(logic.score), 350, 110)
		var new_best = logic.score > start_best
		label(menu, "NEW BEST!" if new_best else "BEST " + str(best), 500, 36, Color("2ed6a1"))
		button("PLAY AGAIN", 640, new_game)
		button("HOME", 760, show_screen.bind("home"))

func button(value, y, action):
	var b = Button.new()
	b.text = value
	b.position = Vector2(160, y)
	b.size = Vector2(400, 90)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 34)
	menu.add_child(b)
	b.pressed.connect(action)

func toggle_buttons(y):
	button("SOUND " + ("ON" if sound_on else "OFF"), y, press_toggle.bind(0))
	button("MUSIC " + ("ON" if music_on else "OFF"), y + 110, press_toggle.bind(1))
	button("MOTION " + ("ON" if motion_on else "OFF"), y + 220, press_toggle.bind(2))

func play():
	if over:
		restart()
	show_screen("")

func new_game():
	restart()
	show_screen("")

func load_settings():
	var cfg = ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		sound_on = cfg.get_value("game", "sound", true)
		music_on = cfg.get_value("game", "music", true)
		motion_on = cfg.get_value("game", "motion", true)

func press_toggle(i):
	if i == 0:
		sound_on = not sound_on
	elif i == 1:
		music_on = not music_on
	else:
		motion_on = not motion_on
	var cfg = ConfigFile.new()
	cfg.set_value("game", "sound", sound_on)
	cfg.set_value("game", "music", music_on)
	cfg.set_value("game", "motion", motion_on)
	cfg.save(SETTINGS)
	update_music()
	show_screen(screen)

func update_music():
	if not music_on:
		music.stop()
	elif not music.playing:
		music.play()

# A quiet four-second loop, generated in code
func make_music():
	var rate = 22050
	var notes = [220.0, 261.6, 329.6, 392.0, 349.2, 329.6, 261.6, 293.7]
	var length = int(rate * 0.5)
	var data = PackedByteArray()
	data.resize(length * notes.size() * 2)
	for n in notes.size():
		for i in length:
			var env = minf(1.0, i / 600.0) * (1.0 - float(i) / length)
			var v = sin(TAU * notes[n] * i / rate) + 0.5 * sin(TAU * notes[n] * i / rate / 2.0)
			data.encode_s16((n * length + i) * 2, int(v * env * 1400))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = length * notes.size()
	return wav

func vibrate(ms):
	if motion_on:
		Input.vibrate_handheld(ms)

func check_over():
	over = logic.energy < ABILITIES[HAMMER].cost and not any_piece_fits()

func use_ability():
	# Rainbow targets an empty socket; the others target the top of a cube
	var p = to_world(pointer, 0.1 if mode == RAINBOW else 0.6)
	var at = Vector2i(floori(p.x), floori(p.z))
	var cost = ABILITIES[mode].cost
	if mode == RAINBOW:
		if logic.energy < cost or not logic.can_place(0, at):
			return
		logic.energy -= cost
		commit(0, at, RAINBOW_COLOR, 2)
	else:
		var removed
		if mode == LIGHTNING:
			removed = logic.lightning(at, cost)
		else:
			removed = logic.blast(at, 1 if mode == BOMB else 0, cost)
		if removed.is_empty():
			return
		for cell in removed:
			burst(cell, COLORS[removed[cell]])
		beep(1200 if mode == LIGHTNING else 180, 0.3)
	mode = -1
	check_over()

func press_ability(i):
	if logic.energy < ABILITIES[i].cost:
		mode = -1
	elif i == SHUFFLE:
		mode = -1
		logic.shuffle(pieces, ABILITIES[i].cost)
		beep(520, 0.2)
		check_over()
	else:
		mode = i if mode != i else -1

func any_piece_fits():
	for q in pieces:
		if q != null and logic.fits_anywhere(q.shape):
			return true
	return false

# Places a shape, plays effects, saves the best score
func commit(shape_id, at, color, mult = 1):
	var filled = {}
	for y in logic.SIZE:
		for x in logic.SIZE:
			if logic.grid[y][x] != -1:
				filled[Vector2i(x, y)] = logic.grid[y][x]
	for c in logic.cells(shape_id):
		filled[at + c] = color
	logic.place(shape_id, at, color, mult)
	var cleared = false
	for cell in filled:
		if logic.grid[cell.y][cell.x] == -1:
			cleared = true
			burst(cell, COLORS[filled[cell]])
	var freq = 330
	if cleared:
		# The pitch climbs with every clear in a row
		freq = 880.0 * pow(1.12, mini(maxi(logic.combo - 1, 0), 8))
		vibrate(40)
	beep(freq, 0.25 if cleared else 0.08)
	if cleared and logic.combo > 1:
		get_tree().create_timer(0.12).timeout.connect(beep.bind(freq * 1.5, 0.2))
	if logic.score > best:
		best = logic.score
		FileAccess.open(SAVE, FileAccess.WRITE).store_32(best)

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
	start_best = best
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
	var index = COLORS.find(color)
	if index >= 0 and index < MARKS.size():
		for m in MARKS[index]:
			block(holder, Vector3(m[0], 0.61, m[1]) * s, Vector3(m[2], 0.04, m[3]) * s, color.darkened(0.5))
	return holder

# Four small cubes in different colours
func rainbow_cube(pos):
	var parts = [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
	for i in 4:
		cube(pos + Vector3(parts[i].x, 0, parts[i].y) * 0.23, 0.48, COLORS[i])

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
				if logic.grid[y][x] == RAINBOW_COLOR:
					rainbow_cube(Vector3(x + 0.5, 0, y + 0.5))
				else:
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
	if not over and not any_piece_fits():
		energy_label.text = "NO MOVES - USE A POWER"
	for i in ABILITIES.size():
		var a = ABILITIES[i]
		buttons[i].text = ("> " if mode == i else "") + a.name + "  " + str(a.cost)
		buttons[i].modulate.a = 1.0 if logic.energy >= a.cost else 0.35
	if over and screen == "":
		show_screen("over")

func _input(event):
	# Browsers only allow audio after the first touch
	if event is InputEventMouseButton and event.pressed:
		update_music()
	# While a menu is open, its buttons handle the touch
	if screen != "":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pointer = event.position
		if event.pressed:
			if pointer.y < 190 and pointer.x < 200:
				show_screen("pause")
				get_viewport().set_input_as_handled()
				return
			if pointer.y > 1162:
				if pointer.y < 1220:
					press_ability(clampi(int(pointer.x / 240.0), 0, 2))
				else:
					press_ability(SHUFFLE if pointer.x < 360 else RAINBOW)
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
	commit(p.shape, at, p.color)
	pieces[slot] = null
	if pieces.count(null) == 3:
		pieces = logic.new_pieces()
	check_over()

func burst(cell, color):
	if not motion_on:
		return
	var node = block(self, Vector3(cell.x + 0.5, 0.4, cell.y + 0.5), Vector3.ONE * 0.8, color.lightened(0.4))
	var t = create_tween().set_parallel()
	t.tween_property(node, "position:y", 2.0, 0.4)
	t.tween_property(node, "rotation:y", PI, 0.4)
	t.tween_property(node, "scale", Vector3.ZERO, 0.4).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(node.queue_free)

func beep(freq, seconds):
	if not sound_on:
		return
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
