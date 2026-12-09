extends RayCast3D
class_name SingleCastForField;

const BRICK_EXEMPLAR = preload("uid://clbwypf3yvq2m");
var instance_brick: BrickExemplar = null;
var alr_coll: bool = false;

enum CastState { NONE, HIT, INSIDE };

func _ready() -> void:
	instance_brick = BRICK_EXEMPLAR.instantiate();
	instance_brick.position = target_position;
	add_child(instance_brick);

func _physics_process(delta: float) -> void:
	var is_hitting: bool = get_cast_state() == CastState.HIT;
	if (is_hitting):
		instance_brick.scale.y = (get_collision_point().y -
			instance_brick.global_position.y) + 0.01;
	if (is_hitting and not alr_coll):
		instance_brick.set_vis();
		alr_coll = true;
	elif (not is_hitting and alr_coll):
		instance_brick.set_invis();
		alr_coll = false;

func is_inside() -> bool:
	if (not is_colliding()):
		return false;
	return get_collision_normal().is_zero_approx();

func get_cast_state() -> CastState:
	if (not is_colliding()):
		return CastState.NONE;
	if (is_inside()):
		return CastState.INSIDE;
	return CastState.HIT;

func get_marked():
	instance_brick.get_marked();

func get_unmarked():
	instance_brick.get_unmarked();
