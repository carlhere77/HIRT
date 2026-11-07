shader_type spatial;
// v0.11.0: Pencere camı: gökyüzü yansıması + iç mekân + tül/perde (atlas), parlak yansıma.
// Gece: örnek (MultiMesh) renginin alfası 1 olan pencereler sıcak ışıkla yanar (night = genel parlaklık).
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float night = 0.0;
varying float lit;
void vertex() {
	lit = COLOR.a;
}
void fragment() {
	vec4 t = texture(tex, UV);
	ALBEDO = t.rgb * mix(0.72, 0.3, clamp(night * lit, 0.0, 1.0));
	ROUGHNESS = 0.06;
	METALLIC = 0.25;
	SPECULAR = 0.85;
	float l = dot(t.rgb, vec3(0.333));
	EMISSION = vec3(1.0, 0.74, 0.45) * night * lit * (0.25 + 1.4 * l);
}
