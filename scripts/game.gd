extends Node3D

const PLAYER_SCENE = preload("res://scenes/player.tscn")
var player
var score := 0
var score_label: Label
var ammo_label: Label
var info_label: Label

func _ready():
    _build_world()
    player = PLAYER_SCENE.instantiate()
    add_child(player)
    player.position = Vector3(0, 1.1, 8)
    player.hit_target.connect(_on_target_hit)
    _build_hud()
    _spawn_targets()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("android") else Input.MOUSE_MODE_VISIBLE

func _build_world():
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.035, 0.05, 0.075)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.62, 0.78)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    add_child(sun)
    _box("Floor", Vector3(0,-0.35,0), Vector3(34,0.7,34), Color(0.16,0.19,0.23))
    # Enclosed training arena with lanes, cover and elevated platforms.
    _box("North wall", Vector3(0,2,-17), Vector3(34,4,0.7), Color(0.20,0.25,0.30))
    _box("South wall", Vector3(0,2,17), Vector3(34,4,0.7), Color(0.20,0.25,0.30))
    _box("West wall", Vector3(-17,2,0), Vector3(0.7,4,34), Color(0.20,0.25,0.30))
    _box("East wall", Vector3(17,2,0), Vector3(0.7,4,34), Color(0.20,0.25,0.30))
    _box("Center cover A", Vector3(-4,1,0), Vector3(3,2,1.2), Color(0.29,0.34,0.38))
    _box("Center cover B", Vector3(4,1,-2), Vector3(3,2,1.2), Color(0.29,0.34,0.38))
    _box("Crate west", Vector3(-10,0.8,-6), Vector3(2,1.6,2), Color(0.42,0.29,0.18))
    _box("Crate east", Vector3(10,0.8,5), Vector3(2,1.6,2), Color(0.42,0.29,0.18))
    _box("Raised platform", Vector3(0,2.4,-11), Vector3(12,0.5,3), Color(0.24,0.30,0.34))
    _box("Platform ramp block", Vector3(-7,0.8,10), Vector3(4,1.6,3), Color(0.25,0.31,0.35))
    # Accent lane markings
    for x in [-12, -8, 8, 12]:
        _box("Floor stripe", Vector3(x,0.012,0), Vector3(0.07,0.025,25), Color(0.10,0.55,0.68))

func _box(label: String, pos: Vector3, size: Vector3, color: Color):
    var body = StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh = MeshInstance3D.new()
    var box = BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    mesh.material_override = mat
    body.add_child(mesh)
    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _spawn_targets():
    for i in range(7):
        var target = CharacterBody3D.new()
        target.name = "TrainingBot_%02d" % i
        target.position = Vector3(-11 + (i % 4) * 7.2, 0.95, -8 - int(i / 4) * 5)
        target.set_script(load("res://scripts/training_bot.gd"))
        add_child(target)

func _build_hud():
    var layer = CanvasLayer.new()
    add_child(layer)
    var root = Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(root)
    score_label = _label(root, "SCORE  000", Vector2(24,20), 22)
    ammo_label = _label(root, "24 / 120", Vector2(1060,640), 25)
    info_label = _label(root, "NIGHTFOX // TRAINING ARENA", Vector2(24,670), 14)
    # Crosshair: four clean cyan strokes and center dot.
    for spec in [
        [Vector2(635,345), Vector2(10,2)], [Vector2(655,345), Vector2(10,2)],
        [Vector2(650,330), Vector2(2,10)], [Vector2(650,350), Vector2(2,10)],
        [Vector2(649,344), Vector2(4,4)]
    ]:
        var r = ColorRect.new()
        r.position = spec[0]
        r.size = spec[1]
        r.color = Color(0.20,0.92,0.95,0.95)
        root.add_child(r)
    # Mobile action controls. Movement joystick is drawn by player script; these buttons work on touch.
    _button(root, "FIRE", Vector2(1090,490), Vector2(140,110), func(): player.mobile_fire())
    _button(root, "RELOAD", Vector2(1080,605), Vector2(150,55), func(): player.reload_weapon())
    _button(root, "SWAP", Vector2(930,605), Vector2(130,55), func(): player.switch_weapon())
    _button(root, "JUMP", Vector2(940,490), Vector2(120,75), func(): player.mobile_jump())
    _button(root, "AIM / LOOK", Vector2(25,565), Vector2(190,70), func(): player.toggle_look_hint())

func _label(parent: Control, value: String, pos: Vector2, size: int) -> Label:
    var l = Label.new()
    l.text = value
    l.position = pos
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", Color(0.88,0.95,1))
    parent.add_child(l)
    return l

func _button(parent: Control, caption: String, pos: Vector2, size: Vector2, action: Callable):
    var b = Button.new()
    b.text = caption
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size", 17)
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_stylebox_override("normal", _button_style(Color(0.04,0.15,0.20,0.82)))
    b.add_theme_stylebox_override("pressed", _button_style(Color(0.04,0.42,0.48,0.95)))
    b.pressed.connect(action)
    parent.add_child(b)

func _button_style(color: Color) -> StyleBoxFlat:
    var s = StyleBoxFlat.new()
    s.bg_color = color
    s.border_color = Color(0.15,0.75,0.82)
    s.set_border_width_all(2)
    s.set_corner_radius_all(10)
    return s

func _on_target_hit():
    score += 100
    score_label.text = "SCORE  %03d" % score

func update_ammo(current: int, reserve: int):
    if is_instance_valid(ammo_label):
        ammo_label.text = "%02d / %03d" % [current, reserve]
