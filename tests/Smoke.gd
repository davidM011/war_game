extends SceneTree
const Main = preload("res://core/Main.gd")

func _initialize() -> void:
	run.call_deferred()

func click(g:Main,pos:Vector2,button:MouseButton) -> void:
	var event:=InputEventMouseButton.new()
	event.button_index=button
	event.pressed=true
	event.position=pos
	g.get_viewport().push_input(event,true)

func battle(g:Main)->void:
	for p:Main.Province in g.world.lands:
		if p.is_urban:
			p.buildings.barracks=1
			var army:=g.spawn(p.owner_id,p.id)
			for i:int in 3:
				army.recruit("infantry")
			army.recruit("artillery")
	g.war=true
	g.render()

func run() -> void:
	seed(41)
	var g:=Main.new()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	assert(g.world.lands.size()==14)
	for p:Main.Province in g.world.lands:
		assert(Geometry2D.is_point_in_polygon(p.center,p.polygon))
		for n:int in p.neighbors:
			assert(p.id in g.world.lands[n].neighbors)
		assert(p.id==0 or not g.world.route(0,p.id).is_empty())
	var city:=g.world.lands[1]
	await physics_frame
	for p:Main.Province in g.world.lands:
		for n:int in p.neighbors:
			for i:int in 13:
				var v:=g.terrain.centers[p.id].lerp(g.terrain.centers[n],i/13.0)
				var pos:=g.terrain.surface(v)
				var query:=PhysicsRayQueryParameters3D.create(pos+Vector3.UP*4,pos-Vector3.UP*4)
				var hit:=g.get_world_3d().direct_space_state.intersect_ray(query)
				assert(not hit.is_empty() and absf(hit.position.y-pos.y)<.002)
	print("OK road elevation")
	for key:String in Main.D.BUILDINGS:
		city.buildings[key]=1
	g.render()
	await process_frame
	print("Panel content ends at ",g.hud.details.get_rect().end.y," queue starts at ",g.hud.queue.position.y)
	assert(g.hud.details.get_rect().end.y<g.hud.queue.position.y)
	city.buildings.clear()
	assert(g.armies.is_empty() and not g.can_buy(city,"truck",1))
	g.mobilize()
	assert(not g.war)
	for key:String in ["industry","truck","barracks","infantry","infantry"]:
		assert(g.enqueue(city,key,1))
		for i:int in int(Main.D.definition(key).time)*20:
			g.step()
	assert(is_equal_approx(city.factor(),2.4) and not g.can_buy(city,"truck",1))
	g.render()
	g.selected=g.armies[0]
	click(g,g.screen(g.world.lands[2].district.position),MOUSE_BUTTON_RIGHT)
	assert(g.selected.path.is_empty() and not g.war)
	g.mobilize()
	assert(g.war and g.readiness(2).y>0)
	print("OK industrialization, logistics, peace, mobilization")
	g.free()
	g=Main.new()
	root.add_child(g)
	g.set_process(false)
	battle(g)
	await physics_frame
	city=g.world.lands[1]
	g.set_speed(0)
	g.visit_city(1)
	g.purchase("infantry")
	g.leave_city()
	g._process(1)
	assert(g.clock.steps==0 and city.production_queue[0].left==15)
	click(g,g.armies[0].marker.position,MOUSE_BUTTON_LEFT)
	assert(g.selected==g.armies[0])
	g.split_army()
	assert(g.selected.units.size()==2)
	click(g,g.screen(g.world.lands[2].district.position),MOUSE_BUTTON_RIGHT)
	assert(g.selected.path[0]==2)
	g.set_speed(10)
	g._process(1.51)
	assert(city.production_queue.is_empty() and g.armies[0].units.size()==3)
	assert(g.world.lands[2].owner_id==1)
	print("OK input, graph, economy, capture, queue")
	g.free()
	g=Main.new()
	root.add_child(g)
	g.set_process(false)
	battle(g)
	var a:=g.armies[0]
	var b:=g.armies[1]
	a.order(g.world,2)
	b.at=2
	b.order(g.world,1)
	for i:int in 125:
		g.step()
	assert(a.fighting and b.fighting and a.hp()<380)
	print("OK edge combat")
	a.progress=0
	b.progress=0
	a.path.clear()
	b.path.clear()
	Main.Combat.engage(g.armies)
	var before:=b.hp()
	Main.Combat.tick(g.armies,g.world)
	assert(b.hp()<before and a.firing)
	assert(not g.enqueue(g.world.lands[0],"industry",1))
	assert(g.enqueue(g.world.lands[1],"industry",1))
	for i:int in 300:
		g.produce(g.world.lands[1],0.05)
	assert(g.world.lands[1].factor()==1.5)
	print("OK artillery, industry")
	g.free()
	for side:int in [1,2]:
		g=Main.new()
		root.add_child(g)
		g.set_process(false)
		battle(g)
		if side==1:
			g.armies[0].order(g.world,3)
			g.armies[2].order(g.world,3)
		for i:int in 6000:
			g.step()
			if g.winner:
				break
		print("Winner ",g.winner," at ",g.clock.stamp())
		assert(g.winner==side)
		g.free()
	quit()
