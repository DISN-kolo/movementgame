extends MeshInstance3D
class_name TerrainTest;

@export var size: int = 100;
@export var cell: float = 1.0;
@export var height_scale: float = 10.0;
@export var noise: FastNoiseLite;


func _ready() -> void:
	if noise == null:
		noise = FastNoiseLite.new();
		noise.frequency = 0.02;

	var st: SurfaceTool = SurfaceTool.new();
	st.begin(Mesh.PRIMITIVE_TRIANGLES);

	for x in range(size):
		for z in range(size):
			var p00: Vector3 = _point(x, z);
			var p10: Vector3 = _point(x + 1, z);
			var p01: Vector3 = _point(x, z + 1);
			var p11: Vector3 = _point(x + 1, z + 1);

			st.add_vertex(p00);
			st.add_vertex(p10);
			st.add_vertex(p01);

			st.add_vertex(p10);
			st.add_vertex(p11);
			st.add_vertex(p01);

	st.index();
	st.generate_normals();
	mesh = st.commit();
	create_trimesh_collision();


func _point(x: int, z: int) -> Vector3:
	var h: float = noise.get_noise_2d(x, z) * height_scale;
	return Vector3(x * cell, h, z * cell);
