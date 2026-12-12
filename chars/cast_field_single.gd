extends RayCast3D
class_name SingleCastForField;

const BRICK_EXEMPLAR = preload("uid://clbwypf3yvq2m");
var instance_brick: BrickExemplar = null;
var alr_coll: bool = false;
var field_ref: CastFieldContainer = null;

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

## true if the cast started inside geometry or if it hit something
##above too_tall_y
func is_inside_or_too_tall() -> bool:
	if (not is_colliding()):
		return false;
	if (get_collision_normal().is_zero_approx()):
		return true;
	if (field_ref == null):
		return false;
	return get_collision_point().y > field_ref.too_tall_y;

func get_cast_state() -> CastState:
	if (not is_colliding()):
		return CastState.NONE;
	if (is_inside_or_too_tall()):
		return CastState.INSIDE;
	return CastState.HIT;

func get_marked():
	instance_brick.get_marked();

func get_unmarked():
	instance_brick.get_unmarked();
