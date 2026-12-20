extends RefCounted

var id:int
var name:String
var owner_id:int
var home:int
var is_core:bool:
	get: return home != 0 and owner_id == home
var is_urban:bool
var morale:int = 90
var truck:bool=false
var buildings:Dictionary = {}
var production_queue:Array[Dictionary] = []
var neighbors:Array[int] = []
var base_production:Dictionary
var center:Vector2
var polygon:PackedVector2Array
var district:Node3D
var caption:Label

# Valores por segundo de simulação.
func factor() -> float:
	var control:float = 1.0 if is_core else 0.25 + morale * 0.005
	return control * (1.6 if truck else 1.0) * (1.0 + 0.5 * buildings.get("industry",0))
