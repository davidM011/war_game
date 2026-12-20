extends Node3D
const Land=preload("res://visual/ProvinceTerrain3D.gd")
const Kit=preload("res://visual/Kit.gd")
const FILE:="res://models/truck.glb"
var time:float=0
var vehicle:=Node3D.new()
var moving:bool=true
var road:Array[Vector3]=[]

func set_route(terrain:Land,id:int)->void:
	var p:=terrain.world.lands[id]
	var start:=terrain.centers[id]
	var dest:Vector2=terrain.centers[p.neighbors[0]]
	for n:int in p.neighbors:
		if terrain.world.lands[n].owner_id==p.owner_id:
			dest=terrain.centers[n]
			break
	var dir:Vector2=(dest-start).normalized()
	for i:int in 61:
		# A carroceria deve ficar além da trincheira mesmo no retorno.
		var v:Vector2=start+dir*lerpf(3.22,maxf(3.75,start.distance_to(dest)*.46),i/60.0)
		road.append(terrain.surface(v,.043)-get_parent_node_3d().position)
	_process(0)

var imported:bool=false

func _ready()->void:
	add_child(vehicle)
	imported=load_vehicle()
	if not imported:
		build()
	_process(0)

# Lê o GLB também na primeira execução sem depender do importador do editor.
func load_vehicle()->bool:
	if not FileAccess.file_exists(FILE) and not ResourceLoader.exists(FILE):
		return false
	var model:Node3D
	if ResourceLoader.exists(FILE):
		var packed:=load(FILE) as PackedScene
		if packed:
			model=packed.instantiate() as Node3D
	if not model:
		var doc:=GLTFDocument.new()
		var state:=GLTFState.new()
		if doc.append_from_file(FILE,state)!=OK:
			return false
		model=doc.generate_scene(state) as Node3D
	if not model:
		return false
	vehicle.add_child(model)
	var bounds:=AABB()
	for child:Node in model.find_children("*","MeshInstance3D",true,false):
		var mesh:=child as MeshInstance3D
		var box:AABB=vehicle.global_transform.affine_inverse()*mesh.global_transform*mesh.get_aabb()
		bounds=bounds.merge(box) if bounds.has_volume() else box
	if not bounds.has_volume():
		model.queue_free()
		return false
	var size:=.74/maxf(bounds.size.x,bounds.size.z)
	model.scale*=size
	model.position-=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*size
	if bounds.size.x>bounds.size.z:
		vehicle.rotation.y=PI*.5
	return true

func build()->void:
	var k:=Kit.new()
	var olive:=Color("56623b")
	var dark:=Color("232931")
	var canvas:=Color("988c64")
	k.box(Vector3(0,.127,0),Vector3(.326,.083,.84),dark)
	k.box(Vector3(0,.227,-.33),Vector3(.32,.147,.202),olive)
	k.box(Vector3(0,.271,-.142),Vector3(.35,.243,.187),olive)
	k.box(Vector3(0,.326,-.147),Vector3(.354,.092,.19),Color("244859"))
	k.box(Vector3(0,.394,-.149),Vector3(.376,.034,.216),olive)
	k.box(Vector3(0,.197,.2),Vector3(.375,.133,.48),olive)
	k.box(Vector3(0,.318,.2),Vector3(.347,.212,.466),canvas)
	for i:int in 6:
		k.box(Vector3(i*.039-.098,.227,-.435),Vector3(.021,.11,.016),dark)
	for s:int in [-1,1]:
		k.box(Vector3(.14*s,.223,-.441),Vector3(.048,.041,.024),Color("ffd585"))
		k.box(Vector3(.091*s,.445,.2),Vector3(.192,.048,.474),canvas,Vector3(0,0,-s*.29))
		k.box(Vector3(.188*s,.279,-.144),Vector3(.033,.23,.025),olive)
		for z:float in [-.294,.139,.32]:
			k.tube(Vector3(.174*s,.089,z),.089,.075,dark,-1,Vector3(0,0,PI/2),14)
			k.tube(Vector3(.174*s,.089,z),.049,.086,olive,-1,Vector3(0,0,PI/2))
	k.mount(vehicle,.32)

func _process(delta:float)->void:
	if moving:
		time=fmod(time+delta*.68,TAU)
	if road.size()<2:
		return
	var t:=clampf((1.-cos(time))*30.,0,59.999)
	var i:=floori(t)
	position=road[i].lerp(road[i+1],t-i)
	var forward:Vector3=road[i+1]-road[i]
	if time>=PI:
		forward=-forward
	if forward.length_squared()>.000001:
		look_at(global_position+forward)
