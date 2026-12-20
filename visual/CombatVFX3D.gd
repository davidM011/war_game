extends Node3D

static func plume(parent:Node3D,pos:Vector3,fire:bool=false)->GPUParticles3D:
	var emitter:=GPUParticles3D.new()
	emitter.position=pos
	emitter.amount=13 if fire else 21
	emitter.lifetime=.21 if fire else 2.3
	emitter.one_shot=fire
	emitter.explosiveness=.96 if fire else .08
	emitter.local_coords=false
	var pm:=ParticleProcessMaterial.new()
	pm.direction=Vector3.UP
	pm.spread=90 if fire else 19
	pm.initial_velocity_min=.28
	pm.initial_velocity_max=1.25 if fire else .54
	pm.gravity=Vector3(.17,.13,0)
	pm.scale_min=.43
	pm.scale_max=1.35
	var ramp:=GradientTexture1D.new()
	ramp.gradient=Gradient.new()
	ramp.gradient.colors=PackedColorArray([Color("ffb525") if fire else Color(.055,.052,.046,.83),Color(.28,.26,.25,0)])
	pm.color_ramp=ramp
	emitter.process_material=pm
	var mesh:=SphereMesh.new()
	mesh.radius=.082
	mesh.height=.164
	mesh.radial_segments=6
	mesh.rings=3
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material=mat
	emitter.draw_pass_1=mesh
	emitter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(emitter)
	return emitter

func shot(start:Vector3,end:Vector3,high:bool)->void:
	var burst:=OmniLight3D.new()
	burst.light_color=Color("ff9b34")
	burst.light_energy=5
	burst.omni_range=1.85
	add_child(burst)
	burst.position=start
	plume(burst,Vector3.ZERO,true)
	var flash:=burst.create_tween()
	flash.tween_property(burst,"light_energy",0.0,.13)
	flash.tween_interval(.17)
	flash.tween_callback(burst.queue_free)
	var tracer:=MeshInstance3D.new()
	var m:=BoxMesh.new()
	m.size=Vector3(.038,.038,.32)
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("ffe08c")
	m.material=mat
	tracer.mesh=m
	add_child(tracer)
	tracer.position=start
	if Vector2(end.x-start.x,end.z-start.z).length()>.01:
		tracer.look_at(end)
	var arc:float=2.65 if high else .16
	var tween:=tracer.create_tween()
	tween.tween_method(func(t:float)->void:
		tracer.position=start.lerp(end,t)+Vector3.UP*4*t*(1-t)*arc
	,0.0,1.0,.68 if high else .23)
	tween.tween_callback(tracer.queue_free)
