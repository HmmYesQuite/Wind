shader_type canvas_item;

varying vec2 worldPos;

uniform sampler2D opaqueMap : filter_nearest;
uniform vec2 mapCorner;

void vertex() {
	worldPos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	
}

float opaqueAt(vec2 pos) {
	
	vec2 tile = floor(pos / 8.0);
	vec2 spot = tile - mapCorner;
	return texelFetch(opaqueMap, ivec2(spot), 0).r;
	
}

void fragment() {
	
	
	
}

void light() {
	
	vec2 dir = LIGHT_DIRECTION.xy;
	float edge = 0.0;
	for (int i = 1; i <= 6; i++) {
		vec2 ahead = worldPos + dir * float(i);
		
		if (opaqueAt(ahead) == 0.0) {
			edge = 1.0 - (float(i) - 1.0) /6.0;
			break;
		}
	}
	
	
	
	LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb * LIGHT_ENERGY, LIGHT_COLOR.a);
	LIGHT.rgb *= 1.0 + edge;
	
}