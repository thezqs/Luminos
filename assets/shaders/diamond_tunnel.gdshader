shader_type canvas_item;

// Captura la pantalla detrás de este nodo
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Parámetros configurables
uniform vec2 light_center = vec2(0.5, 0.5);
uniform vec4 ray_color : source_color = vec4(1.0, 0.85, 0.5, 1.0);
uniform float grid_density : hint_range(4.0, 64.0) = 20.0; // Frecuencia de la rejilla
uniform float ray_speed : hint_range(-10.0, 10.0) = 0.5;   // Velocidad de movimiento
uniform float inner_radius : hint_range(0.0, 0.5) = 0.02;
uniform float falloff : hint_range(0.1, 5.0) = 1.5;         // Atenuación hacia las orillas
uniform float boost : hint_range(0.5, 5.0) = 2.0;           // Intensidad del filtro sobre el fondo

void fragment() {
	// 1. Obtener la imagen del fondo
	vec4 bg_color = texture(screen_texture, SCREEN_UV);

	// 2. Coordenadas relativas al centro
	vec2 delta = UV - light_center;
	float angle = atan(delta.y, delta.x);
	float dist = length(delta);

	// 3. Crear patrón de rejilla diagonal combinando dos ondas en el espacio polar
	// Al sumar y restar 'dist' con 'angle', creamos diagonales que se cruzan
	float line1 = sin((angle * grid_density) + (dist * grid_density * 2.0) + (TIME * ray_speed));
	float line2 = sin((angle * grid_density) - (dist * grid_density * 2.0) - (TIME * ray_speed));

	// Multiplicamos para obtener la intersección (patrón de rejilla/malla)
	float grid = smoothstep(0.1, 0.9, line1) * smoothstep(0.1, 0.9, line2);

	// 4. Máscaras de distancia (fade desde el centro y hacia afuera)
	float fade_inner = smoothstep(inner_radius, inner_radius + 0.05, dist);
	float fade_outer = pow(1.0 - clamp(dist * 1.2, 0.0, 1.0), falloff);

	float intensity = grid * fade_inner * fade_outer * boost;

	// 5. Filtrar el fondo: Iluminación aditiva/multiplicativa
	// Sumamos la luz de la rejilla directamente sobre los colores del fondo
	vec3 final_color = bg_color.rgb + (ray_color.rgb * intensity * ray_color.a);

	COLOR = vec4(final_color, bg_color.a);
}