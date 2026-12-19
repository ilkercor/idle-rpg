extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
var failures := 0
var totals := 0
var path := "user://collection-%d" % Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, context: String) -> void:
	totals += 1
	if not ok:
		push_error(context)
		failures += 1

func tap(pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	for down in [true,false]:
		event.pressed = down
		root.push_input(event,true)

const Battle = preload("res://expedition.gd")

func sample_turn(kind: String, stage: int, turn: int) -> Dictionary:
	var team := Battle.TEAM.duplicate()
	team[Battle.slot(kind)] = kind
	var fight := Battle.start([1,1,1],"push",stage,0,team)
	fight.hp[0] = 60
	fight.round = turn-1
	fight.tick = Battle.WALK+turn
	return Battle.turn(fight)

func run() -> void:
	check(sample_turn("briaruff",12,2).hits[0]==3,"Thorns after mitigation")
	check(sample_turn("tidewhim",12,4).amount==16,"Ripple heals on fourth turn")
	check(sample_turn("glimclaw",12,4).hits[1]==39,"Prism fourth strike")
	check(sample_turn("flaruffin",10,1).hits[1]==26,"Blaze doubles boss damage")
	check(sample_turn("rimepuff",12,4).damage==5,"Frost extended shield")
	check(sample_turn("crowndusk",12,6).amount==32,"Crown doubled healing")
	var online := Battle.fresh()
	online.run = Battle.start([3000,3000,3000],"push",1,0)
	var offline := online.duplicate(true)
	for tick in range(1,320):
		Battle.advance(online,tick)
	Battle.advance(offline,319)
	check(online==offline,"Offline rolls match live combat")
	for zone in 6:
		var kind: String = Battle.SPECIAL[zone]
		check(online.shards.get(kind,0)>=5,"First clears guarantee shards for "+kind)
		var farm := Battle.fresh()
		farm.best=300
		farm.run=Battle.start([3000,3000,3000],"farm",10+zone*50,0)
		Battle.advance(farm,720)
		check(farm.shards.keys()==[kind] and farm.report.is_empty() and farm.run.shards==farm.shards,"Farm region and payout")
	var f = Scene.instantiate()
	var s := Progress.new(path)
	f.state=s
	root.add_child(f)
	await process_frame
	var ui = f.hud.management
	var book = ui.collection
	var now := Time.get_unix_time_from_system()
	s.income.sunroot=500
	s.nest_action("start",Battle.TANK,now)
	s.nest_action("start",Battle.HEALER,now)
	var pending := s.nest.duplicate(true)
	s.dungeon.shards={"briaruff":5,"tidewhim":1}
	check(s.unlock_special("briaruff")!="" and s.dungeon.shards.briaruff==5,"No pooling")
	check(s.nest_action("start","briaruff")!="","No special egg")
	check(s.assign_forge("briaruff",now)!="" and s.nest.forge.is_empty(),"Five shards cannot start production")
	s.dungeon.shards.briaruff=6
	s.path=path+"/bad"
	check(s.unlock_special("briaruff")!="" and s.dungeon.shards.briaruff==6 and s.nest==pending,"Failed unlock rolls back")
	s.path=path
	var coins := s.gold()
	ui.open("collection")
	check(ui.page=="collection" and book.selected==3,"Focus available unlock")
	await process_frame
	for zone in 6:
		var key: String = Battle.SPECIAL[zone]
		s.dungeon.shards[key]=6+zone
		tap(book.card(ui,zone+3).get_center())
		await process_frame
		tap(book.action(ui).get_center())
		check(book.revealed>=0 and s.pet_index(key)>=0 and s.dungeon.shards[key]==zone,"Unlock "+key)
		await process_frame
		f.hud.nest_time+=1.4
		await process_frame
		tap(book.action(ui).get_center())
		check(book.revealed<0 and not s.dungeon.team.has(key),"Reveal consumes tap")
		tap(book.action(ui).get_center())
		check(s.dungeon.team[Battle.slot(key)]==key,"Switch "+key)
		check(s.unlock_special(key)!="" and s.dungeon.shards[key]==zone,"No duplicates")
		await process_frame
	check(s.gold()==coins and s.nest.pods==pending.pods and s.nest.active==pending.active,"Free and independent of Nest")
	tap(book.manage(ui).get_center())
	check(ui.page=="bag" and ui.index==s.pet_index("crowndusk"),"Manage special")
	await process_frame
	ui.open("pets")
	await process_frame
	check(s.nest_action("feed_all","",now,-1,14)=="","Feed unlocked pets")
	var funds := s.gold()
	var wallet: Dictionary = s.dungeon.shards.duplicate()
	check(s.nest_action("upgrade","",now,s.pet_index("briaruff"))!="" and s.gold()==funds and s.dungeon.shards==wallet,"Other shards cannot pay for training")
	s.path=path+"/bad"
	check(s.nest_action("upgrade","",now,s.pet_index("rimepuff"))!="" and s.gold()==funds and s.dungeon.shards==wallet,"Failed upgrade restores Gold and shards")
	s.path=path
	wallet.rimepuff -= 1
	check(s.nest_action("upgrade","",now,s.pet_index("rimepuff"))=="" and s.dungeon.shards==wallet,"Spend only the matching shard")
	check(s.expedition_action("push",0,now)=="" and s.party(now)==[2,1,1],"Custom lineup")
	check(s.select_member(Battle.TANK)!="" and s.deployed("rimepuff") and not s.deployed(Battle.TANK),"Team locked while away")
	ui.open("dungeon")
	await process_frame
	var loaded := Progress.new(path)
	loaded.restore()
	check(loaded.dungeon.team==s.dungeon.team and loaded.dungeon.shards==s.dungeon.shards and loaded.dungeon.run.team==s.dungeon.team,"Restore run and collection")
	var legacy := Progress.new(path)
	var old: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.dungeon = {"best":8,"run":{},"report":{},"heal_until":0}
	old.nest.pets = [old.nest.pets[0]]
	check(legacy._load_data(old) and legacy.dungeon.shards.is_empty() and legacy.dungeon.team==Battle.TEAM,"Older saves have standard team")
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	data.dungeon.shards.briaruff=-1
	check(not loaded._load_data(data),"Reject negative shards")
	data.dungeon.shards.briaruff=0
	data.dungeon.team[0]="glimclaw"
	check(not loaded._load_data(data),"Reject invalid role")
	s.path=path+"/bad"
	var before := s.dungeon.duplicate(true)
	check(not s.advance_dungeon(now+200) and s.dungeon==before,"No shards on failed checkpoint")
	s.path=path
	s.advance_dungeon(now+200)
	check(s.dungeon.report.shards.get("briaruff",0)>=1,"Team can earn shards")
	await process_frame
	f.free()
	for file in [path,path+".backup"]:
		DirAccess.remove_absolute(file)
	print("COLLECTION TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
