extends Node3D
const MapData = preload("res://map/MapManager.gd")
const Province = preload("res://map/Province.gd")
const HALF := Vector2(26.6,16.65)
const N := 60
var world:MapData
var noise:=FastNoiseLite.new()
var centers:Array[Vector2]=[]
var materials:Array[ShaderMaterial]=[]
var coast:ImageTexture
var shader:=Shader.new()
var faces:Array[Dictionary]=[]

# Interpolação baricêntrica na mesma subdivisão usada pelo SurfaceTool.
func surface(v:Vector2,lift:float=0)->Vector3:
	var best:float=INF
	var id:int=0
	for i:int in centers.size():
		var d:=centers[i].distance_squared_to(v)
		if d<best:
			best=d
			id=i
	var data:Dictionary=faces[id]
	var vertices:PackedVector3Array=data.vertices
	var bases:Array[Transform2D]=data.bases
	var offset:int=0
	for basis:Transform2D in bases:
		var uv:Vector2=basis*v
		if uv.x>=-.0001 and uv.y>=-.0001 and uv.x+uv.y<=N+.0001:
			uv=uv.max(Vector2.ZERO)
			uv*=minf(1.0,(N-.0001)/maxf(.001,uv.x+uv.y))
			var i:=floori(uv.x)
			var j:=floori(uv.y)
			var index:=offset+i*(N+1)-int(i*(i-1)*.5)+j
			var row:=N-i+1
			var u:=uv.x-i
			var w:=uv.y-j
			var z:float
			if u+w<=1 or i+j>=N-1:
				z=vertices[index].y*(1-u-w)+vertices[index+1].y*w+vertices[index+row].y*u
			else:
				z=vertices[index+row+1].y*(u+w-1)+vertices[index+1].y*(1-u)+vertices[index+row].y*(1-w)
			return Vector3(v.x,z+lift,v.y)
		offset+=int((N+1)*(N+2)*.5)
	return point(v,lift)

static func xy(v:Vector2)->Vector2:
	return (v-Vector2(878,465))*0.05

func edge(v:Vector2)->float:
	var d:=v.abs()-HALF+Vector2.ONE*5
	return 5-minf(maxf(d.x,d.y),0)-d.max(Vector2.ZERO).length()-1.16+noise.get_noise_2dv(v*0.68)*2.25

func height(v:Vector2)->float:
	var first:float=INF
	var second:float=INF
	for c:Vector2 in centers:
		var r:=v.distance_squared_to(c)
		if r<first:
			second=first
			first=r
		elif r<second:
			second=r
	var ridge:=1-smoothstep(0,2.6,sqrt(second)-sqrt(first))
	var hills:=noise.get_noise_2dv(v)
	var peaks:=smoothstep(-0.32,0.46,noise.get_noise_2dv(v*0.38+Vector2(22,19)))
	var elevation:=clampf(0.43+0.39*hills+ridge*peaks*(1.2+hills*0.6),0.2,1.8)
	elevation=lerpf(0.35,elevation,smoothstep(2.35,3.9,sqrt(first)))
	return lerpf(-0.3,elevation,smoothstep(-0.5,1.2,edge(v)))

func point(v:Vector2,lift:float=0)->Vector3:
	return Vector3(v.x,height(v)+lift,v.y)

func setup(data:MapData)->void:
	world=data
	noise.seed=1472
	noise.frequency=0.47
	noise.fractal_octaves=4
	for p:Province in world.lands:
		centers.append(xy(p.center))
	shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform vec3 faction : source_color;
uniform float selected;
varying vec3 local;
void vertex(){ local=VERTEX; }
float tile(vec2 p){
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float field(vec2 p){
	vec2 c=floor(p), w=fract(p);
	w=w*w*(3.-2.*w);
	return mix(mix(tile(c),tile(c+vec2(1,0)),w.x),mix(tile(c+vec2(0,1)),tile(c+vec2(1)),w.x),w.y);
}
void fragment(){
	float grain=fract(sin(dot(floor(local.xz*54.),vec2(12.9898,78.233)))*43758.545);
	float slope=1.-abs(dot(NORMAL,mat3(VIEW_MATRIX)*vec3(0.,1.,0.)));
	vec3 ground=mix(COLOR.rgb,vec3(.24,.185,.137),smoothstep(.1,.42,slope));
	float moss=field(local.xz*.85)*.56+field(local.xz*3.3)*.29+field(local.xz*14.)*.15;
	vec2 patch=mat2(vec2(.86,.51),vec2(-.51,.86))*local.xz*vec2(1.4,2.);
	float farm=tile(floor(patch));
	float furrows=sin(patch.x*55.)*.035*(1.-smoothstep(.02,.08,fwidth(patch.x)));
	vec3 crops=mix(vec3(.21,.32,.105),vec3(.77,.58,.24),farm)+furrows;
	ground=mix(ground,crops,(1.-smoothstep(.32,.54,local.y))*smoothstep(.39,.59,moss)*.72);
	ground*=.61+.72*moss;
	ground=mix(ground,vec3(.76,.8,.81),smoothstep(1.36,1.75,local.y));
	ground=mix(ground,vec3(.76,.58,.31),1.-smoothstep(.02,.19,local.y));
	float level=abs(fract(local.y*6.25+.5)-.5);
	float contour=1.-smoothstep(.0,.055+fwidth(local.y)*2.,level);
	float stripe=step(.31,fract(UV.x*1.6));
	float border=(1.-smoothstep(.043,.077+fwidth(UV.y)*.48,UV.y))*stripe*step(.01,local.y);
	vec3 ink=mix(vec3(.84,.92,.88),vec3(1.,.55,.03),selected);
	float line=1.-smoothstep(.075,.135+fwidth(UV.y)*.5,UV.y);
	ground*=OUTPUT_IS_SRGB?.81:1.;
	ALBEDO=mix(ground,faction,.29+selected*.15)*(.96+grain*.08-contour*.13);
	ALBEDO*=1.-line*.86;
	EMISSION=ink*border*.91+selected*vec3(.065,.039,.006);
	ROUGHNESS=.91;
}
"""
	# O oceano lê a distância costeira gerada com a mesma função do relevo.
	var img:=Image.create(768,512,false,Image.FORMAT_RF)
	for y:int in img.get_height():
		for x:int in img.get_width():
			var v:=Vector2((x+0.5)/12.0-32,(y+0.5)/12.0-512.0/24)
			img.set_pixel(x,y,Color(edge(v),0,0))
	coast=ImageTexture.create_from_image(img)
	for p:Province in world.lands:
		build(p)

func build(p:Province)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c:=centers[p.id]
	var bases:Array[Transform2D]=[]
	var vertices:=PackedVector3Array()
	# Leques com o mesmo número de segmentos em cada lado compartilhado.
	for k:int in p.polygon.size():
		var a:=xy(p.polygon[k-1])
		var b:=xy(p.polygon[k])
		bases.append(Transform2D((c-a)/N,(b-a)/N,a).affine_inverse())
		var altitude:=absf((c-a).cross((b-a).normalized()))
		var axis:Vector2=(b-a).normalized()
		if axis.x<0:
			axis=-axis
		for i:int in N+1:
			var row:=N-i+1
			for j:int in row:
				var v:=a+(c-a)*(float(i)/N)+(b-a)*(float(j)/N)
				var pos:=point(v)
				st.set_uv(Vector2(v.dot(axis),altitude*i/N))
				st.set_color(Color("799858").lerp(Color("a69e77"),smoothstep(0.28,1.2,pos.y)))
				st.add_vertex(pos)
				vertices.append(pos)
	# Índices locais em linhas triangulares decrescentes.
	var base:int=0
	for k:int in p.polygon.size():
		for i:int in N+1:
			var row:=N-i+1
			for j:int in row-1:
				var t:=base+j
				for idx:int in [t,t+1,t+row]:
					st.add_index(idx)
				if j<row-2:
					for idx:int in [t+1,t+row+1,t+row]:
						st.add_index(idx)
			base+=row
	st.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=st.commit()
	faces.append({"vertices":vertices,"bases":bases})
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	materials.append(mat)
	node.material_override=mat
	add_child(node)
	var body:=StaticBody3D.new()
	body.set_meta("province",p.id)
	var shape:=CollisionShape3D.new()
	shape.shape=node.mesh.create_trimesh_shape()
	shape.shape.backface_collision=true
	body.add_child(shape)
	node.add_child(body)

func paint(id:int,side:int,active:bool)->void:
	materials[id].set_shader_parameter("faction",[Color("929388"),Color("287ed8"),Color("d84b45")][side])
	materials[id].set_shader_parameter("selected",1.0 if active else 0.0)
