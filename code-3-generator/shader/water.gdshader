// Defines this as a 3D shader, allowing access to standard 3D rendering features.
shader_type spatial;
// Enables standard transparency blending and allows the shader to contribute to depth sorting.
render_mode blend_mix, depth_prepass_alpha;

// Water Colors (deep water, shallow shore area)
group_uniforms Water_Colors;
uniform vec3 deep_color    : source_color = vec3(0.03, 0.18, 0.45);
uniform vec3 shallow_color : source_color = vec3(0.25, 0.75, 0.90);

// Wave & Surface Settings (Speed wave, height wave)
group_uniforms Wave_Settings;
uniform float wave_speed     : hint_range(0.0, 5.0) = 1.5;
uniform float wave_amplitude : hint_range(0.0, 2.0) = 0.5;

// --- Material Properties ----
// blurry or sharp surface reflections
// intensity specular highlights
// metallic the surface
// transparency of the material
group_uniforms Material_Properties;
uniform float roughness : hint_range(0.0, 1.0) = 0.2;
uniform float specular  : hint_range(0.0, 1.0) = 0.8;
uniform float metallic  : hint_range(0.0, 1.0) = 0.1;
uniform float alpha     : hint_range(0.0, 1.0) = 1.0;

// --- Constants ---
// Sets the baseline height for the deep/shallow water transition
// Determines the sensitivity of the color transition across heights
// Controls the visible intensity of the water surface ripples
// Defines the sharpness of the light glow at glancing angles
// Adjusts the brightness of the glow reflection effect
const float HEIGHT_BLEND_OFFSET = 0.6;
const float HEIGHT_BLEND_SCALE  = 0.1; 
const float WAVE_NORMAL_SCALE   = 0.3; 
const float FRESNEL_POWER       = 3.0; 
const float FRESNEL_INTENSITY   = 0.2; 

// Stores the 3D world-space coordinates of each pixel, interpolated from vertex positions
varying vec3 world_pos;

// Calculates sine-based wave displacement.
// Combines x,y and time to create a directional wave motion
// Multiplies sine and cosine to create non-linear rolling wave pattern
float get_wave(vec2 pos, float t) {
    float angle = pos.x * 0.1 + pos.y * 0.1 + t;
    return sin(angle) * cos(pos.x * 0.05 - t);
}

//--Vertex---
void vertex() {
    // Set How fast should the waves travel
	// First Wave The large, gentle base wave.
	// Second Wave A smaller, faster wave added on top.
	// the movement irregular instead perfectly (make it more alive) 
	// Move the point up or down based on wave 
	// Save the final world position for the Fragment Shader (knows right color deep blue or shallow) 
    float t = TIME * wave_speed;
    float h = get_wave(VERTEX.xz, t) * wave_amplitude;
    h += get_wave(VERTEX.xz * 1.5 + vec2(10.0), t * 1.2) * (wave_amplitude * 0.5);
    VERTEX.y += h;
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

//--Fragment---
void fragment() {
    // BASE WATER COLOR, Determine color based on world height
	// COMPOSITION
	// EMISSION & Glow Rim
    // Add specular-like highlights at grazing angles.
    float height = clamp(world_pos.y * HEIGHT_BLEND_SCALE + HEIGHT_BLEND_OFFSET, 0.0, 1.0);
    vec3 water_col = mix(deep_color, shallow_color, height);
    ALBEDO = water_col;
    float fresnel = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), FRESNEL_POWER);
    EMISSION = (vec3(fresnel) * FRESNEL_INTENSITY);
    
	// ---PBR Material Properties ----
	// intensity of the shiny highlight
	// how "metal-like" the surface is
	//how blurry/matte
	// opacity
    SPECULAR = specular;
    METALLIC = metallic;
    ROUGHNESS = roughness;
    ALPHA = alpha;

// ORGANIC NORMALS: Simulates surface ripples by distorting the normal vectors
// Scales the world coordinates to define the ripple frequency
// Calculates ripple offset on the X-axis using layered sine waves
// Calculates ripple offset on the Z-axis using layered cosine waves
// Combines offsets into a 3D vector and normalizes it to unit length
// Blends the base vertex normal with animated ripple normal
    vec2 uv = world_pos.xz * 0.4; 
    float nx = sin(uv.x + TIME * 0.5) * 0.1 + sin(uv.x * 2.1 + TIME) * 0.05; 
    float nz = cos(uv.y + TIME * 0.5) * 0.1 + cos(uv.y * 2.3 + TIME) * 0.05; 
    vec3 wave_normal = normalize(vec3(nx, 1.0, nz)); 
    NORMAL = mix(NORMAL, wave_normal, WAVE_NORMAL_SCALE); 
}