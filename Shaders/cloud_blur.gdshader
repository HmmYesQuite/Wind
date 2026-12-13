shader_type canvas_item;
render_mode unshaded;

//shader name should be changed later for clarity

uniform float blurSize = 0.0;
uniform float haze : hint_range(0.0, 1.0) = 0.0;
global uniform vec4 cloudLight;
global uniform vec4 cloudShade;
global uniform vec4 cloudHaze;
uniform float rimWidth : hint_range(0.0, 8.0) = 3.0;
global uniform vec4 cloudRim;
global uniform vec2 sunDir;
uniform float sideLight : hint_range(0.0, 1.0) = 0.35;

varying vec4 modulateColor;

void vertex() {
	modulateColor = COLOR;
}

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0); //Custome dither pattern

float band(float value, vec2 pix, float steps)
{
	
	float dithered = BAYER[int(mod(pix, 4.0).x + mod(pix, 4.0).y * 4.0)] / 16.0;
	dithered = mix(0.5, dithered, 0.75); //the 0.75 is the normally the dither var
	
	return floor(value * steps + dithered) / steps;
}

void fragment() {
	vec4 tex;
	
	if (blurSize <= 0.0) {
		tex = texture(TEXTURE, UV);
	} else {
		vec2 stepSize = TEXTURE_PIXEL_SIZE * blurSize * 0.5;
		vec4 total = vec4(0.0);
		for (int x = -2; x <= 2; x++) {
			for (int y = -2; y <= 2; y++) {
				total += texture(TEXTURE, UV + vec2(float(x), float(y)) * stepSize);
			}
		}
		tex = total / 25.0;
	}
	
	float shade = clamp((tex.r - 0.25) / 0.6, 0.0, 1.0);
	
	float side = dot(UV - 0.5, sunDir) * 2.0;
	side = band(side, floor(UV / TEXTURE_PIXEL_SIZE), 3.0);
	side *= sideLight * cloudRim.a;
	shade = clamp(shade + side, 0.0, 1.0);
	
	vec3 color = mix(cloudShade.rgb, cloudLight.rgb, shade);
	
	//for the highlighted edges
	float ahead = texture(TEXTURE, UV + sunDir * TEXTURE_PIXEL_SIZE * rimWidth).a;
	float edge = (1.0 - ahead) * cloudRim.a;
	color = mix(color, cloudRim.rgb, edge);
	
	color = mix(color, cloudHaze.rgb, haze);
	COLOR = vec4(color, tex.a) * modulateColor;
	
}
