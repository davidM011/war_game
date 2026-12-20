extends Node3D

func setup(coast:Texture2D)->void:
	var env:=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky:=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("477fba")
	sky.sky_horizon_color=Color("ffdbad")
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d6e5ff")
	env.ambient_light_energy=0.52
	env.fog_enabled=true
	env.fog_light_color=Color("afccdb")
	env.fog_density=0.0018
	var air:=WorldEnvironment.new()
	air.environment=env
	add_child(air)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-37,-52,0)
	sun.light_color=Color("ffdda9")
	sun.light_energy=1.18
	sun.shadow_enabled=true
	sun.shadow_blur=1.5
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance=85
	add_child(sun)
	var sea:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(320,320)
	plane.subdivide_width=240
	plane.subdivide_depth=240
	sea.mesh=plane
	sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
uniform sampler2D shore : filter_linear, repeat_disable;
varying vec2 p;
void vertex(){
	p=VERTEX.xz;
	VERTEX.y=.016*sin(p.x*2.+TIME)*cos(p.y*1.7+TIME*.8);
}
void fragment(){
	float d=texture(shore,p/vec2(64.,42.66667)+.5).r;
	float wave=sin(p.x*4.+TIME*1.8+cos(p.y*6.))+cos(p.y*8.+TIME*1.4+p.x*2.);
	float ripples=sin(p.y*17.+wave*2.+TIME);
	float foam=(1.-smoothstep(.03,.31,abs(d-.23+.065*wave)))*(.72+.2*ripples);
	vec3 water=mix(vec3(.009,.053,.115),vec3(.038,.37,.43),smoothstep(-4.4,.25,d));
	ALBEDO=mix(water*(1.+.048*wave+.02*ripples),vec3(.85,.96,.98),foam);
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.06*wave,1.,.045*ripples));
	ROUGHNESS=.22;
	SPECULAR=.34;
}
"""
	mat.shader=shader
	mat.set_shader_parameter("shore",coast)
	sea.material_override=mat
	add_child(sea)
