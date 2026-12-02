shader_type canvas_item;

uniform float progress : hint_range(-1, 2) = -0.3;

uniform float band_size : hint_range(0.1, 1) = 0.3;

uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
    float height = 1.0 - UV.y;

    float fill_in = smoothstep(progress - band_size, progress, height);
    float fill_out = smoothstep(progress, progress + band_size, height);

    float band = fill_in - fill_out;

    COLOR = vec4(flash_color.rgb, band * flash_color.a);
}