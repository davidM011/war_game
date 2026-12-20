extends RefCounted
const D = preload("res://data/GameDefs.gd")
const MapData = preload("res://map/MapManager.gd")
var side:int
var at:int
var path:Array[int] = []
var progress:float = 0
var units:Array[Dictionary] = []
var fighting:bool = false
var firing:bool = false
var model:Node3D
var marker:Polygon2D
var count_label:Label
var health:ColorRect
var line:Line2D

func recruit(key:String) -> void:
	units.append({"key":key,"hp":float(D.UNITS[key].hp)})

func speed() -> float:
	var slow:float = INF
	for u:Dictionary in units:
		slow = minf(slow,D.UNITS[u.key].speed)
	return slow

func hp(full:bool=false) -> float:
	var sum:float = 0
	for u:Dictionary in units:
		sum += D.UNITS[u.key].hp if full else u.hp
	return sum

func position_on(m:MapData) -> Vector2:
	var origin := m.lands[at].center
	return origin if path.is_empty() else origin.lerp(m.lands[path[0]].center,progress)

func order(m:MapData,dest:int) -> void:
	if fighting:
		return
	# Uma ordem durante a marcha preserva o trecho já iniciado.
	if progress>0:
		path = [path[0]] + m.route(path[0],dest)
	else:
		path = m.route(at,dest)

func advance(m:MapData,dt:float) -> void:
	if fighting or path.is_empty():
		return
	progress += dt*speed()/m.lands[at].center.distance_to(m.lands[path[0]].center)
	if progress>=1:
		at = path.pop_front()
		progress = 0

func take_damage(amount:float) -> void:
	while amount>0 and not units.is_empty():
		var hit:float = minf(amount,units[0].hp)
		units[0].hp -= hit
		amount -= hit
		if units[0].hp<=0:
			units.pop_front()
