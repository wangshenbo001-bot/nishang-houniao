shader_type canvas_item;
render_mode blend_add, unshaded;

// v3.0 Right-Arm Prosthetic Overdrive Plasma Aura Shader
// Animates high-voltage energy scanlines & pulsing golden-cyan overdrive edge corona
// on the ProstheticArmHudWidget when Emergency Overdrive (+35%) is primed.

uniform vec4 accent_color : source_color = vec4(1.0, 0.80, 0.22, 1.0);
uniform vec4 secondary_color : source_color = vec4(0.18, 0.90, 1.0, 1.0);
uniform float overdrive_amount : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_speed : hint_range(0.5, 12.0) = 4.6;
uniform float scan_density : hint_range(6.0, 64.0) = 24.0;

void fragment() {
	if (overdrive_amount <= 0.005) {
		COLOR = vec4(0.0);
	} else {
		float edge_x = min(UV.x, 1.0 - UV.x);
		float edge_y = min(UV.y, 1.0 - UV.y);
		float edge_dist = min(edge_x, edge_y);

		// Perimeter energy corona
		float border_glow = (1.0 - smoothstep(0.0, 0.14, edge_dist));
		// Traveling diagonal energy sweep across widget plate
		float sweep_pos = fract(TIME * 0.55);
		float diag = (UV.x * 0.72 + UV.y * 0.28);
		float sweep = exp(-pow((diag - sweep_pos) / 0.09, 2.0)) * 0.45;
		// Subtle horizontal cyber scanlines
		float scan = 0.72 + 0.28 * sin(UV.y * scan_density * 6.28318 - TIME * pulse_speed * 2.0);
		float throb = 0.74 + 0.26 * sin(TIME * pulse_speed);

		vec3 col = mix(secondary_color.rgb, accent_color.rgb, 0.55 + 0.45 * sin(TIME * 2.6 + UV.x * 5.0));
		float energy = (border_glow * 0.78 + sweep * 0.55) * scan * throb * overdrive_amount;
		COLOR = vec4(col * energy * 1.45, clamp(energy, 0.0, 0.85));
	}
}
