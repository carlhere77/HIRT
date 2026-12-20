shader_type spatial;
// v0.11.1: vertex_pbr + örnek başına kasa rengi. UV2.y < -0.5 olan köşeler (pencere/balkon kasası) rengini
// MultiMesh örneğinin özel verisinden (INSTANCE_CUSTOM: rgb renk, a metallik) alır. Böylece beyaz PVC,
// ahşap ve alüminyum kasalar aynı mesh'i paylaşır; bölge başına pencere çeşidi (çizim çağrısı) üçte birine iner.
varying vec4 tint;
void vertex() {
	tint = INSTANCE_CUSTOM;
}
void fragment() {
	float mark = step(UV2.y, -0.5);
	ALBEDO = COLOR.rgb * mix(vec3(1.0), tint.rgb, mark);
	ROUGHNESS = UV2.x;
	METALLIC = mix(UV2.y, tint.a, mark);
	SPECULAR = 0.5;
}
