extends Node
# Native account screens for Android: same Firebase project and server as the web
const KEY = "AIzaSyCxWmMrae3-TznZW9VlQtOSsC6xiC1xSqA"
const API = "https://blockverse-server.zenoodayoub123.workers.dev"
const FILE = "user://account.cfg"
var main
var cfg = ConfigFile.new()
var view = "me"
var token = ""
var expires = 0.0
var pair = ""
var cache = {}
var turn = 0
var status
var list

func _ready():
	cfg.load(FILE)
	main.account = cfg.get_value("u", "name", "")
	if signed():
		sync()
	register_push()
	check_update()

# Sends this phone's notification token to the server
func register_push():
	if not OS.has_feature("android"):
		return
	var push = Engine.get_singleton("JavaClassWrapper").wrap("com.godot.game.Push")
	if push == null:
		return
	# Firebase prepares the token in the background
	for i in 20:
		var t = push.token()
		if t is String and t != "":
			if signed():
				await api("/device", {"token": t})
			else:
				await http(API + "/device/anon", {"token": t})
			return
		await get_tree().create_timer(1.0).timeout

func signed():
	return cfg.get_value("u", "refresh", "") != ""

func http(url, data = null, method = -1, auth = ""):
	var r = HTTPRequest.new()
	r.timeout = 15.0
	add_child(r)
	var head = ["Content-Type: application/json"]
	if auth != "":
		head.append("Authorization: Bearer " + auth)
	if method < 0:
		method = HTTPClient.METHOD_GET if data == null else HTTPClient.METHOD_POST
	if r.request(url, head, method, "" if data == null else JSON.stringify(data)) != OK:
		r.queue_free()
		return [0, null]
	var res = await r.request_completed
	r.queue_free()
	return [res[1], JSON.parse_string(res[3].get_string_from_utf8())]

func id_token():
	if token != "" and Time.get_unix_time_from_system() < expires:
		return token
	var res = await http("https://securetoken.googleapis.com/v1/token?key=" + KEY, {"grant_type": "refresh_token", "refresh_token": cfg.get_value("u", "refresh", "")})
	if res[0] != 200:
		return ""
	token = res[1].id_token
	expires = Time.get_unix_time_from_system() + 3000
	return token

func api(path, data = null, method = -1):
	var t = await id_token()
	if t == "":
		return null
	var res = await http(API + path, data, method, t)
	return res[1] if res[0] == 200 else null

func sync():
	return await api("/me", {"name": main.account, "best": main.best})

func say(text):
	if is_instance_valid(status):
		status.text = text

func open(v = "me"):
	view = v
	main.show_screen("account")

func field(hint, y, secret = false):
	var e = LineEdit.new()
	e.placeholder_text = hint
	e.secret = secret
	e.position = Vector2(100, y)
	e.size = Vector2(520, 80)
	e.add_theme_font_size_override("font_size", 30)
	main.use_font(e)
	main.menu.add_child(e)
	return e

func btn(text, y, action, primary = false):
	return main.tile(text, "USER", Rect2(100, y, 520, 82), "#fff", action, 30, false, "#c9780a" if primary else "#262352")

func draw():
	turn += 1
	var title = {"me": "حسابي", "friends": "الأصدقاء", "search": "البحث عن أصدقاء", "leaders": "المتصدرين", "challenges": "التحديات", "blocked": "المحظورين"}
	main.label(main.menu, title[view] if signed() else "تسجيل الدخول", 40, 52)
	status = main.label(main.menu, "", 1080, 26)
	btn("الرئيسية", 1150, main.show_screen.bind("home"))
	if not signed():
		login_page()
	elif view == "me":
		profile()
	else:
		social()

func login_page():
	btn("المتابعة بحساب Google", 150, google, true)
	var code = field("الكود من المتصفح", 250)
	btn("تأكيد الكود", 345, func(): claim(code.text.strip_edges()))
	var mail = field("الإيميل", 500)
	var pass_word = field("كلمة السر", 595, true)
	btn("دخول", 700, func(): email("signInWithPassword", mail.text, pass_word.text), true)
	btn("إنشاء حساب", 795, func(): email("signUp", mail.text, pass_word.text))
	btn("نسيت كلمة السر", 890, func(): reset(mail.text))
	# Shown before signing in: continuing means accepting these
	main.policy_links(990)

func google():
	pair = Crypto.new().generate_random_bytes(24).hex_encode()
	OS.shell_open(API + "/auth#" + pair)
	say("سجّل بالمتصفح، وبعدين اكتب الكود هون")

func claim(code):
	if pair == "":
		return say("اضغط زر Google أولاً")
	say("لحظة...")
	var res = await http(API + "/pair/claim", {"s": pair, "code": code})
	if res[0] != 200:
		return say("الكود غلط أو انتهى")
	cfg.set_value("u", "refresh", res[1].refresh)
	token = ""
	await entered(res[1].name, res[1].email)

func email(action, address, password):
	say("لحظة...")
	var res = await http("https://identitytoolkit.googleapis.com/v1/accounts:%s?key=%s" % [action, KEY], {"email": address.strip_edges(), "password": password, "returnSecureToken": true})
	if res[0] != 200:
		return say("ما زبطت: تأكد من الإيميل وكلمة السر (6 أحرف على الأقل)")
	cfg.set_value("u", "refresh", res[1].refreshToken)
	token = res[1].idToken
	expires = Time.get_unix_time_from_system() + 3000
	var name_now = str(res[1].get("displayName", ""))
	await entered(name_now, res[1].email)

func reset(address):
	var res = await http("https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=" + KEY, {"requestType": "PASSWORD_RESET", "email": address.strip_edges()})
	say("أرسلنا رابط على إيميلك" if res[0] == 200 else "اكتب إيميل صحيح")

func entered(name_now, address):
	main.account = (name_now if name_now != "" else address.get_slice("@", 0)).left(20)
	cfg.set_value("u", "name", main.account)
	cfg.set_value("u", "email", address)
	cfg.save(FILE)
	cache = {}
	await sync()
	register_push()
	open("me")

func leave():
	cfg.clear()
	cfg.save(FILE)
	token = ""
	cache = {}
	main.account = ""
	register_push()
	open("me")

func profile():
	main.square(main.menu, Vector2(290, 130), Vector2(140, 140), Color("6c4dff"), 70)
	main.label(main.menu, main.account.left(1), 160, 56)
	main.label(main.menu, main.account, 290, 40)
	main.label(main.menu, cfg.get_value("u", "email", ""), 350, 24, Color("b9c2ff"))
	var stats = [["أعلى سكور", main.best], ["المرحلة", main.unlocked + 1], ["العملات", main.coins()]]
	for i in 3:
		main.square(main.menu, Vector2(40 + 220 * i, 410), Vector2(200, 130), Color("262352"), 24)
		var value = main.label(main.menu, str(stats[i][1]), 425, 40)
		var caption = main.label(main.menu, stats[i][0], 485, 22, Color("b9c2ff"))
		for l in [value, caption]:
			l.position.x = 40 + 220 * i
			l.size.x = 200
	var rename = field("اسمك", 590)
	rename.text = main.account
	rename.max_length = 20
	btn("حفظ الاسم", 685, func(): save_name(rename.text.strip_edges()), true)
	btn("تسجيل خروج", 800, leave)
	var armed = [false]
	btn("حذف الحساب", 895, func(): remove_account(armed))
	btn("المحظورين", 990, open.bind("blocked"))

func save_name(value):
	if value == "":
		return
	main.account = value
	cfg.set_value("u", "name", value)
	cfg.save(FILE)
	say("لحظة...")
	if await sync() == null:
		say("تأكد من الإنترنت")
	else:
		open("me")

func remove_account(armed):
	if not armed[0]:
		armed[0] = true
		return say("اضغط مرة ثانية للتأكيد")
	say("لحظة...")
	if await api("/me", null, HTTPClient.METHOD_DELETE) == null:
		return say("ما زبطت، تأكد من الإنترنت")
	await http("https://identitytoolkit.googleapis.com/v1/accounts:delete?key=" + KEY, {"idToken": token})
	leave()

func social():
	var top = 140
	if view == "search":
		var q = field("أول حرفين من الاسم", 130)
		btn("بحث", 225, func(): search(q.text.strip_edges()), true)
		top = 330
	var scroll = ScrollContainer.new()
	scroll.position = Vector2(30, top)
	scroll.size = Vector2(660, 1060 - top)
	main.menu.add_child(scroll)
	list = VBoxContainer.new()
	list.custom_minimum_size.x = 660
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)
	if view != "search":
		load_view()

# Saved copy first, then the server's answer
func load_view():
	var v = view
	var mine = turn
	if cache.has(v):
		fill(cache[v])
	else:
		say("جاري التحميل...")
	var path = {"challenges": "/challenges", "blocked": "/blocks"}.get(v, "/friends")
	if v == "challenges":
		await flush()
	var data = await api(path)
	var me = await sync() if v == "leaders" else null
	if data == null or (v == "leaders" and me == null):
		if mine == turn:
			say("تأكد من الإنترنت")
		return
	if v == "leaders":
		data = data.filter(func(p): return p.state == "friend") + [me]
		data.sort_custom(func(a, b): return a.best > b.best)
	cache[v] = data
	if v == "challenges":
		main.take_news({"won": data.filter(func(c): return c.mine != null and c.theirs != null and c.mine > c.theirs).map(func(c): return c.id)})
	if mine == turn:
		say("")
		fill(data)

func search(q):
	if q.length() < 2:
		return say("اكتب حرفين على الأقل")
	var mine = turn
	say("جاري البحث...")
	var found = await api("/search?q=" + q.uri_encode())
	var friends = await api("/friends")
	if mine != turn:
		return
	if found == null or friends == null:
		return say("تأكد من الإنترنت")
	for p in found:
		for f in friends:
			if f.uid == p.uid:
				p.state = f.state
	say("" if found.size() > 0 else "ما لقينا حدا بهالاسم")
	fill(found)

func row(text):
	var box = HBoxContainer.new()
	var l = Label.new()
	l.text = text
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	l.add_theme_font_size_override("font_size", 28)
	main.use_font(l)
	box.add_child(l)
	list.add_child(box)
	return box

func small(box, text, action, width = 130):
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 70)
	b.add_theme_font_size_override("font_size", 24)
	main.use_font(b)
	main.apply_style(b, Color("262352"), Color.WHITE)
	b.pressed.connect(action)
	box.add_child(b)

func fill(data):
	for n in list.get_children():
		n.queue_free()
	if data.is_empty() and view != "search":
		row("ما في شي لسا")
	for item in data:
		if view == "challenges":
			var done = item.mine != null
			var text = item.name + ": دورك" if not done else "%s: %d - %s" % [item.name, item.mine, "بانتظاره" if item.theirs == null else str(int(item.theirs))]
			var line = row(text)
			if not done:
				small(line, "العب", func(): main.start_duel(int(item.id), int(item.seed)))
			small(line, "...", options.bind(item.uid, item.name), 80)
			continue
		if view == "blocked":
			small(row(item.name), "إلغاء الحظر", unblock.bind(item.uid), 200)
			continue
		var box = row("%s  (%d)" % [item.name, item.best])
		if view == "leaders":
			if item.get("state", "") == "friend":
				small(box, "...", options.bind(item.uid, item.name), 80)
			continue
		var state = item.get("state", "")
		if state == "friend":
			small(box, "تحدّي", func(): challenge(item.uid))
		if state == "received":
			small(box, "قبول", func(): friend("add", item, data))
		if state == "":
			small(box, "إضافة", func(): friend("add", item, data))
		else:
			small(box, "إلغاء" if state == "sent" else "حذف", func(): friend("remove", item, data))
		small(box, "...", options.bind(item.uid, item.name), 80)

# Report or block one player
func options(uid, player):
	for n in list.get_children():
		n.queue_free()
	say("")
	row(player)
	wide("إبلاغ: اسم مسيء", report.bind(uid, "name"))
	wide("إبلاغ: صورة مسيئة", report.bind(uid, "photo"))
	wide("إبلاغ: غش", report.bind(uid, "cheat"))
	var armed = [false]
	wide("حظر اللاعب", func(): block(uid, armed))
	wide("رجوع", open.bind(view))

func wide(text, action):
	var box = HBoxContainer.new()
	list.add_child(box)
	small(box, text, action, 660)

func report(uid, reason):
	var mine = turn
	say("لحظة...")
	var res = await api("/report", {"uid": uid, "reason": reason})
	if mine == turn:
		say("ما زبطت، تأكد من الإنترنت" if res == null else "وصلنا البلاغ، شكراً")

func block(uid, armed):
	if not armed[0]:
		armed[0] = true
		return say("اضغط مرة ثانية لتأكيد الحظر")
	var mine = turn
	say("لحظة...")
	var res = await api("/block", {"uid": uid})
	if res != null:
		cache = {}
	if mine != turn:
		return
	if res == null:
		say("ما زبطت، تأكد من الإنترنت")
	else:
		open(view)

func unblock(uid):
	var mine = turn
	say("لحظة...")
	var res = await api("/unblock", {"uid": uid})
	if res != null:
		cache = {}
	if mine != turn:
		return
	if res == null:
		say("ما زبطت، تأكد من الإنترنت")
	else:
		open("blocked")

# The button changes at once and is undone if the server refuses
func friend(action, item, data):
	var was = item.get("state", "")
	item.state = "" if action == "remove" else ("friend" if was == "received" else "sent")
	cache.erase("friends")
	var mine = turn
	fill(data)
	if await api("/friends/" + action, {"uid": item.uid}) == null:
		item.state = was
		if mine == turn:
			fill(data)
			say("ما زبطت، تأكد من الإنترنت")

func challenge(uid):
	say("لحظة...")
	var c = await api("/challenges", {"uid": uid})
	if c == null:
		say("ما زبطت")
	else:
		main.start_duel(int(c.id), int(c.seed))

func finish(id, score):
	main.meta.set_value("pending", str(id), score)
	main.meta.save(main.META)
	flush()

func flush():
	if not signed() or not main.meta.has_section("pending"):
		return
	for id in main.meta.get_section_keys("pending"):
		if await api("/challenges/score", {"id": int(id), "score": main.meta.get_value("pending", id)}) != null and main.meta.has_section_key("pending", id):
			main.meta.erase_section_key("pending", id)
			main.meta.save(main.META)

func number(v):
	var p = v.split(".")
	return int(p[0]) * 10000 + int(p[1]) * 100 + int(p[2]) if p.size() == 3 else 0

# Compares the installed version with the one in the latest APK release
func check_update():
	var repo = ProjectSettings.get_setting("application/config/repo", "")
	if repo == "":
		return
	var res = await http("https://api.github.com/repos/%s/releases/tags/apk-latest" % repo)
	if res[0] != 200:
		return
	var title = str(res[1].get("name", ""))
	var latest = title.get_slice(" ", title.get_slice_count(" ") - 1)
	if number(latest) <= number(ProjectSettings.get_setting("application/config/version", "")):
		return
	while main.screen != "home":
		await get_tree().create_timer(1.0).timeout
	var layer = CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var shade = ColorRect.new()
	shade.color = Color(0.08, 0.07, 0.18, 0.96)
	layer.offset = main.menu.offset
	shade.position = -layer.offset
	shade.size = main.view_size
	layer.add_child(shade)
	main.label(layer, "في تحديث جديد " + latest, 430, 44)
	var url = "https://github.com/%s/releases/download/apk-latest/vokseltra.apk" % repo
	big(layer, "تحديث الآن", 580, "6c4dff", func(): OS.shell_open(url))
	big(layer, "لاحقاً", 700, "262352", layer.queue_free)

func big(layer, text, y, color, action):
	var b = Button.new()
	b.text = text
	b.position = Vector2(150, y)
	b.size = Vector2(420, 90)
	b.add_theme_font_size_override("font_size", 32)
	main.use_font(b)
	var look = StyleBoxFlat.new()
	look.bg_color = Color(color)
	look.set_corner_radius_all(24)
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, look)
	b.pressed.connect(action)
	layer.add_child(b)
