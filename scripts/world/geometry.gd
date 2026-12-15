class_name Shapes
extends RefCounted

# All lathed and extruded forms use clockwise faces. Radii can vary by ring.
static func lathe(rings: Array, sides: int=12, rough: float=0., stretch: float=1.) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(rings.size()-1):
		for i in sides:
			var pts: Array[Vector3] = []
			for k in [0,1,3,2]:
				var a: float = TAU*(i+k%2)/sides
				var r: Vector2 = rings[j+k/2]
				var d := r.x*(1.+rough*(sin(a*3+.1*j)*.6+sin(5*a+j*.2)*.4))
				pts.append(Vector3(cos(a)*d,r.y,sin(a)*d*stretch))
			quad(st,pts[0],pts[1],pts[2],pts[3])
	st.generate_normals()
	st.generate_tangents()
	return st.commit()

static func quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3, v: float=0., end: float=1.) -> void:
	var verts := [a,b,c,d]
	var uv := [Vector2(0,v),Vector2(1,v),Vector2(1,end),Vector2(0,end)]
	for i in [0,1,2,0,2,3]:
		st.set_uv(uv[i])
		st.add_vertex(verts[i])

static func frond(palm: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 19 if palm else 8
	for i in count:
		var t := float(i)/count
		var u := float(i+1)/count
		var a := Vector3(0,1.1*t-(1.27 if palm else .67)*t*t,t)
		var b := Vector3(0,1.1*u-(1.27 if palm else .67)*u*u,u)
		for side in [-1,1]:
			var w := .18 if palm else .155
			var m := Vector3(side*w,-.07,.15 if palm else 0.)
			var f := sin(t*PI)**.67
			var g := sin(u*PI)**.67
			quad(st,a,a+m*f,b+m*g-(Vector3.BACK*.009 if palm else Vector3.ZERO),b,t,u)
	st.generate_normals()
	return st.commit()

static func stone() -> ArrayMesh:
	# Beveled paver with clipped corners and broad top face.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := [Vector3(-.44,.5,-.5),Vector3(.46,.5,-.5),Vector3(.5,.5,-.44),Vector3(.5,.5,.46),Vector3(.44,.5,.5),Vector3(-.46,.5,.5),Vector3(-.5,.5,.43),Vector3(-.5,.5,-.45)]
	for i in 8:
		var a: Vector3 = top[i]
		var b: Vector3 = top[(i+1)%8]
		for t in [Vector3(0,.5,0),a*.96+Vector3.UP*.02,b*.96+Vector3.UP*.02]:
			st.set_uv(Vector2(t.x+.5,t.z+.5))
			st.add_vertex(t)
		quad(st,a*.96+Vector3.UP*.02,a-Vector3.UP*.12,b-Vector3.UP*.12,b*.96+Vector3.UP*.02)
		quad(st,a-Vector3.UP*.12,a-Vector3.UP,b-Vector3.UP,b-Vector3.UP*.12)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()
