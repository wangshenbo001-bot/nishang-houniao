shader_type canvas_item;
render_mode blend_add, unshaded;

// v3.0 Expanding Radial Shockwave Distortion & Chromatic Rim Shader
// Drives high-impact supersonic rings for Prosthetic Cannon, Wall Collisions & Mythic Overcap Ultimates.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 ring_color : source_color = vec4(0.32, 0.88, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.95, 0.82, 1.0);
uniform float ring_width : hint_range(0.02, 0.35) = 0.13;
uniform float distortion_strength : hint_range(0.0, 1.0) = 0.48;
uniform float chromatic_spread : hint_range(0.0, 0.08) = 0.024;
uniform float alpha_mul : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float dist = length(p);
	float ang = atan(p.y, p.x);

	// Non-linear ease-out expansion radius
	float ease_p = 1.0 - pow(1.0 - progress, 2.35);
	float radius = mix(0.08, 0.94, ease_p);
	float width = ring_width * (1.0 - ease_p * 0.42);

	// Organic supersonic ripple modulation along circumference
	float ripple = sin(ang * 12.0 + TIME * 14.0) * 0.014 * distortion_strength
		+ cos(ang * 7.0 - TIME * 10.0) * 0.010 * distortion_strength;
	float r_eff = dist + ripple;

	// Chromatic RGB split rings for high-energy refraction feel
	float band_r = exp(-pow((r_eff - (radius + chromatic_spread)) / max(0.01, width), 2.0));
	float band_g = exp(-pow((r_eff - radius) / max(0.01, width), 2.0));
	float band_b = exp(-pow((r_eff - (radius - chromatic_spread)) / max(0.01, width), 2.0));

	// Sharp inner Mach shock edge + subtle trailing wake
	float sharp_edge = exp(-pow((r_eff - radius) / max(0.008, width * 0.32), 2.0));
	float wake = smoothstep(radius, max(0.0, radius - width * 2.2), r_eff) * step(r_eff, radius) * 0.28;

	// Radial energy spokes
	float rays = pow(0.5 + 0.5 * sin(ang * 16.0 - progress * 6.0), 4.0) * band_g * 0.42;

	// Fade out cleanly at edges & end of life
	float fade = (1.0 - progress * progress) * (1.0 - smoothstep(0.86, 1.0, dist)) * alpha_mul;
	vec3 rgb = vec3(
		ring_color.r * band_r * 1.45,
		ring_color.g * band_g * 1.45,
		ring_color.b * band_b * 1.55
	);
	rgb += core_color.rgb * (sharp_edge * 1.35 + rays) + ring_color.rgb * wake;

	float a = clamp((max(band_g, max(band_r, band_b)) + wake + rays) * fade, 0.0, 1.0);
	COLOR = vec4(rgb * fade, a);
}
