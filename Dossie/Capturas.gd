extends SceneTree
const Main=preload("res://core/Main.gd")
func _initialize()->void:
	run.call_deferred()
func run()->void:
	var game:=Main.new()
	root.add_child(game)
	game.set_speed(0)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Dossie/overview.png")
	game.visit_city(1)
	game.camera.update_view(1)
	game.render()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Dossie/cidade.png")
	game.leave_city()
	var p:=game.world.lands[1]
	for k:String in Main.D.BUILDINGS:
		p.buildings[k]=1
	p.truck=true
	game.spawn(1,1).recruit("light_tank")
	game.armies[0].recruit("infantry")
	game.armies[0].recruit("artillery")
	game.spawn(2,3).recruit("infantry")
	game.economy(0)
	game.camera.target=game.terrain.point(game.terrain.centers[1])-Vector3(.91,.35,0)
	game.camera.desired=5.4
	game.camera.update_view(1)
	game.render()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Dossie/closeup.png")
	var truck:Node3D=p.district.truck
	print("Tripo GLB ",truck.imported)
	assert(truck.imported)
	if truck.imported:
		game.camera.target=truck.global_position-Vector3(.35,.18,0)
		game.camera.desired=2.45
		game.camera.update_view(1)
		print("Facing ",-truck.global_basis.z)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://Dossie/caminhao.png")
	game.camera.target=game.terrain.point(game.terrain.centers[1])
	game.camera.desired=6.0
	game.camera.update_view(1)
	game.mobilize()
	var attacker:=game.armies[0]
	var defender:=game.armies[1]
	defender.at=attacker.at
	defender.units.resize(1)
	defender.units[0].hp=32
	game.render()
	Main.Combat.engage(game.armies)
	Main.Combat.tick(game.armies,game.world,game.shoot)
	var model:=attacker.model as Main.Unit
	assert(model.recoil>0 and model.turret!=null and game.fx.get_child_count()>=4)
	assert((defender.model as Main.Unit).smoke.emitting)
	print("OK 3D combat")
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://Dossie/combate.png")
	quit()


