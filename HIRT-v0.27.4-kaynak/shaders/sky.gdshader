shader_type sky;
// HIRT — gerçekçi gökyüzü: yükseklik degradesi, güneş diski ve halesi, hacimsi görünümlü bulutlar, yıldızlar.
// Parametreler main.gd tarafından günün saatine göre (seyrek) güncellenir; TIME kullanılmaz,
// böylece ışıma (radiance) haritası her karede yeniden hesaplanmaz.

uniform vec3 zenith_color : source_color = vec3(0.22, 0.42, 0.78);
uniform vec3 horizon_color : source_color = vec3(0.68, 0.78, 0.9);
uniform vec3 ground_color : source_color = vec3(0.32, 0.33, 0.35);
uniform vec3 sun_glow_color : source_color = vec3(1.0, 0.8, 0.55);
uniform vec3 cloud_light : source_color = vec3(1.0, 0.98, 0.95);
uniform vec3 cloud_shadow : source_color = vec3(0.55, 0.6, 0.68);
uniform float cloud_cover : hint_range(0.0, 1.0) = 0.42;
uniform vec2 cloud_offset = vec2(0.0);
uniform float star_amount : hint_range(0.0, 1.0) = 0.0;
uniform float sun_size = 1.0;
uniform float exposure = 1.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p, int oct) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < oct; i++) {
		v += a * vnoise(p);
		p = rot * p * 2.03 + vec2(17.1, 9.2);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = dir.y;
	vec3 col;
	if (h >= 0.0) {
		float t = pow(1.0 - h, 4.0);
		col = mix(zenith_color, horizon_color, t);
	} else {
		col = mix(horizon_color * 0.8, ground_color, clamp(-h * 5.0, 0.0, 1.0));
	}
	float sd = 0.0;
	if (LIGHT0_ENABLED) {
		sd = max(dot(dir, LIGHT0_DIRECTION), 0.0);
		float above = smoothstep(-0.1, 0.05, LIGHT0_DIRECTION.y);
		col += sun_glow_color * (pow(sd, 6.0) * 0.28 + pow(sd, 48.0) * 0.5) * above;
		if (!AT_CUBEMAP_PASS) {
			float disk = smoothstep(1.0 - 0.00025 * sun_size, 1.0 - 0.00012 * sun_size, sd);
			col += LIGHT0_COLOR * disk * 12.0 * above;
		}
	}
	// bulutlar: ufka doğru incelen düzlemsel izdüşüm
	if (h > 0.0) {
		vec2 uv = dir.xz / (h + 0.12) * 0.55 + cloud_offset;
		int oct = AT_CUBEMAP_PASS ? 2 : 5;
		float n = fbm(uv, oct);
		float cov = 1.0 - cloud_cover;
		float c = smoothstep(cov, cov + 0.28, n);
		float fade = smoothstep(0.0, 0.18, h);
		float n2 = 0.0;
		if (LIGHT0_ENABLED) {
			n2 = fbm(uv + LIGHT0_DIRECTION.xz * 0.12, AT_CUBEMAP_PASS ? 1 : 3);
		}
		float lit = clamp(0.6 + (n - n2) * 2.6, 0.0, 1.0);
		vec3 cc = mix(cloud_shadow, cloud_light, lit);
		cc += sun_glow_color * pow(sd, 8.0) * 0.35 * (1.0 - c);   // ince kenarlardan sızan ışık
		col = mix(col, cc, c * fade * 0.96);
		// yıldızlar
		if (star_amount > 0.001 && !AT_CUBEMAP_PASS) {
			vec2 sp = dir.xz / (h + 1.0) * 400.0;
			float s = hash12(floor(sp));
			float star = step(0.9975, s) * (0.5 + 0.5 * hash12(floor(sp) + 3.1));
			col += vec3(star) * star_amount * (1.0 - c) * smoothstep(0.05, 0.3, h);
		}
	}
	COLOR = col * exposure;
}
