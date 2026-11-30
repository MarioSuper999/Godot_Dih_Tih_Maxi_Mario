extends StaticBody3D
var room_dict = {
	# example = [Vector2(min_short_side,max_short_side), Vector2(min_ration,max_ratio)]
	square = [Vector2(2, 5), Vector2(1,1)],
	long = [Vector2(0.5, 1), Vector2(4,5)],
}
var types = ["square", "long"]
var room_type = room_dict[types.pick_random()]
var axis = ["z","x"].pick_random()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func box_innit(type):
	if not type == "any":
		room_type = room_dict[type]
	var scaling = Vector3()
	var dir = [1,-1].pick_random()
	var short_side = randi_range(room_type[0].x,room_type[0].y)
	if axis == "x":
		scaling = Vector3(short_side * randi_range(room_type[1].x,room_type[1].y),1,short_side)
	elif axis == "z":
		scaling = Vector3(short_side,1,short_side * randi_range(room_type[1].x,room_type[1].y))
	else:
		print("fuck you")
		#del_system32()
		return
		 
	self.scale = scaling
	
	var size = scaling*20
	return [size, axis, dir, room_type]



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
