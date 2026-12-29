shader_type spatial;
render_mode unshaded;
uniform vec4 rim_color : source_color = vec4(0.25, 0.92, 1.0, 1.0);
uniform vec4 accent_color : source_color = vec4(1.0, 0.2, 0.78, 1.0);
uniform float pulse_speed = 2.0;
uniform float energy = 2.2;
void fragment() {
	float sweep = sin(UV.x * 12.0 - TIME * pulse_speed) * 0.5 + 0.5;
	float breathe = sin(TIME * pulse_speed * 0.6) * 0.2 + 0.8;
	vec3 col = mix(rim_color.rgb, accent_color.rgb, sweep);
	ALBEDO = col;
	EMISSION = col * energy * breathe;
}
