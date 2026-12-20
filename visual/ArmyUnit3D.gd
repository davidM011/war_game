extends Node3D
const Kit=preload("res://visual/Kit.gd")
const Army=preload("res://entities/ArmyStack.gd")
const FX=preload("res://visual/CombatVFX3D.gd")
const DARK:=Color("24282a")
const GREEN:=Color("666f43")
const FIELD:=Color("494f37")
const METAL:=Color("586165")
var faction:Color
var legs:Array[Node3D]=[]
var arms:Array[Node3D]=[]
var turret:Node3D
var barrel:Node3D
var smoke:GPUParticles3D
var signature:int=-1
var phase:float=0
var recoil:float=0
var gun:Node3D
var formation:Node3D

func sync(a:Army)->void:
	var types:Dictionary={}
	for u:Dictionary in a.units:
		types[u.key]=true
	if signature!=hash(types):
		signature=hash(types)
		if formation:
			formation.queue_free()
		formation=Node3D.new()
		add_child(formation)
		arms.clear()
		legs.clear()
		turret=null
		barrel=null
		gun=null
		faction=Color("258bfc") if a.side==1 else Color("f04542")
		if types.has("light_tank"):
			tank()
		if types.has("infantry"):
			squad(-.72 if turret else 0.0)
		if types.has("artillery"):
			howitzer(.75 if types.size()>1 else 0.0)
		rotation.y=-PI*.5 if a.side==1 else PI*.5
	if smoke==null:
		smoke=FX.plume(self,Vector3.UP*.31)
	smoke.emitting=a.hp()<a.hp(true)*.4

func squad(offset:float)->void:
	var fixed:=Kit.new()
	for i:int in 4:
		var p:=Vector3(offset+(i%2-.5)*.32,0,(floorf(i*.5)-.5)*.39+.083*(i%2))
		fixed.box(p+Vector3.UP*.197,Vector3(.122,.153,.079),GREEN)
		fixed.box(p+Vector3(0,.213,.062),Vector3(.104,.126,.058),FIELD)
		fixed.tube(p+Vector3.UP*.302,.049,.076,Color("ba8860"))
		fixed.tube(p+Vector3.UP*.343,.071,.061,FIELD,.044)
		fixed.tube(p+Vector3.UP*.321,.074,.014,faction)
		fixed.box(p+Vector3(0,.17,-.041),Vector3(.124,.024,.021),DARK)
		fixed.box(p+Vector3(0,.197,-.044),Vector3(.031,.142,.016),FIELD,Vector3(0,0,.56))
		fixed.tube(p+Vector3.UP*.354,.053,.038,FIELD,.026)
		for s:int in [-1,1]:
			var leg:=Kit.new()
			leg.box(Vector3(0,-.066,0),Vector3(.048,.131,.057),FIELD)
			leg.box(Vector3(0,-.131,-.015),Vector3(.053,.04,.081),DARK)
			var limb:=leg.mount(formation)
			limb.position=p+Vector3(s*.036,.155,0)
			legs.append(limb)
		var rifle:=Kit.new()
		for s:int in [-1,1]:
			rifle.box(Vector3(s*.062,0,-.064),Vector3(.036,.044,.137),GREEN,Vector3(0,s*.17,0))
		rifle.box(Vector3(.034,.014,-.093),Vector3(.031,.042,.214),Color("674323"))
		rifle.box(Vector3(.034,.019,-.236),Vector3(.018,.017,.148),DARK)
		var pose:=rifle.mount(formation)
		pose.position=p+Vector3.UP*.242
		arms.append(pose)
	fixed.mount(formation)

func tank()->void:
	var chassis:=Kit.new()
	for s:int in [-1,1]:
		chassis.box(Vector3(.236*s,.126,0),Vector3(.137,.19,.69),DARK)
		for tread:int in 15:
			chassis.box(Vector3(.238*s,.032,tread*.046-.322),Vector3(.147,.035,.032),METAL)
			chassis.box(Vector3(.238*s,.213,tread*.046-.322),Vector3(.145,.027,.031),METAL)
		for end:int in [-1,1]:
			chassis.box(Vector3(.236*s,.146,.343*end),Vector3(.138,.139,.166),DARK,Vector3(-end*.53,0,0))
		for j:int in 6:
			chassis.tube(Vector3(.293*s,.107,j*.128-.32),.072,.046,METAL,-1,Vector3(0,0,PI/2))
		chassis.box(Vector3(.241*s,.243,0),Vector3(.153,.032,.828),FIELD)
	chassis.box(Vector3(0,.217,.027),Vector3(.421,.221,.676),GREEN)
	chassis.box(Vector3(0,.211,-.343),Vector3(.422,.152,.224),GREEN,Vector3(.59,0,0))
	chassis.box(Vector3(0,.319,.242),Vector3(.365,.032,.122),faction)
	for i:int in 6:
		chassis.box(Vector3(-.14+i*.055,.337,.236),Vector3(.027,.015,.098),DARK)
	for s:int in [-1,1]:
		chassis.tube(Vector3(.152*s,.282,-.395),.029,.029,Color("fbe3a2"),-1,Vector3(PI/2,0,0))
	chassis.mount(formation,.47)
	var top:=Kit.new()
	top.tube(Vector3.ZERO,.208,.181,GREEN,.172)
	top.tube(Vector3(.065,.105,.049),.078,.041,FIELD)
	top.box(Vector3(0,.034,0),Vector3(.38,.034,.059),faction)
	top.tube(Vector3(-.126,.31,.08),.008,.514,DARK)
	for i:int in 10:
		var a:=TAU*i/10
		top.tube(Vector3(.158*cos(a),.094,.158*sin(a)),.009,.012,METAL)
	turret=top.mount(formation,.38)
	turret.position=Vector3(0,.406,-.062)
	var cannon:=Kit.new()
	cannon.tube(Vector3(0,0,-.406),.032,.55,METAL,-1,Vector3(PI/2,0,0))
	cannon.tube(Vector3(0,0,-.67),.043,.079,DARK,-1,Vector3(PI/2,0,0))
	barrel=cannon.mount(turret,.64)

func howitzer(x:float)->void:
	var k:=Kit.new()
	for s:int in [-1,1]:
		k.tube(Vector3(.212*s,.134,0),.133,.071,DARK,-1,Vector3(0,0,PI/2))
		k.tube(Vector3(.212*s,.134,0),.069,.09,METAL,-1,Vector3(0,0,PI/2))
		k.box(Vector3(.173*s,.083,.306),Vector3(.056,.064,.754),FIELD,Vector3(.16,s*.39,0))
	k.box(Vector3(0,.233,-.063),Vector3(.42,.304,.051),GREEN,Vector3(-.19,0,0))
	k.box(Vector3(0,.354,-.096),Vector3(.421,.047,.052),faction)
	k.tube(Vector3(0,.391,-.31),.046,.943,METAL,-1,Vector3(1.15,0,0))
	k.tube(Vector3(0,.566,-.71),.062,.136,DARK,-1,Vector3(1.15,0,0))
	gun=k.mount(formation,.43)
	gun.position.x=x

func aim(dest:Vector3)->void:
	var delta:=dest-global_position
	if Vector2(delta.x,delta.z).length()<.01:
		return
	var angle:=atan2(-delta.x,-delta.z)
	if turret:
		turret.rotation.y=angle-rotation.y
	if gun:
		gun.rotation.y=angle-rotation.y

# Usa os limites locais de cada peça, incluindo as formações laterais.
func hit_by(origin:Vector3,ray:Vector3,max_distance:float)->bool:
	for node:Node in formation.get_children():
		var piece:=node as MeshInstance3D
		if piece==null:
			continue
		var local_origin:=piece.to_local(origin)
		var local_ray:=piece.global_basis.inverse()*ray
		var hit:Variant=piece.get_aabb().grow(.035).intersects_ray(local_origin,local_ray)
		if hit!=null and local_origin.distance_to(hit)<max_distance:
			return true
	return false

func fire(dest:Vector3,ranged:bool)->Vector3:
	aim(dest)
	recoil=.16
	if gun and (ranged or not turret):
		return gun.to_global(Vector3(0,.59,-.78))
	if barrel:
		return barrel.to_global(Vector3(0,0,-.71))
	return to_global(Vector3(0,.25,-.49))

func animate(dt:float,moving:bool,battle:bool)->void:
	phase+=dt*11
	recoil=maxf(0,recoil-dt)
	if barrel:
		barrel.position.z=recoil*.73
	for i:int in legs.size():
		legs[i].rotation.x=sin(phase+i*2.84)*.63 if moving else 0
	for arm:Node3D in arms:
		arm.rotation.x=.14+recoil if battle else -.53+(.12*sin(phase) if moving else 0.0)
