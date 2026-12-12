extends Node3D
class_name CastFieldContainer;

var x_rad: int = 4;
var z_len: int = 20;
var spacer: float = 0.198/1.6;
var central_pos: Vector3 = Vector3(0.0, 1.0, -0.532);

var ledge_row_z: int = -1;
var x_gap: int = 6;

const SINGLE_CAST_FOR_FIELD = preload("uid://cimq22qri4u6f");
var scff_i: SingleCastForField = null;

var casts_references: Dictionary[Vector2i, SingleCastForField];
var tgt_pos = Vector3(0, -1.995, 0);

var pc_ref: Player = null;

# TODO make these actually depend on the bottom of the top raycasts for vaults

## Fraction of the player's height above which a cast hit counts
##as "too tall" (== "start inside wall" also)
var too_tall_height_frac: float = 0.5;
var too_tall_y: float = INF;

var row_meanies: Array[float] = [];
var row_marked: Array[bool] = [];

## Result of a single in_group_checker() pass
class InGroupRes:
	var max_y: float = -INF;
	var min_y: float = INF;
	var second_min_y: float = INF;
	var totals: float = 0;
	var count: int = 0;
	var meanie: float = 0;
	var has_outlier: bool = false;
	var forgave_one: bool = false;

	func reset() -> void:
		max_y = -INF;
		min_y = INF;
		second_min_y = INF;
		totals = 0;
		count = 0;
		meanie = 0;
		has_outlier = false;
		forgave_one = false;

var group_res: InGroupRes = InGroupRes.new();

func _ready() -> void:
	row_meanies.resize(z_len + 1);
	row_marked.resize(z_len + 1);
	for x in range(-x_rad, x_rad + 1):
		for z in range(0, z_len + 1):
			scff_i = SINGLE_CAST_FOR_FIELD.instantiate();
			scff_i.position = central_pos + Vector3(
				x * spacer,
				0,
				- z * spacer
			);
			scff_i.target_position = tgt_pos;
			scff_i.field_ref = self;
			add_child(scff_i);
			casts_references[Vector2i(x, z)] = scff_i;

func _physics_process(delta: float) -> void:
	rotation.y = pc_ref.head_pc.rotation.y;
	too_tall_y = (
		pc_ref.feet_y +
		pc_ref.default_capsule_height * too_tall_height_frac
	);
	ledge_row_z = -1;
	for z in range(0, z_len + 1):
		var light_up_row: bool = false;
		row_meanies[z] = -INF;
		for x_left in range(-x_rad, x_rad - x_gap + 2):
			var res: InGroupRes = in_group_checker(
				x_left,
				x_left + x_gap,
				z,
				0.1
			);
			if (res.has_outlier == false):
				light_up_row = true;
				row_meanies[z] = res.meanie;
				break;
		row_marked[z] = light_up_row;
		if (light_up_row == true):
			mark_row(z);
		else:
			unmark_row(z);

## Just sets a cast row's prisms green.
func mark_row(z: int) -> void:
	for x in range(-x_rad, x_rad + 1):
		casts_references[Vector2i(x, z)].get_marked();

## Just returns a cast row's prisms to normal color.
func unmark_row(z: int) -> void:
	for x in range(-x_rad, x_rad + 1):
		casts_references[Vector2i(x, z)].get_unmarked();

## Checks if a group of casts in a row is eligible to be "vaultable".
## Returns the shared group_res instance
func in_group_checker(
		x_from: int,
		x_to: int,
		z: int,
		parameter: float) -> InGroupRes:
	var res: InGroupRes = group_res;
	res.reset();
	for x in range(x_from, x_to):
		var current_cast: SingleCastForField = casts_references[
			Vector2i(x, z)
		];
		if (current_cast.is_inside_or_too_tall()):
			res.has_outlier = true;
			return res;
		if (current_cast.is_colliding() == false):
			if (res.forgave_one == false):
				res.forgave_one = true;
			else:
				res.has_outlier = true;
			continue;
		var cur_col_y: float = current_cast.get_collision_point().y;
		res.max_y = max(cur_col_y, res.max_y);
		if (cur_col_y < res.min_y):
			res.second_min_y = res.min_y;
			res.min_y = cur_col_y;
		elif (cur_col_y < res.second_min_y):
			res.second_min_y = cur_col_y;
		res.totals += cur_col_y;
		res.count += 1;

	res.meanie = res.totals/res.count;
	if (res.forgave_one == true and res.has_outlier == false):
		res.has_outlier = (
			(res.max_y - res.meanie > parameter) or
			(res.meanie - res.min_y > parameter)
		);
		return res;

	if (res.count >= x_gap - 1):
		var mean_without_lowest: float = (
			res.totals - res.min_y
		)/(res.count - 1);
		res.has_outlier = (
			(res.max_y - mean_without_lowest > parameter) or
			(mean_without_lowest - res.second_min_y > parameter)
		);
		res.meanie = mean_without_lowest;
	return res;
