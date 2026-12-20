extends Node3D
const Land=preload("res://visual/ProvinceTerrain3D.gd")
const Kit=preload("res://visual/Kit.gd")
const Province=preload("res://map/Province.gd")
var land:Land
var links:Array[Vector4]=[]
var rng:=RandomNumberGenerator.new()

func setup(terrain:Land)->void:
	land=terrain
	rng.seed=364
	var road:=SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p:Province in land.world.lands:
		for n:int in p.neighbors:
			if n<=p.id:
				continue
			var a:=land.centers[p.id]
			var b:=land.centers[n]
			links.append(Vector4(a.x,a.y,b.x,b.y))
			ribbon(road,a,b,.115,.03,0)
			var offset:=(b-a).normalized().orthogonal()*.29
			ribbon(road,a+offset,b+offset,.078,.031,1)
	var roads:=MeshInstance3D.new()
	roads.mesh=road.commit()
	roads.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""
shader_type spatial;
render_mode cull_disabled;
void fragment(){
	float x=abs(UV.x);
	float dash=(1.-step(.066,x))*step(.48,fract(UV.y*2.9));
	vec3 asphalt=mix(vec3(.065,.068,.077),vec3(.7,.64,.46),max(dash,step(.9,x)*.65));
	float rail=1.-step(.11,abs(x-.57));
	vec3 ties=mix(vec3(.15,.103,.062),vec3(.048),step(.36,fract(UV.y*8.)));
	ALBEDO=UV2.x>.5?mix(ties,vec3(.5),rail):asphalt;
}
"""
	roads.material_override=mat
	add_child(roads)
	var pine:=Kit.new()
	pine.tube(Vector3(0,.15,0),.038,.3,Color("573b26"),.027,Vector3.ZERO,5)
	pine.tube(Vector3(0,.32,0),.178,.39,Color("174837"),0,Vector3.ZERO,6)
	pine.tube(Vector3(0,.48,0),.135,.36,Color("327058"),0,Vector3.ZERO,6)
	var rock:=Kit.new()
	rock.tube(Vector3(0,.046,0),.17,.19,Color("888980"),.082,Vector3(.2,0,.28),5)
	scatter(pine.finish(),false)
	scatter(rock.finish(),true)

func ribbon(st:SurfaceTool,a:Vector2,b:Vector2,width:float,lift:float,kind:int)->void:
	var steps:=ceili(a.distance_to(b)/.085)
	var side:=(b-a).normalized().orthogonal()*width
	var last:Array[Vector3]=[]
	for i:int in steps+1:
		var v:=a.lerp(b,float(i)/steps)
		var row:Array[Vector3]=[land.surface(v-side,lift),land.surface(v+side,lift)]
		if i>0:
			for k:int in [0,1,2,2,1,3]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(-1 if k%2==0 else 1,a.distance_to(b)*(i-1+floorf(k*.5))/steps))
				st.set_uv2(Vector2(kind,0))
				st.add_vertex(last[k] if k<2 else row[k-2])
		last=row

func clear_site(v:Vector2)->bool:
	for c:Vector2 in land.centers:
		if v.distance_squared_to(c)<6:
			return false
	for l:Vector4 in links:
		if Geometry2D.get_closest_point_to_segment(v,Vector2(l.x,l.y),Vector2(l.z,l.w)).distance_squared_to(v)<.34:
			return false
	return true

func scatter(mesh:Mesh,rocks:bool)->void:
	var items:Array[Transform3D]=[]
	for i:int in (850 if rocks else 5200):
		var v:=Vector2(rng.randf_range(-26,26),rng.randf_range(-16,16))
		var pos:=land.surface(v,-.045)
		if pos.y<.15 or not clear_site(v):
			continue
		if not rocks and (pos.y>.79 or land.noise.get_noise_2dv(v*.79+Vector2(5,9))<.085):
			continue
		var scale_factor:=rng.randf_range(.57,1.38)
		items.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale_factor),pos))
	var node:=MultiMeshInstance3D.new()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=items.size()
	for i:int in items.size():
		mm.set_instance_transform(i,items[i])
	node.multimesh=mm
	add_child(node)
