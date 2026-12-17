shader_type canvas_item;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 box_size = clamp(fwidth(UV) * tex_size, 1e-5, 1.0);
	vec2 tx = UV * tex_size - 0.5 * box_size;
	vec2 tx_offset = smoothstep(vec2(1.0) - box_size, vec2(1.0), fract(tx));
	vec2 uv = (floor(tx) + 0.5 + tx_offset) / tex_size;
	COLOR = texture(TEXTURE, uv) * v_modulate;
}
