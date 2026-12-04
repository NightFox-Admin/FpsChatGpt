extends CharacterBody3D

var health := 3
var phase := 0.0
var start_x := 0.0

func _ready():
    start_x = position.x
    _make_bot()

func _physics_process(delta):
    phase += delta
    position.x = start_x + sin(phase * 0.7) * 0.65

func _make_bot():
    var shell = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.65
    shell.mesh = mesh
    shell.position.y = 0.82
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.85,0.32,0.18)
    mat.metallic = 0.25
    shell.material_override = mat
    add_child(shell)
    var visor = MeshInstance3D.new()
    var visor_mesh = BoxMesh.new()
    visor_mesh.size = Vector3(0.42,0.12,0.08)
    visor.mesh = visor_mesh
    visor.position = Vector3(0,1.15,-0.34)
    var visor_mat = StandardMaterial3D.new()
    visor_mat.albedo_color = Color(0.15,0.9,0.95)
    visor.material_override = visor_mat
    add_child(visor)
    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.65
    collision.shape = shape
    collision.position.y = 0.82
    add_child(collision)

func take_hit():
    health -= 1
    if health <= 0:
        queue_free()
