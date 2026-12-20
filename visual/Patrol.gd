extends Node3D
const Kit=preload("res://visual/Kit.gd")
const METAL:=Color("626955")
const DARK:=Color("282f2b")
const LIGHT:=Color("dfd3ad")
const YELLOW:=Color("dfa335")
var blades:Array[Node3D]=[]
var phase:float=0.0

# Patrulha decorativa em formação. Não participa da seleção ou dos combates.
func _ready()->void:
	var k:=Kit.new()
	var axis:=Vector3(PI/2,0,0)
	k.tube(Vector3(0,0,.17),.056,1.02,METAL,.145,axis,12)
	k.tube(Vector3(0,0,-.44),.149,.223,METAL,.149,axis,12)
	k.tube(Vector3(0,0,-.57),.151,.059,YELLOW,.143,axis,12)
	k.tube(Vector3(0,0,-.65),.107,.109,DARK,.027,axis,12)
	k.box(Vector3(0,.132,-.123),Vector3(.156,.112,.316),Color("38515a"),Vector3(.13,0,0))
	for z:float in [-.246,-.136,.002]:
		k.box(Vector3(0,.143,z),Vector3(.164,.117,.018),METAL)
	k.box(Vector3(0,.116,.585),Vector3(.055,.218,.19),METAL,Vector3(-.31,0,0))
	k.box(Vector3(0,.126,.653),Vector3(.06,.19,.05),YELLOW,Vector3(-.31,0,0))
	for s:int in [-1,1]:
		k.box(Vector3(.424*s,-.018,-.148),Vector3(.759,.067,.319),METAL,Vector3(0,-s*.092,s*.071))
		k.box(Vector3(.839*s,.01,-.11),Vector3(.125,.061,.26),YELLOW,Vector3(0,-s*.14,s*.071))
		k.box(Vector3(.178*s,.025,.557),Vector3(.361,.043,.177),METAL,Vector3(0,-s*.18,0))
		k.tube(Vector3(.637*s,.047,-.136),.089,.014,LIGHT)
		k.tube(Vector3(.637*s,.058,-.136),.054,.013,Color("384d61"))
		k.box(Vector3(.36*s,0,-.341),Vector3(.017,.017,.15),DARK)
	var mesh:=k.finish(.24)
	for i:int in 3:
		var plane:=MeshInstance3D.new()
		plane.mesh=mesh
		plane.position=Vector3([0,-1.85,1.85][i],i*.07,0 if i==0 else 1.38)
		add_child(plane)
		var prop:=Kit.new()
		for j:int in 3:
			var a:=TAU*j/3
			prop.box(Vector3(-sin(a),cos(a),0)*.146,Vector3(.041,.268,.017),DARK,Vector3(0,0,a))
		var blade:=prop.mount(plane)
		blade.position.z=-.613
		blades.append(blade)
	fly(0)

func fly(dt:float)->void:
	phase=fmod(phase+dt*.16,TAU)
	var dir:=Vector3(-19*sin(phase),0,12*cos(phase))
	position=Vector3(19*cos(phase),3.15+.18*sin(phase*3),12*sin(phase))
	rotation=Vector3(0,atan2(-dir.x,-dir.z),.16)
	for blade:Node3D in blades:
		blade.rotation.z+=dt*26
