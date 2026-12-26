extends Node3D

const Logic = preload("res://board_logic.gd")
const AuthJS = preload("res://auth_js.gd")
const SLOT_Y = 1040.0
const LIFT = 160.0
const COLORS = [Color("d9486b"), Color("dd9a2c"), Color("1e9e78"), Color("2f7dd1"), Color("7c5cc9"), Color("dfe6f2")]
const RAINBOW_COLOR = 5
const SAVE = "user://best.save"
const GAME = "user://game.save"
const LOGIC_FIELDS = ["grid", "score", "combo", "energy", "ice", "crystals", "lines_cleared", "bombs"]
const SETTINGS = "user://settings.cfg"
# The mark of the game: an isometric cube
const LOGO = '<path d="M64 8L114 36L64 64L14 36Z" fill="#4cc9f0"/><path d="M14 36L64 64V120L14 92Z" fill="#2f7dd1"/><path d="M114 36L64 64V120L114 92Z" fill="#7c5cc9"/><path d="M64 8L114 36V92L64 120L14 92V36ZM14 36L64 64L114 36M64 64V120" stroke="#eef3ff" stroke-width="3" fill="none" stroke-linejoin="round"/>'
const GLYPHS = {
	"GIFT": '<path d="M20 50H108V68H20ZM28 74H60V112H28ZM68 74H100V112H68ZM60 46C30 46 28 14 48 18C58 20 62 34 64 42C66 34 70 20 80 18C100 14 98 46 68 46Z" fill="#fff"/>',
	"CALENDAR": '<path d="M20 28H108V48H20ZM20 56H108V112H20ZM36 12H48V34H36ZM80 12H92V34H80Z" fill="#fff"/>',
	"TROPHY": '<path d="M36 18H92V50C92 70 80 82 70 85V98H88V112H40V98H58V85C48 82 36 70 36 50ZM14 28H30V40H24C24 50 28 54 34 56L30 66C18 62 14 50 14 40ZM98 28H114V40C114 50 110 62 98 66L94 56C100 54 104 50 104 40H98Z" fill="#fff"/>',
	"FRIENDS": '<path d="M46 26a20 20 0 1 0 .1 0ZM8 108C8 58 84 58 84 108ZM88 34a16 16 0 1 0 .1 0ZM88 72C108 72 122 86 122 108H94C94 92 88 82 78 76Z" fill="#fff"/>',
	"USER": '<path d="M64 14a26 26 0 1 0 .1 0ZM16 114C16 58 112 58 112 114Z" fill="#fff"/>',
	"SWORDS": '<path d="M14 14L40 18L96 74L106 64L116 74L100 90L112 104L104 112L90 100L74 116L64 106L74 96L18 40ZM114 14L88 18L68 38L86 56L110 40ZM42 64L32 74L22 64L12 74L28 90L16 104L24 112L38 100L54 116L64 106L54 96L60 90Z" fill="#fff"/>',
	"SHOP": '<path d="M22 16H106L118 46C118 62 92 62 91 46C90 62 65 62 64 46C63 62 38 62 37 46C36 62 10 62 10 46ZM22 68H46V112H22ZM52 68H106V112H52Z" fill="#fff"/>',
	"STAR": '<path d="M64 10L80 46L118 50L89 76L98 114L64 94L30 114L39 76L10 50L48 46Z" fill="#fff"/>',
	"GEAR": '<path d="M54 8H74L78 26L94 18L108 32L100 48L120 54V74L100 80L108 96L94 110L78 102L74 120H54L50 102L34 110L20 96L28 80L8 74V54L28 48L20 32L34 18L50 26ZM64 44a20 20 0 1 0 .1 0Z" fill="#fff"/>',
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
const BUTTON_COLORS = ["#d9a441", "#e0607e", "#4cc9f0", "#3fc49a", "#9b86f0"]
const BACKGROUND = """
shader_type spatial;
render_mode unshaded;
uniform vec4 top_color : source_color = vec4(0.04, 0.06, 0.12, 1.0);
uniform vec4 low_color : source_color = vec4(0.05, 0.13, 0.20, 1.0);
uniform float speed = 1.0;
void fragment() {
	vec2 uv = SCREEN_UV * vec2(1.0, 1.78);
	vec3 col = mix(top_color.rgb, low_color.rgb, SCREEN_UV.y);
	float a = sin((uv.x + uv.y) * 3.0 + TIME * speed * 0.15);
	float b = sin((uv.x - uv.y * 0.6) * 4.0 - TIME * speed * 0.11);
	col += vec3(0.02, 0.07, 0.09) * smoothstep(0.4, 1.0, a);
	col += vec3(0.06, 0.03, 0.10) * smoothstep(0.5, 1.0, b);
	vec2 grid = abs(fract(uv * 9.0) - 0.5);
	col += step(0.485, max(grid.x, grid.y)) * 0.012;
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
var logo_texture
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
var meta = ConfigFile.new()
var gloss_cache = {}
var account = ""
const META = "user://meta.cfg"
const TINTS = {"GIFT": "#ff5c7a", "CALENDAR": "#5ad8ff", "TROPHY": "#ffcc33", "FRIENDS": "#c3a6ff", "USER": "#8fd0ff", "SWORDS": "#e8ecff", "SHOP": "#ff9a5c", "STAR": "#ffd83d", "GEAR": "#cfd6ff", "HOME": "#ffb057"}
var screen = ""
var start_best = 0
var level = -1
var arabic = true
var font
const ARABIC = {
	"TOTAL": "المجموع",
	"PLAY NOW": "العب الآن", "CHALLENGE": "تحدي الأصدقاء", "FIND FRIENDS": "ابحث عن أصدقاء", "REWARDS": "المكافآت", "TASKS": "المهام", "LEADERS": "المتصدرين", "FRIENDS": "الأصدقاء", "SHOP": "المتجر", "AWARDS": "الإنجازات", "MAIN": "الرئيسية", "EVENTS": "الأحداث", "PROFILE": "ملفي", "GUEST": "ضيف - سجّل الدخول", "SOON": "قريبًا", "RECORDS": "سجلاتك", "HIGH SCORE": "أعلى نتيجة", "SIGN IN": "سجّل الدخول", "NEEDS ACCOUNT": "هذه الميزة تحتاج حسابًا", "GUEST PLAY": "تابع اللعب كضيف", "CHOOSE": "اختر النمط", "GOOGLE SOON": "غوغل (قريبًا)", "EMAIL SOON": "الإيميل (قريبًا)", "FACEBOOK SOON": "فيسبوك (قريبًا)",
	"CONTINUE": "إكمال اللعب", "SETTINGS": "الإعدادات",
	"PREV": "السابق", "NEXT": "التالي", "MY LEVEL": "مرحلتي",
	"BEST": "الأفضل", "BLAST BEST": "أفضل تفجير", "PRISM ENERGY": "طاقة المنشور",
	"NO MOVES - USE A POWER": "لا حركة متاحة، استخدم قدرة",
	"HAMMER": "مطرقة", "BOMB": "قنبلة", "LIGHTNING": "برق", "SHUFFLE": "تبديل", "RAINBOW": "قوس قزح",
	"NICE!": "جيد", "SUPER!": "ممتاز", "AWESOME!": "رائع", "AMAZING!": "مذهل", "UNREAL!": "أسطوري",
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
const LEVEL_COUNT = 10000
var current_level = {}
var map_page = 0
var total_score = 0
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
	env.background_color = Color("0a0e18")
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
	label(hud, "BLOCKVERSE", 24, 58, Color("eef3ff"))
	score_label = label(hud, "", 92, 68)
	best_label = label(hud, "", 178, 28, Color("8b95ad"))
	var bar = ColorRect.new()
	bar.color = Color("151b2b")
	bar.position = Vector2(60, 1120)
	bar.size = Vector2(600, 32)
	hud.add_child(bar)
	energy_fill = ColorRect.new()
	energy_fill.color = Color("4cc9f0")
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
	picture(hud, svg(button_body("#8b95ad", GLYPHS["PAUSE"]), 1.0), Vector2(28, 92), 84)
	menu.layer = 2
	add_child(menu)
	background.set_shader_parameter("speed", 1.0 if motion_on else 0.0)
	music.stream = make_music()
	add_child(music)
	restart()
	show_screen("home")
	meta.load(META)
	show_screen("home")
	load_font()
	if OS.has_feature("web"):
		JavaScriptBridge.eval(AuthJS.CODE, true)
		var timer = Timer.new()
		timer.autostart = true
		timer.timeout.connect(check_account)
		add_child(timer)

# Full-screen menus: "home", "pause", "over"; "" goes back to the board
func show_screen(which):
	screen = which
	for n in menu.get_children():
		n.queue_free()
	if which == "":
		return
	var shade = ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.10, 0.94)
	shade.size = Vector2(720, 1280)
	menu.add_child(shade)
	if which in ["home", "modes", "login", "goals"]:
		var art = TextureRect.new()
		art.texture = load("res://home.jpg")
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu.add_child(art)
		shade.color.a = 0.0 if which == "home" else 0.82
		menu.move_child(shade, -1)
	if which == "pause" or which == "settings":
		var lang = button("", "MOTION", "#8b95ad", 40, press_toggle.bind(3))
		lang.icon = null
		lang.text = "English" if arabic else "العربية"
		lang.position.x = 500
		lang.size = Vector2(190, 70)
	if which == "home":
		home_screen()
	elif which == "modes":
		label(menu, "CHOOSE", 250, 64)
		paint(button("CLASSIC", "PLAY", "#2f7dd1", 450, play_classic), "#2563c9")
		paint(button("BLAST", "BOMB", "#e0607e", 580, play_blast), "#c93a62")
		paint(button("ADVENTURE", "HOME", "#9b86f0", 710, open_map), "#6d45c9")
		button("HOME", "HOME", "#9b86f0", 900, show_screen.bind("home"))
	elif which == "goals":
		goals_screen()
	elif which == "login":
		label(menu, "SIGN IN", 260, 72)
		label(menu, "NEEDS ACCOUNT", 390, 32, Color("8b95ad"))
		button("GOOGLE SOON", "USER", "#4a5266", 520, soon).disabled = true
		button("EMAIL SOON", "USER", "#4a5266", 640, soon).disabled = true
		button("FACEBOOK SOON", "USER", "#4a5266", 760, soon).disabled = true
		paint(button("GUEST PLAY", "PLAY", "#3fc49a", 900, show_screen.bind("home")), "#1f9d72")
	elif which == "settings":
		label(menu, "SETTINGS", 200, 72, Color("eef3ff"))
		toggle_buttons(450)
		button("HOME", "HOME", "#9b86f0", 900, show_screen.bind("home"))
	elif which == "map":
		label(menu, "ADVENTURE", 110, 72, Color("eef3ff"))
		var first = map_page * 20
		label(menu, str(first + 1) + " - " + str(first + 20) + "  |  " + say("TOTAL") + " " + str(total_score), 210, 30, Color("8b95ad"))
		for k in 20:
			var i = first + k
			var b = button(str(i + 1), "PLAY", "#3fc49a" if i < unlocked else ("#d9a441" if i == unlocked else "#4a5266"), 280 + 122 * int(k / 4), start_level.bind(i))
			b.icon = null
			b.position.x = 60 + 155 * (k % 4)
			b.size = Vector2(135, 100)
			b.disabled = i > unlocked
		page_button("PREV", 60, 910, -1)
		page_button("NEXT", 370, 910, 1)
		page_button("-100", 60, 1020, -100)
		page_button("+100", 370, 1020, 100)
		var mine = button("MY LEVEL", "PLAY", "#d9a441", 1140, open_map)
		mine.size.y = 80
		var home = button("", "HOME", "#9b86f0", 30, show_screen.bind("home"))
		home.position.x = 20
		home.size = Vector2(90, 80)
	elif which == "pause":
		label(menu, "PAUSED", 200, 72, Color("eef3ff"))
		picture(menu, logo_texture, Vector2(305, 300), 110)
		button("RESUME", "PLAY", "#3fc49a", 450, show_screen.bind(""))
		button("RESTART" if level >= 0 else "NEW GAME", "AGAIN", "#d9a441", 570, new_game)
		toggle_buttons(720)
		button("HOME", "HOME", "#9b86f0", 1100, show_screen.bind("home"))
	elif which == "win":
		label(menu, say("LEVEL") + " " + str(level + 1) + " " + say("DONE!"), 190, 70, Color("eef3ff"))
		picture(menu, logo_texture, Vector2(270, 320), 180)
		label(menu, str(total_score), 540, 100)
		label(menu, say("TOTAL"), 670, 30, Color("8b95ad"))
		if level + 1 < LEVEL_COUNT:
			button("NEXT LEVEL", "PLAY", "#3fc49a", 760, start_level.bind(level + 1))
		button("MAP", "HOME", "#9b86f0", 890, open_map)
		fanfare(523.0, [1.0, 1.25, 1.5, 2.0, 1.5, 2.0])
	else:
		var title = "GAME OVER"
		if level >= 0:
			title = "OUT OF MOVES" if moves <= 0 else "NO MOVES"
		label(menu, title, 180, 72, Color("eef3ff"))
		picture(menu, logo_texture, Vector2(270, 300), 180)
		label(menu, str(logic.score), 520, 120)
		if level < 0:
			var new_best = logic.score > start_best
			label(menu, "NEW BEST!" if new_best else say("BEST") + " " + str(current_best()), 670, 40, Color("f2d28a"))
			button("PLAY AGAIN", "AGAIN", "#3fc49a", 790, new_game)
			button("HOME", "HOME", "#9b86f0", 920, show_screen.bind("home"))
		else:
			button("TRY AGAIN", "AGAIN", "#3fc49a", 790, new_game)
			button("MAP", "HOME", "#9b86f0", 920, open_map)
		fanfare(330.0, [1.5, 1.25, 1.0, 0.75])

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
	apply_style(b, Color("232a66"), Color(color))
	menu.add_child(b)
	b.pressed.connect(action)
	return b

func toggle_buttons(y):
	button(say("SOUND") + ": " + say("ON" if sound_on else "OFF"), "SOUND", "#4cc9f0" if sound_on else "#4a5266", y, press_toggle.bind(0))
	button(say("MUSIC") + ": " + say("ON" if music_on else "OFF"), "MUSIC", "#e0607e" if music_on else "#4a5266", y + 120, press_toggle.bind(1))
	button(say("MOTION") + ": " + say("ON" if motion_on else "OFF"), "MOTION", "#d9a441" if motion_on else "#4a5266", y + 240, press_toggle.bind(2))

# ---- textures, stickers and effects
func svg(body, zoom):
	var image = Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">' + body + '</svg>', zoom)
	return ImageTexture.create_from_image(image)

func button_body(color, glyph):
	return '<rect x="6" y="6" width="116" height="116" rx="30" fill="#151d30" stroke="' + color + '" stroke-width="5"/><g transform="translate(19 19) scale(0.7)">' + glyph + '</g>'

func make_textures():
	logo_texture = svg(LOGO, 2.0)
	for key in GLYPHS:
		var art = GLYPHS[key]
		if TINTS.has(key):
			var tint = Color(TINTS[key])
			art = '<defs><linearGradient id="t" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient></defs>' % [tint.lightened(0.35).to_html(false), tint.darkened(0.15).to_html(false)] + art.replace('fill="#fff"', 'fill="url(#t)" stroke="#0b0f2e" stroke-width="5"')
		glyph_textures[key] = svg(art, 0.5)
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
	for part in [[70.0, 170.0, Color(0.04, 0.06, 0.11, 0.88)], [70.0, 3.0, Color("d9a441")], [237.0, 3.0, Color("d9a441")]]:
		var band = ColorRect.new()
		band.position = Vector2(0, part[0])
		band.size = Vector2(720, part[1])
		band.color = part[2]
		holder.add_child(band)
	label(holder, word, 82, 66, Color("f2d28a"))
	label(holder, "+" + str(gained), 168, 44, Color("eef3ff"))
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
	c.scale_amount_min = 4.0
	c.scale_amount_max = 9.0
	var ramp = Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
	ramp.colors = PackedColorArray([Color("d9a441"), Color("f2d28a"), Color("4cc9f0"), Color("9b86f0"), Color("ffffff")])
	c.color_initial_ramp = ramp
	hud.add_child(c)
	c.emitting = true
	get_tree().create_timer(1.6).timeout.connect(c.queue_free)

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

# Every level is built from its number, so all players get the same 10000 levels
func make_level(i):
	var rng = RandomNumberGenerator.new()
	rng.seed = 7000 + i
	# Difficulty climbs over the first 600 levels, then layouts keep changing
	var d = minf(i / 600.0, 1.0)
	var kind = 0 if i < 3 else i % 5
	var boss = 1 if i % 10 == 9 else 0
	var extra = rng.randi_range(0, 3) + 4 * boss
	if kind == 0:
		var lines = 4 + mini(i, 4) + int(20 * d) + extra
		return {"moves": int(lines * (3.6 - 0.8 * d)) + 8, "lines": lines}
	if kind == 1:
		var score = 150 + int(1100 * d) + 25 * extra
		return {"moves": int(score / (6.0 + 2.0 * d)) + 8, "score": score}
	var count = 4 + int(20 * d) + extra
	var cells = []
	for k in 64:
		cells.append(Vector2i(k % 8, int(k / 8)))
	# Pick the cells, never more than 6 in one row or column
	var chosen = []
	var rows = [0, 0, 0, 0, 0, 0, 0, 0]
	var cols = [0, 0, 0, 0, 0, 0, 0, 0]
	while chosen.size() < count and not cells.is_empty():
		var c = cells.pop_at(rng.randi_range(0, cells.size() - 1))
		if rows[c.y] < 6 and cols[c.x] < 6:
			rows[c.y] += 1
			cols[c.x] += 1
			chosen.append(c)
	var out = {"moves": 24 + count * 2 + 6 * boss}
	if kind == 2:
		out["ice"] = chosen
	elif kind == 3:
		out["crystals"] = chosen
	else:
		var half = int(chosen.size() / 2)
		out["ice"] = chosen.slice(0, half)
		out["crystals"] = chosen.slice(half)
		out["moves"] += 6
	return out

func open_map():
	map_page = int(mini(unlocked, LEVEL_COUNT - 1) / 20)
	show_screen("map")

func turn_page(step):
	map_page = clampi(map_page + step, 0, int((LEVEL_COUNT - 1) / 20))
	show_screen("map")

# "step" counts pages; the hundred buttons jump by 100 levels
func page_button(value, x, y, step):
	var pages = step if absi(step) == 1 else int(step / 20)
	var b = button(value, "PLAY", "#4cc9f0", y, turn_page.bind(pages))
	b.icon = null
	b.position.x = x
	b.size = Vector2(290, 90)

func current_best():
	return best_blast if blast_mode else best

# The game in progress is written after every move
func save_game():
	if over or (level >= 0 and goal_met()):
		DirAccess.remove_absolute(GAME)
		return
	var state = {}
	for key in LOGIC_FIELDS:
		state[key] = logic.get(key)
	var f = FileAccess.open(GAME, FileAccess.WRITE)
	if f != null:
		f.store_var({"level": level, "blast": blast_mode, "moves": moves, "pieces": pieces, "start_best": start_best, "logic": state})

func continue_game():
	var f = FileAccess.open(GAME, FileAccess.READ)
	if f == null:
		return
	var d = f.get_var()
	if not d is Dictionary:
		return
	level = d.level
	blast_mode = d.blast
	restart()
	for key in LOGIC_FIELDS:
		logic.set(key, d.logic[key])
	pieces = d.pieces
	moves = d.moves
	start_best = d.start_best
	show_screen("")
	refresh()

func paint(b, color):
	apply_style(b, Color(color), Color(color).lightened(0.35))

func tile(value, glyph, rect, edge, action, font_size = 20, stacked = true, fill = "#141a3ad9"):
	var b = button(value, glyph, edge, rect.position.y, action)
	apply_style(b, Color.from_string(fill, Color.BLACK), Color(edge))
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_constant_override("h_separation", 10)
	b.add_theme_constant_override("icon_max_width", 40 if stacked else 46)
	b.expand_icon = false
	if stacked:
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.position = rect.position
	b.size = rect.size
	return b

func soon():
	var l = label(menu, "SOON", 470, 44, Color("7df9ff"))
	var t = l.create_tween()
	t.tween_interval(0.8)
	t.tween_property(l, "modulate:a", 0.0, 0.4)
	t.tween_callback(l.queue_free)

# Playing needs no account; the social screens ask for one
func home_screen():
	var logo = TextureRect.new()
	logo.texture = load("res://logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.position = Vector2(180, 92)
	logo.size = Vector2(360, 240)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(logo)
	var login = open_account
	var me = tile("GUEST", "USER", Rect2(14, 16, 270, 70), "#7c5cc9", open_account, 19, false)
	if account != "":
		me.text = account.left(16)
	var coins = tile("", "STAR", Rect2(296, 22, 140, 58), "#d9a441", show_screen.bind("goals"), 20, false)
	coins.text = str(meta.get_value("m", "coins", 0))
	tile("SOON", "STAR", Rect2(448, 22, 140, 58), "#4cc9f0", soon, 18, false)
	tile("", "GEAR", Rect2(624, 16, 82, 70), "#7c5cc9", show_screen.bind("settings"), 18, false)
	tile("REWARDS", "GIFT", Rect2(14, 130, 116, 104), "#e0607e", show_screen.bind("goals"))
	tile("TASKS", "CALENDAR", Rect2(14, 248, 116, 104), "#4cc9f0", show_screen.bind("goals"))
	tile("LEADERS", "TROPHY", Rect2(590, 130, 116, 104), "#d9a441", open_account.bind("leaders"))
	tile("FRIENDS", "FRIENDS", Rect2(590, 248, 116, 104), "#9b86f0", open_account.bind("friends"))
	var card = Panel.new()
	var look = StyleBoxFlat.new()
	look.bg_color = Color(0.07, 0.08, 0.22, 0.85)
	look.set_corner_radius_all(18)
	look.set_border_width_all(2)
	look.border_color = Color("7c5cc9")
	card.add_theme_stylebox_override("panel", look)
	card.position = Vector2(548, 540)
	card.size = Vector2(160, 290)
	menu.add_child(card)
	var rows = [["RECORDS", ""], ["HIGH SCORE", str(best)], ["BLAST BEST", str(best_blast)], ["LEVEL", str(unlocked + 1)]]
	for i in rows.size():
		var top = 12 if i == 0 else 58 + 76 * (i - 1)
		var name_label = label(card, rows[i][0], top, 24 if i == 0 else 18, Color("eef3ff"))
		name_label.size.x = 160
		if i > 0:
			var value_label = label(card, rows[i][1], top + 28, 28, Color("f2d28a"))
			value_label.size.x = 160
	tile("PLAY NOW", "PLAY", Rect2(140, 880, 440, 110), "#ffe45c", show_screen.bind("modes"), 40, false, "#e8920c")
	var saved = FileAccess.file_exists(GAME)
	var resume = tile("CONTINUE", "AGAIN", Rect2(190, 1004, 340, 76), "#3fc49a" if saved else "#4a5266", continue_game, 26, false)
	resume.disabled = not saved
	tile("CHALLENGE", "SWORDS", Rect2(14, 1096, 340, 76), "#b18cff", soon, 24, false, "#5a2fb0")
	tile("FIND FRIENDS", "FRIENDS", Rect2(366, 1096, 340, 76), "#6cc4ff", open_account.bind("search"), 24, false, "#1d55b8")
	var nav = [["SHOP", "SHOP", soon], ["AWARDS", "TROPHY", show_screen.bind("goals")], ["MAIN", "HOME", show_screen.bind("home")], ["EVENTS", "STAR", soon], ["PROFILE", "USER", open_account]]
	for i in nav.size():
		tile(nav[i][0], nav[i][1], Rect2(144 * i + 2, 1186, 140, 92), "#ffe45c" if i == 2 else "#3a4280", nav[i][2], 18, true, "#c9780a" if i == 2 else "#141a3af0")

func open_account(view = "me"):
	if OS.has_feature("web"):
		if not JavaScriptBridge.eval("window.bv ? (bv.best = %d, bv.open('%s'), true) : false" % [best, view], true):
			JavaScriptBridge.eval(AuthJS.CODE, true)
			JavaScriptBridge.eval("window.bv && bv.open('%s')" % view, true)
	else:
		show_screen("login")

func check_account():
	var value = JavaScriptBridge.eval("window.bv ? bv.name() : ''", true)
	if value is String and value != account:
		account = value
		if screen == "home":
			show_screen("home")

# Tajawal is downloaded once per visit; font.ttf stays as the fallback
func load_font():
	var request = HTTPRequest.new()
	add_child(request)
	request.request_completed.connect(func(result, code, _headers, body):
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			return
		var file = FontFile.new()
		file.data = body
		if font != null:
			file.fallbacks = [font]
		font = file
		for node in hud.get_children():
			if node is Label:
				use_font(node)
		show_screen(screen))
	request.request("https://cdn.jsdelivr.net/gh/google/fonts@main/ofl/tajawal/Tajawal-ExtraBold.ttf")

# A rounded button face with a lit top and a darker lip
func gloss(color, edge):
	var key = color.to_html() + edge.to_html()
	if not gloss_cache.has(key):
		var body = '<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient></defs>' % [color.lightened(0.22).to_html(false), color.darkened(0.22).to_html(false)]
		body += '<rect x="3" y="3" width="122" height="122" rx="36" fill="url(#g)" fill-opacity="%s" stroke="#%s" stroke-width="5"/>' % [color.a, edge.to_html(false)]
		body += '<rect x="22" y="10" width="84" height="14" rx="7" fill="#fff" fill-opacity="0.18"/>'
		var box_style = StyleBoxTexture.new()
		box_style.texture = svg(body, 0.5)
		box_style.set_texture_margin_all(22)
		box_style.set_content_margin_all(6)
		gloss_cache[key] = box_style
	return gloss_cache[key]

func apply_style(b, color, edge):
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(state, gloss(color, edge))

func count_move(lines):
	var today = Time.get_date_string_from_system()
	if meta.get_value("m", "day", "") != today:
		meta.set_value("m", "day", today)
		meta.set_value("m", "pieces", 0)
		meta.set_value("m", "lines", 0)
	meta.set_value("m", "pieces", meta.get_value("m", "pieces", 0) + 1)
	meta.set_value("m", "lines", meta.get_value("m", "lines", 0) + lines)
	meta.set_value("m", "total", meta.get_value("m", "total", 0) + lines)
	meta.save(META)

func claim(id, reward):
	meta.set_value("claimed", id, Time.get_date_string_from_system())
	meta.set_value("m", "coins", meta.get_value("m", "coins", 0) + reward)
	meta.save(META)
	fanfare(523.0, [1.0, 1.5, 2.0])
	show_screen("goals")

# Daily reward, daily tasks and lifetime achievements
func goals_screen():
	var today = Time.get_date_string_from_system()
	var fresh = meta.get_value("m", "day", "") == today
	var rows = [
		["gift", "مكافأة اليوم", 1, 1, 100, true],
		["pieces", "ضع 30 قطعة اليوم", meta.get_value("m", "pieces", 0) if fresh else 0, 30, 150, true],
		["lines", "امسح 10 صفوف اليوم", meta.get_value("m", "lines", 0) if fresh else 0, 10, 150, true],
		["total", "امسح 100 صف", meta.get_value("m", "total", 0), 100, 500, false],
		["score", "حقق 1000 نقطة", best, 1000, 300, false],
		["level", "أنهِ 10 مراحل", unlocked, 10, 500, false]]
	label(menu, "المهام والإنجازات", 80, 48)
	label(menu, "رصيدك: " + str(meta.get_value("m", "coins", 0)), 170, 30, Color("f2d28a"))
	for i in rows.size():
		var r = rows[i]
		var taken = meta.get_value("claimed", r[0], "")
		var done = taken == today if r[5] else taken != ""
		var text = r[1] + "  " + str(mini(r[2], r[3])) + "/" + str(r[3]) + "  +" + str(r[4])
		var b = tile("", "TROPHY", Rect2(30, 240 + 130 * i, 660, 108), "#ffd83d", claim.bind(r[0], r[4]), 28, false)
		b.text = r[1] + "  ✓" if done else text
		b.disabled = done or r[2] < r[3]
		if b.disabled:
			apply_style(b, Color("1b2048"), Color("3a4280"))
	tile("HOME", "HOME", Rect2(200, 1100, 320, 90), "#9b86f0", show_screen.bind("home"), 30, false)

func goal_met():
	var goal = current_level
	if goal.has("lines"):
		return logic.lines_cleared >= goal.lines
	if goal.has("score"):
		return logic.score >= goal.score
	return logic.ice.is_empty() and logic.crystals.is_empty()

func goal_text():
	var goal = current_level
	if goal.has("lines"):
		return say("LINES") + " " + str(mini(logic.lines_cleared, goal.lines)) + "/" + str(goal.lines)
	if goal.has("score"):
		return say("SCORE") + " " + str(logic.score) + "/" + str(goal.score)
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
	total_score += logic.score
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("adventure", "unlocked", unlocked)
	cfg.set_value("adventure", "total", total_score)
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
		total_score = cfg.get_value("adventure", "total", 0)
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

# A calm eight-note-per-chord loop, generated in code
func make_music():
	var rate = 22050
	var melody = [220, 330, 440, 523, 659, 523, 440, 330, 175, 262, 349, 440, 523, 440, 349, 262, 262, 330, 392, 523, 659, 523, 392, 330, 196, 294, 392, 494, 587, 494, 392, 294]
	var bass = [110, 87, 131, 98]
	var length = int(rate * 0.28)
	var data = PackedByteArray()
	data.resize(length * melody.size() * 2)
	for n in melody.size():
		for i in length:
			var t = float(i) / rate
			var env = minf(1.0, i / 500.0) * (1.0 - float(i) / length)
			var v = sin(TAU * melody[n] * t) * env * 700.0
			var whole = float((n % 8) * length + i) / (8.0 * length)
			v += sin(TAU * bass[int(n / 8)] * t) * sin(PI * whole) * 900.0
			if n % 4 == 0 and t < 0.12:
				v += sin(TAU * (90.0 * t - 250.0 * t * t)) * (1.0 - t / 0.12) * 1500.0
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
	save_game()

func press_ability(i):
	if logic.energy < ABILITIES[i].cost:
		mode = -1
	elif i == SHUFFLE:
		mode = -1
		logic.shuffle(pieces, ABILITIES[i].cost)
		add_bombs()
		fanfare(440.0, [1.0, 1.5, 1.2, 1.8, 2.0])
		check_over()
		save_game()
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
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color("0a0e18"))
	parent.add_child(l)
	return l

func restart():
	logic.reset()
	start_best = current_best()
	if level >= 0:
		current_level = make_level(level)
		logic.load_level(current_level)
		moves = current_level.moves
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
		m.roughness = 0.35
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
	block(holder, Vector3(0, 0.25, 0) * s, Vector3(0.92, 0.5, 0.92) * s, color)
	block(holder, Vector3(0, 0.55, 0) * s, Vector3(0.74, 0.1, 0.74) * s, color.lightened(0.18))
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
	block(stage, Vector3(4, -0.2, 4), Vector3(8.24, 0.2, 8.24), Color("0a0e18"))
	for y in logic.SIZE:
		for x in logic.SIZE:
			block(stage, Vector3(x + 0.5, -0.1, y + 0.5), Vector3(0.94, 0.2, 0.94), Color("2b2f55"))
			if logic.grid[y][x] != -1:
				var holder = cube(Vector3(x + 0.5, 0, y + 0.5), 1.0, COLORS[logic.grid[y][x]])
				if logic.bombs.has(Vector2i(x, y)):
					mark_bomb(holder, 1.0)
				if logic.ice.has(Vector2i(x, y)):
					var shell = block(holder, Vector3(0, 0.36, 0), Vector3(1.0, 0.76, 1.0), Color(0.82, 0.95, 1.0, 0.6))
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
	var shown = logic.score
	if level >= 0:
		shown = total_score + (logic.score if level >= unlocked else 0)
	score_label.text = str(shown)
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
	count_move(logic.last_lines)
	if pieces.count(null) == 3:
		pieces = logic.new_pieces()
		add_bombs()
	check_over()
	save_game()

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
