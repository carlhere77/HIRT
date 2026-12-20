shader_type spatial;
// v0.11.0: Yaprak/iğne/çiçek kartları: alfa kesme, rüzgârda salınım (gövde tabanı sabit, tepe daha çok),
// yaprak titreşimi, arkadan aydınlanma. Renk tonu köşe renginden (COLOR) gelir.
render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float alpha_cut = 0.45;
uniform float wind = 1.0;
uniform float sway_height = 8.0;
uniform vec3 backlight_col : source_color = vec3(0.32, 0.42, 0.14);
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y / sway_height, 0.0, 1.0);
	h = h * h;
	float ph = wp.x * 0.31 + wp.z * 0.23;
	VERTEX.x += sin(TIME * 1.5 + ph) * 0.09 * h * wind;
	VERTEX.z += cos(TIME * 1.2 + ph * 1.3) * 0.07 * h * wind;
	VERTEX += NORMAL * sin(TIME * 4.3 + ph * 7.0 + VERTEX.y * 3.1) * 0.02 * wind * clamp(VERTEX.y, 0.0, 1.0);
}
void fragment() {
	// iki yüz de aynı (dışa bakan) normali kullansın: kartın arkası kararmasın
	if (!FRONT_FACING) NORMAL = -NORMAL;
	vec4 t = texture(albedo_tex, UV);
	ALBEDO = t.rgb * COLOR.rgb;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ROUGHNESS = 0.78;
	SPECULAR = 0.3;
	BACKLIGHT = backlight_col * COLOR.rgb;
}
