extends RefCounted
# Combina as primitivas de cada peça rígida em uma superfície.
var st:=SurfaceTool.new()
var count:int=0
func _init()->void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func add(mesh:PrimitiveMesh,p:Vector3,tint:Color,rot:Vector3)->void:
	var basis:=Basis.from_euler(rot)
	var arrays:=mesh.get_mesh_arrays()
	var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	for i:int in verts.size():
		st.set_normal(basis*normals[i])
		st.set_color(tint)
		st.add_vertex(p+basis*verts[i])
	for index:int in indices:
		st.add_index(count+index)
	count+=verts.size()

func box(p:Vector3,size:Vector3,color:Color,rot:Vector3=Vector3.ZERO)->void:
	var m:=BoxMesh.new()
	m.size=size
	add(m,p,color,rot)

func tube(p:Vector3,r:float,h:float,color:Color,top:float=-1,rot:Vector3=Vector3.ZERO,sides:int=8)->void:
	var m:=CylinderMesh.new()
	m.radial_segments=sides
	m.rings=0
	m.height=h
	m.bottom_radius=r
	m.top_radius=r if top<0 else top
	add(m,p,color,rot)

func finish(metal:float=0)->ArrayMesh:
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.metallic=metal
	mat.roughness=.84-metal*.48
	st.set_material(mat)
	return st.commit()

func mount(parent:Node3D,metal:float=0)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=finish(metal)
	parent.add_child(node)
	return node
