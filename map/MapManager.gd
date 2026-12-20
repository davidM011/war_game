extends RefCounted
const Province = preload("res://map/Province.gd")
const NAMES := ["Alvor","Cedro","Mirante","Serra","Estrela","Porto","Vale","Pinhais","Duna","Bruma","Lago","Passo","Ferro","Aurora"]
var lands:Array[Province] = []
var graph := AStar2D.new()

func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 904
	for row:int in 3:
		var count:int = 4 if row == 1 else 5
		for col:int in count:
			var p := Province.new()
			p.id = lands.size()
			p.name = NAMES[p.id]
			p.center = Vector2(346+(col+0.5)*1064/count+rng.randf_range(-21,21),132+(row+0.5)*222+rng.randf_range(-26,26))
			p.home = 1 if p.id in [0,1,5,9,10] else (2 if p.id in [3,4,8,12,13] else 0)
			p.owner_id = p.home
			p.is_urban = p.id in [1,3,10,12]
			p.base_production = {"money":2.0 if p.is_urban else 1.2,"supplies":1.0,"oil":1.4 if row==1 else 0.5,"manpower":0.65}
			lands.append(p)
			graph.add_point(p.id,p.center,1.0 if p.is_urban else 1.12)
	for p:Province in lands:
		p.polygon = PackedVector2Array([Vector2(346,132),Vector2(1410,132),Vector2(1410,798),Vector2(346,798)])
		for q:Province in lands:
			if p != q:
				p.polygon = clip(p.polygon,(p.center+q.center)/2,q.center-p.center)
		# O vizinho de cada lado é o segundo centro equidistante no ponto médio.
		for i:int in p.polygon.size():
			var mid:Vector2 = (p.polygon[i]+p.polygon[i-1])/2
			for q:Province in lands:
				if q.id > p.id and absf(mid.distance_to(p.center)-mid.distance_to(q.center)) < 0.001 and not p.neighbors.has(q.id):
					p.neighbors.append(q.id)
					q.neighbors.append(p.id)
					graph.connect_points(p.id,q.id)

# Recorte de Voronoi pelo semiplano mais próximo do centro.
func clip(poly:PackedVector2Array,mid:Vector2,normal:Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i:int in poly.size():
		var a := poly[i-1]
		var b := poly[i]
		var da := (a-mid).dot(normal)
		var db := (b-mid).dot(normal)
		if (da<0) != (db<0):
			out.append(a.lerp(b,da/(da-db)))
		if db<0:
			out.append(b)
	return out

func route(start:int,dest:int) -> Array[int]:
	var ids:Array[int] = []
	for i:int in graph.get_id_path(start,dest):
		if i != start:
			ids.append(i)
	return ids
