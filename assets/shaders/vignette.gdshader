shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.4;
uniform float strength : hint_range(0.0, 10.0) = 2.0;
uniform vec4 modulate : source_color = vec4(1,1,1,1);

void fragment() {
	float d = distance(UV, vec2(0.5)) * intensity;

	float vignette = pow(d, strength);

	vignette = clamp(vignette, 0.0, 1.0);

	COLOR = vec4(vignette_color.rgb, vignette_color.a * vignette) * modulate;
}