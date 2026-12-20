extends Node3D
const Defs=preload("res://data/GameDefs.gd")
const Kit=preload("res://visual/Kit.gd")
const FX=preload("res://visual/CombatVFX3D.gd")
const Province=preload("res://map/Province.gd")
const STEEL:=Color("52606a")
const STONE:=Color("a89f8c")
const OLIVE:=Color("686942")
const INK:=Color("252e33")
const AMBER:=Color("eeac39")
const Convoy=preload("res://visual/Convoy.gd")
var truck:Convoy
var work:Node3D
var signature:int=-1
var kit:Kit
var lights:Kit

func sync(p:Province,direction:Vector2)->void:
	var building:bool=not p.production_queue.is_empty() and p.production_queue[0].key in Defs.BUILDINGS
	var code:=hash([p.owner_id,p.buildings,p.truck,building])
	if code==signature:
		return
	signature=code
	for child:Node in get_children():
		child.queue_free()
	work=null
	if building:
		var crane:=Kit.new()
		for s:int in [-1,1]:
			crane.box(Vector3(.075*s,.69,0),Vector3(.039,1.38,.054),AMBER)
		for i:int in 8:
			crane.box(Vector3(0,.09+i*.16,0),Vector3(.226,.029,.04),AMBER,Vector3(0,0,.76 if i%2 else -.76))
		crane.box(Vector3(.27,1.38,0),Vector3(1.45,.087,.114),AMBER)
		crane.box(Vector3(-.361,1.28,0),Vector3(.242,.154,.19),STEEL)
		crane.box(Vector3(.806,1.,0),Vector3(.015,.69,.015),INK)
		crane.box(Vector3(.806,.635,0),Vector3(.224,.143,.178),STONE)
		work=crane.mount(self,.27)
		work.position=Vector3(-1.88,0,-.61)
	truck=null
	if p.truck:
		truck=Convoy.new()
		add_child(truck)
	kit=Kit.new()
	lights=Kit.new()
	if p.is_urban:
		city(p.id)
		station(Color("417caa") if p.owner_id==1 else Color("a73f38"))
	if p.buildings.has("barracks"):
		camp(Vector3(-1.19,0,1.08),Color("2489ff") if p.owner_id==1 else Color("f43331"))
	if p.buildings.has("ordnance_foundry"):
		foundry(Vector3(1.21,0,1.05))
	if p.buildings.has("industry"):
		mill(Vector3(1.22,0,-1.17))
		for level:int in range(1,p.buildings.industry):
			var tank:=Vector3(1.04+.36*level,0,-.56)
			kit.tube(tank+Vector3.UP*.23,.16,.46,STEEL,-1,Vector3.ZERO,16)
			kit.tube(tank+Vector3.UP*.46,.175,.085,STONE,.06)
			kit.tube(tank+Vector3.UP*.31,.166,.052,AMBER)
	if p.buildings.has("fortification"):
		bunker(direction.rotated(.66))
		for level:int in range(1,p.buildings.fortification):
			bunker(direction.rotated(.66+level*PI*.5))
	if kit.count>0:
		kit.mount(self,.12)
	if lights.count>0:
		var windows:=lights.mount(self)
		var mat:=windows.mesh.surface_get_material(0) as StandardMaterial3D
		mat.emission_enabled=true
		mat.emission=Color("ffb149")
		mat.emission_energy_multiplier=.76

func city(id:int)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=id+62
	kit.box(Vector3(0,.018,0),Vector3(1.21,.038,1.15),STONE)
	for x:int in range(-4,4):
		for z:int in range(-4,0):
			if absf(x+.5)<1.2 or (x>1 and z< -2):
				continue
			var pos:=Vector3((x+.5)*.36,0,z*.37-.14)
			var floors:=rng.randi_range(2,4)
			var h:=floors*.12
			var brick:Color=[Color("b47254"),Color("d1b995"),Color("967563"),Color("b99a70")][rng.randi_range(0,3)]
			kit.box(pos+Vector3.UP*h*.5,Vector3(.277,h,.284),brick)
			var tile:Color=Color("864736") if x%2 else Color("46505a")
			for sign_x:int in [-1,1]:
				kit.box(pos+Vector3(.081*sign_x,h+.058,0),Vector3(.204,.037,.318),tile,Vector3(0,0,-sign_x*.54))
			kit.box(pos+Vector3(.084,h+.11,-.085),Vector3(.04,.18,.043),brick.darkened(.3))
			kit.box(pos+Vector3(0,.068,.147),Vector3(.051,.136,.016),INK)
			for f:int in floors:
				for s:int in [-1,1]:
					lights.box(pos+Vector3(.063*s,.066+f*.12,0),Vector3(.038,.045,.289),AMBER)
					lights.box(pos+Vector3(0,.066+f*.12,.063*s),Vector3(.281,.045,.038),AMBER)
	kit.tube(Vector3(0,.05,0),.26,.07,STEEL)

# Estação municipal, relógio e mastro de rádio.
func station(tint:Color)->void:
	var base:=Vector3(0,0,-1.03)
	var brick:=Color("b47a59")
	kit.box(base+Vector3.UP*.19,Vector3(.98,.38,.46),brick)
	kit.box(base+Vector3.UP*.39,Vector3(1.03,.073,.51),STEEL)
	kit.box(base+Vector3.UP*.46,Vector3(.317,.92,.334),Color("d2b38b"))
	for h:float in [.47,.89]:
		kit.box(base+Vector3.UP*h,Vector3(.387,.051,.389),STONE)
	kit.tube(base+Vector3.UP*1.066,.286,.31,STEEL,0,Vector3(0,PI/4,0),4)
	kit.tube(base+Vector3.UP*1.33,.013,.38,INK)
	kit.box(base+Vector3(.127,1.448,0),Vector3(.25,.14,.025),tint)
	kit.box(base+Vector3(.126,1.448,.016),Vector3(.242,.022,.006),Color("ffedbf"))
	var face:=base+Vector3(0,.698,.176)
	kit.tube(face,.137,.026,INK,-1,Vector3(PI/2,0,0),24)
	lights.tube(face+Vector3.BACK*.017,.117,.019,STONE,-1,Vector3(PI/2,0,0),24)
	for i:int in 12:
		var angle:=TAU*i/12
		kit.box(face+Vector3(.098*sin(angle),.098*cos(angle),.03),Vector3(.009,.021,.01),INK,Vector3(0,0,-angle))
	for s:int in [-1,1]:
		kit.box(face+Vector3(.032*s,.023,.037),Vector3(.014,.09,.013),INK,Vector3(0,0,-.94*s))
		for i:int in 3:
			lights.box(base+Vector3((.224+.098*i)*s,.254,.236),Vector3(.051,.1,.014),AMBER)
		kit.box(base+Vector3(.33*s,.18,.296),Vector3(.31,.025,.17),tint,Vector3(.1,0,0))
	kit.box(base+Vector3(0,.122,.244),Vector3(.19,.244,.03),INK)
	var mast:=Vector3(-1.67,0,-1.35)
	for i:int in 3:
		kit.box(mast+Vector3((i-1)*.057,.59,0),Vector3(.016,1.21,.018),STEEL,Vector3(0,0,(i-1)*.09))
	for i:int in 7:
		kit.box(mast+Vector3(0,.17*i+.124,0),Vector3(.18,.017,.02),STEEL,Vector3(0,0,.92 if i%2 else -.92))
	lights.tube(mast+Vector3.UP*1.21,.027,.046,AMBER)

func camp(v:Vector3,flag:Color)->void:
	kit.box(v,Vector3(1.25,.067,.87),Color("958464"))
	for i:int in 3:
		var p:=v+Vector3(i*.33-.43,.12,-.13)
		kit.box(p,Vector3(.265,.185,.45),OLIVE)
		for s:int in [-1,1]:
			kit.box(p+Vector3(s*.073,.128,0),Vector3(.189,.034,.49),OLIVE.lightened(.16),Vector3(0,0,-s*.57))
		kit.box(p+Vector3(0,0,.228),Vector3(.106,.162,.018),INK)
	var tower:=v+Vector3(.447,0,.235)
	for i:int in [-1,1]:
		for j:int in [-1,1]:
			kit.box(tower+Vector3(i*.093,.27,j*.093),Vector3(.025,.54,.025),INK)
	kit.box(tower+Vector3.UP*.44,Vector3(.23,.12,.23),OLIVE)
	kit.box(tower+Vector3.UP*.59,Vector3(.303,.039,.303),STEEL)
	kit.tube(tower+Vector3.UP*.74,.015,.44,STONE)
	kit.box(tower+Vector3(.135,.891,0),Vector3(.27,.122,.018),flag)

func foundry(v:Vector3)->void:
	kit.box(v,Vector3(1.3,.089,1.04),STONE)
	kit.box(v+Vector3(0,.198,-.19),Vector3(1.2,.38,.59),STEEL)
	for i:int in 4:
		kit.box(v+Vector3(-.45+.3*i,.455,-.19),Vector3(.35,.06,.65),Color("899497"),Vector3(0,0,.44))
		lights.box(v+Vector3(-.45+.3*i,.307,.11),Vector3(.22,.05,.025),AMBER)
	kit.box(v+Vector3(.51,.44,.29),Vector3(.067,.87,.067),AMBER)
	kit.box(v+Vector3(.18,.841,.29),Vector3(.93,.062,.074),AMBER)
	kit.tube(v+Vector3(-.21,.59,.29),.012,.47,INK)
	kit.box(v+Vector3(-.19,.124,.31),Vector3(.54,.128,.26),OLIVE)
	for s:int in [-1,1]:
		kit.box(v+Vector3(-.19,.093,.31+s*.14),Vector3(.58,.099,.078),INK)

func mill(v:Vector3)->void:
	kit.box(v+Vector3.UP*.21,Vector3(1.18,.42,.77),Color("984933"))
	kit.box(v+Vector3.UP*.421,Vector3(1.24,.065,.81),STONE)
	for s:int in [-1,1]:
		var p:=v+Vector3(s*.32,0,-.12)
		kit.tube(p+Vector3.UP*.753,.106,.93,Color("8a4333"),.066)
		kit.tube(p+Vector3.UP*1.12,.079,.085,STONE)
		FX.plume(self,p+Vector3.UP*1.22)

func bunker(dir:Vector2)->void:
	var part:=Kit.new()
	var root:=Node3D.new()
	add_child(root)
	root.position=Vector3(dir.x,0,dir.y)*1.95
	root.rotation.y=atan2(dir.x,dir.y)
	part.box(Vector3(0,.13,0),Vector3(.84,.26,.45),STONE)
	part.box(Vector3(0,.19,.229),Vector3(.58,.065,.022),INK)
	part.box(Vector3(0,.29,0),Vector3(.96,.092,.53),STEEL)
	part.box(Vector3(0,.016,.36),Vector3(1.51,.034,.15),Color("503520"))
	for i:int in 11:
		var x:=.14*i-.7
		part.box(Vector3(x,.066,.49),Vector3(.129,.094,.082),Color("bda476"),Vector3(0,.12,0))
		part.box(Vector3(x,.16,.56),Vector3(.02,.24,.02),INK)
		part.box(Vector3(x,.19,.56),Vector3(.16,.013,.013),INK,Vector3(0,0,.48 if i%2 else -.48))
		part.box(Vector3(x,.195,.56),Vector3(.012,.08,.012),INK,Vector3(0,0,-.62))
	part.mount(root)
