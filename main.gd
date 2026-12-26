extends Node3D

const Logic = preload("res://board_logic.gd")
const SLOT_Y = 1040.0
const LIFT = 160.0
const COLORS = [Color("ff2e63"), Color("ff9f0a"), Color("12c95b"), Color("1493ff"), Color("9b45ff"), Color("f4f6ff")]
const RAINBOW_COLOR = 5
const SAVE = "user://best.save"
const SETTINGS = "user://settings.cfg"
# One sticker per colour, so colours are not the only clue (heart, star, gem, drop, bolt, rainbow)
const STICKERS = [
	'<path d="M64 112C20 82 8 60 8 40C8 22 22 12 38 12C50 12 59 19 64 29C69 19 78 12 90 12C106 12 120 22 120 40C120 60 108 82 64 112Z" fill="#fff"/>',
	'<path d="M64 6L81 44L122 48L91 76L100 118L64 96L28 118L37 76L6 48L47 44Z" fill="#fff"/>',
	'<path d="M36 16H92L120 50L64 118L8 50Z" fill="#fff"/><path d="M36 16L48 50L64 118L80 50L92 16Z" fill="#c9ffe0"/>',
	'<path d="M64 6C90 44 108 64 108 84C108 108 88 122 64 122C40 122 20 108 20 84C20 64 38 44 64 6Z" fill="#fff"/>',
	'<path d="M76 4L22 72H58L50 124L106 52H70Z" fill="#fff"/>',
	'<path d="M64 6L81 44L122 48L91 76L100 118L64 96L28 118L37 76L6 48L47 44Z" fill="#ff2e63"/><circle cx="64" cy="68" r="26" fill="#ff9f0a"/><circle cx="64" cy="68" r="17" fill="#12c95b"/><circle cx="64" cy="68" r="8" fill="#1493ff"/>'
]
const GLYPHS = {
	"HAMMER": '<g transform="rotate(-35 64 62)"><rect x="32" y="28" width="64" height="28" rx="8" fill="#fff"/><rect x="56" y="52" width="16" height="52" rx="7" fill="#fff"/></g>',
	"BOMB": '<circle cx="58" cy="72" r="30" fill="#fff"/><rect x="70" y="36" width="20" height="20" rx="5" fill="#fff"/><path d="M86 40Q94 20 108 30" stroke="#fff" stroke-width="8" fill="none" stroke-linecap="round"/>',
	"LIGHTNING": '<path d="M74 16L34 68H60L52 108L96 52H68Z" fill="#fff"/>',
	"SHUFFLE": '<path d="M28 44H46L80 80H92M28 80H46L80 44H92" stroke="#fff" stroke-width="10" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="M88 30L110 44L88 58ZM88 66L110 80L88 94Z" fill="#fff"/>',
	"RAINBOW": '<path d="M22 88A42 42 0 0 1 106 88" stroke="#fff" stroke-width="12" fill="none"/><path d="M38 88A26 26 0 0 1 90 88" stroke="#ffe14d" stroke-width="12" fill="none"/><path d="M53 88A11 11 0 0 1 75 88" stroke="#7df9ff" stroke-width="10" fill="none"/>',
	"PLAY": '<path d="M40 22L106 64L40 106Z" fill="#fff"/>',
	"PAUSE": '<rect x="38" y="30" width="18" height="62" rx="6" fill="#fff"/><rect x="72" y="30" width="18" height="62" rx="6" fill="#fff"/>',
	"HOME": '<path d="M16 62L64 18L112 62H96V108H74V80H54V108H32V62Z" fill="#fff"/>',
	"AGAIN": '<path d="M96 50A36 36 0 1 0 100 74" stroke="#fff" stroke-width="13" fill="none" stroke-linecap="round"/><path d="M108 24V62H70Z" fill="#fff"/>',
	"SOUND": '<path d="M18 48H40L68 22V106L40 80H18Z" fill="#fff"/><path d="M82 44Q96 64 82 84M96 30Q120 64 96 98" stroke="#fff" stroke-width="9" fill="none" stroke-linecap="round"/>',
	"MUSIC": '<circle cx="36" cy="96" r="18" fill="#fff"/><circle cx="92" cy="84" r="18" fill="#fff"/><path d="M50 96V30L106 18V84" stroke="#fff" stroke-width="10" fill="none" stroke-linejoin="round"/>',
	"MOTION": '<path d="M52 16L64 52L100 64L64 76L52 112L40 76L4 64L40 52Z" fill="#fff"/><path d="M100 10L106 28L124 34L106 40L100 58L94 40L76 34L94 28Z" fill="#fff"/>'
}
const BUTTON_COLORS = ["#ff9f0a", "#ff2e63", "#1493ff", "#12c95b", "#9b45ff"]
const BACKGROUND = """
shader_type spatial;
render_mode unshaded;
uniform vec4 top_color : source_color = vec4(0.30, 0.10, 0.62, 1.0);
uniform vec4 low_color : source_color = vec4(0.95, 0.25, 0.55, 1.0);
uniform float speed = 1.0;
void fragment() {
	vec2 uv = SCREEN_UV * vec2(1.0, 1.78);
	vec3 col = mix(top_color.rgb, low_color.rgb, SCREEN_UV.y);
	vec2 d = uv - vec2(0.5, 0.89);
	col += step(0.5, fract((atan(d.y, d.x) / 6.28318 + TIME * 0.02 * speed) * 14.0)) * 0.03;
	for (int i = 0; i < 16; i++) {
		float f = float(i);
		vec2 p = vec2(fract(f * 0.618), 1.9 - fract(f * 0.347 + TIME * speed * (0.015 + 0.003 * f)) * 2.0);
		float r = 0.015 + 0.03 * fract(f * 0.73);
		col += (1.0 - smoothstep(r - 0.004, r, distance(uv, p))) * 0.09;
	}
	ALBEDO = col;
}
"""

var logic = Logic.new()
var pieces = []
var drag = -1
var pointer = Vector2.ZERO
var best = 0
var over = false

var camera = Camera3D.new()
var stage = Node3D.new()
var box = BoxMesh.new()
var rounded
var sticker_textures = []
var glyph_textures = {}
var button_textures = []
var background = ShaderMaterial.new()
var hud
var energy_fill
var ability_icons = []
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
var level = -1
var arabic = true
var font
const ARABIC = {
	"BEST": "الأفضل", "BLAST BEST": "أفضل تفجير", "PRISM ENERGY": "طاقة المنشور",
	"NO MOVES - USE A POWER": "لا حركة متاحة، استخدم قدرة",
	"HAMMER": "مطرقة", "BOMB": "قنبلة", "LIGHTNING": "برق", "SHUFFLE": "تبديل", "RAINBOW": "قوس قزح",
	"NICE!": "حلو!", "SUPER!": "ممتاز!", "AWESOME!": "رهيب!", "AMAZING!": "مذهل!", "UNREAL!": "خيالي!",
	"CLASSIC": "كلاسيكي", "BLAST": "تفجير", "ADVENTURE": "مغامرة", "HOME": "الرئيسية", "MAP": "الخريطة",
	"PAUSED": "إيقاف مؤقت", "RESUME": "متابعة", "RESTART": "إعادة المرحلة", "NEW GAME": "لعبة جديدة",
	"DONE!": "اكتملت!", "NEXT LEVEL": "المرحلة التالية", "LOCKED": "مقفلة",
	"GAME OVER": "انتهت اللعبة", "OUT OF MOVES": "خلصت الحركات", "NO MOVES": "لا حركة متاحة",
	"NEW BEST!": "رقم قياسي جديد!", "PLAY AGAIN": "العب مرة ثانية", "TRY AGAIN": "حاول مرة ثانية",
	"SOUND": "الأصوات", "MUSIC": "الموسيقى", "MOTION": "الحركة", "ON": "تعمل", "OFF": "متوقفة",
	"LEVEL": "المرحلة", "MOVES": "الحركات", "LINES": "الصفوف", "SCORE": "النقاط", "ICE": "الجليد", "CRYSTALS": "البلورات"
}
var blast_mode = false
var best_blast = 0
var moves = 0
var unlocked = 0
const LEVELS = [
	{"moves": 15, "lines": 3},
	{"moves": 18, "score": 150},
	{"moves": 22, "ice": [Vector2i(3, 3), Vector2i(4, 3), Vector2i(3, 4), Vector2i(4, 4)]},
	{"moves": 25, "crystals": [Vector2i(1, 1), Vector2i(6, 1), Vector2i(1, 6), Vector2i(6, 6)]},
	{"moves": 22, "lines": 8},
	{"moves": 24, "ice": [Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3)]},
	{"moves": 30, "crystals": [Vector2i(3, 0), Vector2i(4, 0), Vector2i(0, 3), Vector2i(0, 4), Vector2i(7, 3), Vector2i(7, 4), Vector2i(3, 7), Vector2i(4, 7)]},
	{"moves": 30, "score": 400},
	{"moves": 35, "ice": [Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 4), Vector2i(5, 5), Vector2i(6, 6), Vector2i(7, 7)]},
	{"moves": 35, "ice": [Vector2i(2, 2), Vector2i(5, 2), Vector2i(2, 5), Vector2i(5, 5)], "crystals": [Vector2i(3, 3), Vector2i(4, 3), Vector2i(3, 4), Vector2i(4, 4)]}
]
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
	if ResourceLoader.exists("res://font.ttf"):
		font = load("res://font.ttf")
	if FileAccess.file_exists(SAVE):
		best = FileAccess.open(SAVE, FileAccess.READ).get_32()
	load_settings()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("14162b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.4
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 0.65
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
	rounded = make_rounded_box()
	make_textures()
	var shader = Shader.new()
	shader.code = BACKGROUND
	background.shader = shader
	var backdrop = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(40, 60)
	backdrop.mesh = plane
	backdrop.material_override = background
	backdrop.position = Vector3(4, -3, 4)
	add_child(backdrop)
	hud = CanvasLayer.new()
	add_child(hud)
	label(hud, "BLOCKVERSE", 24, 58, Color("ffe14d"))
	score_label = label(hud, "", 92, 68)
	best_label = label(hud, "", 178, 28, Color("ffd0ec"))
	var bar = ColorRect.new()
	bar.color = Color("2a1457")
	bar.position = Vector2(60, 1120)
	bar.size = Vector2(600, 32)
	hud.add_child(bar)
	energy_fill = ColorRect.new()
	energy_fill.color = Color("c43cff")
	energy_fill.position = Vector2(64, 1124)
	energy_fill.size = Vector2(0, 24)
	hud.add_child(energy_fill)
	energy_label = label(hud, "", 1119, 22)
	for i in ABILITIES.size():
		var icon = picture(hud, button_textures[i], Vector2(144 * i + 26, 1158), 92)
		ability_icons.append(icon)
		var b = label(hud, "", 1246, 18)
		b.position.x = 144 * i
		b.size = Vector2(144, 30)
		buttons.append(b)
	picture(hud, svg(button_body("#7b4dff", GLYPHS["PAUSE"]), 1.0), Vector2(28, 92), 84)
	menu.layer = 2
	add_child(menu)
	background.set_shader_parameter("speed", 1.0 if motion_on else 0.0)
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
	shade.color = Color(0.16, 0.05, 0.33, 0.88)
	shade.size = Vector2(720, 1280)
	menu.add_child(shade)
	if which == "home" or which == "pause":
		var lang = button("", "MOTION", "#7b4dff", 40, press_toggle.bind(3))
		lang.icon = null
		lang.text = "English" if arabic else "العربية"
		lang.position.x = 500
		lang.size = Vector2(190, 70)
	if which == "home":
		label(menu, "BLOCKVERSE", 170, 92, Color("ffe14d"))
		label(menu, say("BEST") + " " + str(best), 300, 34, Color("ffd0ec"))
		sticker_row(390)
		button("CLASSIC", "PLAY", "#12c95b", 520, play_classic)
		button("BLAST", "BOMB", "#ff2e63", 630, play_blast)
		button("ADVENTURE", "HOME", "#9b45ff", 740, show_screen.bind("map"))
		toggle_buttons(870)
	elif which == "map":
		label(menu, "ADVENTURE", 130, 72, Color("ffe14d"))
		for i in LEVELS.size():
			var open = i <= unlocked
			var text = str(i + 1) if open else "LOCKED"
			var b = button(text, "PLAY", "#12c95b" if i < unlocked else "#ff9f0a", 280 + 130 * (i / 2), start_level.bind(i))
			b.position.x = 130 + 250 * (i % 2)
			b.size.x = 210
			b.disabled = not open
			if not open:
				b.icon = null
		button("HOME", "HOME", "#9b45ff", 1000, show_screen.bind("home"))
	elif which == "pause":
		label(menu, "PAUSED", 200, 72, Color("ffe14d"))
		sticker_row(310)
		button("RESUME", "PLAY", "#12c95b", 450, show_screen.bind(""))
		button("RESTART" if level >= 0 else "NEW GAME", "AGAIN", "#ff9f0a", 570, new_game)
		toggle_buttons(720)
		button("HOME", "HOME", "#9b45ff", 1100, show_screen.bind("home"))
	elif which == "win":
		label(menu, say("LEVEL") + " " + str(level + 1) + " " + say("DONE!"), 190, 70, Color("ffe14d"))
		var star = picture(menu, sticker_textures[1], Vector2(260, 320), 200)
		bounce(star, 0.0)
		label(menu, str(logic.score), 560, 100)
		if level + 1 < LEVELS.size():
			button("NEXT LEVEL", "PLAY", "#12c95b", 760, start_level.bind(level + 1))
		button("MAP", "HOME", "#9b45ff", 890, show_screen.bind("map"))
		fanfare(523.0, [1.0, 1.25, 1.5, 2.0, 1.5, 2.0])
	else:
		var title = "GAME OVER"
		if level >= 0:
			title = "OUT OF MOVES" if moves <= 0 else "NO MOVES"
		label(menu, title, 180, 72, Color("ffe14d"))
		var star = picture(menu, sticker_textures[3], Vector2(260, 300), 200)
		bounce(star, 0.0)
		label(menu, str(logic.score), 520, 120)
		if level < 0:
			var new_best = logic.score > start_best
			label(menu, "NEW BEST!" if new_best else say("BEST") + " " + str(current_best()), 670, 40, Color("7dffb0"))
			button("PLAY AGAIN", "AGAIN", "#12c95b", 790, new_game)
			button("HOME", "HOME", "#9b45ff", 920, show_screen.bind("home"))
		else:
			button("TRY AGAIN", "AGAIN", "#12c95b", 790, new_game)
			button("MAP", "HOME", "#9b45ff", 920, show_screen.bind("map"))
		fanfare(330.0, [1.5, 1.25, 1.0, 0.75])

func sticker_row(y):
	for i in 5:
		var icon = picture(menu, svg(button_body(BUTTON_COLORS[i], STICKERS[i]), 1.0), Vector2(60 + 125 * i, y), 100)
		bounce(icon, i * 0.12)

func bounce(node, delay):
	if not motion_on:
		return
	var t = node.create_tween().set_loops()
	t.tween_interval(delay)
	t.tween_property(node, "scale", Vector2.ONE * 1.18, 0.25).set_trans(Tween.TRANS_BACK)
	t.tween_property(node, "scale", Vector2.ONE, 0.25)
	t.tween_interval(0.8 - delay)

func button(value, glyph, color, y, action):
	var b = Button.new()
	b.text = say(value)
	use_font(b)
	b.icon = glyph_textures[glyph]
	b.position = Vector2(150, y)
	b.size = Vector2(420, 96)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 34)
	b.add_theme_constant_override("h_separation", 20)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(46)
	style.border_width_bottom = 9
	style.border_color = Color(color).darkened(0.35)
	for state in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(state, style)
	menu.add_child(b)
	b.pressed.connect(action)
	return b

func toggle_buttons(y):
	button(say("SOUND") + ": " + say("ON" if sound_on else "OFF"), "SOUND", "#1493ff" if sound_on else "#6b6390", y, press_toggle.bind(0))
	button(say("MUSIC") + ": " + say("ON" if music_on else "OFF"), "MUSIC", "#ff2e63" if music_on else "#6b6390", y + 120, press_toggle.bind(1))
	button(say("MOTION") + ": " + say("ON" if motion_on else "OFF"), "MOTION", "#ff9f0a" if motion_on else "#6b6390", y + 240, press_toggle.bind(2))

# ---- textures, stickers and effects
func svg(body, zoom):
	var image = Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">' + body + '</svg>', zoom)
	return ImageTexture.create_from_image(image)

func button_body(color, glyph):
	return '<circle cx="64" cy="68" r="58" fill="#24104d"/><circle cx="64" cy="60" r="56" fill="' + color + '"/><ellipse cx="46" cy="28" rx="24" ry="11" fill="#ffffff" fill-opacity="0.35"/><g transform="translate(13 10) scale(0.8)">' + glyph + '</g>'

func make_textures():
	for body in STICKERS:
		sticker_textures.append(svg(body, 1.0))
	for key in GLYPHS:
		glyph_textures[key] = svg(GLYPHS[key], 0.4)
	for i in ABILITIES.size():
		button_textures.append(svg(button_body(BUTTON_COLORS[i], GLYPHS[ABILITIES[i].name]), 1.0))

func picture(parent, texture, pos, s):
	var t = TextureRect.new()
	t.texture = texture
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = pos
	t.size = Vector2(s, s)
	t.pivot_offset = Vector2(s, s) / 2.0
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t

# A big sticker with a cheer, shown after a clear
func cheer(word, gained):
	if not motion_on:
		return
	var holder = Control.new()
	holder.position = Vector2(0, 420)
	holder.size = Vector2(720, 280)
	holder.pivot_offset = Vector2(360, 140)
	holder.scale = Vector2.ONE * 0.2
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(holder)
	picture(holder, sticker_textures[1], Vector2(225, 0), 270).modulate = Color(1.0, 0.85, 0.1, 0.9)
	label(holder, word, 80, 78, Color("ffffff"))
	label(holder, "+" + str(gained), 180, 54, Color("7dffb0"))
	var t = holder.create_tween()
	t.tween_property(holder, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.45)
	t.tween_property(holder, "modulate:a", 0.0, 0.25)
	t.tween_callback(holder.queue_free)

func confetti(amount):
	if not motion_on:
		return
	var c = CPUParticles2D.new()
	c.position = Vector2(360, 540)
	c.one_shot = true
	c.explosiveness = 0.95
	c.amount = amount
	c.lifetime = 1.2
	c.direction = Vector2(0, -1)
	c.spread = 80.0
	c.initial_velocity_min = 350.0
	c.initial_velocity_max = 800.0
	c.gravity = Vector2(0, 1100)
	c.angle_max = 360.0
	c.scale_amount_min = 8.0
	c.scale_amount_max = 18.0
	var ramp = Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
	ramp.colors = PackedColorArray([Color("ff2e63"), Color("ffe14d"), Color("12c95b"), Color("1493ff"), Color("ffffff")])
	c.color_initial_ramp = ramp
	hud.add_child(c)
	c.emitting = true
	get_tree().create_timer(1.6).timeout.connect(c.queue_free)

# A cube with soft rounded edges
func make_rounded_box():
	var source = BoxMesh.new()
	source.subdivide_width = 8
	source.subdivide_height = 8
	source.subdivide_depth = 8
	var arrays = source.get_mesh_arrays()
	var verts = arrays[Mesh.ARRAY_VERTEX]
	var normals = arrays[Mesh.ARRAY_NORMAL]
	var inner = Vector3.ONE * 0.3
	for i in verts.size():
		var core = verts[i].clamp(-inner, inner)
		normals[i] = (verts[i] - core).normalized()
		verts[i] = core + normals[i] * 0.2
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

# Continues the classic game in progress, or starts one
func play_classic():
	play_endless(false)

func play_blast():
	play_endless(true)

func play_endless(blast):
	if level >= 0 or over or blast != blast_mode:
		level = -1
		blast_mode = blast
		restart()
	show_screen("")

func start_level(i):
	level = i
	blast_mode = false
	restart()
	show_screen("")

func goal_met():
	var goal = LEVELS[level]
	if goal.has("lines"):
		return logic.lines_cleared >= goal.lines
	if goal.has("score"):
		return logic.score >= goal.score
	return logic.ice.is_empty() and logic.crystals.is_empty()

func goal_text():
	var goal = LEVELS[level]
	if goal.has("lines"):
		return say("LINES") + " " + str(mini(logic.lines_cleared, goal.lines)) + "/" + str(goal.lines)
	if goal.has("score"):
		return say("SCORE") + " " + str(goal.score)
	var parts = []
	if goal.has("ice"):
		parts.append(say("ICE") + " " + str(logic.ice.size()))
	if goal.has("crystals"):
		parts.append(say("CRYSTALS") + " " + str(logic.crystals.size()))
	return "  ".join(parts)

func unlock_next():
	if level + 1 <= unlocked:
		return
	unlocked = level + 1
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("adventure", "unlocked", unlocked)
	cfg.save(SETTINGS)

func new_game():
	restart()
	show_screen("")

func load_settings():
	var cfg = ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		sound_on = cfg.get_value("game", "sound", true)
		music_on = cfg.get_value("game", "music", true)
		motion_on = cfg.get_value("game", "motion", true)
		unlocked = cfg.get_value("adventure", "unlocked", 0)
		arabic = cfg.get_value("game", "arabic", true)
		best_blast = cfg.get_value("blast", "best", 0)

func press_toggle(i):
	if i == 0:
		sound_on = not sound_on
	elif i == 1:
		music_on = not music_on
	elif i == 3:
		arabic = not arabic
	else:
		motion_on = not motion_on
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("game", "sound", sound_on)
	cfg.set_value("game", "music", music_on)
	cfg.set_value("game", "motion", motion_on)
	cfg.set_value("game", "arabic", arabic)
	cfg.save(SETTINGS)
	background.set_shader_parameter("speed", 1.0 if motion_on else 0.0)
	update_music()
	refresh()
	show_screen(screen)

func update_music():
	if not music_on:
		music.stop()
	elif not music.playing:
		music.play()

# A bouncy loop with melody, bass and drums, generated in code
func make_music():
	var rate = 22050
	var melody = [523, 659, 784, 659, 880, 784, 659, 523, 587, 698, 880, 698, 988, 880, 698, 587, 659, 784, 988, 784, 1047, 988, 784, 659, 698, 880, 1047, 880, 784, 659, 587, 523]
	var bass = [131, 147, 165, 175]
	var length = int(rate * 0.2)
	var data = PackedByteArray()
	data.resize(length * melody.size() * 2)
	for n in melody.size():
		for i in length:
			var t = float(i) / rate
			var env = minf(1.0, i / 200.0) * (1.0 - float(i) / length)
			var v = (sin(TAU * melody[n] * t) + 0.3 * sin(TAU * melody[n] * 3 * t)) * env * 800.0
			v += sin(TAU * bass[int(n / 8)] * t) * env * 1000.0
			if n % 2 == 0 and t < 0.1:
				v += sin(TAU * (130.0 * t - 450.0 * t * t)) * (1.0 - t * 10.0) * 2200.0
			elif n % 2 == 1 and t < 0.03:
				v += randf_range(-600.0, 600.0)
			data.encode_s16((n * length + i) * 2, int(v))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = length * melody.size()
	return wav

func fanfare(base, notes):
	for i in notes.size():
		tone(base * notes[i], 0.16, 1.0, i * 0.08)

func vibrate(ms):
	if motion_on:
		Input.vibrate_handheld(ms)

func check_over():
	over = logic.energy < ABILITIES[HAMMER].cost and not any_piece_fits()
	if level >= 0 and moves <= 0:
		over = true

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
		if mode == LIGHTNING:
			tone(1800.0, 0.35, 0.15, 0.0, 0.3)
		else:
			tone(220.0, 0.5, 0.3, 0.0, 0.7)
		confetti(30)
	mode = -1
	check_over()

func press_ability(i):
	if logic.energy < ABILITIES[i].cost:
		mode = -1
	elif i == SHUFFLE:
		mode = -1
		logic.shuffle(pieces, ABILITIES[i].cost)
		add_bombs()
		fanfare(440.0, [1.0, 1.5, 1.2, 1.8, 2.0])
		check_over()
	else:
		mode = i if mode != i else -1

# In Blast mode some pieces carry an explosive cube
func add_bombs():
	if not blast_mode:
		return
	for p in pieces:
		if p != null and randf() < 0.35:
			p["bomb"] = randi() % logic.cells(p.shape).size()

func mark_bomb(holder, s):
	var sticker = Sprite3D.new()
	sticker.texture = button_textures[BOMB]
	sticker.pixel_size = 0.75 * s / 128.0
	sticker.rotation_degrees.x = -90
	sticker.position.y = 0.66 * s
	holder.add_child(sticker)

func any_piece_fits():
	for q in pieces:
		if q != null and logic.fits_anywhere(q.shape):
			return true
	return false

# Places a shape, plays effects, saves the best score
func commit(shape_id, at, color, mult = 1, bomb = -1):
	var filled = {}
	for y in logic.SIZE:
		for x in logic.SIZE:
			if logic.grid[y][x] != -1:
				filled[Vector2i(x, y)] = logic.grid[y][x]
	for c in logic.cells(shape_id):
		filled[at + c] = color
	var before = logic.score
	if bomb >= 0:
		logic.bombs[at + logic.cells(shape_id)[bomb]] = true
	logic.place(shape_id, at, color, mult)
	var count = 0
	var cleared = logic.last_lines > 0
	for cell in filled:
		if logic.grid[cell.y][cell.x] == -1:
			count += 1
			burst(cell, COLORS[filled[cell]])
	if logic.last_blasts > 0:
		tone(160.0, 0.6, 0.3, 0.0, 0.8)
	if cleared:
		var lines_word = ["NICE!", "SUPER!", "AWESOME!", "AMAZING!", "UNREAL!"]
		var level = clampi(logic.combo - 1, 0, 4)
		if count > 8:
			level = mini(level + 1, 4)
		# The tune climbs with every clear in a row
		fanfare(523.0 * pow(1.12, mini(logic.combo - 1, 8)), [1.0, 1.25, 1.5, 2.0])
		cheer(lines_word[level], logic.score - before)
		confetti(40 + 20 * level)
		vibrate(40)
	else:
		tone(330.0, 0.1, 2.0)
	if level < 0 and logic.score > current_best():
		if blast_mode:
			best_blast = logic.score
			var cfg = ConfigFile.new()
			cfg.load(SETTINGS)
			cfg.set_value("blast", "best", best_blast)
			cfg.save(SETTINGS)
		else:
			best = logic.score
			FileAccess.open(SAVE, FileAccess.WRITE).store_32(best)

func say(text):
	return ARABIC.get(text, text) if arabic else text

func use_font(control):
	if font != null:
		control.add_theme_font_override("font", font)

func label(parent, value, y, size, color = Color.WHITE):
	var l = Label.new()
	l.text = say(value)
	use_font(l)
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
	start_best = current_best()
	if level >= 0:
		logic.load_level(LEVELS[level])
		moves = LEVELS[level].moves
	pieces = logic.new_pieces()
	add_bombs()
	over = false
	drag = -1
	mode = -1
	refresh()

func material(color):
	if not materials.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.2
		if color.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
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
	var body = block(holder, Vector3(0, 0.3, 0) * s, Vector3(0.94, 0.62, 0.94) * s, color)
	body.mesh = rounded
	var index = COLORS.find(color)
	if index >= 0:
		var sticker = Sprite3D.new()
		sticker.texture = sticker_textures[index]
		sticker.pixel_size = 0.5 * s / 128.0
		sticker.rotation_degrees.x = -90
		sticker.position.y = 0.63 * s
		holder.add_child(sticker)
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
	block(stage, Vector3(4, -0.2, 4), Vector3(8.24, 0.2, 8.24), Color("14162b"))
	for y in logic.SIZE:
		for x in logic.SIZE:
			block(stage, Vector3(x + 0.5, -0.1, y + 0.5), Vector3(0.94, 0.2, 0.94), Color("2b2f55"))
			if logic.grid[y][x] != -1:
				var holder = cube(Vector3(x + 0.5, 0, y + 0.5), 1.0, COLORS[logic.grid[y][x]])
				if logic.bombs.has(Vector2i(x, y)):
					mark_bomb(holder, 1.0)
				if logic.ice.has(Vector2i(x, y)):
					var shell = block(holder, Vector3(0, 0.36, 0), Vector3(1.0, 0.76, 1.0), Color(0.82, 0.95, 1.0, 0.6))
					shell.mesh = rounded
				if logic.crystals.has(Vector2i(x, y)):
					var gem = block(holder, Vector3(0, 0.9, 0), Vector3.ONE * 0.34, Color("7df9ff"))
					gem.rotation_degrees = Vector3(35, 45, 0)
	for i in 3:
		var p = pieces[i]
		if p == null or i == drag:
			continue
		var e = extent(p.shape)
		var start = to_world(Vector2(120 + 240 * i, SLOT_Y)) - Vector3(e.x, 0, e.y) * 0.25
		var list = logic.cells(p.shape)
		for k in list.size():
			var c = list[k]
			var holder = cube(start + Vector3(c.x + 0.5, 0, c.y + 0.5) * 0.5, 0.5, COLORS[p.color])
			if p.get("bomb", -1) == k:
				mark_bomb(holder, 0.5)
	if drag >= 0:
		var p = pieces[drag]
		var at = target_cell(p.shape)
		var ok = logic.can_place(p.shape, at)
		var corner = drag_corner(p.shape)
		var list = logic.cells(p.shape)
		for k in list.size():
			var c = list[k]
			if ok:
				block(stage, Vector3(at.x + c.x + 0.5, 0.03, at.y + c.y + 0.5), Vector3(0.9, 0.06, 0.9), COLORS[p.color].lightened(0.5))
			var holder = cube(corner + Vector3(c.x + 0.5, 1.0, c.y + 0.5), 1.0, COLORS[p.color])
			if p.get("bomb", -1) == k:
				mark_bomb(holder, 1.0)
	score_label.text = str(logic.score)
	best_label.text = say("BLAST BEST" if blast_mode else "BEST") + " " + str(current_best())
	if level >= 0:
		best_label.text = say("LEVEL") + " " + str(level + 1) + " | " + say("MOVES") + " " + str(moves) + " | " + goal_text()
	energy_label.text = say("PRISM ENERGY") + " " + str(logic.energy) + "/100"
	energy_fill.size.x = 592.0 * logic.energy / 100.0
	if not over and not any_piece_fits():
		energy_label.text = say("NO MOVES - USE A POWER")
	for i in ABILITIES.size():
		var a = ABILITIES[i]
		var affordable = logic.energy >= a.cost
		buttons[i].text = say(a.name) + " " + str(a.cost)
		ability_icons[i].modulate = Color.WHITE if affordable else Color(0.55, 0.5, 0.65, 0.8)
		ability_icons[i].scale = Vector2.ONE * (1.2 if mode == i else 1.0)
	if screen == "":
		if level >= 0 and goal_met():
			unlock_next()
			show_screen("win")
		elif over:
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
			if pointer.y > 1156:
				press_ability(clampi(int(pointer.x / 144.0), 0, 4))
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
	commit(p.shape, at, p.color, 1, p.get("bomb", -1))
	pieces[slot] = null
	moves -= 1
	if pieces.count(null) == 3:
		pieces = logic.new_pieces()
		add_bombs()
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

# A short synth note; slide changes the pitch, noise adds crunch
func tone(freq, seconds, slide = 1.0, delay = 0.0, noise = 0.0):
	if not sound_on:
		return
	if delay > 0.0:
		get_tree().create_timer(delay).timeout.connect(tone.bind(freq, seconds, slide, 0.0, noise))
		return
	var rate = 22050
	var count = int(rate * seconds)
	var data = PackedByteArray()
	data.resize(count * 2)
	var phase = 0.0
	for i in count:
		var t = float(i) / count
		phase += TAU * freq * lerpf(1.0, slide, t) / rate
		var v = sin(phase) + 0.25 * sin(phase * 2.0) + 0.12 * sin(phase * 3.0)
		v = lerpf(v, randf_range(-1.0, 1.0), noise)
		data.encode_s16(i * 2, int(v * (1.0 - t) * 7000.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	var player = AudioStreamPlayer.new()
	player.stream = wav
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
