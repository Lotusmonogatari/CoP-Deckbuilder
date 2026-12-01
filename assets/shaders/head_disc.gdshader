shader_type canvas_item;
// A head shot drawn into a round frame by the game (floor vote, 2026-12-01, Cameron): the picture itself is a plain square with no vignette or
// outline. The frame is a soft party-colour backdrop, the picture fading out cleanly into it before the edge, and a ring of the party's colour.

uniform vec4 ring_colour : source_color = vec4(1.0);
// How much of the radius the ring takes (0 to 1) and how far inside it the picture fades away.
uniform float ring_width = 0.07;
uniform float fade = 0.14;
// How strong the party-colour backdrop behind the head is.
uniform float backdrop = 0.45;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float aa = fwidth(d) * 1.5;
	float outside = 1.0 - smoothstep(1.0 - aa, 1.0, d);
	float inner = 1.0 - ring_width;
	vec4 tex = texture(TEXTURE, UV);
	float picture_alpha = tex.a * (1.0 - smoothstep(inner - fade, inner, d));
	vec3 back = ring_colour.rgb;
	float back_alpha = backdrop * (1.0 - smoothstep(inner - 0.02, inner, d));
	// The picture over the backdrop.
	float out_alpha = picture_alpha + back_alpha * (1.0 - picture_alpha);
	vec3 out_rgb = out_alpha > 0.0 ? (tex.rgb * picture_alpha + back * back_alpha * (1.0 - picture_alpha)) / out_alpha : back;
	// The ring on top.
	float ring = smoothstep(inner - aa, inner, d);
	out_rgb = mix(out_rgb, ring_colour.rgb, ring);
	out_alpha = max(out_alpha, ring);
	COLOR = vec4(out_rgb, out_alpha * outside);
}
