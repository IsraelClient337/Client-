extends CharacterBody3D

var arena: Node
var bot_name := "BOT"
var health := 100
var attack_timer := 1.0

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.40
    capsule.height = 1.8
    collision.shape = capsule
    add_child(collision)

    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.40
    body_mesh.height = 1.8
    body.mesh = body_mesh
    var body_material := StandardMaterial3D.new()
    body_material.albedo_color = Color("#c53c4a")
    body_material.emission_enabled = true
    body_material.emission = Color("#321018")
    body.material_override = body_material
    add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    head.position.y = 0.92
    var head_material := StandardMaterial3D.new()
    head_material.albedo_color = Color("#e4b4a5")
    head.material_override = head_material
    add_child(head)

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
    if health <= 0:
        arena.bot_killed()
        queue_free()
        get_tree().create_timer(2.0).timeout.connect(_respawn)

func _respawn() -> void:
    if not is_inside_tree():
        return
    health = 100
    global_position = Vector3(randf_range(-14.0, 14.0), 1.0, randf_range(-15.0, -8.0))
