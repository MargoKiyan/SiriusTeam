shader_type canvas_item;
render_mode unshaded;

uniform vec2 focus = vec2(0.5);

void fragment() {
	vec2 d = (UV - focus) * vec2(1.0, 0.94);
	float edge = smoothstep(0.29, 0.74, length(d));
	COLOR = vec4(0.019, 0.016, 0.045, 0.16 * edge);
}
