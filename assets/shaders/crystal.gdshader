shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint = vec3(.018,.71,1.);
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec3 n=normalize(NORMAL);
	float edge=pow(1.-abs(dot(n,VIEW)),2.3);
	float beam=.56+.44*sin(13.*local.y-TIME*1.72+5.*local.x);
	float facet=.45+.55*abs(dot(n,normalize(vec3(-.65,.5,.32))));
	float axis=smoothstep(-.52,.37,local.y);
	vec3 base=mix(tint*.12,tint*1.25,axis)*facet;
	ALBEDO=base;
	ROUGHNESS=.21;
	METALLIC=.34;
	EMISSION=base*(.54+.56*beam)+vec3(.36,.87,1.)*(.77*edge+.28*pow(axis,6.));
}
