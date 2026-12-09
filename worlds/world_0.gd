extends Node3D

var spawn_poss: Array[Vector3] = [];
var spawn_rots: Array[Vector3] = [];

func _ready() -> void:
	convert_csg_boxes_to_convex();
	for node in $SpawnNodes.get_children():
		spawn_poss.append(node.position);
		spawn_rots.append(node.rotation);

func get_spawn_pos(id: int) -> Vector3:
	return spawn_poss[id];
	
func get_spawn_rot(id: int) -> Vector3:
	return spawn_rots[id];

func convert_csg_boxes_to_convex() -> void:
	var csg_boxes: Array[Node] = find_children("*", "CSGBox3D", true, false);
	for node in csg_boxes:
		var csg_box: CSGBox3D = node as CSGBox3D;
		if (not csg_box.use_collision or not csg_box.is_root_shape()):
			continue;
		csg_box.use_collision = false;

		var body: StaticBody3D = StaticBody3D.new();
		body.collision_layer = csg_box.collision_layer;
		body.collision_mask = csg_box.collision_mask;

		var box_shape: BoxShape3D = BoxShape3D.new();
		box_shape.size = csg_box.size;
		var collision_shape: CollisionShape3D = CollisionShape3D.new();
		collision_shape.shape = box_shape;

		body.add_child(collision_shape);
		csg_box.add_child(body);
