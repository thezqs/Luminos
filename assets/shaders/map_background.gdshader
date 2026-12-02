shader_type canvas_item;

uniform vec2 camera_pos = vec2(0.0);
uniform float tile_size : hint_range(16.0, 512.0) = 128.0;
uniform float parallax_factor : hint_range(0.0, 2.0) = 0.3;
uniform vec4 line_color : source_color = vec4(1, 1, 1, 0.15);
uniform float shape_type : hint_range(0.0, 2.0, 1.0) = 0.0; // 0=hex, 1=círculo, 2=cuadrado

// Hash para variación por celda
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// SDF hexágono
float hexagon(vec2 p, float r) {
    p = abs(p);
    return max(dot(p, normalize(vec2(1.0, 1.73))), p.x) - r;
}

// SDF círculo
float circle(vec2 p, float r) {
    return length(p) - r;
}

// SDF cuadrado
float square(vec2 p, float r) {
    vec2 d = abs(p) - r;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

void fragment() {
    // UV en píxeles del mundo (esto es la clave del movimiento con el mundo)
    vec2 world_uv = UV * (1.0 / TEXTURE_PIXEL_SIZE) + camera_pos * parallax_factor;

    // Tiling infinito
    vec2 cell = floor(world_uv / tile_size);
    vec2 local = fract(world_uv / tile_size) - 0.5;

    // Variación por celda para que no se vea uniforme
    float h = hash(cell);
    float size = 0.15 + h * 0.2;

    // Elegir SDF según shape_type
    float d = 0.0;
    if (shape_type < 0.5) {
        d = hexagon(local * 2.0, size * 2.0);
    } else if (shape_type < 1.5) {
        d = circle(local, size);
    } else {
        d = square(local, size);
    }

    // Solo dibuja el borde (línea)
    float line = smoothstep(0.02, 0.0, abs(d));

    // Solo algunas celdas tienen forma (variación)
    float visible = step(0.7, h);

    COLOR = vec4(line_color.rgb, line_color.a * line * visible);
}