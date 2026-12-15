shader_type spatial;
render_mode cull_disabled;
uniform vec3 color : source_color = vec3(.03,.55,.44);
uniform float light = .1;
void vertex(){
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.x+=.055*UV.y*sin(TIME*1.55+world.x*.39+world.z*.5);
}
void fragment(){
	vec3 c=mix(color*.08,color*.32,UV.y)*(.87+.13*cos(UV.x*12.56));
	ALBEDO=c;
	EMISSION=c*light*UV.y*.77;
	ROUGHNESS=.59;
	BACKLIGHT=c*.15;
}
