extends SceneTree
const Main = preload("res://core/Main.gd")
const DAY = 1200

# Keep the original step, orders, recruitment, AI, damage and victory checks.
class Observer extends Main.Army:
	var issued := false
	func order(m:MapData,dest:int) -> void:
		super.order(m,dest)
		issued = true

class Trial extends Main:
	var trained := [0,0,0]
	func _ready() -> void:
		set_process(false)
		for n in [camera,terrain,fx,overlay,hud]:
			add_child(n)
		hud.note = Label.new()
		hud.add_child(hud.note)
		for side in [1,2]:
			stock.append({"money":1200.0,"supplies":850.0,"oil":500.0,"manpower":500.0})
		economy(0)
		check_win()

	func render() -> void:
		pass
	func layout_armies() -> void:
		pass
	func shoot(_a:Army,_b:Army,_ranged:bool) -> void:
		pass
	func spawn(side:int,id:int) -> Army:
		var a := Observer.new()
		a.side = side
		a.at = id
		armies.append(a)
		a.model = Node3D.new()
		a.marker = Polygon2D.new()
		a.line = Line2D.new()
		for n in [a.model,a.marker,a.line]:
			add_child(n)
		return a

	func produce(p:Province,dt:float) -> void:
		if p.production_queue.is_empty():
			return
		var count := p.production_queue.size()
		var key:String = p.production_queue[0].key
		super.produce(p,dt)
		if p.production_queue.size() < count and key in D.UNITS:
			trained[p.owner_id] += 1

	func forces(side:int) -> Dictionary:
		var result := {}
		for a in armies:
			if a.side == side:
				for u in a.units:
					result[u.key] = result.get(u.key,0)+1
		return result

	func route_info(start:int,goal:int) -> Dictionary:
		var prev := start
		var length := 0.0
		var cost := 0.0
		var path := world.route(start,goal)
		for id in path:
			var d := world.lands[prev].center.distance_to(world.lands[id].center)
			length += d
			cost += d*world.graph.get_point_weight_scale(id)
			prev = id
		return {"path":path,"direct":world.lands[start].center.distance_to(world.lands[goal].center),"length":length,"astar":cost}

	func play(origin:int,target:int,days:int,policy:String,rng_seed:int) -> Dictionary:
		seed(rng_seed)
		var base := world.lands[origin]
		var factory := world.lands[11-origin]
		var ok := enqueue(base,"barracks",1) and enqueue(factory,"industry",1)
		assert(ok)
		var first := -1
		var next_unit := "artillery"
		var peace_max := 0
		while clock.steps < DAY*4:
			var r := readiness(1)
			if first < 0 and r.x and r.y and r.z >= 2:
				first = clock.steps
			peace_max = maxi(peace_max,readiness(2).z)
			if first >= 0 and clock.steps == first+days*DAY:
				break
			if factory.production_queue.is_empty() and not factory.truck:
				enqueue(factory,"truck",1)
			if base.production_queue.is_empty():
				if first < 0:
					enqueue(base,"infantry",1)
				elif policy != "idle" and enqueue(base,next_unit if policy=="mixed" else "infantry",1):
					next_unit = "artillery" if next_unit=="infantry" else "infantry"
			step()
		assert(first==840 and clock.steps==first+days*DAY)
		var start := clock.steps
		var row := {"origin":origin,"target":target,"days":days,"policy":policy,"seed":rng_seed,
			"prep":start*Clock.DT,"stock":stock.duplicate(true).slice(1),"blue":forces(1),"red":forces(2),
			"red_peak":peace_max,"orders":[],"captures":[],"first_capture":null,"first_city":null}
		mobilize()
		assert(war)
		for a in armies:
			if a.side==1:
				a.order(world,target)
		var owners := []
		for p in world.lands:
			owners.append(p.owner_id)
		while not winner and clock.steps-start < 5*DAY:
			step()
			var t := (clock.steps-start)*Clock.DT
			for p in world.lands:
				if owners[p.id]!=p.owner_id:
					row.captures.append([t,p.id,owners[p.id],p.owner_id])
					owners[p.id]=p.owner_id
					if row.first_capture==null:
						row.first_capture=t
					if p.is_urban and row.first_city==null:
						row.first_city=t
			if clock.steps%200==0:
				for a in armies:
					if a.side==2 and a.progress==0 and not a.path.is_empty():
						var dest := int(a.path.back())
						if not (a as Observer).issued:
							continue
						(a as Observer).issued = false
						var cities := []
						for p in world.lands:
							if p.owner_id==1 and p.is_urban:
								cities.append([p.id,route_info(a.at,p.id)])
						row.orders.append([t,a.at,dest,world.lands[dest].owner_id,route_info(a.at,dest),cities])
		row.winner=winner
		row.total=clock.steps*Clock.DT
		row.losses=[trained[1]-readiness(1).z,trained[2]-readiness(2).z]
		row.end_forces=[forces(1),forces(2)]
		return row

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var out := FileAccess.open("res://Dossie/Ciclo01.jsonl",FileAccess.WRITE)
	var count := 0
	for origin in [1,10]:
		for target in [3,12]:
			for days in [0,1,2]:
				for policy in (["opening"] if days==0 else ["idle","infantry","mixed"]):
					for s in [41,73,109]:
						var game := Trial.new()
						root.add_child(game)
						out.store_line(JSON.stringify(game.play(origin,target,days,policy,s)))
						game.free()
						count+=1
						await process_frame
	out.close()
	print("OK strategic trials ",count)
	quit()

