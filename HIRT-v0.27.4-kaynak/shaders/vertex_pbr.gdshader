shader_type spatial;
// v0.10.4: dünya birleştirmesi için tek malzeme. Renk köşe renginde (doğrusal), pürüzlülük ve metallik
// UV2'de taşınır: yüzlerce düz renkli malzeme bölge başına tek çizim çağrısına iner.
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = UV2.x;
	METALLIC = UV2.y;
	SPECULAR = 0.5;
}
