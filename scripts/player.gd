extends CharacterBody3D

var arena: Node
var camera: Camera3D
var pitch := 0.0
var fire_cooldown := 0.0

const MOVE_SPEED := 7.0
const JUMP_SPEED := 5.5
const LOOK_SENSITIVITY := 0.0025

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.36
    capsule.height = 1.8
    collision.shape = capsule
    add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 0.62, 0)
    camera.current = true
    add_child(camera)

    var weapon := MeshInstance3D.new()
    var weapon_mesh := BoxMesh.new()
    weapon_mesh.size = Vector3(0.16, 0.14, 0.55)
    weapon.mesh = weapon_mesh
    weapon.position = Vector3(0.30, -0.25, -0.48)
    var weapon_material := StandardMaterial3D.new()
    weapon_material.albedo_color = Color("#303746")
    weapon.material_override = weapon_material
    camera.add_child(weapon)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity += get_gravity() * delta

    var input_vector: Vector2 = arena.get_move_vector()
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    if direction.length() > 0.01:
        velocity.x = direction.x * MOVE_SPEED
        velocity.z = direction.z * MOVE_SPEED
    else:
        velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * 5.0 * delta)

    if Input.is_key_pressed(KEY_SPACE):
        jump_now()

    fire_cooldown = maxf(0.0, fire_cooldown - delta)
    if arena.fire_held and fire_cooldown <= 0.0:
        fire()

    move_and_slide()

func mobile_look(delta_pixels: Vector2) -> void:
    rotate_y(-delta_pixels.x * LOOK_SENSITIVITY)
    pitch = clampf(pitch - delta_pixels.y * LOOK_SENSITIVITY, deg_to_rad(-75.0), deg_to_rad(75.0))
    camera.rotation.x = pitch

func jump_now() -> void:
    if is_on_floor():
        velocity.y = JUMP_SPEED

func fire() -> void:
    fire_cooldown = 0.18
    arena.shoot_from_player(camera.global_position, -camera.global_transform.basis.z)
