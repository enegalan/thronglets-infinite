shader_type canvas_item;

// Keep in sync with WorldDrawer.OUTLINE_MODE_* / OUTLINE_PAD_AXES.
const float OUTLINE_MODE_GREEN = 1.0;
const float OUTLINE_MODE_ORANGE = 2.0;
const float OUTLINE_PAD_AXES = 2.0;
const float OUTLINE_MODE_EPS = 0.0001;
const float OUTLINE_BORDER_EPS = 0.00001;
const float OUTLINE_MODE_HALF = 0.5;

uniform int h_frames = 4;
uniform int v_frames = 6;
uniform sampler2D dirt_tex : hint_default_transparent, filter_nearest;
// Tool-target outline (axe, bug, pick, mop, …).
uniform vec4 outline_green : source_color = vec4(0.35, 1.0, 0.45, 1.0);
// Selected building outline (matches VeniceSprites / t037-33).
uniform vec4 outline_orange : source_color = vec4(0.825, 0.542, 0.179, 1.0);

varying vec4 custom_data;
varying vec4 inst_color;

void vertex() {
	custom_data = INSTANCE_CUSTOM;
	inst_color = COLOR;
}

void fragment() {
	vec2 size = 1.0 / vec2(float(h_frames), float(v_frames));
	int current_frame = int(custom_data.x + 0.5);
	int frame_x = current_frame % h_frames;
	int frame_y = current_frame / h_frames;
	vec2 frame_offset = vec2(float(frame_x), float(frame_y)) * size;

	// custom.z: 0 = none; MODE_GREEN+border / MODE_ORANGE+border (border = UV pad).
	float z = custom_data.z;
	float outline_mode = floor(z + OUTLINE_MODE_EPS);
	float border = z - outline_mode;

	vec2 uv = UV;
	if (outline_mode > OUTLINE_MODE_HALF && border > OUTLINE_BORDER_EPS) {
		uv = (uv - vec2(border)) / (1.0 - OUTLINE_PAD_AXES * border);
	}
	vec2 corrected_uv = vec2(uv.x, 1.0 - uv.y);

	float a = 0.0;
	vec4 tex = vec4(0.0);
	bool in_frame = corrected_uv.x >= 0.0 && corrected_uv.x <= 1.0 && corrected_uv.y >= 0.0
			&& corrected_uv.y <= 1.0;
	if (in_frame) {
		vec2 sample_uv = corrected_uv * size + frame_offset;
		tex = texture(TEXTURE, sample_uv);
		a = tex.a;
	}

	if (outline_mode > OUTLINE_MODE_HALF) {
		float neighbor = 0.0;
		// 1 world-px neighbor step (not 1 atlas texel) so small scales stay as thick as trees.
		// border = pad/padded_size → pad/world_size = border/(1 - 2*border).
		float sample_step = border / max(1.0 - OUTLINE_PAD_AXES * border, OUTLINE_BORDER_EPS);
		vec2 local_px = vec2(sample_step);
		vec2 n_uv;
		n_uv = corrected_uv + vec2(-local_px.x, 0.0);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(local_px.x, 0.0);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(0.0, -local_px.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(0.0, local_px.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(-local_px.x, -local_px.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(local_px.x, -local_px.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(-local_px.x, local_px.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}
		n_uv = corrected_uv + vec2(local_px.x, local_px.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv * size + frame_offset).a);
		}

		if (a < 0.15) {
			if (neighbor > 0.15) {
				vec4 oc = outline_mode >= OUTLINE_MODE_ORANGE ? outline_orange : outline_green;
				COLOR = vec4(oc.rgb, oc.a);
			} else {
				discard;
			}
		} else {
			float dirty = clamp(custom_data.y, 0.0, 1.0);
			if (dirty > 0.001) {
				vec2 sample_uv = corrected_uv * size + frame_offset;
				vec4 dirt = texture(dirt_tex, sample_uv);
				float factor = clamp(dirt.a * dirty, 0.0, 1.0);
				tex.rgb = mix(tex.rgb, dirt.rgb, factor);
			}
			COLOR = mix(tex, tex * inst_color, clamp(custom_data.w, 0.0, 1.0));
		}
	} else {
		if (a < 0.15) {
			discard;
		}
		float dirty = clamp(custom_data.y, 0.0, 1.0);
		if (dirty > 0.001) {
			vec2 sample_uv = corrected_uv * size + frame_offset;
			vec4 dirt = texture(dirt_tex, sample_uv);
			float factor = clamp(dirt.a * dirty, 0.0, 1.0);
			tex.rgb = mix(tex.rgb, dirt.rgb, factor);
		}
		// INSTANCE_CUSTOM.w > 0: multiply instance tint (props). Throngs leave w=0.
		COLOR = mix(tex, tex * inst_color, clamp(custom_data.w, 0.0, 1.0));
	}
}
