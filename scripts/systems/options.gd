class_name Options
extends RefCounted

const SIZES := [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3440,1440),Vector2i(3840,2160)]
const PRESETS := ["Low","Medium","High","Ultra"]
const CAPS := [30,60,120,165,240,0]
const SCALES := [.5,.67,.8,1.0,1.25]
const FIELDS := ["scale","shadows","aa","ao","ssr","fog","glow","particles","fsr"]
const CONFIG := [[1,0,1,0,0,0,0,0,1],[2,1,1,0,0,0,1,1,1],[3,2,1,1,0,1,1,2,0],[3,3,3,1,1,1,1,3,0]]
const LABELS := {"preset":PRESETS,"display":["Windowed","Borderless","Exclusive"],"resolution":["1280 × 720","1920 × 1080","2560 × 1440","3440 × 1440","3840 × 2160"],"cap":["30","60","120","165","240","Unlimited"],"scale":["50%","67%","80%","100%","125%"],"shadows":["Off","Low","High","Ultra"],"aa":["Off","FXAA","MSAA 2x","MSAA 4x"],"particles":["Off","Light","Full","Dense"],"follow":["Soft","Classic","Tight"],"skin":["Moonstone","Sunfire","Amethyst"]}

static func preset() -> void:
	var a := Profile.settings
	for i in FIELDS.size():
		a[FIELDS[i]] = CONFIG[a.preset][i]

static func display(view: Window) -> void:
	if DisplayServer.get_name()=="headless":
		return
	var a := Profile.settings
	view.mode = [Window.MODE_WINDOWED,Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN][a.display]
	if a.display==0:
		var screen := DisplayServer.screen_get_usable_rect(view.current_screen).size
		var desired: Vector2i = SIZES[a.resolution]
		view.size = desired.min(Vector2i(screen.x,maxi(540,screen.y-32)))
		view.move_to_center()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if a.vsync else DisplayServer.VSYNC_DISABLED)

static func apply(v: Viewport,env: Environment,sun: DirectionalLight3D) -> void:
	var a := Profile.settings
	Engine.max_fps = CAPS[a.cap]
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if a.fsr and a.scale<3 else Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = SCALES[a.scale]
	v.msaa_3d = [Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][a.aa]
	v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if a.aa==1 else Viewport.SCREEN_SPACE_AA_DISABLED
	env.ssao_enabled = bool(a.ao)
	env.ssr_enabled = bool(a.ssr)
	env.volumetric_fog_enabled = bool(a.fog)
	env.glow_enabled = bool(a.glow)
	sun.shadow_enabled = a.shadows>0
	sun.directional_shadow_max_distance = [0,24,48,78][a.shadows]
	sun.directional_shadow_mode = [0,0,1,2][a.shadows]
	Sound.apply()
