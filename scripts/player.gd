extends CharacterBody3D

signal hit_target
const SPEED = 6.4
const JUMP_VELOCITY = 4.8
var gravity = 14.0
var head: Node3D
var camera: Camera3D
var weapon_root: Node3D
var weapon_index := 0
var weapon_names = ["PULSE RIFLE", "COMPACT BLASTER"]
var magazine_sizes = [24, 12]
var ammo := 24
var reserve := 120
var reloading := false
var fire_cooldown := 0.0
var look_touch_id := -1
var look_last := Vector2.ZERO
var touch_move := Vector2.ZERO
var move_origin := Vector2.ZERO
var joystick_active := false
var look_hint := false

func _ready():
    head = $Head
    camera = $Head/Camera3D
    _create_viewmodel()
    _sync_ammo()

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * 0.0025)
        head.rotate_x(-event.relative.y * 0.0025)
        head.rotation.x = clamp(head.rotation.x, -1.35, 1.35)
    if event.is_action_pressed("fire"): mobile_fire()
    if event.is_action_pressed("reload"): reload_weapon()
    if event.is_action_pressed("weapon_next"): switch_weapon()
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x > get_viewport().size.x * 0.42:
                look_touch_id = event.index
                look_last = event.position
            elif event.position.x < get_viewport().size.x * 0.4:
                joystick_active = true
                move_origin = event.position
        else:
            if event.index == look_touch_id: look_touch_id = -1
            if event.position.x < get_viewport().size.x * 0.4:
                joystick_active = false
                touch_move = Vector2.ZERO
    if event is InputEventScreenDrag:
        if event.index == look_touch_id:
            rotate_y(-event.relative.x * 0.004)
            head.rotate_x(-event.relative.y * 0.004)
            head.rotation.x = clamp(head.rotation.x, -1.35, 1.35)
        elif joystick_active and event.position.x < get_viewport().size.x * 0.4:
            touch_move = ((event.position - move_origin) / 70.0).limit_length(1.0)

func _physics_process(delta):
    fire_cooldown = maxf(0.0, fire_cooldown - delta)
    if not is_on_floor(): velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"): velocity.y = JUMP_VELOCITY
    var input_vec = Input.get_vector("move_left","move_right","move_forward","move_back")
    if touch_move.length() > 0.08: input_vec = touch_move
    var direction = (transform.basis * Vector3(input_vec.x,0,input_vec.y)).normalized()
    if direction:
        velocity.x = direction.x * SPEED
        velocity.z = direction.z * SPEED
    else:
        velocity.x = move_toward(velocity.x,0,SPEED*delta*8)
        velocity.z = move_toward(velocity.z,0,SPEED*delta*8)
    move_and_slide()

func _create_viewmodel():
    weapon_root = Node3D.new()
    weapon_root.position = Vector3(0.34,-0.28,-0.62)
    camera.add_child(weapon_root)
    _build_weapon_mesh()

func _build_weapon_mesh():
    for child in weapon_root.get_children(): child.queue_free()
    var body = _mesh_box(Vector3(0.23,0.16,0.58), Color(0.075,0.105,0.13))
    body.position = Vector3(0,0,0)
    weapon_root.add_child(body)
    var top = _mesh_box(Vector3(0.12,0.07,0.38), Color(0.10,0.65,0.72))
    top.position = Vector3(0,0.105,-0.05)
    weapon_root.add_child(top)
    var barrel = _mesh_cylinder(0.045,0.38,Color(0.035,0.045,0.055))
    barrel.rotation.x = PI/2
    barrel.position = Vector3(0,0,-0.42)
    weapon_root.add_child(barrel)
    var grip = _mesh_box(Vector3(0.12,0.23,0.16),Color(0.12,0.14,0.16))
    grip.position = Vector3(0,-0.17,0.12)
    grip.rotation.x = -0.2
    weapon_root.add_child(grip)
    var accent = _mesh_box(Vector3(0.045,0.035,0.19),Color(0.15,0.95,0.90))
    accent.position = Vector3(0.13,0.02,-0.08)
    weapon_root.add_child(accent)

func _mesh_box(size: Vector3, color: Color) -> MeshInstance3D:
    var m = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = size
    m.mesh = mesh
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = 0.35
    mat.roughness = 0.42
    m.material_override = mat
    return m

func _mesh_cylinder(radius: float, height: float, color: Color) -> MeshInstance3D:
    var m = MeshInstance3D.new()
    var mesh = CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    m.mesh = mesh
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    return m

func mobile_fire():
    if reloading or fire_cooldown > 0 or ammo <= 0:
        if ammo <= 0: reload_weapon()
        return
    ammo -= 1
    fire_cooldown = 0.13 if weapon_index == 0 else 0.22
    _sync_ammo()
    var tween = create_tween()
    weapon_root.position.z = -0.52
    weapon_root.position.y = -0.30
    tween.tween_property(weapon_root,"position",Vector3(0.34,-0.28,-0.62),0.09)
    var from = camera.global_position
    var to = from + -camera.global_transform.basis.z * 100.0
    var query = PhysicsRayQueryParameters3D.create(from,to)
    query.exclude = [self]
    var result = get_world_3d().direct_space_state.intersect_ray(query)
    if result and result.collider.has_method("take_hit"):
        result.collider.take_hit()
        hit_target.emit()

func reload_weapon():
    if reloading or ammo == magazine_sizes[weapon_index] or reserve <= 0: return
    reloading = true
    var duration = 1.35 if weapon_index == 0 else 1.15
    var tween = create_tween()
    tween.tween_property(weapon_root,"rotation",Vector3(0.55,0.0,-0.28),duration*0.35)
    tween.tween_property(weapon_root,"position",Vector3(0.34,-0.55,-0.52),duration*0.35)
    tween.tween_interval(duration*0.15)
    tween.tween_property(weapon_root,"rotation",Vector3.ZERO,duration*0.15)
    tween.tween_property(weapon_root,"position",Vector3(0.34,-0.28,-0.62),duration*0.15)
    await tween.finished
    var needed = magazine_sizes[weapon_index] - ammo
    var loaded = mini(needed,reserve)
    ammo += loaded
    reserve -= loaded
    reloading = false
    _sync_ammo()

func switch_weapon():
    if reloading: return
    weapon_index = 1 - weapon_index
    var tween = create_tween()
    tween.tween_property(weapon_root,"position:y",-0.75,0.13)
    tween.tween_callback(_build_weapon_mesh)
    tween.tween_property(weapon_root,"position:y",-0.28,0.16)
    ammo = mini(ammo,magazine_sizes[weapon_index])
    _sync_ammo()

func mobile_jump():
    if is_on_floor(): velocity.y = JUMP_VELOCITY

func toggle_look_hint():
    look_hint = not look_hint

func _sync_ammo():
    var game = get_tree().current_scene
    if game and game.has_method("update_ammo"): game.update_ammo(ammo,reserve)
