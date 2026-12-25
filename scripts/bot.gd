extends CharacterBody3D

var arena: Node
var bot_name := "BOT"
var health := 100
var attack_timer := 1.0
var body_root: Node3D

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.8
    collision.shape = capsule
    add_child(collision)
    _create_humanoid()

func _create_humanoid() -> void:
    body_root = Node3D.new()
    add_child(body_root)

    var variant := randi() % 3
    var uniform_colors := [Color("#343e50"), Color("#4a3438"), Color("#343f39")]
    var uniform := _mat(uniform_colors[variant])
    var dark := _mat(Color("#171d27"))
    var skin := _mat([Color("#d2a18a"), Color("#9d705e"), Color("#e0b59a")][variant])
    var helmet := _mat([Color("#202b35"), Color("#3a292c"), Color("#263a31")][variant])
    var visor := _mat(Color("#9b2738"), 0.25)

    _part(CapsuleMesh.new(), Vector3(0, 0.05, 0), Vector3(0.62, 0.86, 0.40), uniform)
    _part(_box(Vector3(0.62, 0.25, 0.34)), Vector3(0, 0.40, 0), Vector3.ONE, uniform)
    _part(_sphere(0.20), Vector3(0, 0.98, 0), Vector3.ONE, skin)
    _part(_sphere(0.22), Vector3(0, 1.12, 0), Vector3(1.08, 0.72, 1.08), helmet)
    _part(_box(Vector3(0.28, 0.055, 0.06)), Vector3(0, 1.02, -0.18), Vector3.ONE, visor)

    for side in [-1.0, 1.0]:
        _part(_capsule(0.105, 0.72), Vector3(side * 0.39, 0.34, 0), Vector3(1, 1, 1), uniform)
        _part(_sphere(0.12), Vector3(side * 0.39, -0.04, -0.01), Vector3.ONE, skin)
        _part(_capsule(0.13, 0.76), Vector3(side * 0.17, -0.65, 0), Vector3.ONE, dark)
        _part(_box(Vector3(0.25, 0.12, 0.36)), Vector3(side * 0.17, -1.02, -0.05), Vector3.ONE, dark)

    _part(_box(Vector3(0.12, 0.18, 0.12)), Vector3(0, 0.42, -0.20), Vector3.ONE, dark)

func _box(size: Vector3) -> BoxMesh:
    var mesh := BoxMesh.new()
    mesh.size = size
    return mesh

func _sphere(radius: float) -> SphereMesh:
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    return mesh

func _capsule(radius: float, height: float) -> CapsuleMesh:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    return mesh

func _mat(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = 0.78
    return material

func _part(mesh: PrimitiveMesh, pos: Vector3, scale_value: Vector3, material: Material) -> void:
    var item := MeshInstance3D.new()
    item.mesh = mesh
    item.position = pos
    item.scale = scale_value
    item.material_override = material
    body_root.add_child(item)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(arena.player):
        return

    var target: Vector3 = arena.player.global_position
    var offset := target - global_position
    offset.y = 0.0
    var distance := offset.length()

    if distance > 6.0:
        var direction := offset.normalized()
        velocity.x = direction.x * 2.6
        velocity.z = direction.z * 2.6
    else:
        velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)

    if offset.length() > 0.1:
        look_at(Vector3(target.x, global_position.y, target.z), Vector3.UP)

    if not is_on_floor():
        velocity += get_gravity() * delta
    move_and_slide()

    attack_timer -= delta
    if distance < 18.0 and attack_timer <= 0.0:
        attack_timer = randf_range(1.0, 1.8)
        if randf() > 0.25:
            arena.player_hurt(randi_range(5, 10))

func take_damage(amount: int) -> void:
    health -= amount
    Sfx.play_sfx("hit")
    if health <= 0:
        arena.bot_killed()
        queue_free()
        get_tree().create_timer(2.0).timeout.connect(_respawn)

func _respawn() -> void:
    if not is_inside_tree():
        return
    health = 100
    global_position = Vector3(randf_range(-14.0, 14.0), 1.0, randf_range(-15.0, -8.0))
