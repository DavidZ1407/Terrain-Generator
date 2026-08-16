@tool
extends MeshInstance3D

# --- Enums & Settings ---
# Defines the grid density of the terrain. 
# Higher values result in smoother, more detailed terrain but increase calculation time
enum ResolutionPreset { 
	res_64 = 64, 
	res_128 = 128, 
	res_256 = 256, 
	res_512 = 512, 
	res_1024 = 1024 
}

# Slider for world size: allows fine-tuned control over the mesh dimensions
@export_range(10.0, 2000.0, 10.0) var world_size := 500.0:
	set(value):
		world_size = value
		generate_water()

# Dropdown for resolution: uses the enum to switch between predefined mesh densities
@export var resolution_preset: ResolutionPreset = ResolutionPreset.res_256:
	set(value):
		resolution_preset = value
		generate_water()
		
# --- Constants ---
# Constants for AABB definition Calculation (cutting off) 
const AABB_HEIGHT_EXTENT = 40.0
const AABB_VERTICAL_OFFSET = -20.0

# Initializes the mesh generation when the node enters the scene tree
func _ready() -> void:
	generate_water() 

# Creates a new SurfaceTool instance to build mesh data
# Sets the primitive type to triangles to form the surface
func generate_water() -> void:
	var st = SurfaceTool.new() 
	st.begin(Mesh.PRIMITIVE_TRIANGLES) 

	# Converts the selected enum value to an integer for looping
	var res = int(resolution_preset) 

	# Nested loops to generate a grid of vertices covering the mesh area
	# Calculates the X-coordinate relative to the world size
	# Calculates the Z-coordinate relative to the world size
	for z in range(res):
		for x in range(res):
			var wx = (float(x) / (res - 1) - 0.5) * world_size 
			var wz = (float(z) / (res - 1) - 0.5) * world_size 
			
			# Normalizes U coordinate (0 to 1) based on loop progress
			# Normalizes V coordinate (0 to 1) based on loop progress
			# Assigns the UV map coordinate to the current vertex
			# Adds the vertex to the surface tool
			var u = float(x) / (res - 1) 
			var v = float(z) / (res - 1) 
			st.set_uv(Vector2(u, v)) 
			st.add_vertex(Vector3(wx, 0.0, wz)) 

	# Loops through the grid to connect vertices and form triangles using indices
	# Calculates the index of the current grid cell vertex
	for z in range(res - 1):
		for x in range(res - 1):
			var i = z * res + x 
			
			# Defines two triangles per grid cell to form a smooth quad face
			# Triangle 1
			st.add_index(i); 
			st.add_index(i + 1); 
			st.add_index(i + res) 
			# Triangle 2
			st.add_index(i + 1); 
			st.add_index(i + res + 1); 
			st.add_index(i + res) 
			
	# Automatically generates surface normals for proper lighting.
	st.generate_normals() 
	
	# Initializes a new ArrayMesh object
	# Bakes the surface tool data into the mesh
	# Assigns the newly generated mesh to the MeshInstance3D
	var array_mesh = ArrayMesh.new() 
	st.commit(array_mesh) 
	self.mesh = array_mesh 
	
	# Makes the bounding box larger to keep waves from getting cut off
	self.mesh.custom_aabb = AABB(
		Vector3(-world_size, AABB_VERTICAL_OFFSET, -world_size), 
		Vector3(world_size * 2, AABB_HEIGHT_EXTENT, world_size * 2)
	)
