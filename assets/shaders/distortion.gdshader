shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

uniform float frequency : hint_range(1.0, 100.0) = 30.0;
uniform float speed : hint_range(0.1, 10.0) = 3.0;
uniform float strength : hint_range(0.0, 0.05) = 0.005;

void fragment() {
    float wave = sin(SCREEN_UV.y * frequency + TIME * speed);

    vec2 jittered_uv = SCREEN_UV;
    jittered_uv.x += wave * strength;

    vec4 bg = textureLod(screen_texture, jittered_uv, 0.0);
    COLOR = bg;
}