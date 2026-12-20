extends RefCounted
const Army = preload("res://entities/ArmyStack.gd")
const Province = preload("res://map/Province.gd")

static func think(game:Node) -> void:
	# A IA desenvolve as duas cidades sem acumular tropas indefinidamente.
	if not game.war:
		for id:int in [3,12]:
			var city:Province=game.world.lands[id]
			if not city.production_queue.is_empty():
				continue
			if not city.buildings.has("industry"):
				game.enqueue(city,"industry",2)
			elif not city.truck:
				game.enqueue(city,"truck",2)
			elif not city.buildings.has("barracks"):
				game.enqueue(city,"barracks",2)
			elif game.readiness(2).z<4:
				game.enqueue(city,"infantry",2)
		return
	for p:Province in game.world.lands:
		if p.owner_id!=2 or not p.production_queue.is_empty():
			continue
		if p.is_urban:
			if not p.buildings.has("barracks") and game.enqueue(p,"barracks",2):
				continue
			if p.id==3 and game.enqueue(p,"ordnance_foundry",2):
				continue
			if not game.enqueue(p,"light_tank",2):
				game.enqueue(p,"infantry",2)

	for a:Army in game.armies.duplicate():
		if a.side!=2 or a.fighting or not a.path.is_empty():
			continue
		var best:float = -INF
		var target:int = -1
		for p:Province in game.world.lands:
			if p.owner_id==2:
				continue
			var score:float = 210 if p.owner_id==0 else (180 if p.is_urban else 0)
			score -= game.world.lands[a.at].center.distance_to(p.center)*0.55
			for b:Army in game.armies:
				if b.side==1 and b.at==p.id:
					score -= b.hp()
			if score>best:
				best = score
				target = p.id
		if target<0:
			continue
		# Mantém uma guarnição e despacha reforços em grupos.
		if game.world.lands[a.at].is_urban and game.world.lands[a.at].owner_id==2:
			if a.units.size()<3:
				continue
			var force:Army=game.spawn(2,a.at)
			while a.units.size()>1:
				force.units.append(a.units.pop_back())
			force.order(game.world,target)
		else:
			a.order(game.world,target)
