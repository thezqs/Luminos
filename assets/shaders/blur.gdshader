shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 5.0) = 4;

float rand(vec2 co) {
    vec3 p = fract(vec3(co.xyx) * vec3(443.897, 441.423, 437.195));
    p += dot(p, p.yzx + 19.19);
    return fract((p.x + p.y) * p.z);
}

void fragment() {
    float noise = (rand(SCREEN_UV) - 0.5) * 0.003 * blur_amount;
    vec2 jittered_uv = SCREEN_UV + vec2(noise);

    vec4 blurred_bg = textureLod(screen_texture, jittered_uv, blur_amount);

    COLOR = blurred_bg;
}