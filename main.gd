extends Node3D

const Logic = preload("res://board_logic.gd")
const AuthJS = preload("res://auth_js.gd")
const Account = preload("res://account.gd")
const SLOT_Y = 1040.0
const LIFT = 160.0
# The dragged piece travels a little farther than the finger
const DRAG_GAIN = 1.25
# How near (in cells) a free spot must be for the piece to jump into it
const SNAP = 0.95
const RAINBOW_COLOR = 5
const SAVE = "user://best.save"
# Coming-soon buttons stay hidden until their features exist
const SHOW_SOON = false
# Accounts, friends and challenges only work in the web version for now
var online = true
var account_ui
const LOGIC_FIELDS = ["grid", "score", "combo", "energy", "ice", "crystals", "lines_cleared", "bombs"]
const SETTINGS = "user://settings.cfg"
# The mark of the game: an isometric cube
const LOGO = '<path d="M64 8L114 36L64 64L14 36Z" fill="#4cc9f0"/><path d="M14 36L64 64V120L14 92Z" fill="#2f7dd1"/><path d="M114 36L64 64V120L114 92Z" fill="#7c5cc9"/><path d="M64 8L114 36V92L64 120L14 92V36ZM14 36L64 64L114 36M64 64V120" stroke="#eef3ff" stroke-width="3" fill="none" stroke-linejoin="round"/>'
const GLYPHS = {
	"GIFT": '<path d="M62 40C40 8 14 30 40 42Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M66 40C88 8 114 30 88 42Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="22" y="60" width="84" height="54" rx="8" fill="#ff4d6d" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="14" y="40" width="100" height="26" rx="8" fill="#ff6f8a" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="54" y="40" width="20" height="74" rx="3" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M26 49H44" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"CALENDAR": '<rect x="16" y="24" width="96" height="92" rx="14" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M16 52V38Q16 24 30 24H98Q112 24 112 38V52Z" fill="#ff4d6d" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="34" y="12" width="13" height="26" rx="6" fill="#c9d2f5" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="81" y="12" width="13" height="26" rx="6" fill="#c9d2f5" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M42 84L58 100L90 68" fill="none" stroke="#1a1247" stroke-width="23" stroke-linecap="round" stroke-linejoin="round"/><path d="M42 84L58 100L90 68" fill="none" stroke="#2ed9a3" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>',
	"TROPHY": '<path d="M38 30H20Q18 62 46 66" fill="none" stroke="#1a1247" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><path d="M38 30H20Q18 62 46 66" fill="none" stroke="#ffc531" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M90 30H108Q110 62 82 66" fill="none" stroke="#1a1247" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><path d="M90 30H108Q110 62 82 66" fill="none" stroke="#ffc531" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><rect x="54" y="78" width="20" height="24" rx="4" fill="#ff8a1f" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="34" y="96" width="60" height="20" rx="7" fill="#8b5cf6" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M34 16H94V46Q94 82 64 86Q34 82 34 46Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M64 30L69 42L82 43L72 52L75 65L64 58L53 65L56 52L46 43L59 42Z" fill="#fff"/><path d="M44 26V48" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"FRIENDS": '<circle cx="88" cy="44" r="18" fill="#62d4ff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M60 108Q60 68 90 68Q120 68 120 108Z" fill="#2f6bff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="46" cy="42" r="23" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M8 116Q8 70 46 70Q84 70 84 116Z" fill="#ff4d6d" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M34 34Q38 26 48 25" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"USER": '<circle cx="64" cy="42" r="27" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M16 116Q16 74 64 74Q112 74 112 116Z" fill="#2f6bff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M50 33Q55 23 67 24" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"SWORDS": '<path d="M16 14L40 18L92 72L76 90L20 38Z" fill="#c9d2f5" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M112 14L88 18L36 72L52 90L108 38Z" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M62 92L92 62" fill="none" stroke="#1a1247" stroke-width="21" stroke-linecap="round" stroke-linejoin="round"/><path d="M62 92L92 62" fill="none" stroke="#ffc531" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><path d="M66 92L36 62" fill="none" stroke="#1a1247" stroke-width="21" stroke-linecap="round" stroke-linejoin="round"/><path d="M66 92L36 62" fill="none" stroke="#ffc531" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><path d="M86 88L104 108" fill="none" stroke="#1a1247" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><path d="M86 88L104 108" fill="none" stroke="#ff8a1f" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/><path d="M42 88L24 108" fill="none" stroke="#1a1247" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><path d="M42 88L24 108" fill="none" stroke="#ff8a1f" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/>',
	"SHOP": '<rect x="24" y="56" width="80" height="60" rx="6" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="52" y="76" width="26" height="40" rx="4" fill="#2f6bff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M22 16H106L118 46Q118 62 105 62Q92 62 91 48Q90 62 78 62Q65 62 64 48Q63 62 50 62Q38 62 37 48Q36 62 23 62Q10 62 10 46Z" fill="#ff4d6d" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M50 20L46 46H64V20ZM82 20H64H78L82 46H91Z" fill="#fff" opacity="0.85"/>',
	"STAR": '<path d="M64 12L79 45L115 49L88 74L96 110L64 91L32 110L40 74L13 49L49 45Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M52 50L63 27" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"COIN": '<circle cx="64" cy="64" r="52" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="64" cy="64" r="36" fill="#ff8a1f"/><path d="M64 36L72 55L92 57L77 70L81 90L64 80L47 90L51 70L36 57L56 55Z" fill="#fff3b0"/><path d="M28 50Q36 28 58 24" stroke="#fff" stroke-width="7" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"GEAR": '<path d="M53 10H75L79 27L94 19L109 34L101 49L118 53V75L101 79L109 94L94 109L79 101L75 118H53L49 101L34 109L19 94L27 79L10 75V53L27 49L19 34L34 19L49 27Z" fill="#c9d2f5" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="64" cy="64" r="19" fill="#8b5cf6" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"HOME": '<rect x="30" y="56" width="68" height="58" rx="6" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="52" y="78" width="24" height="36" rx="6" fill="#ff8a1f" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M10 62L64 14L118 62L106 74L64 37L22 74Z" fill="#ff4d6d" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"PLAY": '<path d="M34 22Q34 10 46 16L108 54Q120 64 108 74L46 112Q34 118 34 106Z" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"PAUSE": '<rect x="30" y="24" width="26" height="80" rx="10" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="72" y="24" width="26" height="80" rx="10" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"AGAIN": '<path d="M98 52A37 37 0 1 0 100 76" fill="none" stroke="#1a1247" stroke-width="26" stroke-linecap="round" stroke-linejoin="round"/><path d="M98 52A37 37 0 1 0 100 76" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/><path d="M118 22V66H74Z" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"SOUND": '<path d="M14 46H38L68 20V108L38 82H14Z" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M83 46Q96 64 83 82" fill="none" stroke="#1a1247" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><path d="M83 46Q96 64 83 82" fill="none" stroke="#62d4ff" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M99 30Q124 64 99 98" fill="none" stroke="#1a1247" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><path d="M99 30Q124 64 99 98" fill="none" stroke="#62d4ff" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>',
	"MUSIC": '<path d="M50 94V30L106 18V82" fill="none" stroke="#1a1247" stroke-width="21" stroke-linecap="round" stroke-linejoin="round"/><path d="M50 94V30L106 18V82" fill="none" stroke="#ffffff" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><circle cx="34" cy="96" r="18" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="90" cy="86" r="18" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"MOTION": '<path d="M50 14L64 50L100 64L64 78L50 114L36 78L2 64L36 50Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M100 8L107 27L126 34L107 41L100 60L93 41L74 34L93 27Z" fill="#62d4ff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"HAMMER": '<g transform="rotate(40 64 64)"><rect x="54" y="50" width="20" height="70" rx="9" fill="#ff8a1f" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="24" y="18" width="80" height="40" rx="10" fill="#c9d2f5" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><rect x="24" y="18" width="22" height="40" rx="8" fill="#62d4ff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M52 28H92" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/></g>',
	"BOMB": '<path d="M84 42Q92 16 110 26" fill="none" stroke="#1a1247" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/><path d="M84 42Q92 16 110 26" fill="none" stroke="#ff8a1f" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><rect x="66" y="30" width="28" height="26" rx="6" fill="#c9d2f5" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="56" cy="76" r="40" fill="#3b3170" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M32 70Q34 52 52 48" stroke="#fff" stroke-width="9" stroke-linecap="round" fill="none" opacity="0.65"/><path d="M110 8L115 21L126 27L114 31L110 43L105 31L94 26L106 21Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"LIGHTNING": '<path d="M72 8L26 72H56L46 120L104 50H72L90 8Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M70 22L46 58" stroke="#fff" stroke-width="6" stroke-linecap="round" fill="none" opacity="0.65"/>',
	"SHUFFLE": '<path d="M16 40H40L80 90H94" fill="none" stroke="#1a1247" stroke-width="23" stroke-linecap="round" stroke-linejoin="round"/><path d="M16 40H40L80 90H94" fill="none" stroke="#ffffff" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/><path d="M16 90H40L80 40H94" fill="none" stroke="#1a1247" stroke-width="23" stroke-linecap="round" stroke-linejoin="round"/><path d="M16 90H40L80 40H94" fill="none" stroke="#62d4ff" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/><path d="M90 20L118 40L90 60Z" fill="#62d4ff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><path d="M90 70L118 90L90 110Z" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>',
	"RAINBOW": '<path d="M18 86A46 46 0 0 1 110 86" fill="none" stroke="#1a1247" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/><path d="M18 86A46 46 0 0 1 110 86" fill="none" stroke="#ff4d6d" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/><path d="M32 86A32 32 0 0 1 96 86" fill="none" stroke="#ffc531" stroke-width="13"/><path d="M45 86A19 19 0 0 1 83 86" fill="none" stroke="#2ed9a3" stroke-width="13"/><circle cx="24" cy="94" r="16" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="44" cy="100" r="13" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="104" cy="94" r="16" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><circle cx="84" cy="100" r="13" fill="#ffffff" stroke="#1a1247" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>'
}
# Halo and smiling star beside the score
const HALO = '<defs><radialGradient id="g"><stop offset="0" stop-color="#fff3b0" stop-opacity="1"/><stop offset="0.45" stop-color="#ffc531" stop-opacity="0.7"/><stop offset="1" stop-color="#ff8a1f" stop-opacity="0"/></radialGradient></defs><circle cx="64" cy="64" r="64" fill="url(#g)"/>'
const SPARKY = '<path d="M64 14Q69 14 72 20L83 43L108 46Q118 49 111 57L93 75L98 101Q99 112 88 108L64 96L40 108Q29 112 30 101L35 75L17 57Q10 49 20 46L45 43L56 20Q59 14 64 14Z" fill="#ffc531" stroke="#1a1247" stroke-width="7" stroke-linejoin="round"/><path d="M42 52Q52 48 57 36" fill="none" stroke="#fff3b0" stroke-width="7" stroke-linecap="round"/><ellipse cx="52" cy="65" rx="5" ry="8" fill="#1a1247"/><ellipse cx="76" cy="65" rx="5" ry="8" fill="#1a1247"/><circle cx="54" cy="62" r="2" fill="#fff"/><circle cx="78" cy="62" r="2" fill="#fff"/><path d="M52 79Q64 92 76 79Z" fill="#ff4d6d" stroke="#1a1247" stroke-width="5" stroke-linejoin="round"/><circle cx="41" cy="77" r="5" fill="#ff6f8a"/><circle cx="87" cy="77" r="5" fill="#ff6f8a"/><path d="M108 10L112 22L124 26L112 30L108 42L104 30L92 26L104 22Z" fill="#fff"/><path d="M18 86L21 94L29 97L21 100L18 108L15 100L7 97L15 94Z" fill="#62d4ff"/>'
# Face and lip colour of each ability button
const BUTTON_COLORS = [["#6c4dff", "#4a32c2"], ["#6c4dff", "#4a32c2"], ["#6c4dff", "#4a32c2"], ["#6c4dff", "#4a32c2"], ["#6c4dff", "#4a32c2"]]
# Cube themes sold in the shop; the sixth colour is the rainbow cube
const THEMES = [
	{"id": "classic", "name": "THEME CLASSIC", "price": 0, "colors": ["ff4d5e", "ffab1f", "2fd07a", "2f8cff", "9b5cff", "eef3ff"]},
	{"id": "candy", "name": "THEME CANDY", "price": 500, "colors": ["ff7aa2", "ffc38a", "8fe3b0", "8cc8ff", "c5a3ff", "fff6fb"]},
	{"id": "neon", "name": "THEME NEON", "price": 1000, "colors": ["ff2bd6", "f4ff1f", "00ffa3", "00d5ff", "8a5bff", "ffffff"]},
	{"id": "royal", "name": "THEME ROYAL", "price": 2000, "colors": ["c92a4b", "e0a526", "12866a", "2352b8", "6a3cc0", "f6ecd0"]},
	{"id": "ocean", "name": "THEME OCEAN", "price": 800, "colors": ["0fb5c9", "2a7de1", "34d6a0", "6ee7f2", "4b5fd6", "effcff"]},
	{"id": "sunset", "name": "THEME SUNSET", "price": 1500, "colors": ["ff5e7a", "ff8a4c", "ffc14d", "c04bd6", "7a4fd0", "fff2e0"]}
]
# Backdrop colours, top and bottom
const SKIES = [
	{"id": "night", "name": "SKY NIGHT", "price": 0, "colors": ["12123f", "301761"]},
	{"id": "sea", "name": "SKY SEA", "price": 600, "colors": ["04213d", "0a5c70"]},
	{"id": "forest", "name": "SKY FOREST", "price": 900, "colors": ["0a2418", "1d5a3a"]},
	{"id": "dusk", "name": "SKY DUSK", "price": 1200, "colors": ["2a1145", "8a2f4e"]},
	{"id": "lava", "name": "SKY LAVA", "price": 1800, "colors": ["1c0a10", "7a2414"]},
	{"id": "space", "name": "SKY SPACE", "price": 2500, "colors": ["02020a", "141a4d"]}
]
# Single-use helpers, used from the pause menu
const BOOSTS = [
	{"id": "energy", "name": "BOOST ENERGY", "price": 150, "icon": "LIGHTNING"},
	{"id": "moves", "name": "BOOST MOVES", "price": 250, "icon": "AGAIN"}
]
const REVIVE_COST = 200
const BACKGROUND = """
shader_type spatial;
render_mode unshaded;
uniform vec4 top_color : source_color = vec4(0.07, 0.07, 0.25, 1.0);
uniform vec4 low_color : source_color = vec4(0.19, 0.09, 0.38, 1.0);
uniform float speed = 1.0;
void fragment() {
	vec2 uv = SCREEN_UV * vec2(1.0, 1.78);
	vec3 col = mix(top_color.rgb, low_color.rgb, SCREEN_UV.y);
	float a = sin((uv.x + uv.y) * 3.0 + TIME * speed * 0.15);
	float b = sin((uv.x - uv.y * 0.6) * 4.0 - TIME * speed * 0.11);
	col += vec3(0.01, 0.06, 0.16) * smoothstep(0.4, 1.0, a);
	col += vec3(0.10, 0.03, 0.12) * smoothstep(0.5, 1.0, b);
	vec2 grid = abs(fract(uv * 9.0) - 0.5);
	col += step(0.485, max(grid.x, grid.y)) * 0.012;
	ALBEDO = col;
}
"""

var logic = Logic.new()
var pieces = []
var drag = -1
var drag_node
var colors = []
var revived = false
var paid = 0
var earned = 0
var tutorial_step = 0
var popping = {}
# Friend challenge in progress (0 = none): both players get the same pieces
var duel = 0
var duel_seed = 0
var duel_turn = 0
var energy_bar
var shop_tab = 0
const DUEL_PIECES = 45
const DUEL_PRIZE = 100
# Width of the world seen across a 720px screen; bigger means a smaller board
const BOARD_ZOOM = 9.4
const SITE = "https://blockverse-server.zenoodayoub123.workers.dev"
var shake_tween
var ghost_node
var ghost_cell
var pointer = Vector2.ZERO
var drag_from = Vector2.ZERO
var best = 0
var over = false

var camera = Camera3D.new()
# The layout is drawn for 720x1280; "extra" is what this screen has beyond that
var view_size = Vector2(720, 1280)
var extra = Vector2.ZERO
var safe_top = 0.0
var hud_top = []
var hud_bottom = []
var stage = Node3D.new()
var box = BoxMesh.new()
var quad = PlaneMesh.new()
var tile_materials = {}
var logo_texture
var glyph_textures = {}
var button_textures = []
var background = ShaderMaterial.new()
var hud
var energy_fill
var ability_icons = []
var materials = {}
var score_label
var sticker
var sticker_parts = []
var sticker_tween
var cheer_node
var shown_score = 0
var best_label
var energy_label
var buttons = []
var mode = -1
var sound_on = true
var music_on = true
var motion_on = true
var music = AudioStreamPlayer.new()
var tones = {}
var music_task = 0
var menu = CanvasLayer.new()
var meta = ConfigFile.new()
var gloss_cache = {}
var account = ""
const META = "user://meta.cfg"
var screen = ""
var start_best = 0
var level = -1
var arabic = true
var font
const ARABIC = {
	"TOTAL": "المجموع",
	"THEME OCEAN": "المحيط", "THEME SUNSET": "الغروب",
	"SKY NIGHT": "الليل", "SKY SEA": "البحر", "SKY FOREST": "الغابة", "SKY DUSK": "المغيب", "SKY LAVA": "البركان", "SKY SPACE": "الفضاء",
	"BOOST ENERGY": "طاقة كاملة", "BOOST MOVES": "+5 حركات", "BOOST HINT": "استخدمها من زر الإيقاف أثناء اللعب",
	"TAB CUBES": "مكعبات", "TAB SKIES": "خلفيات", "TAB BOOSTS": "أدوات",
	"STARS": "النجوم", "DAY": "اليوم",
	"PIECES LEFT": "باقي قطع", "CHALLENGE DONE": "خلص دورك!", "SCORE SENT": "نتيجتك بتنبعت لصاحبك", "CHALLENGES": "التحديات",
	"THEME CLASSIC": "الكلاسيكي", "THEME CANDY": "الحلوى", "THEME NEON": "النيون", "THEME ROYAL": "الملكي",
	"USE": "استخدم", "IN USE": "مستخدم", "REVIVE": "أكمل اللعب", "COINS WORD": "عملة", "GOT IT": "يلا نلعب",
	"DRAG HINT": "اسحب القطعة إلى اللوحة", "CLEAR HINT": "املأ صفًا أو عمودًا ليختفي", "POWER HINT": "المسح يشحن طاقة القدرات",
	"GOALS": "المهام والإنجازات", "COINS": "رصيدك", "DAILY GIFT": "مكافأة اليوم", "PLACE 30": "ضع 30 قطعة اليوم", "CLEAR 10": "امسح 10 صفوف اليوم", "CLEAR 100": "امسح 100 صف", "SCORE 10000": "حقق 10000 نقطة", "FINISH 10": "أنهِ 10 مراحل",
	"PLAY NOW": "العب الآن", "CHALLENGE": "تحدي الأصدقاء", "FIND FRIENDS": "ابحث عن أصدقاء", "REWARDS": "المكافآت", "TASKS": "المهام", "LEADERS": "المتصدرين", "FRIENDS": "الأصدقاء", "SHOP": "المتجر", "AWARDS": "الإنجازات", "MAIN": "الرئيسية", "EVENTS": "الأحداث", "PROFILE": "ملفي", "GUEST": "ضيف - سجّل الدخول", "SOON": "قريبًا", "RECORDS": "سجلاتك", "HIGH SCORE": "أعلى نتيجة", "SIGN IN": "سجّل الدخول", "NEEDS ACCOUNT": "هذه الميزة تحتاج حسابًا", "GUEST PLAY": "تابع اللعب كضيف", "CHOOSE": "اختر النمط", "GOOGLE SOON": "غوغل (قريبًا)", "EMAIL SOON": "الإيميل (قريبًا)", "FACEBOOK SOON": "فيسبوك (قريبًا)",
	"CONTINUE": "إكمال اللعب", "SETTINGS": "الإعدادات",
	"PREV": "السابق", "NEXT": "التالي", "MY LEVEL": "مرحلتي",
	"BEST": "الأفضل", "BLAST BEST": "أفضل تفجير", "PRISM ENERGY": "طاقة المنشور",
	"NO MOVES - USE A POWER": "لا حركة متاحة، استخدم قدرة",
	"HAMMER": "مطرقة", "BOMB": "قنبلة", "LIGHTNING": "برق", "SHUFFLE": "تبديل", "RAINBOW": "قوس قزح",
	"COMBO": "كومبو", "NICE!": "جيد", "SUPER!": "ممتاز", "AWESOME!": "رائع", "AMAZING!": "مذهل", "UNREAL!": "أسطوري",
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
	env.background_color = Color("12154a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.4
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 0.65
	sun.shadow_enabled = false
	add_child(sun)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = BOARD_ZOOM
	var angle = deg_to_rad(90)
	camera.position = Vector3(4, 0, 5.38) + Vector3(0, sin(angle), cos(angle)) * 20
	camera.rotation_degrees.x = -90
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
	var title_label = label(hud, "VOKSELTRA", 24, 58, Color("ffc531"))
	score_label = label(hud, "", 92, 68)
	best_label = label(hud, "", 178, 28, Color("b9c2ff"))
	make_sticker()
	energy_bar = square(hud, Vector2(58, 1117), Vector2(604, 38), Color("1a1247"), 19)
	energy_fill = square(hud, Vector2(64, 1123), Vector2(26, 26), Color("2f8cff"), 13)
	energy_label = label(hud, "", 1119, 22)
	for i in ABILITIES.size():
		var icon = picture(hud, button_textures[i], Vector2(144 * i + 26, 1158), 92)
		ability_icons.append(icon)
		var b = label(hud, "", 1246, 18)
		b.position.x = 144 * i
		b.size = Vector2(144, 30)
		buttons.append(b)
	var pause_icon = picture(hud, svg(button_body("#8b5cf6", "#4f2bab", GLYPHS["PAUSE"]), 1.0), Vector2(28, 92), 84)
	for node in [title_label, score_label, best_label, pause_icon, sticker]:
		hud_top.append([node, node.position.y])
	for node in [energy_bar, energy_fill, energy_label] + ability_icons + buttons:
		hud_bottom.append([node, node.position.y])
	menu.layer = 2
	add_child(menu)
	background.set_shader_parameter("speed", 1.0 if motion_on else 0.0)
	add_child(music)
	# Built after the first screen is up, so the game opens sooner
	get_tree().create_timer(1.0).timeout.connect(prepare_music)
	meta.load(META)
	apply_theme()
	layout()
	get_viewport().size_changed.connect(on_resize)
	if not OS.has_feature("web"):
		account_ui = Account.new()
		account_ui.main = self
		add_child(account_ui)
	restart()
	show_screen("home")
	load_font()
	if not OS.has_feature("web"):
		loading_screen()
	if OS.has_feature("web"):
		JavaScriptBridge.eval(AuthJS.CODE, true)
		JavaScriptBridge.eval("window.bv && (bv.best = %d)" % best, true)
		var timer = Timer.new()
		timer.wait_time = 0.5
		timer.autostart = true
		timer.timeout.connect(check_account)
		add_child(timer)

# Fits the game to the whole screen, whatever its shape
func layout():
	view_size = get_viewport().get_visible_rect().size
	extra = view_size - Vector2(720, 1280)
	safe_top = 0.0
	if OS.has_feature("android"):
		var window = DisplayServer.window_get_size()
		if window.y > 0:
			safe_top = DisplayServer.get_display_safe_area().position.y * view_size.y / window.y
	# The board stays in the middle and keeps its size on wide screens
	camera.size = BOARD_ZOOM * view_size.x / 720.0
	hud.offset = extra / 2.0
	menu.offset = extra / 2.0
	var top_shift = top_offset()
	for item in hud_top:
		item[0].position.y = item[1] + top_shift
	for item in hud_bottom:
		item[0].position.y = item[1] + extra.y / 2.0

# How far the score and pause button move up, in hud coordinates
func top_offset():
	return -extra.y / 2.0 + safe_top + maxf(0.0, extra.y - safe_top) * 0.15

# Screen point of a piece slot
func slot_point(i):
	return Vector2(120 + 240 * i, SLOT_Y + extra.y * 0.25) + hud.offset

func on_resize():
	layout()
	refresh()
	if screen in ["home", "modes", "login", "goals", "shop", "map", "pause", "settings"]:
		show_screen(screen)

# Makes a background cover the whole screen
func fill_screen(node):
	node.set_meta("background", true)
	node.position = -menu.offset
	node.size = view_size

# Pins menu items to the top or bottom edge; the rest stay centred
func dock(which):
	var limits = {"home": [250, 860], "shop": [280, 1040], "map": [200, 1040], "pause": [100, 9999], "settings": [100, 9999]}
	if not limits.has(which):
		return
	for node in menu.get_children():
		if node.is_queued_for_deletion() or node.has_meta("background") or not node is Control:
			continue
		if node.position.y < limits[which][0]:
			node.position.y += safe_top - extra.y / 2.0
		elif node.position.y >= limits[which][1]:
			node.position.y += extra.y / 2.0

# Full-screen menus: "home", "pause", "over"; "" goes back to the board
# Same art and progress bar as the web version
func loading_screen():
	var layer = CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	var art = TextureRect.new()
	art.texture = load("res://loading.png")
	layer.add_child(art)
	# Scale the picture and its bar together until they cover the screen
	var zoom = maxf(view_size.x / 720.0, view_size.y / 1280.0)
	layer.scale = Vector2.ONE * zoom
	layer.offset = view_size / 2.0 - Vector2(360, 640) * zoom
	square(layer, Vector2(107, 1039), Vector2(508, 68), Color("121a45"), 34)
	var fill = square(layer, Vector2(113, 1045), Vector2(56, 56), Color("ffc531"), 28)
	var percent = label(layer, "0%", 1050, 34)
	var t = create_tween()
	t.tween_method(func(v):
		fill.size.x = maxf(56.0, 496.0 * v)
		percent.text = str(int(v * 100)) + "%", 0.0, 1.0, 1.0)
	t.tween_callback(layer.queue_free)

func show_screen(which):
	screen = which
	for n in menu.get_children():
		n.queue_free()
	if which == "":
		return
	var shade = ColorRect.new()
	shade.color = Color(0.07, 0.06, 0.22, 0.95)
	fill_screen(shade)
	menu.add_child(shade)
	if which == "tutorial":
		shade.color.a = 0.6
		tutorial_screen()
		return
	if which in ["home", "modes", "login", "goals", "shop"]:
		var art = TextureRect.new()
		art.texture = load("res://home.jpg")
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fill_screen(art)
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
	elif which == "shop":
		shop_screen()
	elif which == "account":
		account_ui.draw()
	elif which == "login":
		label(menu, "SIGN IN", 260, 72)
		label(menu, "NEEDS ACCOUNT", 390, 32, Color("8b95ad"))
		paint(button("GUEST PLAY", "PLAY", "#3fc49a", 900, show_screen.bind("home")), "#1f9d72")
	elif which == "settings":
		label(menu, "SETTINGS", 200, 72, Color("eef3ff"))
		toggle_buttons(450)
		button("HOME", "HOME", "#9b86f0", 900, show_screen.bind("home"))
		policy_links(1040)
	elif which == "map":
		map_screen()
	elif which == "pause":
		label(menu, "PAUSED", 200, 72, Color("eef3ff"))
		if duel == 0:
			var spot = 0
			for item in BOOSTS:
				if stock(item.id) > 0 and (item.id == "energy" or level >= 0):
					var use = tile("", item.icon, Rect2(70 + 300 * spot, 320, 280, 90), "#ffc531", use_boost.bind(item.id), 24, false, "#5a2fb0")
					use.text = say(item.name) + " x" + str(stock(item.id))
					spot += 1
		button("RESUME", "PLAY", "#3fc49a", 450, show_screen.bind(""))
		if duel == 0:
			button("RESTART" if level >= 0 else "NEW GAME", "AGAIN", "#d9a441", 570, new_game)
		toggle_buttons(720)
		button("HOME", "HOME", "#9b86f0", 1100, show_screen.bind("home"))
	elif which == "win":
		label(menu, say("LEVEL") + " " + str(level + 1) + " " + say("DONE!"), 190, 70, Color("eef3ff"))
		var got = meta.get_value("stars", str(level), 1)
		for n in 3:
			var star = picture(menu, glyph_textures["STAR"], Vector2(150 + 145 * n, 330 if n == 1 else 360), 130)
			if n >= got:
				star.modulate = Color(0.25, 0.25, 0.4)
			elif motion_on:
				star.scale = Vector2.ZERO
				var t = star.create_tween()
				t.tween_interval(0.25 * n)
				t.tween_property(star, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		label(menu, str(total_score), 540, 100)
		if earned > 0:
			label(menu, "+" + str(earned) + " " + say("COINS WORD"), 1040, 34, Color("ffc531"))
		label(menu, say("TOTAL"), 670, 30, Color("8b95ad"))
		if level + 1 < LEVEL_COUNT:
			button("NEXT LEVEL", "PLAY", "#3fc49a", 760, start_level.bind(level + 1))
		button("MAP", "HOME", "#9b86f0", 890, open_map)
		fanfare(523.0, [1.0, 1.25, 1.5, 2.0, 1.5, 2.0])
	elif duel > 0:
		label(menu, "CHALLENGE DONE", 180, 64, Color("ffc531"))
		picture(menu, glyph_textures["SWORDS"], Vector2(285, 320), 150)
		label(menu, str(logic.score), 520, 120)
		label(menu, "SCORE SENT", 690, 30, Color("b9c2ff"))
		button("CHALLENGES", "SWORDS", "#8b5cf6", 800, open_account.bind("challenges"))
		button("HOME", "HOME", "#9b86f0", 930, show_screen.bind("home"))
		fanfare(523.0, [1.0, 1.25, 1.5, 2.0])
	else:
		if OS.has_feature("web") and level < 0 and not blast_mode:
			JavaScriptBridge.eval("window.bv && bv.score && bv.score(%d)" % best, true)
		elif not OS.has_feature("web") and account_ui.signed():
			account_ui.sync()
		# Ask to send notifications once the player has finished a couple of games
		if OS.has_feature("android"):
			var games = meta.get_value("m", "games", 0) + 1
			meta.set_value("m", "games", games)
			meta.save(META)
			if games >= 2:
				OS.request_permission("android.permission.POST_NOTIFICATIONS")
		var title = "GAME OVER"
		if level >= 0:
			title = "OUT OF MOVES" if moves <= 0 else "NO MOVES"
		if level < 0:
			var step = 500 * logic.boost
			var gain = int((logic.score - paid) / step)
			if gain > 0:
				paid += gain * step
				add_coins(gain)
			label(menu, "+" + str(paid / step) + " " + say("COINS WORD"), 725, 30, Color("ffc531"))
		if not revived:
			var again = button("", "COIN", "#ffc531", 1060, revive)
			again.text = say("REVIVE") + "  " + str(REVIVE_COST) + " / " + str(coins())
			again.disabled = coins() < REVIVE_COST
			paint(again, "#c9780a")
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
	dock(which)

func square(parent, pos, size, color, radius = 12):
	var p = Panel.new()
	var look = StyleBoxFlat.new()
	look.bg_color = color
	look.set_corner_radius_all(radius)
	p.add_theme_stylebox_override("panel", look)
	p.position = pos
	p.size = size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func coins():
	return meta.get_value("m", "coins", 0)

func add_coins(amount):
	meta.set_value("m", "coins", coins() + amount)
	meta.save(META)

func apply_theme():
	var id = meta.get_value("shop", "theme", "classic")
	colors = []
	for theme in THEMES:
		if theme.id == id or colors.is_empty():
			colors = theme.colors.map(func(hex): return Color(hex))
	var sky = meta.get_value("shop", "sky", "night")
	for item in SKIES:
		if item.id == sky:
			background.set_shader_parameter("top_color", Color(item.colors[0]))
			background.set_shader_parameter("low_color", Color(item.colors[1]))

# Buys a look if needed, then wears it; "kind" is "theme" or "sky"
func pick_look(item, kind):
	var list = "owned" if kind == "theme" else "skies"
	var owned = meta.get_value("shop", list, ["classic" if kind == "theme" else "night"])
	if not item.id in owned:
		if coins() < item.price:
			return
		add_coins(-item.price)
		owned.append(item.id)
		meta.set_value("shop", list, owned)
		fanfare(523.0, [1.0, 1.25, 1.5, 2.0])
	meta.set_value("shop", kind, item.id)
	meta.save(META)
	apply_theme()
	refresh()
	show_screen("shop")

func stock(id):
	return meta.get_value("inv", id, 0)

func buy_boost(item):
	if coins() < item.price:
		return
	add_coins(-item.price)
	meta.set_value("inv", item.id, stock(item.id) + 1)
	meta.save(META)
	fanfare(523.0, [1.0, 1.5, 2.0])
	show_screen("shop")

func use_boost(id):
	if stock(id) < 1 or duel > 0:
		return
	if id == "energy":
		logic.energy = 100
	else:
		moves += 5
	meta.set_value("inv", id, stock(id) - 1)
	meta.save(META)
	fanfare(440.0, [1.0, 1.5, 2.0])
	show_screen("")
	save_game()
	refresh()

func open_shop_tab(i):
	shop_tab = i
	show_screen("shop")

func shop_screen():
	# Striped shop awning with a scalloped edge
	for k in range(-6, 14):
		var stripe = Color("ff4d6d") if k % 2 == 0 else Color("fff4f6")
		square(menu, Vector2(90 * k, 74), Vector2(90, 90), stripe, 45)
		square(menu, Vector2(90 * k, -200), Vector2(90, 319), stripe, 0)
	square(menu, Vector2(190, 36), Vector2(340, 100), Color("1a1247"), 30)
	label(menu, "SHOP", 40, 58, Color("ffc531"))
	square(menu, Vector2(245, 182), Vector2(230, 62), Color("1a1247"), 31)
	picture(menu, glyph_textures["COIN"], Vector2(258, 185), 56)
	var amount = label(menu, str(coins()), 184, 38, Color("ffc531"))
	amount.position.x = 30
	var tabs = ["TAB CUBES", "TAB SKIES", "TAB BOOSTS"]
	for i in 3:
		var on = i == shop_tab
		tile(tabs[i], "STAR", Rect2(20 + 230 * i, 262, 220, 76), "#ffe45c" if on else "#4a4790", open_shop_tab.bind(i), 26, false, "#c9780a" if on else "#232170").icon = null
	var items = [THEMES, SKIES, BOOSTS][shop_tab]
	for i in items.size():
		shop_card(items[i], Vector2(30 + 340 * (i % 2), 360 + 258 * int(i / 2)))
	if shop_tab == 2:
		label(menu, "BOOST HINT", 660, 28, Color("b9c2ff"))
	tile("HOME", "HOME", Rect2(200, 1160, 320, 90), "#8b5cf6", show_screen.bind("home"), 30, false)

# One product on the shelf: picture, name and price tag
func shop_card(item, at):
	square(menu, at, Vector2(320, 244), Color("2a2778"), 28)
	square(menu, at + Vector2(10, 10), Vector2(300, 112), Color("1a1247"), 20)
	var title = label(menu, item.name, at.y + 122, 28)
	title.position.x = at.x
	title.size.x = 320
	var rect = Rect2(at.x + 50, at.y + 162, 220, 74)
	if shop_tab == 2:
		picture(menu, glyph_textures[item.icon], at + Vector2(112, 18), 96)
		var count = label(menu, "x" + str(stock(item.id)), at.y + 76, 30, Color("ffc531"))
		count.position.x = at.x + 110
		count.size.x = 200
		var buy = tile("", "COIN", rect, "#ffc531", buy_boost.bind(item), 26, false, "#c9780a")
		buy.text = str(item.price)
		buy.disabled = coins() < item.price
		return
	var kind = "theme" if shop_tab == 0 else "sky"
	if shop_tab == 0:
		for k in 5:
			var spot = [Vector2(62, 24), Vector2(126, 24), Vector2(190, 24), Vector2(94, 70), Vector2(158, 70)][k]
			square(menu, at + spot + Vector2(0, 5), Vector2(60, 42), Color(item.colors[k]).darkened(0.4), 10)
			square(menu, at + spot, Vector2(60, 40), Color(item.colors[k]), 10)
	else:
		for k in 6:
			square(menu, at + Vector2(24, 18 + 16 * k), Vector2(272, 17), Color(item.colors[0]).lerp(Color(item.colors[1]), k / 5.0), 3)
		for k in 7:
			square(menu, at + Vector2(44 + 37 * k, 30 + (k * 29) % 60), Vector2(6, 6), Color(1, 1, 1, 0.8), 3)
	var owned = meta.get_value("shop", "owned" if kind == "theme" else "skies", ["classic" if kind == "theme" else "night"])
	var mine = item.id in owned
	var used = meta.get_value("shop", kind, "classic" if kind == "theme" else "night") == item.id
	var b = tile("", "COIN", rect, "#2ed9a3" if mine else "#ffc531", pick_look.bind(item, kind), 26, false, "#1f9d72" if mine else "#c9780a")
	b.text = say("IN USE") if used else (say("USE") if mine else str(item.price))
	if mine:
		b.icon = null
	b.disabled = used or (not mine and coins() < item.price)

# Spend coins to carry on a lost game, once per game
func revive():
	if revived or coins() < REVIVE_COST:
		return
	add_coins(-REVIVE_COST)
	revived = true
	over = false
	logic.energy = 100
	if level >= 0:
		moves = maxi(moves, 0) + 5
	show_screen("")
	save_game()
	refresh()

# Challenges picked on the account page, and prizes for the ones won
func take_news(news):
	for id in news.get("won", []):
		var key = "duel_%d" % int(id)
		if not meta.has_section_key("claimed", key):
			meta.set_value("claimed", key, true)
			add_coins(DUEL_PRIZE)
			fanfare(523.0, [1.0, 1.25, 1.5, 2.0])
	var play = news.get("play")
	if play != null:
		start_duel(int(play.id), int(play.seed))

func start_duel(id, seed_value):
	level = -1
	blast_mode = false
	duel = id
	duel_seed = seed_value
	# This account already played it: send the score again, over an empty board
	if meta.has_section_key("duel", duel_key()):
		var done = meta.get_value("duel", duel_key())
		send_duel(id, done)
		logic.reset()
		logic.score = done
		pieces = [null, null, null]
		moves = 0
		over = true
		drag = -1
		mode = -1
		screen = "over"
		refresh()
		show_screen("over")
		return
	if FileAccess.file_exists(save_path()) and continue_game(save_path()):
		return
	restart()
	show_screen("")
	maybe_tutorial()

# Two accounts on one phone must never share a challenge game
func owner_key():
	return account.md5_text().left(8)

func duel_key():
	return "%s_%d_%d" % [owner_key(), duel, duel_seed]

# The same seed and turn always give the same three pieces
func duel_pieces():
	var rng = RandomNumberGenerator.new()
	rng.seed = duel_seed * 1000 + duel_turn
	# Five sets warm up, five are mixed, the last five decide it
	var stage = duel_stage()
	var has_big = false
	var out = []
	for i in 3:
		var shape = logic.EASY[rng.randi_range(0, logic.EASY.size() - 1)]
		if stage == 1 and rng.randf() < 0.35:
			shape = rng.randi_range(14, 19)
		elif stage == 2:
			# Any shape, with the 3x3 square kept rare
			if rng.randf() < 0.05:
				shape = 8
			else:
				shape = rng.randi_range(0, logic.SHAPES.size() - 2)
				if shape >= 8:
					shape += 1
		# At most one big piece in a set
		if shape in [5, 6, 8, 9]:
			if has_big:
				shape = logic.EASY[rng.randi_range(0, logic.EASY.size() - 1)]
			has_big = true
		out.append({"shape": shape, "color": rng.randi_range(0, 4)})
	return out

func duel_stage():
	return clampi(floori(duel_turn / 5.0), 0, 2)

func send_duel(id, score):
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bv && bv.finish && bv.finish(%d, %d)" % [id, score], true)
	else:
		account_ui.finish(id, score)

func maybe_tutorial():
	if not meta.get_value("m", "tutorial", false):
		tutorial_step = 0
		show_screen("tutorial")

func next_tutorial():
	tutorial_step += 1
	if tutorial_step < 3:
		show_screen("tutorial")
		return
	meta.set_value("m", "tutorial", true)
	meta.save(META)
	show_screen("")

# Three short pictures shown before the very first game
func tutorial_screen():
	square(menu, Vector2(40, 300), Vector2(640, 660), Color("232170"), 36)
	var texts = ["DRAG HINT", "CLEAR HINT", "POWER HINT"]
	label(menu, texts[tutorial_step], 360, 36, Color("ffc531"))
	if tutorial_step == 0:
		for x in 5:
			square(menu, Vector2(160 + 82 * x, 490), Vector2(74, 74), Color("1a1247"))
		var piece = Control.new()
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu.add_child(piece)
		for x in 3:
			square(piece, Vector2(242 + 82 * x, 660), Vector2(74, 74), colors[3])
		var t = piece.create_tween().set_loops()
		t.tween_property(piece, "position:y", -170.0, 0.9).set_trans(Tween.TRANS_SINE)
		t.tween_interval(0.5)
		t.tween_property(piece, "position:y", 0.0, 0.01)
		t.tween_interval(0.4)
	elif tutorial_step == 1:
		for x in 8:
			square(menu, Vector2(78 + 72 * x, 560), Vector2(64, 64), Color("1a1247"))
			var cube_face = square(menu, Vector2(78 + 72 * x, 560), Vector2(64, 64), colors[x % 5])
			var t = cube_face.create_tween().set_loops()
			t.tween_interval(0.08 * x)
			t.tween_property(cube_face, "modulate:a", 0.0, 0.25)
			t.tween_interval(1.2 - 0.08 * x)
			t.tween_property(cube_face, "modulate:a", 1.0, 0.01)
	else:
		for i in ABILITIES.size():
			picture(menu, button_textures[i], Vector2(80 + 115 * i, 540), 105)
	var b = button("GOT IT" if tutorial_step == 2 else "NEXT", "PLAY", "#2ed9a3", 820, next_tutorial)
	paint(b, "#1f9d72")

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
	apply_style(b, Color("2b2a86"), Color(color))
	b.add_theme_constant_override("outline_size", 6)
	b.add_theme_color_override("font_outline_color", Color("1a1247"))
	menu.add_child(b)
	b.button_down.connect(bounce.bind(b, 0.94))
	b.button_up.connect(bounce.bind(b, 1.0))
	b.pressed.connect(action)
	return b

# Privacy policy and terms open in the browser
func policy_links(y):
	tile("سياسة الخصوصية" if arabic else "Privacy Policy", "USER", Rect2(40, y, 310, 76), "#b18cff", OS.shell_open.bind(SITE + "/privacy"), 24, false, "#262352")
	tile("شروط الاستخدام" if arabic else "Terms of Use", "USER", Rect2(370, y, 310, 76), "#b18cff", OS.shell_open.bind(SITE + "/terms"), 24, false, "#262352")

func toggle_buttons(y):
	button(say("SOUND") + ": " + say("ON" if sound_on else "OFF"), "SOUND", "#4cc9f0" if sound_on else "#4a5266", y, press_toggle.bind(0))
	button(say("MUSIC") + ": " + say("ON" if music_on else "OFF"), "MUSIC", "#e0607e" if music_on else "#4a5266", y + 120, press_toggle.bind(1))
	button(say("MOTION") + ": " + say("ON" if motion_on else "OFF"), "MOTION", "#d9a441" if motion_on else "#4a5266", y + 240, press_toggle.bind(2))

# ---- textures, stickers and effects
func svg(body, zoom):
	var image = Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">' + body + '</svg>', zoom)
	return ImageTexture.create_from_image(image)

func button_body(color, lip, glyph):
	return '<rect x="4" y="4" width="120" height="120" rx="32" fill="%s" stroke="#1a1247" stroke-width="6"/><rect x="10" y="10" width="108" height="98" rx="26" fill="%s"/><g transform="translate(18 16) scale(0.72)">%s</g>' % [lip, color, glyph]

func make_textures():
	logo_texture = svg(LOGO, 2.0)
	for key in GLYPHS:
		glyph_textures[key] = svg(GLYPHS[key], 0.5)
	for i in ABILITIES.size():
		button_textures.append(svg(button_body(BUTTON_COLORS[i][0], BUTTON_COLORS[i][1], GLYPHS[ABILITIES[i].name]), 1.0))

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

# A star that glows and beats beside the score
func make_sticker():
	sticker = Control.new()
	sticker.position = Vector2(440, 90)
	sticker.size = Vector2(84, 84)
	sticker.pivot_offset = Vector2(42, 42)
	sticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(sticker)
	var halo = picture(sticker, svg(HALO, 1.0), Vector2(-20, -20), 124)
	var star = picture(sticker, svg(SPARKY, 1.0), Vector2.ZERO, 84)
	sticker_parts = [halo, star]
	beat_sticker()

# Restarted when the motion setting changes
func beat_sticker():
	for t in sticker_parts[0].get_meta("tweens", []):
		t.kill()
	var halo = sticker_parts[0]
	var star = sticker_parts[1]
	halo.scale = Vector2.ONE
	halo.modulate.a = 0.8
	star.scale = Vector2.ONE
	star.rotation = 0.0
	if not motion_on:
		halo.set_meta("tweens", [])
		return
	var glow = halo.create_tween().set_loops()
	glow.tween_property(halo, "scale", Vector2.ONE * 1.18, 0.6).set_trans(Tween.TRANS_SINE)
	glow.parallel().tween_property(halo, "modulate:a", 1.0, 0.6)
	glow.tween_property(halo, "scale", Vector2.ONE * 0.85, 0.6).set_trans(Tween.TRANS_SINE)
	glow.parallel().tween_property(halo, "modulate:a", 0.45, 0.6)
	# A double beat, like a heart
	var beat = star.create_tween().set_loops()
	for size in [1.14, 1.0, 1.1, 1.0]:
		beat.tween_property(star, "scale", Vector2.ONE * size, 0.13).set_trans(Tween.TRANS_SINE)
	beat.tween_interval(0.68)
	halo.set_meta("tweens", [glow, beat])

# The number and the star are centred as one group; the star jumps when it grows
func move_sticker(value):
	var wide = 40.0 * str(value).length()
	if font != null:
		wide = font.get_string_size(str(value), HORIZONTAL_ALIGNMENT_LEFT, -1, 68).x
	# 94 is the star plus the gap before it
	score_label.position.x = -47.0
	sticker.position.x = 313.0 + wide / 2.0 + 10.0
	sticker.position.y = score_label.position.y + score_label.get_minimum_size().y / 2.0 - 42.0
	if motion_on and value > shown_score:
		if sticker_tween != null:
			sticker_tween.kill()
		sticker.scale = Vector2.ONE * 1.5
		sticker.rotation = -0.5
		sticker_tween = sticker.create_tween().set_parallel()
		sticker_tween.tween_property(sticker, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		sticker_tween.tween_property(sticker, "rotation", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	shown_score = value

# Sun rays behind the cheer word
func rays_svg(color):
	var body = ""
	for i in 14:
		var from = TAU * i / 14.0
		var to = from + TAU / 30.0
		body += '<path d="M64 64L%.1f %.1fL%.1f %.1fZ" fill="%s" opacity="0.75"/>' % [64 + 64 * cos(from), 64 + 64 * sin(from), 64 + 64 * cos(to), 64 + 64 * sin(to), color]
	return body + '<circle cx="64" cy="64" r="26" fill="%s" opacity="0.6"/>' % color

# Big outlined text for the cheer
func shout(parent, value, y, size, color):
	var l = label(parent, value, y, size, color)
	l.add_theme_constant_override("outline_size", 22)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_y", 10)
	return l

# The big hit: rays, a word, the points counting up and flying stars.
# "power" runs from 0 to 4; the stronger the clear, the bigger the show
func cheer(word, gained, power, combo):
	if not motion_on:
		return
	if is_instance_valid(cheer_node):
		cheer_node.queue_free()
	var tints = ["#4cc9f0", "#2ed9a3", "#ffc531", "#ff8a1f", "#ff4d9d"]
	var tint = Color(tints[power])
	var holder = Control.new()
	holder.position = Vector2(0, 340)
	holder.size = Vector2(720, 400)
	holder.pivot_offset = Vector2(360, 200)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(holder)
	cheer_node = holder
	# A flash over the whole screen for the strong hits
	if power >= 2:
		var flash = ColorRect.new()
		flash.color = Color(tint, 0.45)
		flash.position = -hud.offset - holder.position
		flash.size = view_size
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(flash)
		flash.create_tween().tween_property(flash, "color:a", 0.0, 0.35)
	var span = 520.0 + 55.0 * power
	var rays = picture(holder, svg(rays_svg(tints[power]), 3.0), Vector2(360 - span / 2.0, 200 - span / 2.0), span)
	rays.scale = Vector2.ZERO
	var spin = rays.create_tween().set_parallel()
	spin.tween_property(rays, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	spin.tween_property(rays, "rotation", 1.2, 1.5)
	var title = shout(holder, word, 70, 80 + 9 * power, tint.lightened(0.25))
	title.pivot_offset = Vector2(360, 60)
	title.rotation = -0.3
	title.scale = Vector2.ONE * 2.6
	var slam = title.create_tween().set_parallel()
	slam.tween_property(title, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	slam.tween_property(title, "rotation", -0.06, 0.28)
	var points = shout(holder, "+0", 190, 92 + 10 * power, Color("ffe45c"))
	points.pivot_offset = Vector2(360, 65)
	var count = points.create_tween()
	count.tween_method(func(v): points.text = "+" + str(int(v)), 0.0, float(gained), 0.45)
	count.tween_property(points, "scale", Vector2.ONE * 1.3, 0.1)
	count.tween_property(points, "scale", Vector2.ONE, 0.18)
	if combo > 1:
		shout(holder, say("COMBO") + " x" + str(combo), 320, 46, Color.WHITE)
	var stars = 6 + 3 * power
	for i in stars:
		var s = randf_range(34.0, 70.0)
		var star = picture(holder, glyph_textures["STAR"], Vector2(360, 200) - Vector2(s, s) / 2.0, s)
		var away = Vector2.from_angle(TAU * i / stars + randf_range(-0.3, 0.3)) * randf_range(240.0, 370.0)
		var fly = star.create_tween().set_parallel()
		fly.tween_property(star, "position", star.position + away, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		fly.tween_property(star, "rotation", randf_range(-5.0, 5.0), 0.7)
		fly.tween_property(star, "modulate:a", 0.0, 0.7).set_ease(Tween.EASE_IN)
	var out = holder.create_tween()
	out.tween_interval(1.0)
	out.tween_property(holder, "position:y", 260.0, 0.3)
	out.parallel().tween_property(holder, "modulate:a", 0.0, 0.3)
	out.tween_callback(holder.queue_free)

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

# Every play starts from zero; only the best score is kept
func play_classic():
	play_endless(false)

func play_blast():
	play_endless(true)

func play_endless(blast):
	duel = 0
	level = -1
	blast_mode = blast
	restart()
	show_screen("")
	maybe_tutorial()

func start_level(i):
	duel = 0
	level = i
	blast_mode = false
	restart()
	show_screen("")
	maybe_tutorial()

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
		var lines = 4 + mini(i, 4) + int(14 * d) + extra
		return {"moves": int(lines * (3.8 - 0.4 * d)) + 8, "lines": lines}
	if kind == 1:
		var score = 1500 + int(7500 * d) + 250 * extra
		return {"moves": int(score / (60.0 + 8.0 * d)) + 9, "score": score}
	var count = 4 + int(4 * d) + extra
	var cells = []
	for k in 64:
		cells.append(Vector2i(k % 8, int(k / 8)))
	# Pick the cells, never more than 3 in one row or column
	var chosen = []
	var rows = [0, 0, 0, 0, 0, 0, 0, 0]
	var cols = [0, 0, 0, 0, 0, 0, 0, 0]
	while chosen.size() < count and not cells.is_empty():
		var c = cells.pop_at(rng.randi_range(0, cells.size() - 1))
		if rows[c.y] < 3 and cols[c.x] < 3:
			rows[c.y] += 1
			cols[c.x] += 1
			chosen.append(c)
	var out = {"moves": 26 + int(count * 3.4) + 6 * boss}
	if kind == 2:
		out["ice"] = chosen
		out["moves"] += 10
	elif kind == 3:
		out["crystals"] = chosen
	else:
		var half = int(chosen.size() / 2)
		out["ice"] = chosen.slice(0, half)
		out["crystals"] = chosen.slice(half)
		out["moves"] += 18
	return out

func map_screen():
	label(menu, "ADVENTURE", 70, 64, Color("ffc531"))
	var first = map_page * 10
	var won = 0
	for k in 10:
		won += stars_of(first + k)
	label(menu, str(first + 1) + " - " + str(first + 10) + "  |  " + say("STARS") + " " + str(won) + "/30", 165, 30, Color("b9c2ff"))
	var spots = []
	for k in 10:
		spots.append(Vector2(360 + 230 * sin(k * 0.9 + map_page), 970 - 78 * k))
	# Dotted road between the stops
	for k in 9:
		for step in [0.3, 0.5, 0.7]:
			var dot = spots[k].lerp(spots[k + 1], step)
			square(menu, dot - Vector2(7, 7), Vector2(14, 14), Color("ffc531") if first + k < unlocked else Color("4a4790"), 7)
	for k in 10:
		var i = first + k
		var boss = k == 9
		var size = Vector2(150, 80) if boss else Vector2(100, 68)
		var fill = "#1f9d72" if i < unlocked else ("#e8920c" if i == unlocked else "#34325f")
		var edge = "#2ed9a3" if i < unlocked else ("#ffe45c" if i == unlocked else "#4a4790")
		if boss and i >= unlocked:
			fill = "#c02a50" if i == unlocked else "#5a2444"
			edge = "#ff4d6d"
		var b = tile(str(i + 1), "SWORDS", Rect2(spots[k] - size / 2.0, size), edge, start_level.bind(i), 26, false, fill)
		if not boss:
			b.icon = null
		b.disabled = i > unlocked
		if i < unlocked:
			for n in stars_of(i):
				picture(menu, glyph_textures["STAR"], spots[k] + Vector2(-40 + 27 * n, size.y / 2.0 - 14), 28)
	page_button("PREV", 60, 1050, -1)
	page_button("NEXT", 370, 1050, 1)
	page_button("-100", 30, 1160, -100)
	var mine = button("MY LEVEL", "PLAY", "#ffc531", 1160, open_map)
	mine.icon = null
	mine.position.x = 250
	mine.size = Vector2(220, 90)
	page_button("+100", 490, 1160, 100)
	var home = button("", "HOME", "#9b86f0", 24, show_screen.bind("home"))
	home.position.x = 16
	home.size = Vector2(90, 80)

# Levels finished before stars existed count as one star
func stars_of(i):
	if i >= unlocked:
		return 0
	return meta.get_value("stars", str(i), 1)

# More moves to spare means more stars
func save_stars():
	var spare = float(moves) / float(current_level.moves)
	var got = 3 if spare >= 0.35 else (2 if spare >= 0.15 else 1)
	if got >= meta.get_value("stars", str(level), 0):
		meta.set_value("stars", str(level), got)
		meta.save(META)

func open_map():
	map_page = int(mini(unlocked, LEVEL_COUNT - 1) / 10)
	show_screen("map")

func turn_page(step):
	map_page = clampi(map_page + step, 0, int((LEVEL_COUNT - 1) / 10))
	show_screen("map")

# "step" counts pages; the hundred buttons jump by 100 levels
func page_button(value, x, y, step):
	var pages = step if absi(step) == 1 else int(step / 10)
	var b = button(value, "PLAY", "#4cc9f0", y, turn_page.bind(pages))
	b.icon = null
	b.position.x = x
	b.size = Vector2(290 if absi(step) == 1 else 200, 90)

func current_best():
	return best_blast if blast_mode else best

# Each mode keeps its own game in progress
func save_path():
	if duel > 0:
		return "user://duel_%s.save" % duel_key()
	if level >= 0:
		return "user://game_level.save"
	return "user://game_blast.save" if blast_mode else "user://game.save"

func last_path():
	return meta.get_value("m", "last", "user://game.save")

# The game in progress is written after every move
func save_game():
	if over or (level >= 0 and goal_met()):
		DirAccess.remove_absolute(save_path())
		return
	var state = {}
	for key in LOGIC_FIELDS:
		state[key] = logic.get(key)
	meta.set_value("m", "last", save_path())
	meta.save(META)
	var f = FileAccess.open(save_path(), FileAccess.WRITE)
	if f != null:
		f.store_var({"level": level, "blast": blast_mode, "moves": moves, "pieces": pieces, "start_best": start_best, "revived": revived, "paid": paid, "duel": duel, "duel_seed": duel_seed, "duel_turn": duel_turn, "owner": owner_key(), "x10": true, "logic": state})

func continue_game(path = ""):
	var f = FileAccess.open(last_path() if path == "" else path, FileAccess.READ)
	if f == null:
		return false
	var d = f.get_var()
	if not d is Dictionary:
		return false
	# A challenge saved by another account is not ours to continue
	if d.get("duel", 0) > 0 and d.get("owner", "") != owner_key():
		meta.set_value("m", "last", "user://game.save")
		show_screen("home")
		return false
	level = d.level
	blast_mode = d.blast
	duel = d.get("duel", 0)
	duel_seed = d.get("duel_seed", 0)
	restart()
	duel_turn = d.get("duel_turn", 0)
	for key in LOGIC_FIELDS:
		logic.set(key, d.logic[key])
	pieces = d.pieces
	moves = d.moves
	start_best = d.start_best
	revived = d.get("revived", false)
	paid = d.get("paid", 0)
	# Games saved before scores grew tenfold
	if not d.has("x10"):
		logic.score *= 10
		paid *= 10
	show_screen("")
	refresh()
	maybe_tutorial()
	return true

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
	if online:
		var me = tile("GUEST", "USER", Rect2(14, 16, 270, 70), "#7c5cc9", open_account, 19, false)
		if account != "":
			me.text = account.left(16)
	var purse = tile("", "COIN", Rect2(296 if online else 14, 18, 160, 66), "#ffc531", show_screen.bind("shop"), 22, false)
	purse.text = str(coins())
	if SHOW_SOON:
		tile("SOON", "STAR", Rect2(448, 22, 140, 58), "#4cc9f0", soon, 18, false)
	tile("", "GEAR", Rect2(624, 16, 82, 70), "#7c5cc9", show_screen.bind("settings"), 18, false)
	tile("REWARDS", "GIFT", Rect2(14, 130, 116, 104), "#e0607e", show_screen.bind("goals"))
	tile("TASKS", "CALENDAR", Rect2(14, 248, 116, 104), "#4cc9f0", show_screen.bind("goals"))
	if online:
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
	var saved = FileAccess.file_exists(last_path())
	var resume = tile("CONTINUE", "AGAIN", Rect2(190, 1004, 340, 76), "#3fc49a" if saved else "#4a5266", continue_game, 26, false)
	resume.disabled = not saved
	if online:
		tile("CHALLENGE", "SWORDS", Rect2(14, 1096, 340, 76), "#b18cff", open_account.bind("challenges"), 24, false, "#5a2fb0")
		tile("FIND FRIENDS", "FRIENDS", Rect2(366, 1096, 340, 76), "#6cc4ff", open_account.bind("search"), 24, false, "#1d55b8")
	var nav = [["SHOP", "SHOP", show_screen.bind("shop")], ["AWARDS", "TROPHY", show_screen.bind("goals")], ["MAIN", "HOME", show_screen.bind("home")], ["EVENTS", "STAR", soon], ["PROFILE", "USER", open_account]]
	if not SHOW_SOON:
		nav = [nav[0], nav[1], nav[2], nav[4]]
	if not online:
		nav = nav.filter(func(item): return item[0] != "PROFILE")
	var width = 720 / nav.size()
	for i in nav.size():
		var main = nav[i][0] == "MAIN"
		tile(nav[i][0], nav[i][1], Rect2(width * i + 2, 1186, width - 4, 92), "#ffe45c" if main else "#3a4280", nav[i][2], 18, true, "#c9780a" if main else "#141a3af0")

func open_account(view = "me"):
	if OS.has_feature("web"):
		if not JavaScriptBridge.eval("window.bv ? (bv.best = %d, bv.open('%s'), true) : false" % [best, view], true):
			JavaScriptBridge.eval(AuthJS.CODE, true)
			JavaScriptBridge.eval("window.bv && bv.open('%s')" % view, true)
	else:
		account_ui.open(view)

func check_account():
	var value = JavaScriptBridge.eval("window.bv ? bv.name() : ''", true)
	if value is String and value != account:
		account = value
		if screen == "home":
			show_screen("home")
	var news = JavaScriptBridge.eval("window.bv && bv.take ? bv.take() : ''", true)
	if news is String and news != "":
		take_news(JSON.parse_string(news))

# Tajawal is downloaded once per visit; font.ttf stays as the fallback
func load_font():
	if not online:
		return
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

# Flat button: one accent for main actions, one surface colour for the rest
const ACCENT = Color("6c4dff")
const SURFACE = Color("262352")

func gloss(color, edge, down = false):
	var main = color.to_html(false) in ["e8920c", "c9780a"]
	var key = str(main) + str(down)
	if not gloss_cache.has(key):
		var look = StyleBoxFlat.new()
		look.bg_color = ACCENT if main else SURFACE
		if down:
			look.bg_color = look.bg_color.darkened(0.2)
		look.set_corner_radius_all(24)
		look.set_content_margin_all(8)
		gloss_cache[key] = look
	return gloss_cache[key]

func apply_style(b, color, edge):
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(state, gloss(color, edge, state == "pressed"))

func bounce(b, to):
	b.pivot_offset = b.size / 2.0
	b.create_tween().tween_property(b, "scale", Vector2.ONE * to, 0.09).set_trans(Tween.TRANS_BACK)
	if to < 1.0:
		tone(620.0, 0.05, 1.5)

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

# Which day of the streak today's gift is
func streak_day():
	var now = Time.get_unix_time_from_datetime_dict(Time.get_datetime_dict_from_system())
	var yesterday = Time.get_date_string_from_unix_time(int(now) - 86400)
	var last = meta.get_value("claimed", "gift", "")
	var days = meta.get_value("m", "streak", 0)
	if last == Time.get_date_string_from_system():
		return maxi(days, 1)
	return days + 1 if last == yesterday else 1

func claim(id, reward):
	if id == "gift":
		meta.set_value("m", "streak", streak_day())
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
		["gift", "DAILY GIFT", 1, 1, 100 + 50 * mini(streak_day() - 1, 6), true],
		["pieces", "PLACE 30", meta.get_value("m", "pieces", 0) if fresh else 0, 30, 150, true],
		["lines", "CLEAR 10", meta.get_value("m", "lines", 0) if fresh else 0, 10, 150, true],
		["total", "CLEAR 100", meta.get_value("m", "total", 0), 100, 500, false],
		["score", "SCORE 10000", best, 10000, 300, false],
		["level", "FINISH 10", unlocked, 10, 500, false]]
	label(menu, "GOALS", 80, 48)
	label(menu, say("COINS") + ": " + str(meta.get_value("m", "coins", 0)), 170, 30, Color("f2d28a"))
	for i in rows.size():
		var r = rows[i]
		var taken = meta.get_value("claimed", r[0], "")
		var done = taken == today if r[5] else taken != ""
		var english = {"DAILY GIFT": "Daily gift", "PLACE 30": "Place 30 pieces today", "CLEAR 10": "Clear 10 lines today", "CLEAR 100": "Clear 100 lines", "SCORE 10000": "Score 10000 points", "FINISH 10": "Finish 10 levels"}
		var title = say(r[1]) if arabic else english[r[1]]
		if r[0] == "gift":
			title += " - " + say("DAY") + " " + str(streak_day())
		var text = title + "  " + str(mini(r[2], r[3])) + "/" + str(r[3]) + "  +" + str(r[4])
		var b = tile("", "TROPHY", Rect2(30, 240 + 130 * i, 660, 108), "#ffd83d", claim.bind(r[0], r[4]), 28, false)
		b.text = title + "  ✓" if done else text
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
	earned = 50 if level % 10 == 9 else 20
	add_coins(earned)
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("adventure", "unlocked", unlocked)
	cfg.set_value("adventure", "total", total_score)
	cfg.save(SETTINGS)

func new_game():
	DirAccess.remove_absolute(save_path())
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
	beat_sticker()
	update_music()
	refresh()
	show_screen(screen)

func prepare_music():
	music_task = WorkerThreadPool.add_task(func(): music_ready.call_deferred(make_music()))

func music_ready(wav):
	WorkerThreadPool.wait_for_task_completion(music_task)
	music.stream = wav
	update_music()

func update_music():
	if music.stream == null:
		return
	if not music_on:
		music.stop()
	elif not music.playing:
		music.play()

# A bright four-chord loop with drums, generated in code
func make_music():
	var rate = 22050
	var lead = [
		523, 0, 659, 784, 0, 659, 523, 0, 587, 0, 494, 587, 784, 0, 587, 0,
		523, 0, 659, 880, 0, 784, 659, 0, 698, 0, 523, 440, 523, 587, 659, 0]
	var bass = [131, 98, 110, 87]
	var length = int(rate * 0.21)
	var data = PackedByteArray()
	data.resize(length * lead.size() * 2)
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	for n in lead.size():
		var root = bass[int(n / 8)]
		for i in length:
			var t = float(i) / rate
			var left = 1.0 - float(i) / length
			var attack = minf(1.0, i / 200.0)
			var v = 0.0
			if lead[n] > 0:
				v += (sin(TAU * lead[n] * t) + 0.3 * sin(TAU * lead[n] * 2.0 * t)) * attack * left * left * 650.0
			v += sin(TAU * root * (2.0 if n % 2 == 1 else 1.0) * t) * attack * left * 750.0
			if n % 4 == 0 and t < 0.13:
				v += sin(TAU * (120.0 * t - 320.0 * t * t)) * (1.0 - t / 0.13) * 2100.0
			if n % 4 == 2 and t < 0.1:
				v += rng.randf_range(-1.0, 1.0) * (1.0 - t / 0.1) * 750.0
			if n % 2 == 1 and t < 0.03:
				v += rng.randf_range(-1.0, 1.0) * (1.0 - t / 0.03) * 450.0
			data.encode_s16((n * length + i) * 2, clampi(int(v), -32000, 32000))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = length * lead.size()
	return wav

func fanfare(base, notes):
	for i in notes.size():
		tone(base * notes[i], 0.16, 1.0, i * 0.08)

func vibrate(ms):
	if motion_on:
		Input.vibrate_handheld(ms)

func check_over():
	if duel > 0:
		over = moves <= 0 or not any_piece_fits()
		if over:
			meta.set_value("duel", duel_key(), logic.score)
			meta.save(META)
			send_duel(duel, logic.score)
		return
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
			burst(cell, colors[removed[cell]])
		shake(0.14)
		if mode == LIGHTNING:
			tone(1800.0, 0.35, 0.15, 0.0, 0.3)
		else:
			tone(220.0, 0.5, 0.3, 0.0, 0.7)
		confetti(30)
	mode = -1
	check_over()
	save_game()

func press_ability(i):
	if duel > 0:
		return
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
	for c in logic.cells(shape_id):
		popping[at + c] = true
	var count = 0
	var cleared = logic.last_lines > 0
	for cell in filled:
		if logic.grid[cell.y][cell.x] == -1:
			count += 1
			burst(cell, colors[filled[cell]])
	if logic.last_blasts > 0:
		tone(160.0, 0.6, 0.3, 0.0, 0.8)
	if cleared:
		var lines_word = ["NICE!", "SUPER!", "AWESOME!", "AMAZING!", "UNREAL!"]
		var level = clampi(logic.combo - 1, 0, 4)
		if count > 8:
			level = mini(level + 1, 4)
		# The tune climbs with every clear in a row
		fanfare(523.0 * pow(1.12, mini(logic.combo - 1, 8)), [1.0, 1.25, 1.5, 2.0])
		var word = say(lines_word[level])
		cheer(word, logic.score - before, level, logic.combo)
		if level >= 2:
			tone(110.0, 0.45, 0.4, 0.0, 0.35)
		shake(0.07 + 0.04 * level)
		tone(500.0, 0.28, 3.0, 0.0, 0.45)
		confetti(40 + 20 * level)
		vibrate(40 + 25 * level)
	else:
		tone(190.0, 0.09, 0.5, 0.0, 0.2)
		tone(520.0, 0.07, 1.4)
		float_text("+" + str(logic.score - before), Vector2(at) + extent(shape_id) / 2.0)
		vibrate(12)
	if level < 0 and duel == 0 and logic.score > current_best():
		if blast_mode:
			best_blast = logic.score
			var cfg = ConfigFile.new()
			cfg.load(SETTINGS)
			cfg.set_value("blast", "best", best_blast)
			cfg.save(SETTINGS)
		else:
			best = logic.score
			FileAccess.open(SAVE, FileAccess.WRITE).store_32(best)

const ENGLISH = {"COMBO": "Combo", "THEME OCEAN": "Ocean", "THEME SUNSET": "Sunset", "SKY NIGHT": "Night", "SKY SEA": "Sea", "SKY FOREST": "Forest", "SKY DUSK": "Dusk", "SKY LAVA": "Lava", "SKY SPACE": "Space", "BOOST ENERGY": "Full energy", "BOOST MOVES": "+5 moves", "BOOST HINT": "Use them from the pause button", "TAB CUBES": "Cubes", "TAB SKIES": "Skies", "TAB BOOSTS": "Boosts", "DAY": "day", "THEME CLASSIC": "Classic", "THEME CANDY": "Candy", "THEME NEON": "Neon", "THEME ROYAL": "Royal", "COINS WORD": "coins", "DRAG HINT": "Drag a piece onto the board", "CLEAR HINT": "Fill a row or column to clear it", "POWER HINT": "Clears charge your powers"}

func say(text):
	return ARABIC.get(text, text) if arabic else ENGLISH.get(text, text)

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
	l.add_theme_color_override("font_outline_color", Color("1a1247"))
	parent.add_child(l)
	return l

func restart():
	logic.reset()
	start_best = current_best()
	logic.boost = 3 if level < 0 and duel == 0 else 1
	revived = false
	paid = 0
	earned = 0
	if level >= 0:
		current_level = make_level(level)
		logic.load_level(current_level)
		moves = current_level.moves
	duel_turn = 0
	if duel > 0:
		moves = DUEL_PIECES
		pieces = duel_pieces()
	else:
		pieces = logic.classic_pieces() if level < 0 and not blast_mode else logic.new_pieces()
	add_bombs()
	over = false
	drag = -1
	mode = -1
	refresh()

func material(color):
	if not materials.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = color
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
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

func cube(pos, s, color, parent = null):
	var holder = Node3D.new()
	holder.position = pos
	(stage if parent == null else parent).add_child(holder)
	stone_face(holder, Vector3(0, 0.5 * s, 0), 0.94 * s, color)
	return holder

# A flat tile with a painted bevel, for the 2D look
func stone_face(parent, pos, size, color):
	if not tile_materials.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_texture = make_tile_texture(color)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		tile_materials[color] = m
	var node = MeshInstance3D.new()
	quad.size = Vector2.ONE
	node.mesh = quad
	node.material_override = tile_materials[color]
	node.scale = Vector3(size, 1.0, size)
	node.position = pos
	parent.add_child(node)
	return node

# A carved stone tile: chiselled bevels, grain and small pits, matte finish
func make_tile_texture(color):
	const N = 128
	const EDGE = 18.0
	const ROUND = 9.0
	var image = Image.create(N, N, false, Image.FORMAT_RGBA8)
	var rough = FastNoiseLite.new()
	rough.seed = 7
	rough.frequency = 0.035
	var grain = FastNoiseLite.new()
	grain.seed = 21
	grain.frequency = 0.22
	for y in N:
		for x in N:
			var at = Vector2(x + 0.5, y + 0.5)
			var near = Vector2(clampf(at.x, ROUND, N - ROUND), clampf(at.y, ROUND, N - ROUND))
			if at.distance_to(near) > ROUND:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var big = rough.get_noise_2d(x, y)
			var fine = grain.get_noise_2d(x, y)
			var sides = [at.y, at.x, N - at.x, N - at.y]
			var least = sides.min()
			var paint = color
			var shade = big * 0.22 + fine * 0.16
			# The noise makes the bevel line uneven, like a chipped edge
			if least < EDGE + big * 7.0:
				shade += [0.3, 0.14, -0.2, -0.38][sides.find(least)]
			if fine < -0.45:
				shade -= 0.18
			paint = paint.lightened(shade) if shade > 0.0 else paint.darkened(-shade)
			paint.a = color.a
			image.set_pixel(x, y, paint)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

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
	return to_world(drag_from + (pointer - drag_from) * DRAG_GAIN - Vector2(0, LIFT)) - Vector3(e.x, 0, e.y) / 2.0

# The cell under the piece, or else the nearest free spot close to it
func target_cell(shape_id):
	var p = drag_corner(shape_id)
	var at = Vector2(p.x, p.z)
	var best_cell = Vector2i(at.round())
	if logic.can_place(shape_id, best_cell):
		return best_cell
	var near = SNAP
	# Stay on the spot already shown, so lifting the finger does not lose it
	if ghost_cell != null and logic.can_place(shape_id, ghost_cell) and at.distance_to(Vector2(ghost_cell)) < SNAP:
		return ghost_cell
	var middle = best_cell
	for y in range(-1, 2):
		for x in range(-1, 2):
			var c = middle + Vector2i(x, y)
			var far = at.distance_to(Vector2(c))
			if far < near and logic.can_place(shape_id, c):
				near = far
				best_cell = c
	return best_cell

# Follows the finger; the landing shadow is rebuilt only when the cell changes
func move_drag():
	var p = pieces[drag]
	var corner = drag_corner(p.shape)
	var at = target_cell(p.shape)
	drag_node.position = corner
	# A magnet pull towards the spot it will land on
	if logic.can_place(p.shape, at):
		drag_node.position = corner.lerp(Vector3(at.x, corner.y, at.y), 0.5)
	if at == ghost_cell:
		return
	ghost_cell = at
	for n in ghost_node.get_children():
		n.queue_free()
	if logic.can_place(p.shape, at):
		for c in logic.cells(p.shape):
			block(ghost_node, Vector3(at.x + c.x + 0.5, 0.03, at.y + c.y + 0.5), Vector3(0.9, 0.06, 0.9), colors[p.color].lightened(0.5))
		show_full_lines(p.shape, at)

# Rows and columns that would be completed light up before the piece is dropped
func show_full_lines(shape_id, at):
	var mine = {}
	for c in logic.cells(shape_id):
		mine[at + c] = true
	var glow = Color(1.0, 0.86, 0.3, 0.45)
	var found = false
	for i in logic.SIZE:
		var row = true
		var col = true
		for k in logic.SIZE:
			if logic.grid[i][k] == -1 and not mine.has(Vector2i(k, i)):
				row = false
			if logic.grid[k][i] == -1 and not mine.has(Vector2i(i, k)):
				col = false
		if row:
			block(ghost_node, Vector3(4, 0.66, i + 0.5), Vector3(8.0, 0.06, 0.96), glow)
			found = true
		if col:
			block(ghost_node, Vector3(i + 0.5, 0.66, 4), Vector3(0.96, 0.06, 8.0), glow)
			found = true
	if found:
		tone(880.0, 0.05, 1.2)

func refresh():
	for n in stage.get_children():
		n.queue_free()
	block(stage, Vector3(4, -0.2, 4), Vector3(8.24, 0.2, 8.24), Color("1a1247"))
	for y in logic.SIZE:
		for x in logic.SIZE:
			block(stage, Vector3(x + 0.5, -0.1, y + 0.5), Vector3(0.94, 0.2, 0.94), Color("262366"))
			if logic.grid[y][x] != -1:
				var holder = cube(Vector3(x + 0.5, 0, y + 0.5), 1.0, colors[logic.grid[y][x]])
				if motion_on and popping.has(Vector2i(x, y)):
					holder.scale = Vector3(1.25, 0.5, 1.25)
					holder.create_tween().tween_property(holder, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if logic.bombs.has(Vector2i(x, y)):
					mark_bomb(holder, 1.0)
				if logic.ice.has(Vector2i(x, y)):
					var shell = block(holder, Vector3(0, 0.36, 0), Vector3(1.0, 0.76, 1.0), Color(0.82, 0.95, 1.0, 0.6))
				if logic.crystals.has(Vector2i(x, y)):
					var gem = block(holder, Vector3(0, 0.9, 0), Vector3.ONE * 0.34, Color("7df9ff"))
					gem.rotation_degrees = Vector3(0, 45, 0)
	popping.clear()
	for i in 3:
		var p = pieces[i]
		if p == null or i == drag:
			continue
		var e = extent(p.shape)
		var start = to_world(slot_point(i)) - Vector3(e.x, 0, e.y) * 0.25
		var list = logic.cells(p.shape)
		for k in list.size():
			var c = list[k]
			var holder = cube(start + Vector3(c.x + 0.5, 0, c.y + 0.5) * 0.5, 0.5, colors[p.color])
			if p.get("bomb", -1) == k:
				mark_bomb(holder, 0.5)
	drag_node = null
	if drag >= 0:
		var p = pieces[drag]
		ghost_node = Node3D.new()
		stage.add_child(ghost_node)
		ghost_cell = Vector2i(-99, -99)
		drag_node = Node3D.new()
		stage.add_child(drag_node)
		var list = logic.cells(p.shape)
		for k in list.size():
			var c = list[k]
			var holder = cube(Vector3(c.x + 0.5, 1.0, c.y + 0.5), 1.0, colors[p.color], drag_node)
			if p.get("bomb", -1) == k:
				mark_bomb(holder, 1.0)
		move_drag()
	var shown = logic.score
	if level >= 0:
		shown = total_score + (logic.score if level >= unlocked else 0)
	score_label.text = str(shown)
	move_sticker(shown)
	best_label.text = say("BLAST BEST" if blast_mode else "BEST") + " " + str(current_best())
	if level >= 0:
		best_label.text = say("LEVEL") + " " + str(level + 1) + " | " + say("MOVES") + " " + str(moves) + " | " + goal_text()
	energy_label.text = say("PRISM ENERGY") + " " + str(logic.energy) + "/100"
	energy_bar.visible = duel == 0
	energy_label.visible = duel == 0
	for n in ability_icons + buttons:
		n.visible = duel == 0
	if duel > 0:
		best_label.text = say("CHALLENGE") + " | " + say("PIECES LEFT") + " " + str(moves)
	energy_fill.visible = duel == 0 and logic.energy > 0
	energy_fill.size.x = maxf(26.0, 592.0 * logic.energy / 100.0)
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
			save_stars()
			show_screen("win")
		elif over:
			show_screen("over")

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED:
		if screen == "":
			# Put a piece still under the finger back in its slot
			drag = -1
			refresh()
			if screen == "":
				show_screen("pause")
		return
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if screen == "":
		show_screen("pause")
	elif screen == "home":
		get_tree().quit()
	elif screen != "tutorial":
		show_screen("home")

func _input(event):
	# Browsers only allow audio after the first touch
	if event is InputEventMouseButton and event.pressed:
		update_music()
	# While a menu is open, its buttons handle the touch
	if screen != "":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pointer = event.position
		# Same point measured in the 720x1280 layout
		var p = pointer - hud.offset
		if event.pressed:
			if p.y < 190 + top_offset() and p.x < 200:
				show_screen("pause")
				get_viewport().set_input_as_handled()
				return
			if p.y > 1156 + extra.y / 2.0:
				press_ability(clampi(int(p.x / 144.0), 0, 4))
			elif mode >= 0 and p.y < 880:
				use_ability()
			elif abs(p.y - (SLOT_Y + extra.y * 0.25)) < 110:
				var i = clampi(int(p.x / 240.0), 0, 2)
				if pieces[i] != null:
					drag = i
					drag_from = pointer
					mode = -1
		elif drag >= 0:
			drop()
		refresh()
	elif event is InputEventMouseMotion and drag >= 0:
		pointer = event.position
		move_drag()

func drop():
	var slot = drag
	var p = pieces[slot]
	var at = target_cell(p.shape)
	drag = -1
	if not logic.can_place(p.shape, at):
		return
	# Lines count double in the last stage of a challenge
	commit(p.shape, at, p.color, 2 if duel > 0 and duel_stage() == 2 else 1, p.get("bomb", -1))
	pieces[slot] = null
	moves -= 1
	count_move(logic.last_lines)
	if pieces.count(null) == 3:
		if duel > 0:
			duel_turn += 1
			pieces = duel_pieces()
			if duel_turn == 10:
				float_text("×2", Vector2(4, 4))
		else:
			pieces = logic.classic_pieces() if level < 0 and not blast_mode else logic.new_pieces()
		add_bombs()
	check_over()
	save_game()

func burst(cell, color):
	if not motion_on:
		return
	var from = Vector3(cell.x + 0.5, 0.4, cell.y + 0.5)
	var flash = block(self, from, Vector3.ONE * 0.9, color.lightened(0.6))
	var f = flash.create_tween()
	f.tween_property(flash, "scale", Vector3.ZERO, 0.22).set_ease(Tween.EASE_IN)
	f.tween_callback(flash.queue_free)
	for k in 5:
		var shard = block(self, from, Vector3.ONE * randf_range(0.18, 0.32), color.lightened(randf_range(0.0, 0.3)))
		var away = from + Vector3(randf_range(-1.4, 1.4), randf_range(1.0, 2.6), randf_range(-1.4, 1.4))
		var t = shard.create_tween().set_parallel()
		t.tween_property(shard, "position", away, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(shard, "rotation", Vector3(randf_range(-5, 5), randf_range(-5, 5), 0), 0.45)
		t.tween_property(shard, "scale", Vector3.ZERO, 0.45).set_ease(Tween.EASE_IN)
		t.chain().tween_callback(shard.queue_free)

# A short jolt of the camera; stronger for bigger clears
func shake(power):
	if not motion_on:
		return
	if shake_tween != null:
		shake_tween.kill()
	shake_tween = create_tween()
	for k in 5:
		var fade = power * (1.0 - k / 5.0)
		shake_tween.tween_property(camera, "h_offset", fade * (1 if k % 2 == 0 else -1), 0.04)
		shake_tween.parallel().tween_property(camera, "v_offset", fade * randf_range(-0.6, 0.6), 0.04)
	shake_tween.tween_property(camera, "h_offset", 0.0, 0.04)
	shake_tween.parallel().tween_property(camera, "v_offset", 0.0, 0.04)

# Points that rise from the spot where a piece landed
func float_text(text, cell):
	if not motion_on:
		return
	var at = camera.unproject_position(Vector3(cell.x, 0.8, cell.y)) - hud.offset
	var l = label(hud, text, at.y - 30, 40, Color("ffc531"))
	l.position.x = at.x - 360
	var t = l.create_tween().set_parallel()
	t.tween_property(l, "position:y", at.y - 130, 0.6)
	t.tween_property(l, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(l.queue_free)

# A short synth note; slide changes the pitch, noise adds crunch
func tone(freq, seconds, slide = 1.0, delay = 0.0, noise = 0.0):
	if not sound_on:
		return
	if delay > 0.0:
		get_tree().create_timer(delay).timeout.connect(tone.bind(freq, seconds, slide, 0.0, noise))
		return
	# Each sound is built once and reused, so memory does not grow while playing
	var key = [freq, seconds, slide, noise]
	if not tones.has(key):
		tones[key] = make_tone(freq, seconds, slide, noise)
	var wav = tones[key]
	var player = AudioStreamPlayer.new()
	player.stream = wav
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func make_tone(freq, seconds, slide, noise):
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
	return wav
