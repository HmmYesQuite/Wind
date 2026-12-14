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

uniform vec4 starCool : source_color = vec4(0.62, 0.75, 1.0, 1.0);
uniform vec4 starWarm : source_color = vec4(1.0, 0.85, 0.66, 1.0);
uniform float bigStarAmount : hint_range(0.0, 0.005, 0.0001) = 0.0005;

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

float starAt(vec2 pix, float amount)
{
	if (random(pix) > amount)
	{
		return 0.0;
	}
	
	float speed = 0.5 + random(pix + 7.0) * 2.5;
	float twinkle = sin(TIME * speed + random(pix + 13.0) * TAU);
	
	float fade = clamp((amount - random(pix)) / (amount * 0.2), 0.0, 1.0);
	return (0.65 + twinkle * 0.35) * fade;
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
	
	float night = 1.0 - glowFade;
	night *= 1.0 - smoothstep(horizonY * 0.5, horizonY, pix.y);
	
	//simulation of milky way streak in the sky
	float tilt = 0.35 + sin(TIME * 0.05) * 0.08;
	float milkyWay = 1.0 - abs(pix.y - 27.0 + (pix.x - 80.0) * tilt) / 22.0; //in the future maybe it should drift or have vars for its position and params
	milkyWay = clamp(milkyWay, 0.0, 1.0);
	
	float star = starAt(pix, starAmount * (1.0 + milkyWay * 4.0));
	
	float bright = random(pix + 3.0);
	star *= mix(0.25, 1.0, bright * bright);
	vec4 starColor = mix(starCool, starWarm, random(pix + 21.0));
	
	vec2 bigPix = pix + 500.0; //for larger stars
	float big = starAt(bigPix, bigStarAmount);
	float lengths = starAt(bigPix + vec2(1.0, 0.0), bigStarAmount);
	
	lengths += starAt(bigPix - vec2(1.0, 0.0), bigStarAmount);
	lengths += starAt(bigPix + vec2(0.0, 1.0), bigStarAmount);
	lengths += starAt(bigPix - vec2(0.0, 1.0), bigStarAmount);
	
	if (big + lengths > 0.0)
	{
		star = max(ceil(big), lengths * 0.5);
		starColor = vec4(1.0);
	}
	
	star *= night;
	
	
	
	vec4 mixedGradient = mix(horizonColor, topColor, horizonGradient);
	mixedGradient = mix(mixedGradient, starColor, band(milkyWay * 0.75, pix, 3.0) * 0.12 * night); //values are temp
	mixedGradient = mix(mixedGradient, starColor, star);
	mixedGradient = mix(mixedGradient, glowColor, glow);
	mixedGradient = mix(mixedGradient, sunColor, sun);
	
	
	
	COLOR = mixedGradient;
	
	
	
}
