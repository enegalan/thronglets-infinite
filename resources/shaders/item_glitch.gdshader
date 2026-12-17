shader_type canvas_item;

// Corrupted item picture of the glitched unlock card: the sprite is cut in horizontal
// bands that slide sideways, and blocks of flat blue, magenta and cyan cover parts of it.

uniform vec2 blocks = vec2(8.0, 10.0);
uniform float ticks_per_second = 8.0;
uniform float max_shift = 0.15;
uniform float blue_share = 0.2;
uniform float magenta_share = 0.1;
uniform float cyan_share = 0.03;
uniform vec4 blue : source_color = vec4(0.06, 0.05, 0.95, 1.0);
uniform vec4 magenta : source_color = vec4(0.86, 0.1, 0.86, 1.0);
uniform vec4 cyan : source_color = vec4(0.25, 0.95, 0.95, 1.0);
uniform vec4 under : source_color = vec4(0.48, 0.45, 0.38, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float tick = floor(TIME * ticks_per_second);
	vec2 cell = floor(UV * blocks);
	float band_shift = (hash(vec2(cell.y, tick)) - 0.5) * 2.0 * max_shift;
	band_shift *= step(0.45, hash(vec2(cell.y + 31.0, tick)));
	vec2 uv = vec2(UV.x + band_shift, UV.y);
	vec4 col = texture(TEXTURE, uv);
	if (uv.x < 0.0 || uv.x > 1.0) {
		col = vec4(0.0);
	}
	// Blocks run along the row a few cells at a time, like broken scanlines.
	vec2 run = vec2(floor(cell.x / 3.0), cell.y);
	float pick = hash(run + vec2(tick * 0.37, 0.0));
	if (pick < blue_share) {
		col = blue;
	} else if (pick < blue_share + magenta_share) {
		col = magenta;
	} else if (pick < blue_share + magenta_share + cyan_share) {
		col = cyan;
	} else if (col.a < 0.5) {
		col = under;
	}
	COLOR = col;
}
