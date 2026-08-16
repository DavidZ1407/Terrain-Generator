// Defines this as a 3D shader, allowing access to standard 3D rendering features
shader_type spatial;
// Cull front faces to render the outline behind the original mesh
render_mode cull_front, unshaded; 

// Controls the scale of the outward vertex expansion, Coloure for Outline
uniform float thickness : hint_range(0.0, 1.00) = 0.7;
uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

//--Vertex---
void vertex() {
    // Offset each vertex along its normal to inflate the mesh
    VERTEX += NORMAL * thickness;
}

//--Fragment---
void fragment() {
	// Set the solid color of the expanded geometry
    ALBEDO = outline_color.rgb;
}