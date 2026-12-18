extends RefCounted

const Economy = preload("res://economy.gd")
const Care = preload("res://care.gd")
const TANK := "mosshell_egg"
const FIGHTER := "fangsy_egg"
const HEALER := "puffina_egg"
const TEAM := [TANK,FIGHTER,HEALER]
const SKILLS := ["Shell  ·  Blocks 70% for 3s every 8s","Frenzy  ·  3× damage every fifth hit","Bloom  ·  Heal weakest ally every 6s"]
const COST := 6
const SPECIAL := ["briaruff","tidewhim","glimclaw","flaruffin","rimepuff","crowndusk"]
const SLOTS := [0,2,1,1,0,2]
const RARITY := ["Uncommon","Rare","Rare","Epic","Epic","Legendary"]
const CHANCE := [7,6,5,4,3,2]
const TALENTS := ["Thorns  ·  Reflects half the damage","Ripple  ·  Heals every 4s","Prism  ·  3× every fourth hit","Blaze  ·  Double damage to bosses","Frost  ·  Blocks 70% for 5s every 8s","Crown  ·  Double healing"]
const REGIONS := ["Mossy Caverns","Sunken Ruins","Crystal Depths","Ember Hollow","Frozen Abyss","Forgotten Kingdom"]
const FOES := ["Bramble Slime","Reef Wisp","Quartz Imp","Ember Bat","Frost Puff","Dusk Shade"]
const BOSSES := ["Root King","Tide Keeper","Crystal Golem","Cinder Lord","Ice Warden","Crown Phantom"]
const WALK := 8

static func slot(kind: String) -> int:
	var zone := SPECIAL.find(kind)
	return SLOTS[zone] if zone>=0 else TEAM.find(kind)

static func skill(kind: String) -> String:
	return TALENTS[SPECIAL.find(kind)] if kind in SPECIAL else SKILLS[slot(kind)]

static func chance(stage: int) -> int:
	return CHANCE[region(stage)]*(4 if stage%10==0 else 1)

const REGION_SIZE := 50

static func region_start(stage: int) -> int:
	return stage-(stage-1)%REGION_SIZE

static func region_end(stage: int,best: int) -> int:
	return mini(best,region_start(stage)+REGION_SIZE-1)

static func region(floor_id: int) -> int:
	return floori((floor_id-1)/float(REGION_SIZE))%REGIONS.size()

static func enemy(floor_id: int) -> String:
	return (BOSSES if floor_id%10==0 else FOES)[region(floor_id)]

static func enemy_hp(floor_id: int) -> int:
	var base := 68+floor_id*12
	return base*3 if floor_id%100==0 else (base*2 if floor_id%10==0 else base)

static func max_hp(slot: int,level: int) -> int:
	return int([130,78,66][slot])+int([24,13,11][slot])*(level-1)

static func attack(slot: int,level: int) -> int:
	return int([9,13,6][slot])+int([2,3,2][slot])*(level-1)

static func defense(slot: int,level: int) -> int:
	return int([5,2,1][slot])+level-1

static func start(levels: Array,mode: String,stage: int,now: float,team: Array=TEAM) -> Dictionary:
	var hp := []
	for i in TEAM.size():
		hp.append(max_hp(i,levels[i]) if levels[i]>0 else 0)
	return {"team":team.duplicate(),"shards":{},"levels":levels,"hp":hp,"mode":mode,"start":stage,"floor":stage,"wins":0,"gold":0,
		"started":now,"tick":0,"round":0,"enemy_hp":enemy_hp(stage)}

# One shared second-by-second timeline for watching, background play and offline catch-up.
# Slots always resolve in team order, so reopening the game cannot reroll a fight.
static func turn(run: Dictionary) -> Dictionary:
	var stage := int(run.floor)
	run.round += 1
	var t := int(run.round)
	var hp: Array = run.hp
	var team: Array = run.team
	var order: Array = run.get("order",[0,1,2])
	var hits := [0,0,0]
	var event := {"hits":hits,"target":-1,"damage":0,"heal":-1,"amount":0,"stage":stage,"gold":0}
	for i in order:
		if hp[i]<=0:
			continue
		var level := int(run.levels[i])
		if i==2 and t%(4 if team[i]=="tidewhim" else 6)==0:
			var weakest := -1
			var ratio := 1.0
			for j in TEAM.size():
				if hp[j]<=0: continue
				var fraction := float(hp[j])/max_hp(j,run.levels[j])
				if fraction<ratio:
					weakest = j
					ratio = fraction
			if weakest>=0:
				var amount := mini(max_hp(weakest,run.levels[weakest])-int(hp[weakest]),(12+4*level)*(2 if team[i]=="crowndusk" else 1))
				hp[weakest] += amount
				event.heal = weakest
				event.amount = amount
		if i!=1 and t%2==0:
			continue
		var damage := attack(i,level)
		if i==1 and team[i]=="flaruffin" and stage%10==0: damage *= 2
		if i==1 and t%(4 if team[i]=="glimclaw" else 5)==0:
			damage *= 3
		elif (run.tick+stage+3*i)%13==0:
			damage *= 2
		hits[i] = damage
		run.enemy_hp -= damage
		if run.enemy_hp<=0:
			break
	var front := -1
	for i in order:
		if hp[i]>0:
			front = i
			break
	if run.enemy_hp>0 and t%2==0 and front==0 and team[0]=="briaruff":
		var reflected := ceili(incoming(run,stage,0,t)*0.5)
		run.enemy_hp -= reflected
		hits[0] += reflected
	if run.enemy_hp<=0:
		event.gold = Economy.floor_reward(stage)
		run.gold += event.gold
		run.wins += 1
		if run.mode=="push":
			run.floor += 1
		elif run.has("last"):
			run.floor = run.start if stage>=run.last else stage+1
		run.round = 0
		run.enemy_hp = enemy_hp(run.floor)
		for i in TEAM.size():
			if hp[i]>0:
				var cap := max_hp(i,run.levels[i])
				hp[i] = mini(cap,hp[i]+ceili(cap*0.10))
	elif t%2==0 and front>=0:
		var damage := incoming(run,stage,front,t)
		hp[front] = maxi(0,hp[front]-damage)
		event.target = front
		event.damage = damage
	return event

static func incoming(run: Dictionary, stage: int, i: int, t: int) -> int:
	var power := 9+stage
	if stage%10==0: power += 4+floori(stage*0.25)
	var damage := maxi(1,power-defense(i,run.levels[i]))
	if i==0 and (t-1)%8<(5 if run.team[0]=="rimepuff" else 3):
		damage = ceili(damage*0.3)
	return damage

static func finish(data: Dictionary,now: float,boost: Dictionary={}) -> void:
	var run: Dictionary = data.run
	if run.hp.max()>0: return
	var recovery: int = Care.RECOVERY[1] if run.floor%10==0 else Care.RECOVERY[0]
	Care.discharge(data.ward,now)
	for i in TEAM.size():
		if run.levels[i]>0 and run.hp[i]==0:
			Care.admit(data.ward,run.team[i],now,recovery,boost)
	data.report = {"shards":run.shards,"reason":"Defeat","mode":run.mode,"start":run.start,"floor":run.floor,"wins":run.wins,
		"gold":run.gold,"elapsed":maxi(0,floori(now-run.started)),"recovery":recovery}
	data.run = {}

static func advance(data: Dictionary,now: float,boost: Dictionary={}) -> Dictionary:
	var run: Dictionary = data.run
	var elapsed := floori(now-run.started)
	var event := {}
	while run.tick<elapsed:
		run.tick += 1
		if run.tick<=WALK:
			continue
		event = turn(run)
		if event.gold>0:
			var stage := int(event.stage)
			# Stable per victory across offline catch-up, reload and failed checkpoints.
			var roll := hash([floori(run.started),stage,int(run.wins)])%100
			if (stage%10==0 and stage>data.best) or roll<chance(stage):
				var kind: String = SPECIAL[region(stage)]
				event.shard = kind
				for wallet in [data.shards,run.shards]:
					wallet[kind] = int(wallet.get(kind,0))+1
			data.best = maxi(data.best,event.stage)
		if run.hp.max()==0:
			finish(data,run.started+run.tick,boost)
			return event
	return event

static func fresh() -> Dictionary:
	return {"team":TEAM.duplicate(),"shards":{},"best":0,"ward":[],"run":{},"report":{}}

static func valid_numbers(d: Dictionary,keys: Array) -> bool:
	for key in keys:
		var value = d.get(key)
		if not (value is int or value is float) or not is_finite(value) or value<0 or value!=int(value):
			return false
	return true

static func valid(data: Variant) -> bool:
	if not data is Dictionary or not valid_numbers(data,["best"]) or not data.get("run") is Dictionary or not data.get("report") is Dictionary:
		return false
	var team = data.get("team",TEAM)
	if not team is Array or team.size()!=3: return false
	for i in 3:
		if not team[i] is String or slot(team[i])!=i: return false
	if data.run.get("team",TEAM)!=team and not data.run.is_empty(): return false
	for record in [data,data.run,data.report]:
		var wallet = record.get("shards",{})
		if not wallet is Dictionary or not valid_numbers(wallet,wallet.keys()): return false
		for kind in wallet:
			if kind==Care.MEDIC and is_same(record,data) and int(wallet[kind]) in [0,COST]: continue
			if kind not in SPECIAL: return false
	var until = data.get("heal_until",0)
	if not (until is float or until is int) or not is_finite(until) or until<0:
		return false
	var report: Dictionary = data.report
	if not report.is_empty():
		if report.get("reason") not in ["Defeat","Dawn","Recall"] or report.get("mode") not in ["push","farm"] or not valid_numbers(report,["floor","start","wins","gold","elapsed","recovery"]):
			return false
	var r: Dictionary = data.run
	if r.is_empty(): return true
	if r.get("mode") not in ["push","farm"] or not valid_numbers(r,["floor","start","tick","round","enemy_hp","wins","gold"]):
		return false
	var started = r.get("started")
	if not (started is float or started is int) or not is_finite(started) or started<0: return false
	if r.floor<1 or r.enemy_hp<1:
		return false
	if r.mode=="push" and (r.floor!=data.best+1 or r.start+r.wins!=r.floor): return false
	if r.mode=="farm":
		var last = r.get("last",r.start)
		if r.has("last") and not valid_numbers(r,["last"]): return false
		if r.start<1 or last<r.start or last>region_end(r.start,data.best): return false
		if r.floor!=r.start+int(r.wins)%int(last-r.start+1): return false
	if r.has("order"):
		if not r.order is Array or r.order.size()!=3: return false
		for i in 3:
			if not r.order.has(i) and not r.order.has(float(i)): return false
	for key in ["levels","hp"]:
		if not r.get(key) is Array or r[key].size()!=3: return false
		for n in r[key]:
			if not (n is int or n is float) or not is_finite(n) or n<0 or n!=int(n): return false
	for i in TEAM.size():
		if r.levels[i]==0 and r.hp[i]!=0: return false
		if r.hp[i]>max_hp(i,r.levels[i]): return false
	return r.hp.max()>0
