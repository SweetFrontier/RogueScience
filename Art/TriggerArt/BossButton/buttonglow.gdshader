shader_type canvas_item;

uniform bool shine = true;
uniform sampler2D topmask : filter_nearest;
uniform float minBrightness = 0.4;

varying vec4 MODULATE;

void vertex() {
	MODULATE = COLOR;
}

void fragment() {
	if (MODULATE.r == 1.0) {
		float pixel_y;
		if (texture(topmask, UV).x == 1.0f)
			pixel_y = floor(UV.y*32.0)*0.0625*2.0 - (39.0/32.0);
		else pixel_y = floor(UV.y*32.0)*0.03125;
		float pixel_x = floor(UV.x*2.0 *64.0)*0.015625;
		float chopped_time = (floor(TIME*60.0)*0.016);
		float wavey = (sin(pixel_x - pixel_y + chopped_time*4.0) * 0.5 + 0.5) + 0.1;
		
		COLOR = texture(TEXTURE, UV);
		COLOR *= MODULATE;
		COLOR += floor(COLOR.a * wavey*wavey*wavey *1.7) * 0.2;
	} else {
		float percent = clamp(MODULATE.r, minBrightness, 1.0) - minBrightness;
		float y_offset = floor((percent - (1.0-minBrightness)) * 20.0)*0.03125;
		
		COLOR = texture(TEXTURE, UV+vec2(0, y_offset));
		COLOR *= MODULATE;
	}
}
