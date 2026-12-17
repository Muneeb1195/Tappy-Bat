shader_type canvas_item;

uniform float pixel_steps = 24.0;
uniform vec4 rim_color : source_color = vec4(0.58, 0.96, 1.0, 0.95);
uniform vec4 core_color : source_color = vec4(0.22, 0.68, 0.95, 0.28);
uniform vec4 highlight_color : source_color = vec4(0.94, 0.99, 1.0, 1.0);
uniform float rim_thickness = 0.20;
uniform float inner_opacity = 0.28;
uniform float pulse_speed = 3.2;

void fragment() {
	vec2 q_uv = (floor(UV * pixel_steps) + 0.5) / pixel_steps;
	vec2 p = q_uv * 2.0 - 1.0;
	float dist = length(p);

	if (dist > 0.96) {
		discard;
	}

	float angle = atan(p.y, p.x);
	float shimmer = 0.5 + 0.5 * sin(angle * 3.0 - TIME * pulse_speed);
	float pulse = 0.5 + 0.5 * sin(TIME * (pulse_speed * 0.85));

	float rim_start = 0.96 - rim_thickness - pulse * 0.04;
	float is_rim = step(rim_start, dist);
	float is_outer_edge = step(0.86, dist);

	float ripple = 0.5 + 0.5 * sin(dist * 14.0 - TIME * (pulse_speed * 1.4));
	float core_alpha = inner_opacity * (0.65 + 0.35 * ripple);

	vec2 spec_p = p - vec2(-0.36, -0.36);
	float spec = step(length(spec_p), 0.22) * step(0.42, dist);

	vec3 col = mix(core_color.rgb, rim_color.rgb, is_rim);
	col = mix(col, highlight_color.rgb, max(spec, is_outer_edge * shimmer * 0.65));

	float alpha = mix(core_alpha, rim_color.a * (0.78 + 0.22 * shimmer), is_rim);
	alpha = max(alpha, spec * 0.92);

	COLOR = vec4(col, alpha * COLOR.a);
}
