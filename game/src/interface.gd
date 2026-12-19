extends "res://src/hud.gd"
const M = preload("res://src/mission.gd")
const SETTING_NAMES = [
	"渲染质量",
	"内部渲染比例",
	"全屏显示",
	"垂直同步",
	"视野角度",
	"鼠标灵敏度",
	"镜头晃动",
	"显示帧率",
	"总音量",
	"配乐",
	"音效",
	"无线电语音",
	"剧情字幕",
	"鼠标输入   /   F8"
]
const SETTING_KEYS = [
	"quality",
	"scale",
	"fs",
	"vsync",
	"fov",
	"sens",
	"motion",
	"fps",
	"master",
	"music",
	"fx",
	"voices",
	"sub",
	"compat"
]
const QUALITY = ["流畅   /   LOW", "精细   /   HIGH", "极致   /   ULTRA"]
const LEVEL = ["故事", "标准", "风暴"]
const ARCHIVES = ["潮水逆流", "声音的距离", "留一盏灯"]
var photographs = {}


func _draw():
	if app == null:
		return
	sync()
	match app.state:
		"menu":
			main_menu()
		"loading":
			loading()
		"level":
			level()
		"replace":
			confirm_restart()
		"play":
			if app.world.racing:
				trial_hud(app.world)
			else:
				hud(app.world)
		"time_result":
			split_result(app.world)
		"upgrade":
			upgrade()
		"pause":
			pause_screen()
		"guide":
			guide()
		"credits":
			credits()
		"settings":
			settings()
		"archive":
			archives()
		"photo":
			photo_controls()
		"down":
			result(false)
		"success":
			result(true)
	if app.state == "photo" and app.still and app.still.taking:
		return
	if app.note_time > 0.:
		rect(center.x - 226., 38., 452., 55., tint(BLACK, .91))
		write(app.screenshot_note, center.x, 75., 23, MILK, cn, 1)
	if app.config.fps:
		write("%d  FPS" % Engine.get_frames_per_second(), W - 28., 27., 17, TEAL, Fixed, 2, true)


func main_menu():
	poster(.293)
	var x = round(W * .066)
	var y = H * .5 - 194.
	var start = x
	localized_stamp(x + 2., y - 203., "PELAGIC   /   07", "")
	var mid = spaced("逆 潮", x, y - 131., 49, 5., MILK, cn_bold)
	stroke(mid + 17., y - 146., mid + 115., y - 146., ORANGE, 4.)
	spaced("UNDERTOW", x - 3., y, 154, 1.5, MILK, Display)
	var cursor = y + 108.
	var buttons0 = []
	if not app.savepoint.is_empty():
		buttons0.append(["continue", "继续任务", "CONTINUE"])
	buttons0.append_array(
		[
			["campaign", "开始战役", "CAMPAIGN"],
			["arena", "无尽潮汐", "ENDLESS"],
			["track", "极光夜航", "NIGHT RUN"],
			["settings", "设置", "OPTIONS"],
			["guide", "操作指南", "CONTROLS"],
			["credits", "制作名单", "CREDITS"],
			["quit", "退出游戏", "EXIT"]
		]
	)
	if app.records.found > 0:
		buttons0.insert(buttons0.size() - 2, ["archive", "黑匣子", "ARCHIVES"])
	var size_y = min(72., 519. / float(buttons0.size()))
	for b in buttons0:
		row(x, cursor, 464., size_y - 5., b[0], b[1], b[2])
		cursor += size_y
	if not app.savepoint.is_empty() and selection == 0:
		write(
			(
				"检查点   /   0%d   %s"
				% [
					0 if app.savepoint.zone == 3 else app.savepoint.zone + 1,
					M.TITLES[int(app.savepoint.zone)]
				]
			),
			x,
			y + 72.,
			21,
			TEAL,
			cn
		)
	elif selection == (1 if app.savepoint.is_empty() else 2) and app.records.round > 0:
		write(
			"最高波次   /   %02d      最佳得分   /   %06d" % [app.records.round, app.records.best],
			x,
			y + 72.,
			21,
			TEAL,
			cn
		)
	elif selection == (2 if app.savepoint.is_empty() else 3):
		var note = "夜间计时赛    /    18 道门"
		if app.records.run_ms > 0:
			note = "个人最佳    /    " + stopwatch(app.records.run_ms)
		write(note, x, y + 72., 21, TEAL, cn)
	elif app.records.get("clear", 0) > 0:
		write("已接收信号    /    %02d" % app.records.get("clear", 0), x, y + 72., 21, TEAL, cn)
	var bottom = H - 65.
	for i in 28:
		var h = 4. + (1. + sin(i * .72 + time * 1.3)) * 6. + sin(time * 2.1 - i * 1.2) * 3.
		rect(x + i * 4., bottom - h * .5, 2., h, tint(TEAL, .91))
	spaced("47° 16′ N     161° 08′ E", x + 143., bottom + 6., 16, 1.5, MUTE, Fixed)
	write("1.0   /   离线", W - 77., bottom + 6., 18, tint(MILK, .86), cn, 2)
	if app.page_time < .57:
		rect(0., 0., W, H, tint(BLACK, 1. - smoothstep(.0, .57, app.page_time)))


func heading(name, eng):
	var x = W * .076
	var y = (H - 1080.) * .5
	rect(x, y + 96., 34., 6., ORANGE)
	spaced(eng, x + 54., y + 107., 20, 3., MUTE, Fixed)
	write(name, x - 3., y + 208., 72, MILK, cn_bold)
	return Vector2(x, y)


func level():
	poster(.61)
	rect(0, 0, W, H, tint(INK, .35))
	var pos = heading("开始战役" if app.next_action == "campaign" else "无尽潮汐", "SELECT   /   DIFFICULTY")
	var x = pos.x
	var y = pos.y + 274.
	write(
		"寻找十七年前的求救信号，穿过七号站，关闭日冕环。" if app.next_action == "campaign" else "守住日冕环台。每三波强化一次装备，每五波迎战白鲸。",
		x,
		y,
		26,
		MILK,
		cn
	)
	var details = ["降低承伤，放慢敌方弹体。留出更多时间探索七号站。", "均衡的交战节奏。利用冲刺避开危险，击中核心快速充能。", "更高的承伤，更快的敌机。灵活利用掩体和逆潮能力。"]
	var labels = ["STORY", "STANDARD", "STORM"]
	for i in 3:
		var y0 = y + 84. + i * 145.
		var sel = button_area(["story", "standard", "veteran"][i], x, y0, 940., 127.)
		rect(x, y0, 948., 127., tint(MILK, .92) if sel else tint(INK, .64))
		if sel:
			rect(x, y0, 7., 127., ORANGE)
		for j in i + 1:
			slant(x + 35. + j * 12., y0 + 44., 7., 38., ORANGE if sel else MUTE, 5.)
		write(LEVEL[i], x + 111., y0 + 63., 36, INK if sel else MILK, cn_bold)
		write(labels[i], x + 114., y0 + 93., 17, INK if sel else MUTE, Fixed)
		write(details[i], x + 275., y0 + 73., 21, INK if sel else MILK, cn)
	row(x, y + 566., 354., 57., "back", "返回", "BACK", true)
	footer("方向键选择      /      回车确认")


func loading():
	poster(.64)
	var p = heading("逆潮", "U N D E R T O W")
	var x = p.x
	var y = H - 178.
	write(app.load_text, x, y - 54., 28, MILK, cn_bold)
	write("%03d %%" % roundi(app.load_progress * 100.), x + 634., y - 54., 30, TEAL, Fixed, 2)
	rect(x, y - 22., 634., 4., tint(MILK, .2))
	rect(x, y - 22., 634. * app.load_progress, 4., ORANGE)
	var advice = "按住右键聚焦，击中亮起的核心可以加速逆潮充能。"
	if app.next_action == "track":
		advice = "夜航    /    命中红色浮标或在近处反制。每次过门补满两次冲刺。"
	write(advice, x, y + 34., 22, MILK, cn)
	footer()


func confirm_restart():
	matte()
	var p = heading("开始新的战役？", "07   /   NEW SIGNAL")
	write("新战役会覆盖「%s」的当前检查点。" % M.TITLES[int(app.savepoint.zone)], p.x, p.y + 319., 29, MILK, cn)
	row(p.x, p.y + 476., 473., 66., "new", "重新开始", "NEW CAMPAIGN")
	row(p.x, p.y + 554., 473., 66., "back", "返回", "BACK")
	footer()


func pause_screen():
	matte(.61)
	var p = heading("已暂停", "SYSTEM   /   HOLD")
	var w = app.world
	if w.racing:
		write("极光夜航    /    " + w.objective, p.x, p.y + 283., 24, MUTE, cn)
		write("通过    %02d / 18    道门" % w.splits.size(), p.x, p.y + 341., 34, MILK, cn_bold)
		var actions = [
			["resume", "继续", "RESUME"],
			["restart", "重新计时", "RESTART"],
			["photo", "摄影模式", "PHOTO MODE"],
			["settings", "设置", "OPTIONS"],
			["guide", "操作指南", "CONTROLS"],
			["home", "返回主菜单", "MAIN MENU"]
		]
		for j in actions.size():
			var a = actions[j]
			row(p.x, p.y + 400. + j * 76., 457., 67., a[0], a[1], a[2])
		write(stopwatch(w.clock_ms()), W - 128., p.y + 187., 76, MILK, Tall, 2)
		write("累计用时", W - 132., p.y + 233., 21, MUTE, cn, 2)
		footer(
			(
				"右摇杆   返回上道门    /    加时 2 秒"
				if app.pad_mode
				else "T   重新计时      ·      E   返回上道门      ·      G   个人最佳影子"
			)
		)
		return
	write(
		(
			("无尽潮汐" if w.endless else "战役")
			+ "    /    "
			+ LEVEL[w.difficulty]
			+ "    /    "
			+ w.TITLES[w.current_zone]
		),
		p.x,
		p.y + 283.,
		24,
		MUTE,
		cn
	)
	write(w.objective, p.x, p.y + 341., 34, MILK, cn_bold)
	var stats = [
		["resume", "继续", "RESUME"],
		["restart", "重新挑战" if w.endless else "重试检查点", "RESTART"],
		["settings", "设置", "OPTIONS"],
		["guide", "操作指南", "CONTROLS"],
		["home", "返回主菜单", "MAIN MENU"]
	]
	if w.mode != w.RETURN:
		stats.insert(2, ["photo", "摄影模式", "PHOTO MODE"])
	stats.insert(3, ["archive", "黑匣子", "ARCHIVES"])
	for i in stats.size():
		var r = stats[i]
		row(p.x, p.y + 400. + i * 76., 457., 67., r[0], r[1], r[2])
	write(clock(w.seconds), W - 132., p.y + 171., 61, MILK, Tall, 2)
	write("任务时间", W - 132., p.y + 210., 21, MUTE, cn, 2)
	footer("ESC   继续游戏      ·      P   摄影模式" if w.mode != w.RETURN else "ESC   继续播放")


func archives():
	matte(.89)
	var p = heading("黑匣子", "PELAGIC   /   TAPE ARCHIVE")
	var x = p.x
	var y = p.y + 319.
	var sel = clamp(selection, 0, 2)
	if selection >= 3 and app.archive_current != -1:
		sel = app.archive_current
	var visible_file = (app.records.found & (1 << sel)) != 0
	var found = 0
	for i in 3:
		var ok = (app.records.found & (1 << i)) != 0
		if ok:
			found += 1
		var h = y + i * 114.
		var current = button_area("record_%d" % i, x, h, 479., 98.)
		if current:
			rect(x, h, 477., 98., tint(MILK, .96))
			rect(x, h, 6., 98., ORANGE)
		else:
			rect(x, h, 477., 98., tint(DARK, .61))
		write("%02d" % (i + 1), x + 29., h + 62., 39, ORANGE if current else PURPLE, Tall)
		write(ARCHIVES[i] if ok else "信号缺失", x + 111., h + 56., 28, INK if current else MILK, cn_bold)
		write(M.TITLES[i], x + 111., h + 82., 17, INK if current else MUTE, cn)
		if ok and app.archive_current == i and app.sound.playback.playing:
			for k in 12:
				var height = 6. + 25. * abs(sin(k * 1.14 + time * 5.3))
				rect(x + 371. + k * 5., h + 49. - height * .5, 3., height, INK if current else TEAL)
		elif ok:
			chevron(Vector2(x + 421., h + 49.), Vector2(8., 0.), INK if current else MILK)
		else:
			diamond(Vector2(x + 413., h + 49.), 8., MUTE)
	write("已回收   %d / 3" % found, x, y - 37., 22, TEAL, cn)
	var px = x + 552.
	var width = min(W - px - x, 1042.)
	var height = width * 9. / 16.
	var h0 = p.y + 207.
	if visible_file:
		if not photographs.has(sel):
			photographs[sel] = load("res://art/record_%d.png" % sel)
		draw_texture_rect(photographs[sel], Rect2(px, h0, width, height), false)
		wash(shade_down, px, h0 + height * .57, width, height * .43, tint(BLACK, .68))
		write("2074    /    LOG  %02d" % (sel + 1), px + 31., h0 + height - 32., 19, MILK, Fixed)
		var text = M.Radio.TX["log%d" % sel][1]
		write("林川", px, h0 + height + 58., 24, GOLD, cn_bold)
		write(text, px + 89., h0 + height + 58., 23, MILK, cn)
		if app.sound.playback.playing and app.archive_current == sel:
			var a = app.sound.playback.get_playback_position() / app.sound.playback.stream.get_length()
			rect(px, h0 + height - 3., width * a, 4., TEAL)
	else:
		rect(px, h0, width, height, tint(DARK, .48))
		var u = px + width * .5
		var v = h0 + height * .43
		disk(u, v, 56., tint(PURPLE, .71), 2.)
		diamond(Vector2(u, v), 22., PURPLE)
		write("在「%s」中找到黑匣子后解锁" % M.TITLES[sel], u, v + 122., 25, MUTE, cn, 1)
		if app.archive_hint > 0.:
			write(
				["线索    /    西侧高台，红色货柜后方。", "线索    /    回流泵的正下方。", "线索    /    西侧高台，朝向环心。"][sel],
				u,
				v + 179.,
				23,
				TEAL,
				cn,
				1
			)
	bracket(px, h0, width, height, MILK, 16., 2.)
	row(x, p.y + 881., 416., 66., "back", "返回", "BACK")
	footer("回车播放或停止录音      ·      选择未解锁条目可查看线索")


func photo_controls():
	var s = app.still
	if not s:
		return
	if s.grid == 2:
		var h = max(0., (H - W / 2.39) * .5)
		rect(0., 0., W, h, Color.BLACK)
		rect(0., H - h, W, h, Color.BLACK)
	if s.taking or not s.guides:
		return
	if s.grid == 1:
		for j in [1., 2.]:
			stroke(j * W / 3., 0., j * W / 3., H, tint(MILK, .34))
			stroke(.0, j * H / 3., W, j * H / 3., tint(MILK, .34))
	wash(shade_up, .0, .0, W, 138., tint(BLACK, .68))
	wash(shade_down, .0, H - 161., W, 161., tint(BLACK, .87))
	localized_stamp(57., 64., "PHOTO  /  07", "")
	write("摄影模式", 313., 65., 24, MILK, cn_bold, 0, true)
	write(
		"%02d°    /    EV %+.1f    /    %s" % [roundi(s.cam.fov), s.exposure, s.NAMES[s.grade]],
		W - 64.,
		62.,
		23,
		MILK,
		cn,
		2,
		true
	)
	var help = "WASD  平移     空格 / CTRL  升降     SHIFT  加速     Q / E  旋转     滚轮  变焦     [  ]  曝光     T  色调     G  构图     H  隐藏     R  重置"
	if app.pad_mode:
		help = "左摇杆  平移     右摇杆  视角     RB / LB  升降     LT / RT  变焦     左右  曝光     X  色调     Y  构图     下  隐藏     上  重置"
	write(help, 63., H - 61., 20, MILK, cn, 0, true)
	write(
		"A  拍摄      /      B  返回" if app.pad_mode else "F12  拍摄      /      P  返回",
		W - 63.,
		H - 60.,
		23,
		TEAL,
		cn_bold,
		2,
		true
	)


func upgrade():
	matte(.774)
	var p = heading("选择强化", "EQUIPMENT   /   CALIBRATE")
	var x = p.x
	var y = p.y + 333.
	write("潮能回路恢复。选择一项升级，效果持续至本次行动结束。", x, p.y + 272., 24, MUTE, cn)
	var w = (W - 2 * x - 54.) / 3.
	for i in 3:
		var px = x + i * (w + 27.)
		var on = button_area(["amp", "hull", "drive"][i], px, y, w, 505.)
		var c = [GOLD, TEAL, PURPLE][i]
		rect(px, y, w, 505., tint(DARK, .87))
		if on:
			wash(shade_down, px, y, w, 505., tint(c, .185))
		border(px, y, w, 505., c if on else tint(MUTE, .27), 2. if on else 1.)
		if on:
			rect(px, y, w, 6., c)
		write(
			"0%d   /   " % [i + 1] + ["RESONANCE", "PRESSURE", "VECTOR"][i], px + 35., y + 57., 19, c, Fixed
		)
		var u = px + w * .5
		var v = y + 177.
		disk(u, v, 84., tint(c, .17), 1.2)
		if i == 0:
			for r in [31., 52., 69.]:
				diamond(Vector2(u, v), r, c if r == 52. else tint(c, .52), false, 3.)
			disk(u, v, 8., c)
		elif i == 1:
			var pts = PackedVector2Array(
				[
					Vector2(u - 48., v - 37.),
					Vector2(u, v - 55.),
					Vector2(u + 48., v - 37.),
					Vector2(u + 41., v + 18.),
					Vector2(u, v + 58.),
					Vector2(u - 41., v + 18.),
					Vector2(u - 48., v - 37.)
				]
			)
			draw_polyline(pts, c, 4., true)
			rect(u - 21., v - 5., 42., 10., c)
			rect(u - 5., v - 21., 10., 42., c)
		else:
			for j in 3:
				chevron(Vector2(u + 46. - j * 31., v), Vector2(28., 0.), c, 6.)
		write(M.UPGRADES[i], px + 35., y + 327., 42, MILK, cn_bold)
		write(M.PERKS[i], px + 35., y + 379., 23, MILK, cn)
		if on:
			rect(px + 34., y + 431., w - 68., 49., c)
			write("装 配", u, y + 464., 23, INK, cn_bold, 1)
		else:
			keycap(str(i + 1), px + 35., y + 437., 39., 37., c)
	footer("1 / 2 / 3   快速选择      ·      强化效果可以叠加")


func settings():
	matte(.77)
	var p = heading("设置", "SYSTEM   /   OPTIONS")
	var x = p.x
	var y = p.y + 286.
	var split = 8
	var width = (W - 2. * x - 104.) * .5
	var config = app.config
	for i in SETTING_KEYS.size():
		var k = SETTING_KEYS[i]
		var v = config[k]
		var u = x + (width + 104.) * int(i >= split)
		var h = y + (i % split) * 72.
		var sel = button_area("set_" + k, u, h, width, 61.)
		var text = ""
		match k:
			"quality":
				text = QUALITY[v]
			"scale":
				text = "自动" if v == 0 else "%d %%" % roundi(app.SCALE[v] * 100.)
			"fov":
				text = "%d°" % v
			"sens":
				text = "%.1f" % v
			"compat":
				text = "兼容" if v else "原始"
			"vsync", "fs", "fps", "sub":
				text = "开" if v else "关"
			_:
				text = "%d %%" % roundi(v * 100.)
		if sel:
			rect(u, h, width, 61., tint(TEAL, .128))
			rect(u, h, 4., 61., TEAL)
		else:
			rect(u, h + 60., width, 1., tint(MILK, .123))
		write(SETTING_NAMES[i], u + 23., h + 41., 25, MILK, cn)
		write(text, u + width * .656, h + 41., 24, TEAL if sel else MILK, cn_bold, 1)
		chevron(Vector2(u + width * .37, h + 30.), Vector2(-7., 0.), TEAL if sel else MUTE, 2.2)
		chevron(Vector2(u + width * .94, h + 30.), Vector2(7., 0.), TEAL if sel else MUTE, 2.2)
	for i in 2:
		var u = x + i * (width + 104.)
		spaced(["VIDEO   /   INPUT", "AUDIO   /   ACCESS"][i], u + 2., y - 26., 18, 2., MUTE, Fixed)
	row(x + width + 104., y + 449., 436., 58., "defaults", "恢复默认", "DEFAULTS", true)
	row(x, p.y + 899., 411., 62., "back", "返回", "BACK", true)
	footer("左右方向键或鼠标滚轮调整，设置自动保存")


func guide():
	matte()
	var p = heading("操作指南", "FIELD   /   MANUAL")
	var x = p.x
	var y = p.y + 296.
	var left = [
		["W A S D", "移动"],
		["SPACE", "跳跃，再按一次可二段跳"],
		["SHIFT", "定向冲刺，短暂免伤，可储存两次"],
		["CTRL  /  C", "移动时滑铲，按住蹲伏"],
		["E", "操作终端或拾取黑匣子"],
		["Q", "逆潮，减慢敌机并获得无限能量"],
		["F", "回波反制，短暂免伤并反弹身边的弹体"]
	]
	var right = [
		["LMB", "发射，按住可连续射击"],
		["RMB", "按住聚焦或开启瞄准镜"],
		["1  /  2  /  3", "切换弧光、裂潮、远星，也可用滚轮"],
		["R", "为当前装备重新充能"],
		["ESC", "暂停或返回"],
		["H / F3 / F11", "隐藏界面、显示帧率或切换全屏"],
		["F12", "保存截图至系统图片文件夹"]
	]
	for i in 2:
		var list = [left, right][i]
		if app.pad_mode:
			if i == 0:
				list = [
					["LS", "移动"],
					["RS", "转动视角"],
					["A", "跳跃、二段跳或上浮"],
					["B", "滑铲、蹲伏或下潜"],
					["LB / L3", "定向冲刺"],
					["RB", "反制近身弹体"],
					["R3", "逆潮，减慢敌机并获得无限能量"]
				]
			else:
				list = [
					["RT", "发射"],
					["LT", "聚焦或开镜"],
					["Y", "轮换装备"],
					["X", "交互或重新充能"],
					["D-PAD", "左、上、右切换装备，下开启逆潮"],
					["START", "暂停或返回"],
					["BACK", "摄影模式"]
				]
		if app.world and app.world.racing:
			if not app.pad_mode:
				if i == 0:
					list[4] = ["E", "回到上道门，加时 2 秒"]
					list[5] = ["T / G", "重新计时 / 开关个人最佳影子"]
					list[6] = ["F", "靠近红门时反制，解除浮标"]
				else:
					list[6] = ["P / F12", "摄影模式 / 保存截图"]
			elif i == 0:
				list[6] = ["R3", "返回上道门，加时 2 秒"]
			else:
				list[3] = ["X", "重新充能"]
				list[4] = ["D-PAD", "左、上、右切换装备，下返回上道门"]
		var u = x + i * (W * .448)
		for j in list.size():
			var h = y + j * 73.
			keycap(list[j][0], u, h - 28., 139., 42., TEAL)
			write(list[j][1], u + 174., h + 4., 24, MILK, cn)
		stroke(u, y + 489., u + 664., y + 489., tint(MILK, .19))
	var advice = "绿色能量块补充生命和护盾。逆潮时能量会在敌机间传导，战斗回声会沿你过去 4.5 秒的路线协助攻击。"
	if app.world and app.world.racing:
		advice = "在黄线处起跳，空中再跳一次。过门会补满冲刺。击中浮标或贴近反制可免去红门加时。"
	write(advice, x, p.y + 854., 23, GOLD, cn)
	row(x, p.y + 903., 392., 62., "back", "返回", "BACK", true)
	footer("ESC   返回")


func credits():
	matte(.76)
	var p = heading("制作名单", "UNDERTOW   /   CREDITS")
	var x = p.x
	for data in [
		["原创设计与开发", "Codex   /   Astra Awesome FPS"],
		["引擎", "Godot Engine 4.5.1     ·     Forward+"],
		["主视觉与云层", "OpenAI ImageGen"],
		["地表扫描素材", "Poly Haven     ·     CC0"],
		["配乐与音效", "原创合成配乐及程序音效"],
		["无线电语音", "Qwen3-TTS     /     本地合成"],
		["字体", "Noto Sans SC    ·    Barlow Condensed    ·    Space Mono"]
	]:
		var y = p.y + 322.
		write(data[0], x, y, 24, MUTE, cn)
		write(data[1], x + 331., y, 27, MILK, cn)
		p.y += 71.
	write("素材来源与许可详见随游戏提供的 licenses 文件夹。", x, p.y + 333., 22, MUTE, cn)
	row(x, p.y + 398., 413., 62., "back", "返回", "BACK", true)
	footer()


func split_result(w):
	matte(.43)
	var p = heading("夜航完成", "NIGHT   /   FINISH")
	var last = w.clock_ms()
	var x = p.x
	var y = p.y
	var title = "首次完赛" if w.prior_best <= 0 else ("个人新纪录" if w.is_personal_best else "已完成航线")
	var rank = 3
	for j in 3:
		if last <= w.COURSE_TIME[j]:
			rank = j
			break
	var hue = [GOLD, MILK, Color("f69865"), MUTE][rank]
	write(stopwatch(last), x, y + 386., 129, MILK, Tall)
	write(title, x + 11., y + 454., 27, TEAL, cn_bold)
	write(
		["金", "银", "铜", "完赛"][rank] + "    /    " + ["GOLD", "SILVER", "BRONZE", "FINISH"][rank],
		x + 566.,
		y + 371.,
		31,
		hue,
		cn_bold
	)
	if w.prior_best > 0:
		var delta = (last - w.prior_best) * .001
		write(
			"上次最佳  " + stopwatch(w.prior_best) + "     %+.3f s" % delta,
			x + 216.,
			y + 454.,
			23,
			TEAL if delta < 0 else MUTE,
			cn
		)
	for j in 3:
		var left = x + j * 256.
		var k = 5 + j * 6
		var elapsed = w.splits[k] - (0 if j == 0 else w.splits[k - 6])
		write("0%d    " % (j + 1) + w.Track.AREAS[j], left, y + 555., 21, [TEAL, PURPLE, GOLD][j], cn)
		write(stopwatch(elapsed), left, y + 612., 42, MILK, Tall)
		stroke(left, y + 636., left + 193., y + 636., tint(MILK, .48))
	write(
		(
			"浮标    %d / 6      其中反制    %d      召回    %d      加时    +%.1f 秒"
			% [w.releases, w.reflections, w.attempts, w.penalty]
		),
		x,
		y + 705.,
		24,
		MILK,
		cn
	)
	row(x, y + 786., 467., 65., "restart", "再跑一次", "RETRY")
	row(x, y + 867., 467., 65., "home", "返回主菜单", "MAIN MENU")
	footer("金牌   35.500      /      银牌   48.000      /      铜牌   65.000")


func result(victory):
	if victory:
		if app.world.secret:
			if not photographs.has(2):
				photographs[2] = load("res://art/record_2.png")
			var dim = photographs[2].get_size()
			var size0 = dim * max(W / dim.x, H / dim.y)
			draw_texture_rect(photographs[2], Rect2((Vector2(W, H) - size0) * .5, size0), false)
			wash(shade_left, 0., 0., W * .93, H, tint(BLACK, .9))
			rect(0., 0., W, H, tint(INK, .22))
		else:
			poster(.76)
			rect(0, 0, W, H, tint(INK, .422))
	else:
		matte(.81)
	var w = app.world
	var name = "信号已接收" if victory else ("模拟结束" if w.endless else "信号中断")
	var sub = (
		"SIGNAL   /   RECOVERED"
		if victory
		else ("ENDLESS   /   RESULT" if w.endless else "SIGNAL   /   LOST")
	)
	var p = heading(name, sub)
	var x = p.x
	var y = p.y
	var result_text = "七号站归于沉寂。白鹭号已返航。"
	if w.secret:
		result_text = "灯塔亮了。有人陪你走完了最后一段航程。"
	if not victory:
		result_text = (
			"环台记录    /    第 %02d 波" % w.round_num
			if w.endless
			else "护盾耗尽。可从「%s」检查点恢复。" % w.TITLES[w.current_zone]
		)
	write(result_text, x, y + 277., 27, MILK, cn)
	var accuracy = w.connects * 100. / max(1, w.shots)
	write("%06d" % w.score, x, y + 433., 115, GOLD, Display)
	write("P T S", x + 361., y + 429., 24, MILK, Fixed)
	var stats = [
		["击毁", str(w.kills)],
		["核心击毁", str(w.criticals)],
		["命中率", "%d %%" % roundi(accuracy)],
		["最高连锁", "×%02d" % w.best_chain],
		["用时", clock(w.seconds)],
		["黑匣子", "%d / 3" % w.collected.size()]
	]
	for i in stats.size():
		var u = x + (i % 3) * 244.
		var h = y + 516. + floor(i / 3.) * 111.
		write(stats[i][0], u, h, 22, MUTE, cn)
		write(stats[i][1], u, h + 54., 48, MILK, Tall)
		stroke(u, h + 69., u + 187., h + 69., tint(MUTE, .34))
	row(
		x,
		y + 778.,
		464.,
		66.,
		"home" if victory else "retry",
		"返回主菜单" if victory else ("再试一次" if w.endless else "重试检查点"),
		"MAIN MENU" if victory else "RETRY"
	)
	row(
		x,
		y + 855.,
		464.,
		66.,
		"again" if victory else "home",
		"再玩一次" if victory else "返回主菜单",
		"REPLAY" if victory else "MAIN MENU"
	)
	footer()
