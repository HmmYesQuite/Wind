shader_type canvas_item;

uniform vec2 rectSize = vec2(160.0, 90.0);

uniform float horizonY = 75.0;

uniform float dither : hint_range(0.0, 1.0) = 1.0;
uniform int skySteps : hint_range(2, 16) = 6;

uniform vec4 topColor : source_color = vec4(0.1, 0.5, 0.9, 1.0);
uniform vec4 horizonColor : source_color = vec4(0.2, 0.2, 0.6, 1.0);
uniform vec2 sunPos = vec2(120.0, 40.0);
uniform vec4 glowColor : source_color = vec4(1.0,1.0,1.0,1.0);
uniform float glowRadius = 60.0;
uniform float sunRadius = 5.0;
uniform vec4 sunColor : source_color = vec4(1.0,1.0,0.8,1.0);
uniform float horizonFade : hint_range(1.0, 30.0) = 4.0;
uniform float starAmount : hint_range(0.0, 0.05, 0.001) = 0.006;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0); //Custome dither pattern

float band(float value, vec2 pix, float steps)
{
	
	float dithered = BAYER[int(mod(pix, 4.0).x + mod(pix, 4.0).y * 4.0)] / 16.0;
	dithered = mix(0.5, dithered, dither);
	
	value = floor(value * steps + dithered) / steps;
	
	return value;
	
}

float random(vec2 pix)
{
	vec2 K1 = vec2( 23.14069263277926, 2.665144142690225 ); // found this func for random online
	return fract(cos(dot(pix ,K1)) * 12345.6789);
}

void fragment() {
	
	vec2 pix = floor(UV * rectSize / 1.0); //change th 1.0 for diff pixel sizes, maybe make it dynamic with the zooming
	
	
	
	
	float horizonGradient = clamp((horizonY - pix.y) / horizonY , 0.0, 1.0);
	
	horizonGradient = band(horizonGradient, pix, float(skySteps));
	
	float sunDist = length(pix - sunPos);
	float glow = clamp(1.0 - sunDist / glowRadius, 0.0, 1.0);
	
	
	float sunUp = clamp(1.0 - (pix.y - horizonY) / horizonFade, 0.0, 1.0);
	//sunUp = band(sunUp, pix, 1.0); Use if band is wanted, it looks a bit too dithered tho
	
	
	glow = glow * glow;
	float glowFade = clamp(1.0 - (sunPos.y - horizonY) / 20.0, 0.0 ,1.0);
	glow *= glowFade;
	glow = band(glow, pix, float(skySteps));
	
	float sun = 0.0;
	if (sunDist < sunRadius) {
		sun = 1.0;
	}
	
	glow *= sunUp;
	sun *= sunUp;
	
	float star = 0.0;
	if (random(pix) < starAmount)
	{
		star = 1.0 - (sin((TIME + pix.x + pix.y) * 3.0) / 3.0);
	}
	star *= 1.0 - glowFade;
	star *= horizonGradient;
	
	vec4 mixedGradient = mix(horizonColor, topColor, horizonGradient);
	mixedGradient = mix(mixedGradient, vec4(1.0), star);
	mixedGradient = mix(mixedGradient, glowColor, glow);
	mixedGradient = mix(mixedGradient, sunColor, sun);
	
	
	
	COLOR = mixedGradient;
	
	
	
}
