shader_type canvas_item;

uniform vec4 color : source_color = vec4(1.0);
uniform float outer_radius : hint_range(0.0, 1.0) = 0.5;
uniform float outer_feather : hint_range(0.0, 0.1) = 0.01;
uniform float inner_radius : hint_range(0.0, 1.0) = 0.45;
uniform float inner_feather : hint_range(0.0, 0.2) = 0.1;
uniform float fade_speed : hint_range(0.0, 2.0) = 1.0;
uniform float fade_amount : hint_range(0.0, 0.1) = 0.01;

float circle(vec2 position, float radius, float feather) {
	return smoothstep(radius, radius + feather, length(position - vec2(0.5)));
}

void fragment() {
	float outer = circle(vec2(UV.x, UV.y), outer_radius, outer_feather);
	
	float fade_effect = sin(TIME * fade_speed) * fade_amount;
	
	float inner = 1.0 - circle(vec2(UV.x, UV.y), inner_radius, inner_feather - fade_effect);
	
	COLOR = color;
	COLOR.a -= outer + inner;
}