shader_type canvas_item;

varying vec2 worldPos;
varying float pixelScale;
varying vec2 gridPos;

uniform float dither : hint_range(0.0, 1.0) = 0.75;

uniform sampler2D opaqueMap : filter_nearest;
uniform vec2 mapCorner;
uniform float edgeStrength : hint_range(0.0, 2.0) = 0.75;
uniform mat2 gridTurn = mat2(1.0);
uniform vec2 gridShift;

global uniform vec4 cloudRim;
global uniform vec2 sunDir;
uniform float sunStrength : hint_range(0.0, 1.0) = 0.2;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0); //Custome dither pattern

void vertex() {
	pixelScale = length(CANVAS_MATRIX[0].xy);
	worldPos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	gridPos = gridTurn * worldPos + gridShift;
	
}

float opaqueAt(vec2 pos) {
	
	vec2 tile = floor(pos / 8.0);
	vec2 spot = tile - mapCorner;
	return texelFetch(opaqueMap, ivec2(spot), 0).r;
	
}

float band(float value, vec2 pix, float steps)
{
	
	float dithered = BAYER[int(mod(pix, 4.0).x + mod(pix, 4.0).y * 4.0)] / 16.0;
	dithered = mix(0.5, dithered, dither);
	
	value = floor(value * steps + dithered) / steps;
	
	return value;
	
}

float edgeToward(vec2 pos, vec2 dir, float openBelow)
{
	
	float edge = 0.0;
	for (int i = 1; i <= 6; i++) {
		vec2 ahead = pos + dir * float(i); 
		
		if (opaqueAt(ahead) < openBelow) {
			edge = 1.0 - (float(i) - 1.0) /6.0;
			break;
		}
	}
	
	edge = band(edge, floor(pos), 3.0);
	
	return edge;
}

void fragment() {
	
	vec2 pixelPos = floor(gridPos) + 0.5;
	float sunEdge = edgeToward(pixelPos, gridTurn * sunDir, 0.25);
	
	COLOR.rgb += COLOR.rgb * cloudRim.rgb * sunEdge * edgeStrength * sunStrength * cloudRim.a;
	
}

void light() {
	
	vec2 pixelPos = floor(gridPos) + 0.5;
	vec2 toLight = (LIGHT_POSITION.xy - LIGHT_VERTEX.xy) / pixelScale;
	vec2 lightPos = worldPos + toLight;
	lightPos = gridTurn * lightPos + gridShift;
	vec2 dir = normalize(lightPos - pixelPos);
	
	float edge = edgeToward(pixelPos, dir, 0.75);
	
	LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb * LIGHT_ENERGY, LIGHT_COLOR.a);
	LIGHT.rgb *= 1.0 + edge * edgeStrength;
	
}