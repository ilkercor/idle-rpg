extends SceneTree

const Scene = preload("res://farm.tscn")
const Progress = preload("res://progress.gd")
const Economy = preload("res://economy.gd")
const Art = preload("res://item_art.gd")
var failures := 0
var totals := 0
var path := "user://economy-%d" % Time.get_ticks_usec()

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

func run() -> void:
	var state := Progress.new(path)
	check(state.gold()==0 and not state.upgrade(Progress.SWORD),"No spending without Gold")
	for item in Progress.GEAR:
		check(state.levels[item]==1 and state.price(item)==30,"Starting gear %s" % item)
		check(Art.GEAR_ART[item].size()==16 and Art.GEAR_ART[item].all(func(row): return row.length()==16),"Icon grid %s" % item)
	check(Progress.GEAR.all(func(item): return not state.slots.has(item)),"No gear on bar")
	check(state.tend(0,70)=="Planted" and state.remaining(0,70)==30,"First planting on prepared soil")
	check(state.tend(0,100)=="Harvested" and state.needs_till[0],"Harvest requires tilling")
	check(state.bed_action(0,100)=="Till" and state.tend(0,100)=="Tilled","Contextual hoe")
	check(state.counts.sunroot_seed==5 and state.planted[0]==0,"No seed charge for tilling")
	check(state.tend(0,100)=="Planted" and state.remaining(0,100)==27,"Tilled effect")
	check(state.bed_action(0,101)=="Water" and state.tend(0,101)=="Watered","Contextual watering")
	check(state.tend(0,102)=="Growing" and state.bed_action(0,102)=="Check","Water once")
	check(is_equal_approx(state.watered[0],1.35) and is_equal_approx(state.grow_duration(0),25.65),"Apply five percent to tilled duration")
	check(state.remaining(0,125.64)==1 and state.remaining(0,125.66)==0,"Fractional ripening")
	check(state.save(),"Save prepared crop")
	state = Progress.new(path)
	state.restore()
	check(state.remaining(0,101)==25 and state.tilled[0]==3 and is_equal_approx(state.watered[0],1.35),"Keep tool bonuses")
	check(state.tend(0,104)=="Growing","No rewatering after restore")
	check(state.tend(0,126)=="Harvested","Harvest watered crop")
	check(state.tilled[0]==0 and state.watered[0]==0 and state.needs_till[0],"Reset after harvest")
	state.select_slot(1)
	state.tend(1,130)
	check(state.done_count()==3 and state.gold()==0,"No partial reward")
	state.tend(1,160)
	check(state.done_count()==4 and state.gold()==100 and state.new_reward==100,"One reward for full group")
	state.tend(1,161)
	state.tend(1,162)
	state.tend(1,191)
	check(state.gold()==100 and state.save(),"Repeated harvest no reward")
	var restored := Progress.new(path)
	restored.restore()
	check(restored.gold()==100 and restored.new_reward==0,"No duplicate payout after reload")
	check(restored.upgrade(Progress.SWORD) and restored.gold()==70 and restored.power(Progress.SWORD)==2,"First upgrade")
	check(not restored.slots.has(Progress.SWORD) and restored.levels.sword==2 and restored.price(Progress.SWORD)==60,"One permanent sword")
	check(restored.upgrade(Progress.SWORD) and restored.gold()==10 and restored.spending.sword==90,"Second upgrade")
	check(not restored.upgrade(Progress.HELMET) and restored.gold()==10 and restored.levels.helmet==1,"Insufficient funds")
	check(not restored.upgrade(Progress.ROOT) and restored.gold()==10,"No consumable upgrades")
	var after := Progress.new(path)
	after.restore()
	check(after.gold()==10 and after.levels.sword==3 and after.income.first_steps==100,"Atomic ledger and levels")
	check(Economy.power("sword",1000)==1000 and Economy.power("chestplate",1000)==1000,"Long progression")
	var bad := Progress.new(path+"/not-a-folder")
	bad.income.first_steps = 100
	check(not bad.upgrade("sword") and bad.gold()==100 and bad.levels.sword==1,"Failed save rollback")
	var farm = Scene.instantiate()
	var save := path+"-gear"
	farm.state = Progress.new(save)
	farm.state.goals.assign(Progress.GOALS)
	farm.state.needs_till[0] = true
	farm.state._add(Progress.ROOT,13)
	farm.state._add(Progress.BERRY,3)
	farm.state.selected = 1
	check(farm.state.save(),"Save completed tasks")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(save))
	root.add_child(farm)
	await process_frame
	var hud = farm.hud
	check(farm.state.gold()==100 and farm.state.done_count()==4 and not farm.state.tasks_open,"Pay completed group")
	check(farm.state.counts.sunroot==13 and farm.state.counts.berrybean==3 and farm.state.selected==1,"Preserve stock and selection")
	check(farm.note.contains("+100 Gold"),"Welcome payout shown")
	for screen in [Vector2i(1280,720),Vector2i(1600,720)]:
		root.size = screen
		await process_frame
		check(Rect2(Vector2.ZERO,hud.size).encloses(hud.gear_area()) and not hud.wallet().intersects(hud.switch_area()),"Gear panel fits")
	for i in Progress.GEAR.size():
		check(hud.gear_area().encloses(hud.gear_row(i)) and hud.gear_row(i).encloses(hud.buy_button(i)),"Equipment fits")
		for j in i:
			check(not hud.gear_row(i).intersects(hud.gear_row(j)),"Separate equipment rows")
	tap(hud.wallet().get_center())
	await process_frame
	check(hud.gear_open and not farm.is_physics_processing() and farm.route.is_empty(),"Modal does not walk")
	tap(hud.buy_button(0).get_center())
	check(farm.state.gold()==100 and hud.confirming==Progress.SWORD,"Preview only")
	tap(hud.close_button().get_center())
	check(not hud.gear_open and farm.state.gold()==100 and hud.confirming=="","Cancel upgrade")
	tap(hud.wallet().get_center())
	for part in [Progress.HELMET,Progress.GLOVES,Progress.BOOTS]:
		var i := Progress.GEAR.find(part)
		tap(hud.buy_button(i).get_center())
		tap(hud.buy_button(i).get_center())
	check(farm.state.gold()==10 and farm.state.levels.helmet==2 and farm.state.watering_percent()==5 and farm.state.defense()==8,"Upgrade different items")
	tap(hud.buy_button(0).get_center())
	check(hud.feedback=="Not enough Gold." and farm.state.levels.sword==1,"Unaffordable purchase")
	tap(hud.close_button().get_center())
	farm.hero.position = Vector2(840,384)
	farm.toggle_mode()
	farm.direction = 3
	tap(hud.slot_rect(0).get_center())
	for shown in [Progress.HOE,Progress.ROOT_SEED,Progress.CAN]:
		tap(hud.use_pos())
		farm.animate(Vector2.ZERO,0.08)
		check(farm.hand.item==shown and farm.hand.visible,"Contextual item " + shown)
		check(farm.state.selected==0,"Action preserves selected slot")
		await process_frame
	tap(hud.slot_rect(1).get_center())
	check(farm.hand.item==Progress.CAN,"Changing slot during pour does not cut off tool")
	farm.animate(Vector2.ZERO,0.4)
	await process_frame
	farm.direction = 2
	farm.animate(Vector2.ZERO,0.6)
	check(farm.hand.item==Progress.BERRY_SEED and farm.hand.active.is_empty(),"Show latest selection after watering")
	farm.hand.play_action(Progress.SWORD,Vector2.LEFT)
	farm.animate(Vector2.ZERO,0.2)
	check(farm.hand.item==Progress.SWORD and farm.hand.side<0,"Future action override")
	farm.animate(Vector2.ZERO,0.4)
	check(farm.hand.item==Progress.BERRY_SEED,"Restore after override")
	check(farm.state.tilled[0]==3 and is_equal_approx(farm.state.watered[0],1.35),"Fixed tools through joystick")
	farm.free()
	var final_state := Progress.new(save)
	final_state.restore()
	check(final_state.gold()==10 and final_state.new_reward==0 and final_state.spending.size()==3,"No repayment after upgrades")
	var snapshot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(save))
	snapshot.income.first_steps = 140
	var repriced := Progress.new(path)
	check(repriced._load_data(snapshot) and repriced.gold()==50,"Respect historical payouts")
	snapshot.spending.sword = 999
	check(not repriced._load_data(snapshot),"Reject overspent save")
	data.slots = ["","berrybean_seed","","","sunroot_seed","berrybean","sunroot","",""]
	data.goals = ["plant_sunroot"]
	var partial := Progress.new(path)
	check(partial._load_data(data) and partial.gold()==0 and partial.slots.slice(4,7)==data.slots.slice(4,7),"Custom layout and incomplete goals")
	check(Progress.GEAR.all(func(tool): return not partial.slots.has(tool) and partial.levels.has(tool)),"No lost tools on occupied slots")
	check(Economy.water_percent()==5 and not Progress.GEAR.has(Progress.CAN),"Fixed watering outside Gear")
	check(Economy.water_percent(4)==9 and Economy.water_percent(999)==Economy.WATER_TOTAL_CAP,"Helper bonus")
	check(not restored.upgrade(Progress.CAN) and restored.price(Progress.CAN)==0,"Can cannot be bought")
	check(not partial.upgrade(Progress.HOE) and partial.price(Progress.HOE)==0,"Hoe cannot be bought")
	check(final_state.tilled[0]==3 and is_equal_approx(final_state.watered[0],1.35),"Keep growth bonuses")
	var armor := Progress.new(path)
	armor.income.sunroot = 200
	check(armor.defense()==5,"Starting defense")
	for part in Progress.ARMOR_PARTS:
		var prior := armor.defense()
		check(armor.upgrade(part) and armor.defense()==prior+1 and armor.spending[part]==30,"Upgrade "+part)
	check(armor.gold()==80 and armor.defense()==9,"Combined defense")
	snapshot.spending.erase("sword")
	var shield := Progress.new(path)
	check(shield._load_data(snapshot) and shield.gold()==50,"Restore equipment")
	var before := shield.defense()
	check(shield.upgrade("shield") and shield.gold()==20 and shield.defense()==before+1,"Upgrade shield")
	var again := Progress.new(path)
	again.restore()
	check(again.levels.shield==2 and again.spending.shield==30 and again.defense()==before+1,"Restore shield")
	var fields := Progress.new(path)
	fields.income.sunroot=1310
	check(fields.levels.field==1 and Economy.harvest_amount(1,0)==1,"Base yield")
	fields.path=path+"/bad"
	check(not fields.upgrade(Economy.FIELD) and fields.levels.field==1 and fields.gold()==1310 and not fields.spending.has(Economy.FIELD),"Bad save rolls back field and Gold")
	fields.path=path
	seed(7301)
	for tier in range(2,6):
		check(fields.upgrade(Economy.FIELD) and fields.levels.field==tier,"Shared field level %d" % tier)
		var yields := []
		var multiple := 0
		for roll in 100:
			var amount := Economy.harvest_amount(tier,roll)
			yields.append(amount)
			multiple += int(amount>1)
		check(multiple==10*(tier-1) and yields.min()==1 and yields.max()==tier,"Yield odds and limits %d" % tier)
	check(fields.gold()==0 and fields.at_limit(Economy.FIELD) and fields.price(Economy.FIELD)==0,"Field cost curve")
	fields.income.sunroot+=1000
	check(not fields.upgrade(Economy.FIELD) and fields.gold()==1000,"Cap blocks purchases")
	fields.nest_action("start",Progress.MONKEY)
	var manual := 0
	var auto := 0
	for i in 100:
		var bed := i%4
		fields.crops[bed]=Progress.BERRY
		fields.harvest(bed)
		manual=fields.counts.berrybean
		fields.crops[bed]=Progress.ROOT
		fields.harvest(bed,0)
		auto=fields.nest.pets[0].bag.sunroot
	check(manual>100 and manual<=500 and fields.counts.sunroot==0,"Multiple manual crops in chest")
	check(auto>100 and auto<=500 and not fields.nest.pets[0].bag.has(Progress.BERRY),"Multiple automatic crops stay in Figgy's bag")
	for filename in [path,path+".backup",save,save+".backup"]:
		DirAccess.remove_absolute(filename)
	print("ECONOMY TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
