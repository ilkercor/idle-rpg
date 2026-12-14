extends SceneTree

const Companion = preload("res://companion.gd")
const Battle = preload("res://expedition.gd")
const Progress = preload("res://progress.gd")
const Yard = preload("res://training_yard.gd")
const Care = preload("res://care.gd")
var totals := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	totals += 1
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var c := Companion.new()
	var s := Progress.new("user://yard-test")
	c.state=s
	root.add_child(c)
	var now := Time.get_unix_time_from_system()
	s.dawn=now
	s.nest.pets.clear()
	var team: Array = s.dungeon.team.duplicate()
	for kind in Battle.TEAM+Battle.SPECIAL:
		s.add_pet(kind)
		var count: int = s.nest.pets.size()
		var rest := c.yard_layout(now)
		var cushions := [0,0,0]
		var grass := 0
		var selectable := true
		for p in rest:
			var at: Vector2 = p.at-Yard.ORIGIN
			if at in Yard.GRASS:
				grass+=1
			else:
				for lane in 3:
					if absf(at.x-Yard.LANES[lane])<24: cushions[lane]+=1
			if c.pet_at(p.at-Vector2(0,10))!=p.index: selectable=false
		check(rest.size()==count and rest.all(func(p): return p.mode=="sleep"),"All asleep %d"%count)
		check(grass==maxi(0,count-6) and cushions.max()<=2 and cushions.max()-cushions.min()<=1,"Share beds %d"%count)
		check(selectable,"Separate sleeping hit targets %d"%count)
		await process_frame
		for pet in s.nest.pets: pet.fed_day=s.day_number(now)
		var trained := {}
		var balanced := true
		var clickable := true
		for turn in 9:
			c.clock=turn*Yard.ROUND_TIME+3
			var places := {}
			var group := c.yard_layout(now)
			for p in group:
				places[p.lane]=true
				if p.mode=="train": trained[p.index]=true
				if c.pet_at(p.at-Vector2(0,10*p.scale))!=p.index: clickable=false
			if places.size()!=count or group.filter(func(p): return p.mode=="train").size()!=mini(3,count):
				balanced=false
		check(balanced and trained.size()==count,"Fair rotation %d"%count)
		check(clickable,"Select watchers and trainees %d"%count)
		for pet in s.nest.pets: pet.fed_day=0
	for pet in s.nest.pets: pet.fed_day=s.day_number(now)
	c.clock=15
	check(c.yard_layout(now).filter(func(p): return p.mode=="pair").size()==2,"Paired exercise")
	await process_frame
	c.clock=24.8
	check(c.yard_layout(now).filter(func(p): return p.mode=="swap").size()==6,"Three pairs switching")
	await process_frame
	c.clock=29
	s.dungeon.run={"started":now-10,"levels":[1,1,1]}
	s.nest.forge.worker=Battle.SPECIAL[0]
	Care.admit(s.dungeon.ward,Battle.SPECIAL[1],now,180)
	s.nest.pets[5].fed_day=0
	var mixed := c.yard_layout(now)
	check(mixed.size()==4 and mixed.all(func(p): return p.index>=5),"Exclude dispatched team, worker and patient")
	check(mixed.filter(func(p): return p.mode=="sleep").size()==1,"Mixed sleeping and training")
	check(s.dungeon.team==team and s.nest.pets.all(func(p): return p.training==0),"No team or power changes")
	c.free()
	print("YARD TESTS: %d checks, %d failures"%[totals,failures])
	quit(1 if failures else 0)
