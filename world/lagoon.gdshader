shader_type spatial;

uniform vec4 deep : source_color = vec4(0.20, 0.57, 0.64, 1.0);
uniform vec4 shoal : source_color = vec4(0.50, 0.76, 0.71, 1.0);
varying vec2 coast;

void vertex() {
	coast = VERTEX.xz;
}

void fragment() {
	// A screen-printed postcard sea, not animated water or a play signal.
	float tide = coast.y + 0.50 * sin(coast.x * 0.88) + 0.23 * sin(coast.x * 1.49 + coast.y);
	float wash = 0.5 + 0.5 * sin(tide * 2.7);
	float crest = smoothstep(0.87, 0.98, wash);
	float broken = smoothstep(0.0, 0.32, sin(coast.x * 1.7 - coast.y * 0.4));
	ALBEDO = mix(deep.rgb, shoal.rgb, 0.15 + 0.22 * wash + 0.55 * crest * broken);
	ROUGHNESS = 0.76;
}
