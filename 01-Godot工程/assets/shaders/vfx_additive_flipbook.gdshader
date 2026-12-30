shader_type canvas_item;
render_mode blend_add, unshaded;

// v3.0 Multi-Frame 2x2 Painted Flipbook Additive Luminance-Glow Shader
// Extracts crisp HDR alpha from pitch-black (#000000) matte spritesheets,
// applies elemental chromatic edge tinting, core emissive bloom boost, and sub-frame energy pulse.

uniform int cols = 2;
uniform int rows = 2;
uniform int frame_index = 0;
uniform vec4 tint_color : source_color = vec4(0.35, 0.85, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
uniform float intensity : hint_range(0.2, 4.0) = 1.65;
uniform float alpha_mul : hint_range(0.0, 1.0) = 1.0;
uniform float black_cutoff : hint_range(0.0, 0.25) = 0.04;
uniform float pulse_phase = 0.0;

void fragment() {
	int safe_cols = max(1, cols);
	int safe_rows = max(1, rows);
	int total_frames = safe_cols * safe_rows;
	int f = clamp(frame_index, 0, total_frames - 1);
	int col = f % safe_cols;
	int row = f / safe_cols;

	vec2 cell_size = vec2(1.0 / float(safe_cols), 1.0 / float(safe_rows));
	vec2 cell_min = vec2(float(col), float(row)) * cell_size;
	vec2 cell_max = cell_min + cell_size;
	vec2 frame_uv = cell_min + UV * cell_size;

	// Subtle radial chromatic micro-offset strictly clamped inside quadrant cell (mathematically zero seam bleed!)
	vec2 centered = UV - vec2(0.5);
	float edge_r = length(centered);
	vec2 ca_off = centered * 0.006 * cell_size;
	float r_ch = texture(TEXTURE, clamp(frame_uv + ca_off, cell_min, cell_max)).r;
	vec4 base_tex = texture(TEXTURE, frame_uv);
	float b_ch = texture(TEXTURE, clamp(frame_uv - ca_off, cell_min, cell_max)).b;
	vec3 raw_rgb = vec3(r_ch, base_tex.g, b_ch);

	// Convert pitch-black matte luminance cleanly into HDR alpha
	float max_ch = max(raw_rgb.r, max(raw_rgb.g, raw_rgb.b));
	float luma = dot(raw_rgb, vec3(0.299, 0.587, 0.114));
	float matte_alpha = smoothstep(black_cutoff, 0.52, max_ch) * base_tex.a;

	// Soft edge vignette inside frame cell so 2x2 tile borders never show hard square seams
	float edge_soft = 1.0 - smoothstep(0.41, 0.50, max(abs(centered.x), abs(centered.y)));
	float final_alpha = clamp(matte_alpha * edge_soft * alpha_mul, 0.0, 1.0);

	// Core emissive glow moderated (~75% peak white) to preserve golden-violet nebula detail & enemy silhouettes
	float pulse = 0.90 + 0.10 * sin(TIME * 18.0 + pulse_phase + edge_r * 8.0);
	float hot_core = smoothstep(0.62, 0.96, luma);
	vec3 tinted = mix(raw_rgb * tint_color.rgb * 1.24, mix(raw_rgb * tint_color.rgb, core_color.rgb, 0.45) * 1.36, hot_core);
	vec3 out_rgb = min(tinted * intensity * pulse, vec3(1.12));

	COLOR = vec4(out_rgb * final_alpha, final_alpha);
}
