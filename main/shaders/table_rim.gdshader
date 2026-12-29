shader_type spatial;
uniform vec4 rim_color : source_color = vec4(0.24, 0.13, 0.06, 1.0);
uniform vec4 accent_color : source_color = vec4(0.14, 0.07, 0.03, 1.0);
uniform vec4 brass_color : source_color = vec4(0.62, 0.45, 0.2, 1.0);
uniform float grain_scale = 18.0;
uniform float sheen = 0.08;

void fragment() {
	float grain = sin(UV.x * grain_scale + sin(UV.y * 8.0) * 1.4) * 0.5 + 0.5;
	vec3 wood = mix(accent_color.rgb, rim_color.rgb, grain * 0.75 + 0.25);
	float band = smoothstep(0.92, 0.99, sin(UV.y * 6.28318) * 0.5 + 0.5);
	vec3 col = mix(wood, brass_color.rgb, band * 0.25);
	ALBEDO = col;
	ROUGHNESS = mix(0.42, 0.28, band);
	METALLIC = band * 0.45;
	EMISSION = brass_color.rgb * band * sheen;
}
