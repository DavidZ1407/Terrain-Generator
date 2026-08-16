@tool
extends MeshInstance3D

# --- Enums & Settings ---
# Defines the grid density of the terrain. 
# Higher values result in smoother, more detailed terrain but increase calculation time
enum TerrainResolution {
	RES_32 = 32, 
	RES_64 = 64, 
	RES_128 = 128, 
	RES_256 = 256, 
	RES_512 = 512, 
	RES_1024 = 1024
}

# The physical size of the terrain on the X and Z axes
@export_group("Terrain Dimensions")
@export_range(10.0, 2000.0, 10.0) 
var world_size: float = 500.0: 
	set(value):
		world_size = value
		_regenerate()

# The amount of vertices used to create the mesh
@export 
var resolution: TerrainResolution = TerrainResolution.RES_256: 
	set(value):
		resolution = value
		_regenerate()

# Maximum height of the generated terrain
@export_group("Height & Shape")
@export_range(10.0, 500.0, 10.0) 
var terrain_height: float = 60.0: 
	set(value):
		terrain_height = value
		_regenerate()

# Controls the "waviness" of the noise; higher values make the terrain more chaotic
@export_range(0.01, 1.0, 0.01) 
var noise_frequency: float = 0.1: 
	set(value):
		noise_frequency = value
		_regenerate()

# The random seed; changing this generates a completely different landscape
@export_range(0, 10000, 1) 
var seed_val: int = 50: 
	set(value):
		seed_val = value
		_regenerate()

# How deep the ocean/edges sink; higher values increase the height difference at the borders
@export_group("Island Settings")
@export_range(0.0, 200.0, 1.0) 
var ocean_depth: float = 60.0: 
	set(value):
		ocean_depth = value
		_regenerate()

# Controls the shape of the island border; higher values keep the center flat longer
@export_range(1.0, 100.0, 0.1) 
var island_plateau_size: float = 3.0: 
	set(value):
		island_plateau_size = value
		_regenerate()

# --- Constants for Noise Layers ---
const CONTINENT_SCALE: float = 0.2
const MOUNTAIN_SCALE: float = 1.0
const DETAIL_SCALE: float = 3.0

const MOUNTAIN_WEIGHT: float = 0.35
const DETAIL_WEIGHT: float = 0.10


func _ready() -> void:
	# Initial generation when the node enters the scene tree
	generate_terrain()

func _regenerate() -> void:
	# Ensures the terrain updates only when in the editor or during gameplay
	if Engine.is_editor_hint():
		call_deferred("generate_terrain")

func generate_terrain() -> void:
	# SurfaceTool helps to build custom meshes
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Configure the Perlin noise generator.
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = seed_val
	noise.frequency = noise_frequency
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM

	var res: int = int(resolution)

	#  Create Vertices
	for z: int in range(res):
		for x: int in range(res):
			# Map grid coordinates to world space positions.
			var wx: float = (float(x) / float(res - 1) - 0.5) * world_size
			var wz: float = (float(z) / float(res - 1) - 0.5) * world_size

			# Calculate circular falloff to ensure edges sink to the water level.
			var dist: float = clamp(sqrt(wx * wx + wz * wz) / (world_size * 0.5), 0.0, 1.0)
			var falloff: float = 1.0 - pow(dist, island_plateau_size)

			# Generate height using multiple noise layers (Continent, Mountains, Details).
			var continent: float = noise.get_noise_2d(wx * CONTINENT_SCALE, wz * CONTINENT_SCALE)
			var mountains: float = noise.get_noise_2d(wx * MOUNTAIN_SCALE, wz * MOUNTAIN_SCALE) * MOUNTAIN_WEIGHT
			var detail: float = noise.get_noise_2d(wx * DETAIL_SCALE, wz * DETAIL_SCALE) * DETAIL_WEIGHT

			var h: float = continent + mountains + detail
			# Apply power to sharpen mountain peaks if the area is above sea level.
			if h > 0.0:
				h = pow(h, 1.5)

			# Calculate final elevation including the falloff effect.
			var height: float = (h * terrain_height) - ((1.0 - falloff) * ocean_depth)
			
			# Normalize height values for shader coloring (0.0 to 1.0).
			var shader_height: float = clamp((height + terrain_height) / (terrain_height * 2.0), 0.0, 1.0)

			# - Color: Uses height for grayscale mapping (useful for shaders).
			st.set_color(Color(shader_height, shader_height, shader_height, 1.0))
			# - UV: Normalized 0.0 to 1.0 coordinates for texture mapping.
			st.set_uv(Vector2(float(x) / float(res), float(z) / float(res)))
			# - Vertex: The final 3D position in space.
			st.add_vertex(Vector3(wx, height, wz))

	#  Create Indices (Connect vertices to form triangles)
	for z: int in range(res - 1):
		for x: int in range(res - 1):
			var i: int = z * res + x
			# Add indices to define two triangles for every grid square.
			st.add_index(i) # bottom-left corner
			st.add_index(i + 1) # bottom-right
			st.add_index(i + res) # top-lef
			st.add_index(i + 1) # top-right
			st.add_index(i + res + 1) # bottem-right corner
			st.add_index(i + res)# top-left corner

	# Finalize the mesh generation.
	st.generate_normals()
	var array_mesh: ArrayMesh = ArrayMesh.new()
	st.commit(array_mesh)
	self.mesh = array_mesh
