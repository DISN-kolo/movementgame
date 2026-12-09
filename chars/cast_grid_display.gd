extends Control
class_name CastGridDisplay;

const CELL_SIZE: float = 14.0;
const CELL_STEP: float = 15.0;
const MARGIN: float = 16.0;
const GRID_ALPHA: float = 0.7;

const COLOR_BACKDROP: Color = Color(0, 0, 0, 0.25);
const COLOR_NONE: Color = Color(1, 1, 1, 0);
const COLOR_HIT: Color = Color(1, 1, 1, 1);
const COLOR_MARKED: Color = Color(0.2, 1.0, 0.2, 1);

var container: CastFieldContainer = null;
var cell_rects: Dictionary[Vector2i, ColorRect] = {};
var cell_labels: Dictionary[Vector2i, Label] = {};
var last_keys: Dictionary[Vector2i, int] = {};

func setup(new_container: CastFieldContainer) -> void:
	container = new_container;
	var cols: int = container.x_rad * 2 + 1;
	var rows: int = container.z_len + 1;
	var grid_w: float = cols * CELL_STEP;
	var grid_h: float = rows * CELL_STEP;

	mouse_filter = Control.MOUSE_FILTER_IGNORE;
	modulate.a = GRID_ALPHA;
	anchor_left = 1.0;
	anchor_right = 1.0;
	anchor_top = 0.0;
	anchor_bottom = 0.0;
	offset_left = -(grid_w + MARGIN);
	offset_right = -MARGIN;
	offset_top = MARGIN;
	offset_bottom = MARGIN + grid_h;

	var backdrop: ColorRect = ColorRect.new();
	backdrop.color = COLOR_BACKDROP;
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE;
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT);
	add_child(backdrop);

	for x in range(-container.x_rad, container.x_rad + 1):
		for z in range(0, container.z_len + 1):
			var key: Vector2i = Vector2i(x, z);
			var rect: ColorRect = ColorRect.new();
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE;
			rect.size = Vector2(CELL_SIZE, CELL_SIZE);
			rect.position = Vector2(
				(x + container.x_rad) * CELL_STEP,
				(container.z_len - z) * CELL_STEP
			);
			rect.color = COLOR_NONE;
			add_child(rect);

			var label: Label = Label.new();
			label.text = "X";
			label.visible = false;
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE;
			label.set_anchors_preset(Control.PRESET_FULL_RECT);
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER;
			label.add_theme_font_size_override("font_size", 12);
			label.add_theme_constant_override("outline_size", 3);
			label.add_theme_color_override("font_outline_color", Color.BLACK);
			rect.add_child(label);

			cell_rects[key] = rect;
			cell_labels[key] = label;
			last_keys[key] = -1;

func _process(delta: float) -> void:
	if (container == null):
		return ;
	for key in cell_rects:
		var state: SingleCastForField.CastState = (
			container.casts_references[key].get_cast_state()
		);
		var marked: bool = container.row_marked[key.y];
		var cache_key: int = state;
		if (marked):
			cache_key += 3;
		if (last_keys[key] == cache_key):
			continue;
		last_keys[key] = cache_key;

		var rect: ColorRect = cell_rects[key];
		var label: Label = cell_labels[key];
		label.visible = state == SingleCastForField.CastState.INSIDE;
		if (state == SingleCastForField.CastState.HIT):
			if (marked):
				rect.color = COLOR_MARKED;
			else:
				rect.color = COLOR_HIT;
		else:
			rect.color = COLOR_NONE;
