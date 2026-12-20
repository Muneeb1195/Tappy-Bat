shader_type canvas_item;

uniform sampler2D next_tex : filter_linear;
uniform float mix_amount : hint_range(0.0, 1.0) = 0.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 box_size = clamp(fwidth(UV) * tex_size, 1e-5, 1.0);
	vec2 tx = UV * tex_size - 0.5 * box_size;
	vec2 tx_offset = smoothstep(vec2(1.0) - box_size, vec2(1.0), fract(tx));
	vec2 uv = (floor(tx) + 0.5 + tx_offset) / tex_size;
	vec4 a = texture(TEXTURE, uv);
	vec4 b = texture(next_tex, uv);
	COLOR = mix(a, b, mix_amount) * v_modulate;
}
