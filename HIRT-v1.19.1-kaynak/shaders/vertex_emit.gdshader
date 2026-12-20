shader_type spatial;
// v0.10.4: dünya birleştirmesi için ışıklı tek malzeme: renk köşe renginde, parlaklık UV2.x'te.
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.8;
	EMISSION = COLOR.rgb * UV2.x;
}
