extends "res://src/ink.gd"


func stopwatch(ms):
	return "%02d:%02d.%03d" % [int(ms) / 60000, (int(ms) / 1000) % 60, int(ms) % 1000]


func trial_hud(w):
	if app.hide_hud:
		return
	var p = w.pilot
	if w.hurt_flash > .0:
		wash(vignette, 0., 0., W, H, tint(RED, w.hurt_flash))
	if p.rig.aim > .77 and p.selected == 2:
		optic(p)
	reticle(w, p)
	if p.dash > .0 and app.config.motion > .0:
		for i in 46:
			var v = Vector2.from_angle(i * 2.39996)
			draw_line(
				center + center * v * .73, center + center * v * 1.32, tint(TEAL, p.dash * .79), 1.69, true
			)
	wash(shade_up, .0, .0, W, 288., tint(BLACK, .737))
	wash(shade_down, .0, H - 246., W, 246., tint(BLACK, .716))
	var gold = [TEAL, PURPLE, GOLD][w.current_leg]
	diamond(Vector2(76., 62.), 13., gold, false, 2.4)
	diamond(Vector2(76., 62.), 5., gold, true)
	write("0%d  /  NIGHT RUN" % (w.current_leg + 1), 104., 69., 21, MILK, Fixed, 0, true)
	write(w.objective, 61., 118., 35, MILK, cn_bold, 0, true)
	write("%02d" % (w.next_gate - 1), 63., 179., 46, gold, Display, 0, true)
	write("/   18", 130., 178., 29, MILK, Fixed, 0, true)
	var dist = int(round(w.site.ports[w.next_gate - 1].anchor.distance_to(w.pilot.position)))
	write("%02d m" % dist, 396., 178., 24, MILK, Fixed, 2, true)
	for i in 18:
		var x = 64. + i * 18. + floor(i / 6.) * 7.
		slant(
			x, 198., 13., 7., [TEAL, PURPLE, GOLD][int(i / 6)] if i < w.next_gate - 1 else tint(MUTE, .38), 2.
		)
	var duration = stopwatch(w.clock_ms())
	write(duration, center.x, 103., 62, MILK, Tall, 1, true)
	if w.last_split > .0:
		var ahead = w.diff <= 0
		var cut = "第 %02d 道门" % (w.next_gate - 1)
		if w.difference_valid:
			cut += ("    −" if ahead else "    +") + "%.3f" % abs(w.diff * .001)
		write(
			cut,
			center.x,
			145.,
			23,
			tint(TEAL if ahead else ORANGE, min(1., w.last_split * 3.)),
			cn_bold,
			1,
			true
		)
	if w.prior_best > 0:
		write("个人最佳", W - 68., 69., 22, MUTE, cn, 2, true)
		write(stopwatch(w.prior_best), W - 68., 119., 41, MILK, Tall, 2, true)
		if not w.pace.past.is_empty() and w.pace.replay_on:
			write("影子已同步", W - 69., 159., 19, TEAL, cn, 2, true)
	elif w.active:
		write("浮标    %d / 6" % w.releases, W - 68., 82., 22, MUTE, cn, 2, true)
	if w.penalty > .0:
		write("加时    +%.1f s" % w.penalty, W - 69., 202., 22, ORANGE, cn_bold, 2, true)
	if p.rig.aim < .73 or p.selected != 2:
		equipment(w, p)
		objectives(w, p.camera)
	var y = H - 78.
	write("%04.1f" % p.velocity.length(), 65., y, 65, MILK, Display, 0, true)
	write("m/s", 202., y - 4., 22, MUTE, Fixed, 0, true)
	for j in 2:
		var k = 1. if p.dash_count > j else (1. - p.dash_cd / p.DASH_RESET if j == p.dash_count else .0)
		slant(66. + 96. * j, y + 16., 87., 11., tint(INK, .82), 4.)
		if k > .0:
			slant(66. + 96. * j, y + 16., 87. * k, 11., TEAL if k == 1. else MUTE, 4.)
	keycap("LB" if app.pad_mode else "SHIFT", 289., y - 9., 66., 37., MILK)
	write("冲刺", 369., y + 18., 23, MILK, cn_bold, 0, true)
	var ready = w.parry_cd <= 0.
	keycap("RB" if app.pad_mode else "F", 460., y - 9., 42., 37., TEAL if ready else MUTE, ready)
	write(
		"反制" if ready else "%.1f" % w.parry_cd, 512., y + 18., 23, TEAL if ready else MUTE, cn_bold, 0, true
	)
	if w.reflect_timer > .0:
		disk(
			center.x,
			center.y,
			132. + (.47 - w.reflect_timer) * 339.,
			tint(TEAL, w.reflect_timer * 1.64),
			3.24
		)
		wash(vignette, 0., 0., W, H, tint(TEAL, w.reflect_timer))
	if not w.active:
		var x = center.x - 401.
		var top = H - 357.
		rect(x, top, 802., 189., tint(BLACK, .83))
		rect(x, top, 5., 189., TEAL)
		write("极光夜航", x + 36., top + 53., 32, MILK, cn_bold)
		write("起步即计时", x + 763., top + 51., 22, TEAL, cn_bold, 2)
		write("在黄线处二段跳，穿过 18 道门。每次过门恢复两次冲刺。", x + 36., top + 99., 23, MILK, cn)
		write("击中红色浮标或贴近反制。漏解加时 1.5 秒，落水加时 2 秒。", x + 36., top + 144., 23, MILK, cn)
	else:
		var port = w.site.ports[w.next_gate - 1]
		if w.toast_timer > .0 or port.lock:
			var notice = (
				w.toast
				if w.toast_timer > .0
				else ("红门    /    击中浮标或近身按 RB" if app.pad_mode else "红门    /    击中浮标或近身按 F")
			)
			var width = cn.get_string_size(notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 48.
			rect(center.x - width * .5, H - 280., width, 54., tint(BLACK, .772))
			write(notice, center.x, H - 244., 23, ORANGE if port.lock else MILK, cn_bold, 1)
		var help = "按右摇杆   返回上道门" if app.pad_mode else "T   重新计时     /     E   返回上道门     /     G   影子"
		write(help, center.x, H - 59., 18, tint(MILK, .89), cn, 1, true)


func hud(w):
	var p = w.pilot
	var c = p.camera
	var x = center.x
	var y = center.y
	var a = clamp(app.page_time * 3.5, 0., 1.)
	if w.mode == w.RETURN:
		rect(0, 0, W, H, Color(1., .952, .843, w.veil))
		var pad = smoothstep(.0, 1.24, w.return_time) * 101.
		rect(0, 0, W, pad, BLACK)
		rect(0, H - pad, W, pad, BLACK)
		subtitles(w, 142.)
		if w.return_time > w.to_end - 1.2:
			rect(0, 0, W, H, tint(BLACK, smoothstep(w.to_end - 1.2, w.to_end, w.return_time)))
		return
	wash(vignette, 0, 0, W, H, tint(BLACK, .37))
	if p.surge > 0.:
		wash(vignette, 0, 0, W, H, tint(TEAL, .39 + .119 * sin(app.time * 5.)))
		for i in 56:
			var v = Vector2.from_angle(i * 1.753)
			var d = lerp(.82, 1.54, fposmod(time * .71 + i * .86, 1.))
			var offset = v * center * d
			draw_line(center + offset, center + offset * 1.119, tint(TEAL, .39), 1.44, true)
	if p.dash > 0. and app.config.motion > .05:
		for j in 53:
			var v = Vector2.from_angle(j * 1.317) * center
			var f = fposmod(j * .241 + p.dash * 3.15, .7) + .56
			draw_line(center + v * f, center + v * (f + .25), tint(MILK, .27 * p.dash / .174), 1.48, true)
	if p.health < 34.:
		wash(vignette, 0., 0., W, H, tint(RED, .37 + .131 * sin(time * 6.)))
	if w.hurt_flash > 0.:
		wash(vignette, 0, 0, W, H, tint(RED, w.hurt_flash))
	if w.surge_flash > .0 or w.healed > .0:
		wash(vignette, 0, 0, W, H, tint(TEAL, max(w.surge_flash, w.healed)))
	if w.immersed:
		wash(vignette, 0., 0., W, H, tint(Color("0084ae"), .41))
	if w.washout > 0.:
		rect(0., 0., W, H, tint(Color("cdfaff"), smoothstep(0., 1.12, w.washout)))
	if app.hide_hud:
		return
	if p.selected == 2 and p.rig.aim >= .77:
		optic(p)
	radar(w, p, c)
	indicators(w, c)
	reticle(w, p)
	if p.rig.aim < .73 or p.selected != 2:
		mission_title(w)
		vitals(w, p)
		equipment(w, p)
		objectives(w, c)
	if w.boss_unit and is_instance_valid(w.boss_unit):
		boss_bar(w)
	if w.prompt != "":
		var msg = w.prompt
		var tw = cn.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
		var x0 = x - (tw + 92.) * .5
		rect(x0, y + 116., tw + 92., 62., tint(BLACK, .83))
		keycap("X" if app.pad_mode else "E", x0 + 13., y + 129., 37., 36., TEAL, true)
		write(msg, x0 + 64., y + 156., 25, MILK, cn)
	elif w.toast_timer > 0.:
		var opacity = clamp(w.toast_timer * 3., 0., 1.)
		var span = cn.get_string_size(w.toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
		rect(x - span * .5 - 16., y + 174., span + 32., 46., tint(BLACK, .53 * opacity))
		write(w.toast, x, y + 205., 23, tint(MILK, opacity), cn, 1, true)
	elif w.mode == w.LAND and w.entered > 4.15:
		write(
			(
				"左摇杆   移动      /      A   二段跳      /      LB   冲刺"
				if app.pad_mode
				else "W A S D   移动      /      空格   二段跳      /      SHIFT   冲刺"
			),
			x,
			H - 206.,
			22,
			MILK,
			cn,
			1,
			true
		)
	if w.streak >= 3 and w.streak_time > 0.:
		write("×%02d" % w.streak, W - 74., 301., 54, GOLD, Display, 2, true)
		write("连  锁", W - 77., 330., 19, MILK, cn_bold, 2, true)
		rect(W - 191., 344., 116., 3., tint(INK, .63))
		rect(W - 191., 344., 116. * (w.streak_time / 4.25), 3., GOLD)
	if w.notify_timer > .0:
		var alpha = min(w.notify_timer * 2., 1.)
		disk(W - 228., H - 226., 7., tint(TEAL, alpha), 2.)
		write("已保存检查点", W - 208., H - 219., 20, tint(MILK, alpha), cn, 0, true)
	subtitles(w, 109.)


func mission_title(w):
	var x = 62.
	var y = 57.
	wash(shade_left, 0., 0., 580., 206., tint(INK, .0))
	wash(shade_up, 0., 0., W, 164., tint(BLACK, .32))
	var c = ORANGE.lerp(MILK, clamp(w.objective_pulse, 0., 1.))
	diamond(Vector2(x + 14., y + 5.), 13., c, false, 2.4)
	diamond(Vector2(x + 14., y + 5.), 5., c, true)
	write(
		("00  /  " if w.immersed else "0%d  /  " % [w.current_zone + 1]) + w.SUBS[w.current_zone],
		x + 43.,
		y + 12.,
		21,
		MILK,
		Fixed,
		0,
		true
	)
	if w.immersed:
		var depth = 39. - (w.pilot.position.y - w.depth.BASE.y)
		write("DEPTH   %04.1f m" % depth, x, y + 132., 21, TEAL, Fixed, 0, true)
	write(w.objective, x, y + 58., 32, MILK, cn_bold, 0, true)
	if w.subgoal != "":
		write(w.subgoal, x + 1., y + 94., 21, tint(MILK, .94), cn, 0, true)
	if w.chapter_timer > 0. and not (w.mode == w.HALO and w.boss_unit) and w.foes.is_empty():
		var f = 4.12 - w.chapter_timer
		if w.endless:
			f = (2.2 - w.chapter_timer)
		var a = smoothstep(0., .41, f) * smoothstep(.0, .71, w.chapter_timer)
		var pos = H * .319 - 14. * smoothstep(0., .7, f)
		var v = w.TITLES[w.chapter_id] if not w.endless else "第 %02d 波" % w.round_num
		var sub = w.SUBS[w.chapter_id] if not w.endless else "ENDLESS SURGE"
		write(v, center.x, pos, 51, tint(MILK, a), cn_bold, 1, true)
		write(sub, center.x, pos + 33., 23, tint(MILK, a), Fixed, 1, true)
		var gap = 108. + f * 4.
		stroke(center.x - gap - 61., pos + 25., center.x - gap, pos + 25., tint(ORANGE, a), 3.)
		stroke(center.x + gap, pos + 25., center.x + gap + 61., pos + 25., tint(ORANGE, a), 3.)
	if not w.endless:
		for i in 3:
			diamond(
				Vector2(W - 157. + i * 22., 127.),
				6.,
				PURPLE if i in w.collected else tint(MILK, .66),
				i in w.collected,
				1.61
			)
		write("黑匣子", W - 182., 134., 18, MILK, cn, 2, true)
	write("%06d" % w.score, W - 65., 89., 44, MILK, Tall, 2, true)
	write("PTS", W - 213., 87., 20, MUTE, Fixed, 2, true)
	for i in w.killfeed.size():
		var item = w.killfeed[i]
		var a = smoothstep(.0, .4, item[3])
		var y0 = 181. + i * 29.
		write(item[0], W - 201., y0, 20, tint(MILK, a), cn, 2, true)
		write("+" + str(item[1]), W - 68., y0, 22, tint(GOLD if item[2] else TEAL, a), Fixed, 2, true)
		diamond(Vector2(W - 177., y0 - 7.), 5., tint(GOLD if item[2] else TEAL, a), true)


func vitals(w, p):
	var x = 65.
	var y = H - 72.
	wash(shade_down, 0., H - 208., W, 208., tint(BLACK, .64))
	var hue = RED if p.health <= 35. else MILK
	write("%03d" % ceili(p.health), x, y + 5., 64, hue, Display, 0, true)
	# Rescue cross and segmented health / shield.
	rect(x + 111., y - 29., 23., 7., hue)
	rect(x + 119., y - 37., 7., 23., hue)
	var bw = 259.
	var x0 = x + 154.
	var chunk = bw / 10.
	for i in 10:
		slant(x0 + i * chunk, y - 19., chunk - 3., 19., tint(BLACK, .69), 4.)
		var k = clamp((p.health / p.health_cap) * 10. - i, 0., 1.)
		if k > .01:
			slant(x0 + i * chunk, y - 19., (chunk - 3.) * k, 19., hue, 4.)
	var shield = RED if w.shield_break > 0. else TEAL
	for j in 5:
		var u = x0 + 6. + j * bw / 5.
		slant(u, y - 43., bw / 5. - 3., 14., tint(INK, .77), 3.)
		var f = clamp((p.shield / p.shield_cap) * 5. - j, 0., 1.)
		if f > .01:
			slant(u, y - 43., (bw / 5. - 3.) * f, 14., shield, 3.)
	write("%02d" % ceili(p.shield), x + 126., y - 63., 26, shield, Tall, 2, true)
	write("护 盾", x + 26., y - 64., 19, shield, cn, 0, true)
	stroke(x0, y - 69., x0 + bw, y - 69., tint(MILK, .21), 1.)
	var px = center.x - 115.
	var py = y - 10.
	keycap("LB" if app.pad_mode else "SHIFT", px - 152., py - 12., 62., 31., MILK)
	for j in 2:
		var amount = 1. if p.dash_count > j else (1. - p.dash_cd / p.DASH_RESET if j == p.dash_count else 0.)
		slant(px - 75. + j * 51., py - 1., 43., 11., tint(BLACK, .74), 3.)
		if amount > .01:
			slant(px - 75. + j * 51., py - 1., 43. * amount, 11., TEAL if amount >= 1. else MUTE, 3.)
	var cx = center.x
	var r = 42.
	var ready = p.charge >= 100. or p.surge > 0.
	var energy = p.charge * .01 if p.surge <= 0. else p.surge / 5.75
	disk(cx, py, r, tint(INK, .84))
	disk(cx, py, r + 1., tint(MILK, .31), 2.)
	if energy > .0:
		arc(cx, py, r + 1., -PI * .5, TAU * energy - PI * .5, TEAL if ready else GOLD, 4.)
	if ready:
		disk(cx, py, r + 8. + sin(time * 5.) * 2., tint(TEAL, .45), 1.86)
		compass_symbol(Vector2(cx, py), 28., TEAL)
	else:
		write("%02d" % int(p.charge), cx, py + 11., 34, MILK, Display, 1)
	keycap("RS" if app.pad_mode else "Q", cx + 66., py - 13., 33., 31., TEAL if ready else MILK, ready)
	write(
		"逆潮" if p.surge <= 0. else "逆潮中", cx + 114., py + 11., 20, TEAL if ready else MILK, cn_bold, 0, true
	)
	var primed = w.parry_cd <= 0.
	keycap("RB" if app.pad_mode else "F", cx + 204., py - 13., 33., 31., TEAL if primed else MUTE, primed)
	write(
		"反制" if primed else "%.1f" % w.parry_cd,
		cx + 251.,
		py + 11.,
		20,
		TEAL if primed else MUTE,
		cn_bold,
		0,
		true
	)
	if w.reflect_timer > 0.:
		var radius = 136. + (1. - w.reflect_timer / .47) * 233.
		disk(cx, center.y, radius, tint(TEAL, w.reflect_timer * 1.63), 3.)
		wash(vignette, 0., 0., W, H, tint(TEAL, w.reflect_timer))


func equipment(w, p):
	var x = W - 67.
	var y = H - 68.
	var idx = p.selected
	var tint_g = [TEAL, GOLD, PURPLE][idx]
	var low = p.ammo[idx] <= ceil(p.CAPACITY[idx] * .24)
	var hue = RED if low else MILK
	if p.surge > 0.:
		hue = TEAL
	write(
		"%02d" % p.ammo[idx] if p.surge <= 0. else "∞",
		x - 88.,
		y + 7.,
		87,
		hue,
		Display if p.surge <= 0. else cn_bold,
		2,
		true
	)
	stroke(x - 73., y + 4., x - 58., y - 53., tint(MILK, .57), 3.)
	write("%02d" % p.CAPACITY[idx], x, y, 41, MUTE, Tall, 2, true)
	write(p.WEAPONS[idx], x - 221., y - 29., 27, MILK, cn_bold, 2, true)
	write(p.SERIES[idx], x - 221., y + 3., 19, tint_g, Fixed, 2, true)
	for i in 3:
		var u = x - 150. + i * 55.
		rect(u, y - 106., 43., 32., tint(INK, .67))
		write("%d" % (i + 1), u + 21.5, y - 82., 22, tint_g if i == idx else MUTE, Fixed, 1)
		rect(u, y - 76., 43., 3., tint_g if i == idx else tint(MUTE, .34))
	if p.vent > .0:
		disk(center.x, center.y, 38., tint(BLACK, .29), 4.)
		arc(center.x, center.y, 38., -PI * .5, TAU * (1. - p.vent) - PI * .5, tint_g, 3.)
		write("充能中", center.x, center.y + 79., 19, MILK, cn, 1, true)
	elif low:
		write(
			"[ X ]  充能" if app.pad_mode else "[ R ]  充能",
			center.x,
			center.y + 76.,
			20,
			ORANGE,
			cn_bold,
			1,
			true
		)


func radar(w, p, c):
	var middle = center.x
	var y = 60.
	var angle = fposmod(-rad_to_deg(p.yaw), 360.)
	var headings = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	for i in range(-9, 10):
		var k = roundi(angle / 5.) + i
		var offset = (k * 5. - angle) * 4.47
		var t = 1. - smoothstep(113., 211., abs(offset))
		if k % 9 == 0:
			write(headings[posmod(k / 9, 8)], middle + offset, y - 3., 21, tint(MILK, t), Fixed, 1, true)
		stroke(
			middle + offset,
			y + 7.,
			middle + offset,
			y + (17. if k % 3 == 0 else 13.),
			tint(MILK, .67 * t),
			1.61
		)
	diamond(Vector2(middle, y + 23.), 4., GOLD, true)
	for d in w.foes:
		if not d.active:
			continue
		var local_pos = c.to_local(d.position)
		var off = rad_to_deg(atan2(local_pos.x, -local_pos.z)) * 4.47
		if abs(off) < 204.:
			diamond(Vector2(middle + off, y + 3.), 5.6, RED, true)
		elif (local_pos.length() < 24. and d.wind > .0) or (w.foes.size() == 1 and not d.boss):
			var vec = Vector2(local_pos.x, local_pos.z).normalized()
			var q = center + vec * 256.
			chevron(q, vec * 12., RED if d.wind > 0. else GOLD, 4.)
	for item in w.incoming:
		var v = c.to_local(item[0])
		var dir = Vector2(v.x, v.z).normalized()
		var pos = center + dir * 167.
		var angle0 = dir.angle()
		arc(center.x, center.y, 161., angle0 - .24, angle0 + .24, tint(RED, item[1]), 6.)
		chevron(pos, dir * 13., tint(RED, item[1]), 4.)


func reticle(w, p):
	var x = center.x
	var y = center.y
	var lock = p.zoom and p.rig.aim > .47
	var range_px = 10. + p.rapid * 13. + p.moving * 3.6
	if p.selected == 1:
		range_px += 15.
	var gap = lerp(range_px, 7., p.rig.aim)
	var col = GOLD if w.hit_crit and w.hit_flash > 0. else MILK
	if not lock:
		for v in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var start = center + v * gap
			var end = center + v * (gap + (10. if p.selected != 1 else 7.3))
			draw_line(start, end, tint(BLACK, .74), 4.3, true)
			draw_line(start, end, col, 2.05, true)
		if p.selected == 1:
			disk(x, y, gap - 4., tint(MILK, .63), 1.28)
	disk(x, y, 3.88, tint(INK, .85))
	disk(x, y, 2.32, TEAL if lock else MILK)
	if w.hit_flash > 0.:
		var value = clamp(w.hit_flash * 8., 0., 1.)
		var hit_col = RED if w.hit_kill else col
		for j in 4:
			var d = Vector2.from_angle(j * PI / 2. + PI * .25)
			var r = 11. + (1. - value) * 9.
			draw_line(
				center + d * r,
				center + d * (r + (16. if w.hit_kill else 9.)),
				tint(BLACK, value * .91),
				4.5,
				true
			)
			draw_line(
				center + d * r,
				center + d * (r + (16. if w.hit_kill else 9.)),
				tint(hit_col, value),
				2.85,
				true
			)


func optic(p):
	var r = H * .408
	disk(center.x, center.y, r + H * 1.33, BLACK, H * 2.66)
	disk(center.x, center.y, r, tint(PURPLE, .74), 3.)
	for i in range(4):
		var d = Vector2.from_angle(i * PI * .5)
		draw_line(center + d * 21., center + d * r, Color(0., 0., 0., .84), 2.)
		for j in range(1, 10):
			var off = d.orthogonal() * (7. if j % 3 else 14.)
			draw_line(center + d * 41. * j - off, center + d * 41. * j + off, tint(INK, .84), 2.)
	disk(center.x, center.y, 23., tint(RED, .62), 2.)
	write("VANTA   /   3.0×", center.x + 85., center.y + 85., 19, PURPLE, Fixed, 0, true)
	write("%02d / 05" % p.ammo[2], center.x + 85., center.y + 116., 19, MILK, Fixed, 0, true)


func indicators(w, c):
	for d in w.foes:
		if not d.active or d.boss or c.is_position_behind(d.position):
			continue
		var q = c.unproject_position(d.position)
		var alpha = .87 if d.hp < d.cap or d.wind > 0. else .0
		if d.lost > .38:
			alpha = .0
		if alpha > 0.:
			var u = c.unproject_position(d.position + Vector3.UP * (d.rad * 1.64 + .49))
			var x = u.x
			var y = u.y - 11.
			if (u - center).length() < 23.:
				continue
			var bar_width = clamp(115. - d.position.distance_to(c.global_position) * 2., 49., 88.)
			rect(x - bar_width * .5 - 2., y - 2., bar_width + 4., 9., tint(BLACK, alpha))
			rect(x - bar_width * .5, y, bar_width * d.hp / d.cap, 5., GOLD if d.wind > 0. else RED)
			if d.wind > 0.:
				write("!", x, y - 6., 29, GOLD, Display, 1, true)
	for n in w.floaters:
		if c.is_position_behind(n.p):
			continue
		var u = c.unproject_position(n.p)
		var a = smoothstep(0., .27, n.t)
		write(
			str(n.n),
			u.x + (-45. if n.echo else 27.),
			u.y - (40. if n.echo else 28.),
			31 if n.crit else 25,
			tint(TEAL if n.echo else GOLD if n.crit else MILK, a),
			Display,
			1,
			true
		)


# Rectangle occupied by a marker, including the text and directional arrow.
const MARKER = Rect2(-89., -76., 178., 110.)


func reserved_areas(w):
	var safe = [
		Rect2(0., 0., 490., 211.),
		Rect2(W - 298., 0., 298., 369. if w.streak >= 3 and w.streak_time > 0. else 277.),
		Rect2(center.x - 315., 0., 630., 167. if w.boss_unit else 99.),
		Rect2(center.x - 53., center.y - 47., 106., 133.),
		Rect2(0., H - 196., W, 196.)
	]
	if w.racing:
		safe.append(Rect2(center.x - 436., H - 382., 872., 239.))
	if w.notify_timer > 0.:
		safe.append(Rect2(W - 286., H - 250., 282., 60.))
	if w.prompt != "":
		safe.append(Rect2(center.x - 213., center.y + 105., 426., 84.))
	elif w.toast_timer > 0.:
		var size_x = cn.get_string_size(w.toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 42.
		safe.append(Rect2(center.x - size_x * .5, center.y + 167., size_x, 65.))
	elif w.mode == w.LAND and w.entered > 4.15:
		safe.append(Rect2(center.x - 338., H - 239., 676., 52.))
	if w.chapter_timer > 0. and w.foes.is_empty():
		safe.append(Rect2(center.x - 197., H * .319 - 83., 394., 130.))
	return safe


func marker_location(point, reserved):
	# Any closest unobstructed point lies on a side of the excluded
	# rectangles, an intersection of their sides, or the requested point.
	var origin = point.clamp(Vector2(105., 121.), Vector2(W - 105., H - 221.))
	var xs = [origin.x]
	var ys = [origin.y]
	var best = Vector2.INF
	var near = INF
	for r in reserved:
		if r.position.x > 105. + MARKER.end.x:
			xs.append(r.position.x - MARKER.end.x - 2.)
		if r.end.x < W - 105. + MARKER.position.x:
			xs.append(r.end.x - MARKER.position.x + 2.)
		if r.position.y > 121. + MARKER.end.y:
			ys.append(r.position.y - MARKER.end.y - 2.)
		if r.end.y < H - 221. + MARKER.position.y:
			ys.append(r.end.y - MARKER.position.y + 2.)
	for dx in xs:
		for dy in ys:
			var q = Vector2(dx, dy)
			var d = q.distance_squared_to(origin)
			if d >= near:
				continue
			var bounds = Rect2(MARKER.position + q, MARKER.size)
			var taken = false
			for r in reserved:
				if bounds.intersects(r):
					taken = true
					break
			if not taken:
				if d < .01:
					return q
				best = q
				near = d
	return best if best.is_finite() else origin


func objectives(w, c):
	var reserved = reserved_areas(w)
	for item in w.milestones:
		var p = item[0]
		var loc = c.to_local(p)
		var dist = int(round(loc.length()))
		if dist < 5 and w.prompt != "":
			continue
		var target = c.unproject_position(p) if abs(loc.z) > .005 else center
		var v = target - center
		if w.racing and loc.z < 0. and abs(v.x) < W * .172 and abs(v.y) < H * .241:
			continue
		var on_screen = loc.z < 0. and abs(v.x) < W * .456 and abs(v.y) < H * .387
		var dir = Vector2.ZERO
		if not on_screen:
			dir = Vector2(loc.x, -loc.y).normalized()
			if loc.z > 0. or dir.length_squared() < .5:
				dir = Vector2(1. if loc.x > 0. else -1., .122)
			var edge = min(W * .443 / max(.001, abs(dir.x)), H * .34 / max(.001, abs(dir.y)))
			target = center + dir * edge
		var point = marker_location(target, reserved)
		reserved.append(Rect2(point + MARKER.position, MARKER.size))
		var opacity = .64 if target.distance_to(center) < 64. else 1.
		if w.pilot.zoom:
			opacity *= .34
		if not on_screen or point.distance_to(target) > 21.:
			if on_screen:
				dir = (target - point).normalized()
			if dir.y < -.5:
				chevron(point + Vector2(21. * dir.x, -69.), dir * 8.1, tint(GOLD, opacity), 3.)
			else:
				chevron(point + dir * 30., dir * 9., tint(GOLD, opacity), 3.)
		diamond(point, 15., tint(INK, opacity * .84), true)
		diamond(point, 15., tint(GOLD, opacity), false, 2.7)
		diamond(point, 5.2, tint(GOLD, opacity), true)
		write(
			"%s   %d m" % [item[1], dist], point.x, point.y - 27., 20, tint(MILK, opacity), cn_bold, 1, true
		)
	if w.immersed:
		return
	for item in w.site.logs:
		if (
			not item.node.visible
			or c.is_position_behind(item.p)
			or c.global_position.distance_to(item.p) > 13.5
		):
			continue
		var pos = c.unproject_position(item.p + Vector3.UP * .84)
		if not Rect2(0., 0., W, H).has_point(pos):
			continue
		diamond(pos, 10., PURPLE)
		diamond(pos, 4., PURPLE, true)


func boss_bar(w):
	var b = w.boss_unit
	var y = 130.
	var x = center.x - 271.
	write("白 鲸", x, y, 26, MILK, cn_bold, 0, true)
	write("CETUS    /    0%d" % (b.phase + 1), x + 99., y - 1., 20, MILK, Fixed, 0, true)
	if b.shielded:
		write("屏障", x + 367., y, 22, TEAL, cn_bold, 0, true)
	write("%03d %%" % ceili(b.hp / b.cap * 100.), x + 542., y, 21, MILK, Fixed, 2, true)
	rect(x - 2., y + 11., 546., 15., tint(INK, .84))
	rect(x, y + 13., 542. * b.hp / b.cap, 11., TEAL if b.shielded else (ORANGE if b.phase < 2 else RED))
	for frac in [.32, .663]:
		rect(x + 542. * frac, y + 7., 3., 22., MILK)


func subtitles(w, offset):
	if w.transmission <= .0 or not app.config.sub:
		return
	var tag = w.speaker
	var len0 = cn.get_string_size(w.line, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
	var len1 = cn_bold.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var x = center.x - (len0 + len1 + 80.) * .5
	var y = H - offset - 79.
	var width = len0 + len1 + 80.
	rect(x, y, width, 57., tint(BLACK, .794))
	rect(x, y, 4., 57., w.subtitle_color)
	write(tag, x + 23., y + 37., 24, w.subtitle_color, cn_bold)
	write(w.line, x + len1 + 51., y + 38., 25, MILK, cn)
