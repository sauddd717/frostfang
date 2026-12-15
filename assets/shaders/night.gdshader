shader_type sky;
uniform sampler2D galaxy : source_color, filter_linear_mipmap, repeat_enable;

void sky() {
	vec3 v = normalize(EYEDIR);
	float h = asin(clamp(v.y, -1., 1.));
	float u = atan(v.x,-v.z) / 6.2831853 + 0.45;
	vec3 col = texture(galaxy,vec2(u, clamp(.91-h*.88,0.01,.998))).rgb*1.75;
	float moon = distance(v, normalize(vec3(.38,.32,-1.)));
	col += vec3(.28,.65,.96)*(.017 / max(moon,.02) + 2.0 * (1.0-smoothstep(.036,.037,moon)));
	vec2 p = vec2(fract(u+.55)*6.28,h);
	float time = mod(TIME,8.);
	float f = abs(p.y-.39-0.29*p.x);
	float tail = p.x + time*.55 - .35;
	col += vec3(.4,.85,1.)*exp(-f*680.)*smoothstep(0.,.01,tail)*(1.-smoothstep(.01,.35,tail));
	COLOR = mix(vec3(.055,.13,.24),col,smoothstep(-.18,.04,h));
}
