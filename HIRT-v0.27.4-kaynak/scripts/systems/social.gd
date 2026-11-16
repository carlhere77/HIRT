class_name Social
extends Node




var main: Node
var taunt_npc: NPC = null
var taunt_t: = 0.0

func _hud() -> HUD:
	return main.hud

func _close(npc: NPC) -> void :
	if is_instance_valid(npc) and npc.state == NPC.S.DIALOG:
		npc._resume()


func _surroundings(npc: NPC) -> Dictionary:
	var witnesses: = 0
	var friends: = 0
	for n in main.npcs:
		if n == npc or not is_instance_valid(n) or not n.visible:
			continue
		var d: float = n.global_position.distance_to(npc.global_position)
		if d < 12.0:
			witnesses += 1
			if npc.friends.has(n.npc_id):
				friends += 1
	var police_near: = false
	for u in main.police.cars + main.police.officers:
		if is_instance_valid(u) and u.global_position.distance_to(npc.global_position) < 30.0:
			police_near = true
	return {"witnesses": witnesses, "friends": friends, "police": police_near}


func open_menu(npc: NPC) -> void :
	if npc.state in [NPC.S.FIGHT, NPC.S.DOWN, NPC.S.FLEE, NPC.S.SURRENDER, NPC.S.HOME]:
		return
	if npc.state == NPC.S.TAUNT or (taunt_npc == npc and taunt_t > 0.0):
		respond_taunt(npc)
		return
	if npc.is_crew and main.get("crew_talk") != null:
		main.crew_talk.open(npc)
		return
	npc.set_state(NPC.S.DIALOG)
	var m: = npc.strongest_memory()
	var opener: = DialogueDB.line("selam", npc)
	if not m.is_empty() and m["w"] > 0.4:
		opener = DialogueDB.line_for_memory(m["t"], npc)
	else:
		var mahalle: int = Game.rep_mahalle
		if mahalle <= -45:
			opener = (["Senin yüzünden mahallede huzur kalmadı.", "Çocuklar seni görünce yolunu değiştiriyor.", "Benden uzak dur, başımı belaya sokma."] if npc.traits["cesaret"] < 0.5 else ["Herkes ne yaptığını konuşuyor. Ben korkmam.", "Mahallenin sabrını zorlama."]).pick_random()
		elif mahalle <= -15:
			opener = ["Hakkında iyi şeyler duymadım.", "İşimiz varsa konuşalım, yoksa yoluna git.", "Mahalle seni izliyor, haberin olsun."].pick_random()
		elif mahalle >= 60:
			opener = ["Hoş geldin, mahalle seni konuşuyor.", "Yaptığın iyilikleri unutmadık.", "Çay benden, otur anlat.", "Sen gelince içimiz rahatlıyor."].pick_random()
		elif mahalle >= 25:
			opener = ["Hırt, hoş geldin!", "Seni tanıyorum, iyi işler yapıyorsun.", "Mahallede adın güzel anılıyor."].pick_random()
	# v0.45.0: bugünkü ruh hali ve bize bakışı
	var ac: = npc.attitude_class()
	if (m.is_empty() or m["w"] <= 0.4) and not npc.is_crew and not npc.no_mood() and randf() < 0.6:
		match ac:
			"dusman": opener = ["Ne istiyorsun yine?", "Seninle konuşacak bir şeyim yok.", "Yaptıklarını unuttum mu sandın?"].pick_random()
			"hayran": opener = ["Ooo, mahallenin aslanı! Gel otur.", "Seni görmek ne güzel evlat!", "Sana bir çay ısmarlamadan bırakmam!"].pick_random()
	var news: String = main.neighborhood.recent_news() if main.get("neighborhood") != null else ""
	if news != "" and randf() < 0.35 and not npc.is_crew:
		opener = tr(opener) + "\n" + tr("Duydun mu? ") + news
	var text: = "%s\n\n(%s · %s · %s)" % [tr(opener), tr(npc.ruh_text()), tr("Sana bakışı: %s") % tr(npc.attitude_text()), npc.role_text()]
	if npc.no_mood():
		text = "%s\n\n(%s)" % [tr(opener), npc.role_text()]
	var ch: Array = []
	if npc.story_action != "":
		ch.append(["İş konuşalım...", func():
			_close(npc)
			main.story_talk(npc.story_action)])
	if main.side and main.side.is_debtor(npc):
		ch.append(["Rüstem'in 300 lirasını iste", func():
			_close(npc)
			main.side.ask_debt(npc)])
	if npc.role == "genc" and npc.story_action == "" and not npc.is_crew:
		ch.append(["Ekibe al: \"Gel, benimle takıl.\"", func(): _recruit(npc)])
	ch.append(["Normal konuş", func(): _talk(npc)])
	ch.append(["Laf at", func(): _taunt(npc)])
	ch.append(["Meydan oku", func(): _challenge(npc)])
	ch.append(["Para iste  (suç)", func(): _ask_money(npc)])
	ch.append(["Gözdağı ver  (suç)", func(): _intimidate(npc)])
	if npc.ofke > 30.0 or npc.hostile_to_player or ( not m.is_empty() and m["t"] in ["tehdit", "gasp", "kavga", "laf_at", "nakavt"]):
		ch.append(["Özür dile", func(): _apologize(npc)])
	ch.append(["Konuşmayı bitir", func(): _close(npc)])
	_hud().show_dialog(npc.npc_name, text, ch)

func _reply(npc: NPC, text: String, then_close: bool = true) -> void :
	_hud().show_dialog(npc.npc_name, text, [["Tamam", func():
		if then_close:
			_close(npc)]])


func _talk(npc: NPC) -> void :
	var first_today: = npc.last_social_day != Game.day
	npc.last_social_day = Game.day
	if Game.rep_mahalle <= -45 and npc.guven < 45.0 and not npc.is_crew:
		_reply(npc, ["Önce mahalleye verdiğin zararı düzelt, sonra konuşuruz.", "Beni bu işe karıştırma. Güvenmiyorum sana."].pick_random())
		return
	if npc.attitude_class() == "dusman" and not npc.is_crew and randf() < 0.7:
		npc.change(0.0, 2.0, 0.0, 0.0)
		_reply(npc, ["Seninle sohbet edecek halim yok.", "Git başkasının başını ağrıt.", "Laf atma bana, işim var."].pick_random())
		return
	if first_today and npc.attitude_class() == "hayran" and not npc.is_crew and randf() < 0.5:
		npc.change(-3.0, -4.0, 3.0, 1.0, 3.0)
		var gift: String = ["simit", "ayran", "cikolata"].pick_random()
		if Game.can_add(gift):
			Game.add_item(gift)
			_reply(npc, tr("Al evlat, bu senin. (%s hediye etti)") % tr(Game.ITEMS[gift]["ad"]))
			return
	if first_today:
		var trust_bonus: = 3.0 if Game.rep_mahalle >= 60 else (1.0 if Game.rep_mahalle >= 25 else 0.0)
		npc.change(-3.0, -4.0, 4.0 + npc.traits["sosyal"] * 3.0 + trust_bonus, 1.0, 2.0)
	_reply(npc, DialogueDB.line("sohbet", npc))


func _recruit(npc: NPC) -> void :
	if main.crew_size() >= 3:
		_reply(npc, "Abi ekibin dolu ya, yer açılınca çağır.")
		return
	var respects: bool = npc.saygi >= 50.0 or Game.rep_sokak >= 15 or npc.guven >= 62.0

	if npc.npc_id.begins_with("sgenc") and not npc.hostile_to_player:
		npc.ofke = minf(npc.ofke, 20.0)
		npc.join_crew(main.crew_size())
		main.on_crew_joined(npc)
		_hud().show_dialog(npc.npc_name, ["Ooo abi! Köşenin çocukları emrinde. Islık çal, nerede olursan gelirim.", 
			"Kemal usta duymasın ama tamirden sıkıldım zaten. Gidelim abi!", "Abi çağır yeter. Islığını tanırım artık."].pick_random(), [])
		return
	if respects and npc.ofke < 60.0 and npc.korku < 80.0 and not npc.hostile_to_player:
		npc.join_crew(main.crew_size())
		main.on_crew_joined(npc)
		_hud().show_dialog(npc.npc_name, ["Ciddi misin abi? Geldim!", "Bekliyordum bu anı reis. Arkandayım.", "Mahalle için her şey abi. Nereye?", "Tamamdır, Köşe'dekilere de haber veririm."].pick_random(), [])
		return
	npc.change(0.0, 3.0, 0.0, -1.0)
	_reply(npc, ["Önce kendini ispat et abi. Mahallede adın duyulsun, gelirim.", "Şimdi olmaz, annem beni bekliyor.", "Seni pek tanımıyorum daha, kusura bakma."].pick_random())

func _taunt(npc: NPC) -> void :
	npc.remember("laf_at", 0.6)
	var c: float = npc.traits["cesaret"]
	var a: float = npc.traits["saldirganlik"]
	npc.change(8.0 * (1.0 - c), 8.0 + a * 14.0, -6.0, -3.0 if c > 0.5 else 2.0, -4.0)
	main.events.report("laf_at", main.player, npc, npc.global_position, 0.5, false)
	var line: = DialogueDB.line("laf_at_cevap", npc)
	if npc.ofke > 65.0 and a > 0.55 and c > 0.45:
		_hud().show_dialog(npc.npc_name, line + "\n\n" + DialogueDB.line("satasma_tirman", npc), [["...", func():
			npc.start_fight(main.player)]])
		return
	_reply(npc, line)

func _challenge(npc: NPC) -> void :
	var c: float = npc.traits["cesaret"]
	var a: float = npc.traits["saldirganlik"]
	main.events.report("meydan", main.player, npc, npc.global_position, 1.0, false)
	if (a > 0.55 and c > 0.5) or (npc.ofke > 60.0 and c > 0.4):
		_hud().show_dialog(npc.npc_name, DialogueDB.line("meydan_kabul", npc), [["Gel bakalım!", func():
			npc.start_fight(main.player)]])
		return
	if c < 0.4:
		npc.change(20.0, 0.0, -8.0, 4.0, -6.0)
		npc.remember("meydan", 0.6)
	else:
		npc.change(0.0, 8.0, -4.0, -6.0)
	Game.change_rep(0, 1)
	_reply(npc, DialogueDB.line("meydan_red", npc))

func _ask_money(npc: NPC) -> void :
	var sur: = _surroundings(npc)
	var c: float = npc.traits["cesaret"]
	var fear: = npc.korku / 100.0
	var rep: = Game.rep_sokak / 100.0
	npc.asked_today += 1
	var score: float = fear * 0.6 + rep * 0.45 + (1.0 - c) * 0.5 - sur["friends"] * 0.25 - sur["witnesses"] * 0.04 - (0.3 if sur["police"] else 0.0) - (npc.asked_today - 1) * 0.2
	npc.remember("gasp", 1.0)
	if npc.gave_money_day == Game.day:
		npc.change(5.0, 15.0, -10.0, -5.0)
		main.events.report("gasp", main.player, npc, npc.global_position, 1.5, true)
		_reply(npc, "Bugün zaten verdim! Bir daha gelirsen polisi ararım.")
		return
	if score > 0.55:
		var amount: = int(lerpf(15.0, 120.0, npc.wealth) * (0.6 + fear))
		npc.gave_money_day = Game.day
		npc.change(15.0, 12.0 + c * 10.0, -20.0, -4.0, -10.0)
		Game.add_money(amount, "Para sızdırdın")
		Game.change_rep(-4, 3)
		main.events.report("gasp", main.player, npc, npc.global_position, 2.0, true)
		_reply(npc, DialogueDB.line("para_ver", npc))
		return
	main.events.report("gasp", main.player, npc, npc.global_position, 1.5, true)
	if c < 0.35:
		npc.change(18.0, 5.0, -15.0, -3.0, -8.0)
		npc._call_event = {"type": "gasp", "actor": main.player, "victim": npc, "pos": npc.global_position, "sev": 2.0, "crime": true, "outfit": Game.outfit}
		_hud().show_dialog(npc.npc_name, DialogueDB.line("para_kac", npc), [["...", func():
			npc._flee_from = main.player.global_position
			npc.set_state(NPC.S.FLEE)]])
		return
	if sur["friends"] > 0 and c > 0.4:
		npc.change(0.0, 20.0, -15.0, -5.0)
		_hud().show_dialog(npc.npc_name, DialogueDB.line("para_yardim", npc), [["...", func():
			_close(npc)
			main.call_friends(npc, main.player)]])
		return
	if npc.traits["saldirganlik"] > 0.6 and npc.ofke > 35.0:
		npc.change(0.0, 25.0, -15.0, -5.0)
		_hud().show_dialog(npc.npc_name, DialogueDB.line("para_red", npc) + "\n\n" + DialogueDB.line("satasma_tirman", npc), [["...", func():
			npc.start_fight(main.player)]])
		return
	npc.change(4.0, 15.0, -12.0, -6.0)
	_reply(npc, DialogueDB.line("para_red", npc))

func _intimidate(npc: NPC) -> void :
	var c: float = npc.traits["cesaret"]
	var a: float = npc.traits["saldirganlik"]
	var rep: = Game.rep_sokak / 100.0
	npc.change(25.0 * (1.0 - c) + 10.0 * rep, 15.0 * c * a * 2.0, -15.0, (5.0 if c < 0.4 else -8.0), -8.0)
	npc.remember("tehdit", 1.2)
	Game.change_rep(-3, 2)
	main.events.report("tehdit", main.player, npc, npc.global_position, 2.0, true)
	if c > 0.7 and a > 0.5:
		if randf() < 0.5:
			_hud().show_dialog(npc.npc_name, DialogueDB.line("gozdagi_ofke", npc), [["...", func():
				npc.start_fight(main.player)]])
		else:
			_reply(npc, DialogueDB.line("gozdagi_ofke", npc))
		return
	if npc.korku > 65.0:
		if randf() < npc.traits["sosyal"]:
			npc._call_event = {"type": "tehdit", "actor": main.player, "victim": npc, "pos": npc.global_position, "sev": 2.0, "crime": true, "outfit": Game.outfit}
		_hud().show_dialog(npc.npc_name, DialogueDB.line("gozdagi_korku", npc), [["...", func():
			npc._flee_from = main.player.global_position
			npc.set_state(NPC.S.FLEE)]])
		return
	_reply(npc, DialogueDB.line("gozdagi_korku", npc) if npc.korku > 40.0 else DialogueDB.line("gozdagi_ofke", npc))

func _apologize(npc: NPC) -> void :
	var s: float = npc.traits["sabir"]
	if s > 0.4 or npc.guven > 30.0 or npc.ofke < 50.0:
		npc.change(-8.0, - (10.0 + 25.0 * s), 6.0, -1.0 if npc.group == "gencler" else 2.0, 4.0)
		npc.hostile_to_player = false
		npc.remember("ozur", 0.5)
		Game.change_rep(1, 0)
		_reply(npc, DialogueDB.line("ozur_kabul", npc))
	else:
		npc.change(0.0, -5.0, 0.0, -2.0)
		_reply(npc, DialogueDB.line("ozur_red", npc))


func offer_taunt(npc: NPC) -> void :
	taunt_npc = npc
	taunt_t = 7.0

func respond_taunt(npc: NPC) -> void :
	taunt_t = 0.0
	npc.set_state(NPC.S.DIALOG)
	var ch: Array = []
	ch.append(["Sert cevap ver: \"Ağzından çıkanı kulağın duysun!\"", func():
		if npc.traits["saldirganlik"] > 0.6 and npc.traits["cesaret"] > 0.45:
			npc.change(0.0, 20.0, -5.0, 4.0)
			_hud().show_dialog(npc.npc_name, DialogueDB.line("satasma_tirman", npc), [["...", func(): npc.start_fight(main.player)]])
		else:
			npc.change(15.0, 5.0, 0.0, 10.0)
			Game.change_rep(0, 2)
			_reply(npc, DialogueDB.line("meydan_red", npc))])
	ch.append(["Meydan oku: \"Gel o zaman!\"", func(): _challenge(npc)])
	ch.append(["Geçiştir, yoluna git", func():
		npc.change(-5.0, -10.0, 0.0, -6.0)
		Game.change_rep(0, -1)
		_reply(npc, DialogueDB.line("satasma_yatis", npc))])
	ch.append(["Özür dile: \"Kusura bakma abi.\"", func():
		npc.change(-5.0, -20.0, 4.0, -8.0)
		Game.change_rep(1, -1)
		_reply(npc, DialogueDB.line("satasma_yatis", npc))])
	_hud().show_dialog(npc.npc_name, "\"" + npc.bubble.text + "\"", ch)

func _process(delta: float) -> void :
	if taunt_t > 0.0:
		taunt_t -= delta
		if taunt_npc == null or not is_instance_valid(taunt_npc) or taunt_npc.state != NPC.S.TAUNT:
			taunt_t = 0.0
		elif taunt_t <= 0.0:
			taunt_npc = null
