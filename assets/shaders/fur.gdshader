shader_type spatial;
render_mode cull_disabled;
uniform vec3 ivory : source_color = vec3(.85,.93,1.);
uniform vec3 rune : source_color = vec3(.01,.8,1.);
uniform int region = 0;
varying vec3 p;
float random2(vec2 a){return fract(sin(dot(a,vec2(12.89,78.21)))*43758.54);}
void vertex(){p=VERTEX*2.;}
void fragment(){
	float strand=random2(floor(UV * vec2(420.,95.)));
	float v=p.z;
	float side=abs(p.x);
	float pigment=0.;
	float magic=0.;
	float wave=.027*(strand-.5);
	if(region==0){
		float u=v*4.85+.26*sin(p.y*4.+v*5.)+.16*cos(9.*v)+p.x*.34 + wave;
		float threshold=.15+.095*sin(v*18.+side)-.17*max(0.,-p.y);
		pigment=1.-smoothstep(threshold,threshold+.047,abs(fract(u)-.5));
		pigment*=smoothstep(-.84,-.03,p.y);
		pigment=max(pigment,(1.-smoothstep(.025,.085,side))*smoothstep(.06,.58,p.y));
		magic=(1.-smoothstep(.015,.055,abs(side-.19-.07*sin(30.*v))))*smoothstep(.44,.86,p.y);
	}else if(region==1){
		float u=p.y*2.5+.2*sin(p.z*5.)+wave;
		pigment=(1.-smoothstep(.083,.14,abs(fract(u)-.5)))*smoothstep(-.95,.38,side+p.z*.37-.1);
	}else if(region==2){
		float u=side*3.64-p.y*.8+.09*cos(p.z*8.)+wave;
		pigment=(1.-smoothstep(.09,.16,abs(fract(u)-.5)))*smoothstep(-.35,.63,p.y+side*.45);
		magic=(1.-smoothstep(.015,.05,abs(side-.23+.14*p.y)))*smoothstep(.0,.62,p.y);
	}
	vec3 fur=mix(ivory,vec3(.012,.019,.05),pigment);
	ALBEDO=mix(fur*(.61+.21*strand),rune,magic);
	EMISSION=rune*magic*2.15+fur*.046;
	ROUGHNESS=.82;
	RIM=.2;
	RIM_TINT=.3;
}
