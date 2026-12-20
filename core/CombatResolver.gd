extends RefCounted
const D = preload("res://data/GameDefs.gd")
const Army = preload("res://entities/ArmyStack.gd")
const MapData = preload("res://map/MapManager.gd")

static func contact(a:Army,b:Army) -> bool:
	if a.side==b.side:
		return false
	if a.progress==0 and b.progress==0:
		return a.at==b.at
	if a.path.is_empty() or b.path.is_empty():
		return false
	if a.at==b.path[0] and b.at==a.path[0]:
		return a.progress+b.progress>=1
	return a.at==b.at and a.path[0]==b.path[0] and absf(a.progress-b.progress)<0.025

static func engage(armies:Array[Army]) -> void:
	for a:Army in armies:
		a.fighting = false
	for a:Army in armies:
		for b:Army in armies:
			if contact(a,b):
				a.fighting = true
				b.fighting = true

static func strike(a:Army,b:Army,ranged:bool) -> float:
	var counts:Dictionary = {}
	var armor:String = ""
	for u:Dictionary in b.units:
		var kind:String = D.UNITS[u.key].armor
		counts[kind] = counts.get(kind,0)+1
		if counts[kind]>counts.get(armor,0):
			armor = kind
	var hits:Array[float] = []
	for u:Dictionary in a.units:
		if ranged and u.key!="artillery":
			continue
		var def:Dictionary = D.UNITS[u.key]
		hits.append(def.attack[armor]*u.hp/def.hp)
	hits.sort()
	var damage:float = 0
	for i:int in mini(10,hits.size()):
		damage += hits[-1-i]
	return damage*randf_range(0.85,1.15)

# Acumula antes de aplicar para garantir ataques simultâneos.
static func tick(armies:Array[Army],m:MapData,shoot:Callable=Callable()) -> void:
	var damage:Dictionary = {}
	for a:Army in armies:
		a.firing = false
		if a.progress>0 and not a.fighting:
			continue
		for b:Army in armies:
			if a.side==b.side:
				continue
			var ranged:bool = not a.fighting
			if ranged:
				if b.progress>0 or not m.lands[a.at].neighbors.has(b.at):
					continue
			elif not contact(a,b):
				continue
			var hit := strike(a,b,ranged)
			var p := m.lands[b.at]
			if b.progress==0 and p.owner_id==b.side:
				hit *= 1-0.25*p.buildings.get("fortification",0)
			a.firing = ranged and hit>0
			if hit>0 and shoot.is_valid():
				shoot.call(a,b,ranged)
			damage[b] = damage.get(b,0.0)+hit
			break
	for b:Army in damage:
		b.take_damage(damage[b])
