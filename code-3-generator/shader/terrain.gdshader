// Defines this as a 3D shader, allowing access to standard 3D rendering features
shader_type spatial;

// Terrain Colors (Sand for low, Grass mid , Rock steep slopes, Snow Peaks)  
group_uniforms Terrain_Colors;
uniform vec3 color_sand  : source_color = vec3(0.85, 0.80, 0.55);
uniform vec3 color_grass : source_color = vec3(0.30, 0.75, 0.22);
uniform vec3 color_rock  : source_color = vec3(0.35, 0.35, 0.35);
uniform vec3 color_snow  : source_color = vec3(0.95, 0.95, 0.95);

// World & Height Settings (height color mapping ,height-based shading,vibrance color) 
group_uniforms World_Settings;
uniform float world_max_height  : hint_range(10.0, 500.0) = 30.0;
uniform float ambient_shadows   : hint_range(0.0, 1.0) = 1.0;
uniform float color_saturation  : hint_range(0.5, 2.0) = 1.5;

// --- Slope & Surface Settings (surfaces turn into rock, smooth vertex normals and face-flat normals)
group_uniforms Surface_Details;
uniform float rock_angle_threshold : hint_range(0.0, 1.0) = 1.0;
uniform float flat_shading_amount  : hint_range(0.0, 1.0) = 0.0;

// Terrain Constants 
// (Height grass layer begins to emerge, Height at which the grass coverage is full)
// (Height snow layer begins to appear, Height at which fully covered in snow) 
// The height level representing the ocean surface
const float GRASS_MIN_HEIGHT = 0.05;
const float GRASS_MAX_HEIGHT = 0.25;

const float SNOW_MIN_HEIGHT  = 0.75;
const float SNOW_MAX_HEIGHT  = 0.95;

const float WATERLINE_DEPTH  = 0.05;

// Vertical: position of the vertex in world space used for height-based coloring
// Falloff: value (mask) defining the island shape
// Normal:calculating slope and lighting orientation
varying float v_height;
varying float v_falloff;
varying vec3 v_normal;

//--Vertex----
// Passes height, vertex color, and normal data to the fragment shader
void vertex() {
	v_height = VERTEX.y;
	v_falloff = COLOR.r;
	v_normal = NORMAL; 
}

//-- Fragment --- 
void fragment() {
    //  FLAT SHADING CALCULATION
    // Calculates the gradient change between adjacent pixels
    // the cross product defines the normal vector of the flat triangle face
	// Blends between the original smooth vertex normals and the flat face normals
    vec3 flat_normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
    vec3 final_normal = mix(v_normal, flat_normal, flat_shading_amount);
    
    //  HEIGHT NORMALIZATION
    // Scales the current vertex height to a 0.0 - 1.0 range for easier masking
    float h = clamp(v_height / world_max_height, 0.0, 1.0);
    
    // SLOPE CALCULATION
    // Uses the dot product to measure surface steepness (0.0 = flat, 1.0 = vertical)
    float slope = 1.0 - dot(final_normal, vec3(0.0, 1.0, 0.0));
   

    // GENERATE MASKS: Create hard rock cut-off and soft height-based blends for grass and snow
    float rock_mask = step(rock_angle_threshold, slope);
    float grass_mask = smoothstep(GRASS_MIN_HEIGHT, GRASS_MAX_HEIGHT, h) * v_falloff;
    float snow_mask  = smoothstep(SNOW_MIN_HEIGHT, SNOW_MAX_HEIGHT, h);

    // APPLY COLORS
    // Mixes colors based on the calculated masks (the order dictates layering priority)
    vec3 final_color = mix(color_sand, color_grass, grass_mask);
    final_color = mix(final_color, color_rock, rock_mask);
    final_color = mix(final_color, color_snow, snow_mask);

    // SHORELINE DARKENING
    // Darkens the color if the height is below the defined water line (simulates wet sand)
    if (h < WATERLINE_DEPTH) { final_color *= 0.85; }

    //  COLOR GRADING
    // Converts color to grayscale and blends it back based on saturation settings
    vec3 grayscale = vec3(dot(final_color, vec3(0.299, 0.587, 0.114)));
    final_color = mix(grayscale, final_color, color_saturation);

    // FAKE AMBIENT OCCLUSION (Vertical brightness: Multiplies the base color AO gradient to add depth
    float fake_ao = smoothstep(0.0, 0.4, h);
    final_color *= mix(1.0 - (ambient_shadows * 0.5), 1.0, fake_ao);

    // Output
    // Assigns color to the pixel,Sets normal light reflects flat/smooth surfaces, surface roughness
    ALBEDO = final_color;
    NORMAL = final_normal; 
    ROUGHNESS = 0.9;
}