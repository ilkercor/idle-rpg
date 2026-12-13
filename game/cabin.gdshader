shader_type canvas_item;
uniform float daylight : hint_range(0.0,1.0);

void fragment() {
	// Texture UVs follow the painted arch, reflected sunlight and hearth.
	vec2 p = UV * vec2(1536.0,1024.0);
	float arch = length(vec2(p.x-766.0, min(p.y-169.0,0.0)*1.65));
	float window_mask = (1.0-smoothstep(98.0,110.0,arch)) * (1.0-smoothstep(237.0,265.0,p.y));
	float rays = 1.0-smoothstep(0.74,1.0,length((p-vec2(576.0,448.0))/vec2(232.0,70.0)));
	float fire = 1.0-smoothstep(64.0,355.0,distance(p,vec2(1221.0,343.0)));
	float lamps = 1.0-smoothstep(20.0,165.0,min(distance(p,vec2(195.0,167.0)),distance(p,vec2(1020.0,167.0))));
	vec3 night = COLOR.rgb * mix(vec3(0.61,0.69,0.93),vec3(1.0,1.15,1.1),max(fire,lamps));
	night *= 1.0 - 0.34*rays*smoothstep(0.5,0.85,COLOR.g);
	night = mix(night, vec3(0.06,0.13,0.32)+vec3(0.13,0.26,0.55)*COLOR.g, window_mask*smoothstep(0.16,0.46,COLOR.g));
	COLOR.rgb = mix(night,COLOR.rgb,daylight);
}
