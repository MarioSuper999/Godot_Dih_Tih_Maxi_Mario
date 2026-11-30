extends RigidBody3D

@export_group("Item Specific")

@export var mesh : Mesh
@export var icon : Image
@export var itemname : String
@export var Wait_time : float

@export_group("Scaling")

@export_range (0,10) var distancetoItem : float
@export_range (0,2) var textandIconScaling : float

@export_group("Scene specific (No touchy)")

@export var itemtxt : Label3D
@export var icons : Sprite3D
@export var progressbar : TextureProgressBar
@export var reversepickuptime : Timer

var charnear : bool
var pbody : Node3D
var cant_pickup : bool
var picked_up := false
signal itempickup
var change_direction = false
var timeleft : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	itemtxt.visible = false
	icons.visible = false

	itemtxt.text = InputMap.action_get_events("pickup")[0].as_text()[0]
	charnear = true
	$"Area3D/ItemPickupRange".shape.radius = distancetoItem
	$MeshInstance3D.mesh = mesh
	$ANmedif.shape = mesh.create_trimesh_shape()
	if Wait_time < 0.000000001:
		$pickuptime.wait_time = 0.000000001
		reversepickuptime.wait_time = 0.000000001
	else:
		$pickuptime.wait_time = Wait_time
		reversepickuptime.wait_time = Wait_time
	



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if pbody != null:
		var distance = global_position.distance_to(pbody.global_position)
		itemtxt.pixel_size = distance * 0.008 * textandIconScaling
		icons.pixel_size = distance * 0.013 * textandIconScaling
		if not picked_up:
			if charnear and Input.is_action_just_pressed("pickup") and pbody.rhand != null and not cant_pickup:
				#if reversepickuptime.is_stopped():
					#$pickuptime.wait_time = Wait_time
				#else:
					#$pickuptime.wait_time = reversepickuptime.time_left
				$pickuptime.start()
				reversepickuptime.stop()
				icons.visible = true
				change_direction = false

			elif Input.is_action_just_released("pickup"):
				reversepickuptime.wait_time = $pickuptime.wait_time
				reversepickuptime.start()
				change_direction = true
				timeleft = $pickuptime.time_left
				print(timeleft, "Timeleft")
				#$pickuptime.stop()
				#icons.visible = false

		
		if Input.is_action_just_pressed("drop") and picked_up == true:
			reparent($"/root/Game/Items")
			$Area3D.connect("body_exited",_on_area_3d_body_exited)
			$Area3D.connect("body_entered", _on_area_3d_body_entered)
			itemtxt.visible = true
			picked_up = false
			emit_signal("itempickup", icon, itemname, picked_up)
	if not change_direction:
		progressbar.set_progress_value((100 / $pickuptime.wait_time) * $pickuptime.time_left)
	else:
		progressbar.set_progress_value((100 / $pickuptime.wait_time) * (10-$pickuptime.time_left) + 10 * timeleft)
		print(((100 / $pickuptime.wait_time) * (10-$pickuptime.time_left) + 10 * timeleft))

	
func _change_pickup(state):
	cant_pickup = state

func _pickupwasheld():
	if pbody.rhand != null:
		$pickuptime.stop()
		if $Area3D.is_connected("body_exited", _on_area_3d_body_exited):
			$Area3D.disconnect("body_exited",_on_area_3d_body_exited)
		if $Area3D.is_connected("body_entered", _on_area_3d_body_entered):
			$Area3D.disconnect("body_entered", _on_area_3d_body_entered)
		reparent(pbody.rhand, false)
		global_position = pbody.rhand.global_position
		global_rotation = pbody.rhand.global_rotation
		itemtxt.visible = false
		icons.visible = false
		picked_up = true
		emit_signal("itempickup", icon, itemname, picked_up)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		charnear = true
		pbody = body
		itemtxt.visible = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == pbody:
		charnear = false
		pbody = null
		itemtxt.visible = false
		icons.visible = false


func _on_reversepickuptime_timeout() -> void:
	reversepickuptime.stop()
