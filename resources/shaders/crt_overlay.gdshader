shader_type canvas_item;

// Port of Thronglets' Unity URPGlitch CRT (URPGlitch/RenderFeature//CRT):
// RGB phosphor triad + scanline rows, brightness cheat/lift.
// Tuned against the with/without reference screenshots.
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;

uniform float intensity : hint_range(0.0, 1.0) = 0.75;
uniform float color_cheat : hint_range(0.0, 1.0) = 1.0;
uniform float brightness_cheat : hint_range(0.0, 1.0) = 0.9;
uniform float brightness_lift : hint_range(0.0, 1.0) = 0.04;
uniform float resolution : hint_range(60.0, 600.0) = 300.0;

float phosphor_weight(float dx, float dy) {
	float adx = abs(dx);
	float ady = abs(dy);
	float mn = min(adx, ady);
	float mx = max(adx, ady);
	float weight = mn * 0.430664062 + mx * 0.983398438;
	return clamp(2.0 - 4.0 * weight, 0.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 screen_px = vec2(1.0 / SCREEN_PIXEL_SIZE.x, 1.0 / SCREEN_PIXEL_SIZE.y);
	float aspect = screen_px.x / screen_px.y;
	float cell = screen_px.y * resolution * 0.001;
	float ax = aspect * cell;

	float scan_y = cell * uv.y;
	float row_floor = floor(scan_y);
	float row_fract = fract(scan_y);

	// Odd/even row stagger for the aperture grille (row_floor is always >= 0 here).
	float stagger = fract(abs(row_floor * 0.5));

	float col3 = fract(uv.x * ax + stagger) * 3.0;
	float dy = 0.5 - row_fract;

	float mask_r = phosphor_weight(0.5 - col3, dy);
	float mask_g = phosphor_weight(1.5 - col3, dy);
	float mask_b = phosphor_weight(2.5 - col3, dy);
	float mask_max = max(mask_r, max(mask_g, mask_b));

	mask_r = mix(mask_r, mask_max, color_cheat);
	mask_g = mix(mask_g, mask_max, color_cheat);
	mask_b = mix(mask_b, mask_max, color_cheat);

	vec3 source = texture(screen_tex, uv).rgb;
	vec3 lifted = source * (1.0 + brightness_lift);
	vec3 dark = lifted * brightness_cheat;
	vec3 crt = dark + vec3(mask_r, mask_g, mask_b) * (lifted - dark);

	COLOR = vec4(mix(source, crt, intensity), 1.0);
}
