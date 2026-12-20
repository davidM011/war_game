extends Camera3D
var target:=Vector3(-7,0,0)
var pivot:=target
var distance:float=45
var desired:float=45
var yaw:float=0

func _ready()->void:
	near=0.045
	far=240
	fov=53
	current=true
	update_view(0)

func update_view(dt:float)->void:
	var turn:=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
	yaw+=turn*dt*1.55
	var axes:=Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	target+=axes.normalized().rotated(Vector3.UP,yaw)*dt*distance*.54
	target.x=clampf(target.x,-32,32)
	target.z=clampf(target.z,-21,21)
	var t:=1-exp(-12*dt)
	pivot=pivot.lerp(target,t)
	distance=lerpf(distance,desired,t)
	var angle:=deg_to_rad(32+47*smoothstep(2,38,distance))
	var center:=pivot+Vector3.UP*.39
	position=center+Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,yaw)*distance
	position.y=maxf(position.y,2.1)
	look_at(center)

func navigate(e:InputEvent)->void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		target-=Vector3(e.relative.x,0,e.relative.y).rotated(Vector3.UP,yaw)*distance/900
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:
			var hit:=cast(e.position)
			if not hit.is_empty():
				var anchor:Vector3=hit.position
				target=target.lerp(Vector3(anchor.x,0,anchor.z),.21)
			desired=maxf(2.45,desired*.81)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			desired=minf(60,desired/.81)

func cast(screen:Vector2)->Dictionary:
	var origin:=project_ray_origin(screen)
	var query:=PhysicsRayQueryParameters3D.create(origin,origin+project_ray_normal(screen)*180)
	return get_world_3d().direct_space_state.intersect_ray(query)

