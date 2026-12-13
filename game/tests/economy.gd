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
	var old := path+"-v2"
	var data := {"counts":{"berrybean":3,"berrybean_seed":3,"sunroot":13,"sunroot_seed":6},
		"crops":["","","",""],"goals":Progress.GOALS,"manual":false,"planted":[0,0,0,0],
		"selected":1,"slots":["sunroot_seed","berrybean_seed","sunroot","berrybean","","","","",""],
		"tasks_open":false,"version":2}
	var file := FileAccess.open(old,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	var farm = Scene.instantiate()
	var save := path+"-v3"
	farm.state = Progress.new(save,old)
	root.add_child(farm)
	await process_frame
	var hud = farm.hud
	check(farm.state.gold()==100 and farm.state.done_count()==4 and not farm.state.tasks_open,"Pay old completed group")
	check(farm.state.counts.sunroot==13 and farm.state.counts.berrybean==3 and farm.state.selected==1,"Preserve stock and selection")
	check(FileAccess.file_exists(save) and FileAccess.get_file_as_string(old)==JSON.stringify(data),"Upgrade without changing old save")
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
	check(farm.state.gold()==100 and hud.confirming=="watering_can","Preview only")
	tap(hud.close_button().get_center())
	check(not hud.gear_open and farm.state.gold()==100 and hud.confirming=="","Cancel upgrade")
	tap(hud.wallet().get_center())
	for i in [0,2,3]:
		tap(hud.buy_button(i).get_center())
		tap(hud.buy_button(i).get_center())
	check(farm.state.gold()==10 and farm.state.levels.helmet==2 and farm.state.power("watering_can")==7 and farm.state.defense()==7,"Upgrade different items")
	tap(hud.buy_button(1).get_center())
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
	check(farm.state.tilled[0]==3 and is_equal_approx(farm.state.watered[0],1.89),"Upgraded tools through joystick")
	farm.free()
	var final_state := Progress.new(save,old)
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
	check(Economy.water_percent(1)==5 and Economy.water_percent(2)==7 and Economy.water_percent(3)==9,"Gradual upgrades")
	check(Economy.water_percent(1,4)==9 and Economy.water_percent(1000,999)==Economy.WATER_TOTAL_CAP,"Future helper bonus")
	check(Economy.water_percent(1000)==Economy.WATER_TOOL_CAP,"Can cap")
	var legacy := {"counts":{"berrybean":3,"berrybean_seed":3,"sunroot":13,"sunroot_seed":6},
		"crops":["","","",""],"goals":Progress.GOALS,"income":{"first_steps":100},
		"levels":{"armor":1,"hoe":1,"sword":1,"watering_can":1},"manual":false,
		"planted":[0,0,0,0],"selected":4,
		"slots":["sunroot_seed","berrybean_seed","sunroot","berrybean","hoe","watering_can","sword","",""],
		"spending":{},"tasks_open":false,"tilled":[0,0,3,3],"version":3,"watered":[0,0,0,0]}
	var v3 := path+"-gear"
	var v4 := path+"-context"
	file = FileAccess.open(v3,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var moved := Progress.new(v4,v3)
	moved.restore()
	check(moved.migrated and moved.held()=="sunroot_seed" and moved.slots.count("")==5,"Clear equipped legacy tool")
	check(moved.needs_till==[true,true,false,false] and moved.tilled==[0,0,3,3],"Preserve previously tilled beds")
	check(moved.gold()==100 and moved.counts.sunroot==13 and moved.new_reward==0,"Legacy ledger")
	check(moved.tend(2,200.125)=="Planted" and moved.tend(0,200.25)=="Tilled","Legacy preparation remains usable")
	check(moved.save() and FileAccess.get_file_as_string(v3)==JSON.stringify(legacy),"Preserve original v3")
	var resumed := Progress.new(v4,v3)
	resumed.restore()
	check(not resumed.migrated and resumed.needs_till==[false,true,false,false] and resumed.planted[2]==200.125,"Save individual beds")
	legacy.planted[2]=200
	legacy.crops[2]="sunroot"
	legacy.watered[2]=5
	legacy.levels.watering_can=2
	legacy.spending.watering_can=30
	var watered := Progress.new(path)
	check(watered._load_data(legacy) and watered.gold()==70 and watered.levels.watering_can==2,"Existing upgrades")
	check(watered.tend(2,201)=="Growing" and watered.remaining(2,201)==21,"Legacy watering preserved")
	check(resumed.tend(2,201)=="Watered" and resumed.upgrade(Progress.CAN),"Upgrade after watering")
	check(is_equal_approx(resumed.watered[2],1.35) and resumed.tend(2,202)=="Growing","No retroactive changes")
	var v5 := path+"-pieces"
	var v4_old := path+"-legacy"
	legacy.version = 4
	legacy.needs_till = [true,true,false,false]
	legacy.slots = ["sunroot_seed","berrybean_seed","sunroot","berrybean","","","","",""]
	legacy.spending = {"hoe":30,"armor":30,"watering_can":30}
	legacy.levels.armor = 2
	legacy.levels.hoe = 2
	file = FileAccess.open(v4_old,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	var split := Progress.new(v5,v4_old)
	split.restore()
	check(split.migrated and split.gold()==40 and split.income.hoe_refund==30,"Exact old hoe refund")
	check(split.levels.chestplate==2 and split.spending.chestplate==30 and split.defense()==6,"Old armor mapped once")
	check(split.levels.size()==7 and not split.levels.has("hoe") and not split.levels.has("armor"),"No legacy gear")
	check(not split.upgrade(Progress.HOE) and split.gold()==40 and split.price(Progress.HOE)==0,"Hoe cannot be bought")
	check(split.needs_till==legacy.needs_till and split.watered[2]==5,"Old farm state unaffected")
	check(split.save() and FileAccess.get_file_as_string(v4_old)==JSON.stringify(legacy),"Read-only conversion")
	var stable := Progress.new(v5,v4_old)
	stable.restore()
	check(not stable.migrated and stable.gold()==40 and stable.defense()==6,"No repeat refund")
	check(stable.upgrade(Progress.GLOVES) and stable.gold()==10 and stable.defense()==7,"Gloves defense")
	var parts := Progress.new(v5)
	parts.restore()
	check(parts.levels.gloves==2 and parts.levels.helmet==1 and parts.levels.chestplate==2 and parts.levels.boots==1,"Persist independent levels")
	var armor := Progress.new(path)
	armor.income.first_steps = 200
	check(armor.defense()==5,"Starting defense")
	for part in Progress.ARMOR_PARTS:
		var prior := armor.defense()
		check(armor.upgrade(part) and armor.defense()==prior+1 and armor.spending[part]==30,"Upgrade "+part)
	check(armor.gold()==80 and armor.defense()==9,"Combined defense")
	snapshot.spending.erase("sword")
	snapshot.version=5
	snapshot.levels.erase("shield")
	var shield := Progress.new(path)
	check(shield._load_data(snapshot) and shield.levels.shield==1 and shield.gold()==50,"Old v5 free shield")
	var before := shield.defense()
	check(shield.upgrade("shield") and shield.gold()==20 and shield.defense()==before+1,"Upgrade shield")
	var again := Progress.new(path)
	again.restore()
	check(again.levels.shield==2 and again.spending.shield==30 and again.defense()==before+1,"Restore shield")
	for filename in [path,path+".backup",old,save,save+".backup",v3,v4,v4+".backup",v4_old,v5,v5+".backup"]:
		DirAccess.remove_absolute(filename)
	print("ECONOMY TESTS: %d checks, %d failures" % [totals,failures])
	quit(1 if failures else 0)
