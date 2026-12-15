shader_type spatial;
render_mode cull_disabled, unshaded, blend_add, depth_draw_never;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	float a=pos.x*46.+pos.z*17.;
	float s=pos.y*.5+TIME*.87;
	float surge=.48+.2*sin(a+sin(s*3.))+.18*sin(a*1.7+sin(s*4.+a))+.11*sin(16.*s+a);
	ALBEDO=vec3(.10,.62,.98)*surge;
	ALPHA=.64;
}
