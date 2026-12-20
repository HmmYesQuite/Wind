shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
}

void light() {
	LIGHT = vec4(0.0, UV.x, 0.0, 1.0);
	
}