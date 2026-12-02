shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D noise_texture : hint_default_white;

// Parámetros de control
uniform float blur_amount : hint_range(0.0, 5.0) = 2.0;
uniform float refraction_strength : hint_range(0.0, 0.1) = 0.015;

uniform vec3 glass_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float glass_alpha : hint_range(0.0, 1.0) = 0.25;

// Nuevos controles para el borde de luz (efecto 3D)
uniform float edge_thickness : hint_range(0.0, 0.1) = 0.03;
uniform float edge_brightness : hint_range(0.0, 2.0) = 1.0;

void fragment() {
    // 1. Refracción con ruido
    vec2 noise = texture(noise_texture, UV * 2.0).rg;
    vec2 distorted_uv = SCREEN_UV + (noise - 0.5) * refraction_strength;

    // 2. Fondo difuminado
    vec4 screen_col = textureLod(SCREEN_TEXTURE, distorted_uv, blur_amount);

    // 3. Crear el borde brillante superior (simula la luz rebotando en el borde del cristal)
    // Suavizamos el borde superior (UV.y cercano a 0)
    float top_edge = smoothstep(0.0, edge_thickness, UV.y);
    float light_highlight = (1.0 - top_edge) * edge_brightness;

    // También añadimos un brillo muy sutil en las esquinas o bordes laterales
    float side_edge = smoothstep(0.0, edge_thickness, UV.x) * smoothstep(1.0, 1.0 - edge_thickness, UV.x);
    float border_glow = light_highlight + ((1.0 - side_edge) * 0.2);

    // 4. Mezcla final
    vec3 final_rgb = mix(screen_col.rgb, glass_color, glass_alpha);

    // Le sumamos el destello de los bordes para darle volumen
    final_rgb += vec3(border_glow * 0.4);

    COLOR = vec4(final_rgb, 1.0);
}