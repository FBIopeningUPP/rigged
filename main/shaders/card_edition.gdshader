shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;
uniform vec4 base_color : source_color = vec4(0.95, 0.94, 0.90, 1.0);
uniform int edition_mode = 0; // 0=Normal, 1=Neon-Foil, 2=Glass, 3=Burned
uniform float sheen_speed = 2.2;
void fragment() {
	vec3 col = base_color.rgb;
	float alpha = 1.0;
	vec3 emit = vec3(0.0);
	if (edition_mode == 1) {
		float wave = sin((UV.x * 8.0 + UV.y * 5.0) + TIME * sheen_speed) * 0.5 + 0.5;
		vec3 gold = mix(vec3(0.78, 0.58, 0.22), vec3(1.0, 0.9, 0.55), wave);
		col = mix(col, gold, 0.4);
		emit = gold * (0.18 + wave * 0.25);
	} else if (edition_mode == 2) {
		float shine = pow(max(0.0, sin((UV.x - UV.y) * 10.0 + TIME * sheen_speed)), 4.0);
		col = mix(vec3(0.7, 0.9, 1.0), vec3(1.0), shine);
		alpha = 0.62 + shine * 0.35;
		emit = vec3(0.4, 0.8, 1.0) * shine * 0.6;
	} else if (edition_mode == 3) {
		float flicker = sin(UV.y * 16.0 - TIME * 6.0) * cos(UV.x * 12.0 + TIME * 4.0) * 0.5 + 0.5;
		vec3 ember = mix(vec3(0.18, 0.08, 0.05), vec3(1.0, 0.38, 0.08), flicker);
		col = mix(col, ember, 0.65);
		emit = vec3(1.0, 0.3, 0.05) * flicker * 0.85;
	}
	ALBEDO = col;
	ALPHA = alpha;
	EMISSION = emit;
}
