extends Node3D
const D = preload("res://data/GameDefs.gd")
const Province = preload("res://map/Province.gd")
const MapData = preload("res://map/MapManager.gd")
const Army = preload("res://entities/ArmyStack.gd")
const Combat = preload("res://core/CombatResolver.gd")
const Clock = preload("res://core/SimulationClock.gd")
const AI = preload("res://ai/SimpleAI.gd")
const HUD = preload("res://ui/GameHUD.gd")
const Land=preload("res://visual/ProvinceTerrain3D.gd")
const Atmosphere=preload("res://visual/Environment3D.gd")
const Props=preload("res://visual/MapPropsGenerator.gd")
const District=preload("res://visual/Building3D.gd")
const Unit=preload("res://visual/ArmyUnit3D.gd")
const Camera=preload("res://visual/TacticalCamera3D.gd")
const FX=preload("res://visual/CombatVFX3D.gd")
var camera:=Camera.new()
var terrain:=Land.new()
var fx:=FX.new()
var overlay:=Node2D.new()
var world := MapData.new()
var clock := Clock.new()
var hud := HUD.new()
var armies:Array[Army] = []
var focus:Province
var selected:Army
var stock:Array[Dictionary] = [{}]
var rates:Array[Dictionary] = [{},{},{}]
var vp:Array[int] = [0,0,0]
var winner:int = 0
var city_open:bool=false
var saved_target:Vector3
var saved_zoom:float
var saved_yaw:float

func visit_city(id:int)->void:
	var city:=world.lands[id]
	if winner or not city.is_urban or city.owner_id!=1:
		return
	if not city_open:
		saved_target=camera.target
		saved_zoom=camera.desired
		saved_yaw=camera.yaw
	city_open=true
	selected=null
	focus=city
	camera.yaw=0
	camera.target=city.district.position+Vector3(.18,-.29,0)
	camera.desired=5.85
	hud.tab=0
	render()

func leave_city()->void:
	if not city_open:
		return
	city_open=false
	camera.target=saved_target
	camera.desired=saved_zoom
	camera.yaw=saved_yaw
	hud.refresh()

var war:bool=false

func readiness(side:int)->Vector3i:
	var result:=Vector3i.ZERO
	for p:Province in world.lands:
		if p.owner_id==side:
			result.x+=int(p.buildings.has("industry"))
			result.y+=int(p.truck)
	for a:Army in armies:
		if a.side==side:
			result.z+=a.units.size()
	return result

func mobilize()->void:
	var r:=readiness(1)
	if war or r.x<1 or r.y<1 or r.z<2:
		return
	war=true
	hud.note.text="Guerra declarada. Controle três cidades douradas para vencer."
	render()

var previous:int = 1

func _ready() -> void:
	add_child(camera)
	add_child(terrain)
	terrain.setup(world)
	var air:=Atmosphere.new()
	add_child(air)
	air.setup(terrain.coast)
	var props:=Props.new()
	add_child(props)
	props.setup(terrain)
	add_child(fx)
	add_child(overlay)
	for side:int in [1,2]:
		stock.append({"money":1200.0,"supplies":850.0,"oil":500.0,"manpower":500.0})
	for p:Province in world.lands:
		p.district=District.new()
		add_child(p.district)
		p.district.position=terrain.point(terrain.centers[p.id])
		p.caption=HUD.label(overlay,Vector2.ZERO,"",16,HUD.GOLD if p.is_urban else Color.WHITE)
		p.caption.add_theme_constant_override("outline_size",6)
		p.caption.add_theme_color_override("font_outline_color",Color("101b28"))
		p.caption.size.x=156
		p.caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	focus=world.lands[1]
	add_child(hud)
	hud.setup(self)
	hud.note.text="Construa uma indústria e produza um caminhão. Em uma cidade, erga um quartel e treine duas tropas."
	economy(0)
	check_win()
	render()

func stroke(parent:Node,pts:PackedVector2Array,width:float,color:Color,z:int) -> Line2D:
	var l:=Line2D.new()
	l.points=pts
	l.width=width
	l.default_color=color
	l.z_index=z
	l.antialiased=true
	parent.add_child(l)
	return l

func spawn(side:int,id:int) -> Army:
	var a:=Army.new()
	a.at=id
	a.side=side
	armies.append(a)
	a.model=Unit.new()
	add_child(a.model)
	a.line=stroke(overlay,PackedVector2Array(),4,HUD.GOLD,5)
	a.marker=Polygon2D.new()
	a.marker.polygon=PackedVector2Array([Vector2(-29,-17),Vector2(29,-17),Vector2(29,11),Vector2(22,18),Vector2(-29,18)])
	a.marker.z_index=6
	overlay.add_child(a.marker)
	a.count_label=HUD.label(a.marker,Vector2(-29,-16),"",17)
	a.count_label.size.x=58
	a.count_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	HUD.rect(a.marker,Vector2(-24,9),Vector2(46,4),Color("102232"))
	a.health=HUD.rect(a.marker,Vector2(-24,9),Vector2(46,4),HUD.MINT)
	return a

func render() -> void:
	for p:Province in world.lands:
		var active:bool=selected==null and focus==p
		terrain.paint(p.id,p.owner_id,active)
		var district:=p.district as District
		var dir:=(terrain.centers[p.neighbors[0]]-terrain.centers[p.id]).normalized()
		district.sync(p,dir)
		if district.truck and district.truck.road.is_empty():
			district.truck.set_route(terrain,p.id)
		if district.work:
			district.work.rotation.y=sin(clock.steps*.035)*.89
		p.caption.text=("%s%s  %d%%"%["◆ " if p.is_urban else "",p.name,p.morale])
	if city_open and (focus.owner_id!=1 or selected!=null):
		leave_city()
	layout_armies()
	project()
	hud.refresh()

func layout_armies()->void:
	var slots:Dictionary={}
	for a:Army in armies:
		var v:=Land.xy(a.position_on(world))
		var key:=v.snapped(Vector2.ONE*.55)
		var slot:int=slots.get(key,0)
		slots[key]=slot+1
		v+=Vector2([0,1.58,-1.58][slot%3],floorf(slot/3.0)*1.1)
		var model:=a.model as Unit
		model.position=terrain.surface(v,.043)
		model.sync(a)
		if a.progress==0 and a.path.is_empty() and not a.fighting and not a.firing:
			model.rotation.y=0
			model.aim(model.position+Vector3(-1 if a.side==1 else 1,0,-1))
		if not a.path.is_empty() and not a.fighting:
			var dir:=terrain.centers[a.path[0]]-v
			model.rotation.y=atan2(-dir.x,-dir.y)
			model.aim(terrain.point(terrain.centers[a.path[0]]))
		a.marker.color=Color("117dd8") if a.side==1 else Color("dd4045")
		if a==selected:
			a.marker.color=Color("bc8124")
		a.count_label.text=("! " if a.fighting or a.firing else "")+str(a.units.size())
		a.health.size.x=46*a.hp()/a.hp(true)

func screen(pos:Vector3)->Vector2:
	if camera.is_position_behind(pos):
		return Vector2(-1000,-1000)
	return camera.unproject_position(pos)

func project()->void:
	for p:Province in world.lands:
		p.caption.visible=camera.distance>12 and not p.is_urban
		if p.is_urban:
			hud.place_city(p,screen(p.district.position))
		p.caption.position=screen(p.district.position)+Vector2(-78,16)
	var used:Array[Vector2]=[]
	for a:Army in armies:
		var pos:=screen(a.model.position+Vector3.UP*.72)-Vector2(0,18)
		for i:int in armies.size():
			var overlap:bool=false
			for prior:Vector2 in used:
				if absf(prior.x-pos.x)<61 and absf(prior.y-pos.y)<37:
					overlap=true
					break
			if not overlap:
				break
			pos.y-=38
		used.append(pos)
		a.marker.position=pos
		a.line.clear_points()
		if selected==a and not a.path.is_empty():
			a.line.add_point(screen(a.model.position))
			for id:int in a.path:
				var dest:=terrain.point(terrain.centers[id])
				if camera.is_position_behind(dest):
					break
				a.line.add_point(screen(dest))

func shoot(a:Army,b:Army,ranged:bool)->void:
	var dest:=b.model.position+Vector3.UP*.23
	if not ranged:
		var delta:=dest-a.model.position
		a.model.rotation.y=atan2(-delta.x,-delta.z)
	var start:Vector3=(a.model as Unit).fire(dest,ranged)
	fx.shot(start,dest,ranged)

func _unhandled_input(event:InputEvent) -> void:
	if winner:
		return
	if event.is_action_pressed("ui_cancel"):
		leave_city()
		return
	camera.navigate(event)
	if event.is_action_pressed("ui_select"):
		set_speed(previous if clock.speed==0 else 0)
	if not event is InputEventMouseButton or not event.pressed:
		return
	if event.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		return
	var pos:Vector2=event.position
	if pos.x<330 or pos.y<86:
		return
	var id:int=-1
	var origin:=camera.project_ray_origin(pos)
	var ray:=camera.project_ray_normal(pos)
	var ground:=camera.cast(pos)
	var limit:float=INF if ground.is_empty() else origin.distance_to(ground.position)
	for a:Army in armies:
		var direct:bool=(a.model as Unit).hit_by(origin,ray,limit)
		if direct or Geometry2D.is_point_in_polygon(pos-a.marker.position,a.marker.polygon):
			if event.button_index==MOUSE_BUTTON_LEFT:
				selected=a
				render()
				return
			id=a.at
	if id<0 and not ground.is_empty():
		id=ground.collider.get_meta("province")
	if id<0:
		return
	if event.button_index==MOUSE_BUTTON_LEFT:
		if world.lands[id].is_urban and world.lands[id].owner_id==1:
			visit_city(id)
			return
		leave_city()
		selected=null
		focus=world.lands[id]
	elif selected!=null and selected.side==1:
		if not war:
			for n:int in world.route(selected.at,id):
				if world.lands[n].owner_id!=1:
					hud.note.text="Em paz, use apenas rotas dentro das suas fronteiras."
					return
		selected.order(world,id)
		hud.note.text="Em combate" if selected.fighting else "Ordem de marcha · "+world.lands[id].name
	render()

func set_speed(value:int) -> void:
	if winner==0:
		clock.speed=value
		if value>0:
			previous=value
		hud.refresh()

func split_army() -> void:
	if selected==null or selected.side!=1 or selected.fighting or not selected.path.is_empty() or selected.units.size()<2:
		return
	var part:=spawn(1,selected.at)
	for i:int in floori(selected.units.size()/2.0):
		part.units.append(selected.units.pop_back())
	selected=part
	render()

func can_buy(p:Province,key:String,side:int) -> bool:
	if winner or not p.is_urban or p.owner_id!=side or p.production_queue.size()>=5:
		return false
	var d:=D.definition(key)
	if key in D.CIVIL:
		if p.truck or not p.buildings.has(d.requires):
			return false
		for job:Dictionary in p.production_queue:
			if job.key==key:
				return false
	elif key in D.UNITS:
		if not p.buildings.has(d.requires):
			return false
	else:
		if d.urban and not p.is_urban:
			return false
		var level:int=p.buildings.get(key,0)
		for j:Dictionary in p.production_queue:
			if j.key==key:
				level+=1
		if level>=d.max:
			return false
	for k:String in d.cost:
		if stock[side][k]<d.cost[k]:
			return false
	return true

func enqueue(p:Province,key:String,side:int) -> bool:
	if not can_buy(p,key,side):
		return false
	var d:=D.definition(key)
	for k:String in d.cost:
		stock[side][k]-=d.cost[k]
	p.production_queue.append({"key":key,"left":float(d.time)})
	return true

func purchase(key:String) -> void:
	if city_open and selected==null and enqueue(focus,key,1):
		render()

func produce(p:Province,dt:float) -> void:
	if p.production_queue.is_empty():
		return
	var job:Dictionary=p.production_queue[0]
	job.left-=dt
	if job.left>0.00001:
		return
	p.production_queue.pop_front()
	var k:String=job.key
	if k=="truck":
		p.truck=true
		return
	if k in D.BUILDINGS:
		p.buildings[k]=p.buildings.get(k,0)+1
		return
	for a:Army in armies:
		if a.at==p.id and a.side==p.owner_id and a.path.is_empty():
			a.recruit(k)
			return
	spawn(p.owner_id,p.id).recruit(k)

func economy(dt:float) -> void:
	for side:int in [1,2]:
		for k:String in D.RES:
			rates[side][k]=0.0
	for p:Province in world.lands:
		if p.owner_id:
			for k:String in D.RES:
				rates[p.owner_id][k]+=p.base_production[k]*p.factor()
	for a:Army in armies:
		for u:Dictionary in a.units:
			rates[a.side].money-=0.08
			rates[a.side].supplies-=0.05
			if u.key=="light_tank":
				rates[a.side].oil-=0.08
	for side:int in [1,2]:
		for k:String in D.RES:
			stock[side][k]=maxf(0,stock[side][k]+rates[side][k]*dt)

func check_win() -> void:
	vp.fill(0)
	for p:Province in world.lands:
		if p.is_urban:
			vp[p.owner_id]+=1
	for side:int in [1,2]:
		if vp[side]>=3:
			winner=side
			clock.speed=0
			hud.finish(side)
			return

func step() -> void:
	clock.steps+=1
	economy(Clock.DT)
	for p:Province in world.lands:
		produce(p,Clock.DT)
		if clock.steps%1200==0 and p.owner_id:
			p.morale=mini(100,p.morale+(5 if p.is_core else 10))
	Combat.engage(armies)
	for a:Army in armies:
		a.advance(world,Clock.DT)
	Combat.engage(armies)
	if war and clock.steps%60==0:
		layout_armies()
		Combat.tick(armies,world,shoot)
		for a:Army in armies.duplicate():
			if a.units.is_empty():
				if selected==a:
					selected=null
				a.model.queue_free()
				a.marker.queue_free()
				a.line.queue_free()
				armies.erase(a)
		Combat.engage(armies)
	for a:Army in armies:
		var land:=world.lands[a.at]
		if war and a.progress==0 and not a.fighting and land.owner_id!=a.side:
			land.owner_id=a.side
			land.morale=35
			land.production_queue.clear()
			hud.note.text="%s conquistou %s."%[D.SIDES[a.side],land.name]
	check_win()
	if winner==0 and clock.steps%200==0:
		AI.think(self)

# Passos fixos evitam saltos sobre encontros em velocidades altas.
func _process(delta:float) -> void:
	camera.update_view(delta)
	for p:Province in world.lands:
		var district:=p.district as District
		if district.truck:
			district.truck.moving=clock.speed>0
	project()
	for a:Army in armies:
		(a.model as Unit).animate(delta if clock.speed else 0.0,not a.path.is_empty() and not a.fighting,a.fighting or a.firing)
	if clock.speed==0:
		return
	clock.pending+=delta*clock.speed
	if clock.pending<Clock.DT:
		return
	while clock.pending>=Clock.DT and winner==0:
		clock.pending-=Clock.DT
		step()
	render()
