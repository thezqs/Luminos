shader_type canvas_item;

uniform vec4 bg_color : source_color = vec4(0.02, 0.05, 0.08, 1.0);
uniform vec4 primary_color : source_color = vec4(0.1, 0.55, 0.65, 1.0);
uniform vec4 highlight_color : source_color = vec4(0.3, 0.85, 0.8, 1.0);

uniform float speed : hint_range(-2.0, 2.0) = 0.3;
uniform float scale : hint_range(1.0, 20.0) = 5.0;

varying float time_pulse;
uniform vec4 modulate : source_color = vec4(1,1,1,1);

void vertex() {
    time_pulse = sin(TIME) * speed;
}

void fragment() {
    vec2 uv = UV;

    float scale_y1 = scale * 0.6 + time_pulse * uv.y;
    float scale_x2 = scale * 0.8 - time_pulse * uv.x;
    float speed2 = speed * 0.7;

    float wave1 = sin(uv.x * scale + uv.y * scale_y1 + TIME * speed);
    float wave2 = cos(uv.x * scale_x2 - uv.y * scale + TIME * speed2);

    float blend = (wave1 + wave2) * 0.25 + 0.5;
    blend = smoothstep(0.15, 0.85, blend);

    float blend_pow3 = blend * blend * blend;

    vec3 col = mix(bg_color.rgb, primary_color.rgb, blend);
    col = mix(col, highlight_color.rgb, blend_pow3);

    COLOR = vec4(col, bg_color.a) * modulate;
}