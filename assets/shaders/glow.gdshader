shader_type canvas_item;

uniform vec2 mouse_position = vec2(0.5, 0.5);
uniform float glow_radius = 0.2;
uniform vec4 glow_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float glow_intensity = 1.0;

void fragment() {
    float dist = distance(UV, mouse_position);
    float glow_factor = 1.0 - smoothstep(0.0, glow_radius, dist);

    // RGB se mantiene blanco, solo baja el alpha
    COLOR = vec4(glow_color.rgb, glow_color.a * glow_factor * glow_intensity);
}