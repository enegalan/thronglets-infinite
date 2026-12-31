shader_type canvas_item;
render_mode unshaded, blend_mix;

// Expands the quad by outline_width px, remaps UVs, then paints outline where
// the texel is clear but a neighbor is opaque.
// Fragment COLOR already holds TEXTURE * modulate; keep modulate in a varying
// so the remapped body sample is not multiplied by the unpadded UV sample.
uniform vec4 outline_color : source_color = vec4(0.825, 0.542, 0.179, 1.0);
uniform float outline_width = 1.0;
uniform bool enable_outline = false;

varying vec4 canvas_modulate;

void vertex() {
	canvas_modulate = COLOR;
	if (enable_outline && outline_width > 0.0) {
		vec2 expand = sign(VERTEX.xy) * outline_width;
		if (abs(VERTEX.x) < 0.001) {
			expand.x = 0.0;
		}
		if (abs(VERTEX.y) < 0.001) {
			expand.y = 0.0;
		}
		VERTEX.xy += expand;
	}
}

void fragment() {
	if (!(enable_outline && outline_width > 0.0)) {
		vec4 tex = texture(TEXTURE, UV);
		if (tex.a < 0.15) {
			discard;
		}
		COLOR = tex * canvas_modulate;
	} else {
		vec2 tex_px = TEXTURE_PIXEL_SIZE;
		vec2 tex_size = vec2(1.0) / tex_px;
		vec2 thick = vec2(outline_width);
		vec2 inner0 = thick / (tex_size + 2.0 * thick);
		vec2 inner1 = (tex_size + thick) / (tex_size + 2.0 * thick);
		vec2 tex_uv = (UV - inner0) / (inner1 - inner0);

		float a = 0.0;
		if (tex_uv.x >= 0.0 && tex_uv.x <= 1.0 && tex_uv.y >= 0.0 && tex_uv.y <= 1.0) {
			a = texture(TEXTURE, tex_uv).a;
		}

		vec2 o = tex_px * outline_width;
		float neighbor = 0.0;
		vec2 n_uv;
		n_uv = tex_uv + vec2(-o.x, 0.0);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(o.x, 0.0);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(0.0, -o.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(0.0, o.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(-o.x, -o.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(o.x, -o.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(-o.x, o.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}
		n_uv = tex_uv + vec2(o.x, o.y);
		if (n_uv.x >= 0.0 && n_uv.x <= 1.0 && n_uv.y >= 0.0 && n_uv.y <= 1.0) {
			neighbor = max(neighbor, texture(TEXTURE, n_uv).a);
		}

		if (a < 0.15) {
			if (neighbor > 0.15) {
				COLOR = vec4(outline_color.rgb, outline_color.a);
			} else {
				discard;
			}
		} else {
			vec4 tex = texture(TEXTURE, tex_uv);
			COLOR = tex * canvas_modulate;
		}
	}
}
