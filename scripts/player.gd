extends CharacterBody3D

var arena: Node
var camera: Camera3D
var pitch := 0.0
var fire_cooldown := 0.0
var weapon_root: Node3D
var footstep_timer := 0.0
var ammo_in_magazine := 30
var reserve_ammo := 90
var is_reloading := false
var bob_time := 0.0
var weapon_base_position := Vector3(0.34, -0.31, -0.58)
var recoil_offset := 0.0

const MOVE_SPEED := 5.6
const MOVE_ACCELERATION := 22.0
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
    camera.fov = 82.0
    add_child(camera)
    _create_first_person_viewmodel()

func _create_first_person_viewmodel() -> void:
    weapon_root = Node3D.new()
    weapon_root.position = weapon_base_position
    camera.add_child(weapon_root)

    var arms_path := "res://assets/models/arms.glb"
    if ResourceLoader.exists(arms_path):
        var arms_scene: PackedScene = load(arms_path)
        var arms := arms_scene.instantiate()
        arms.scale = Vector3.ONE * 0.72
        arms.rotation_degrees = Vector3(0, 180, 0)
        arms.position = Vector3(-0.30, -0.08, 0.18)
        weapon_root.add_child(arms)
    else:
        _make_fallback_hands()

    var weapon_path := "res://assets/models/rifle.glb"
    if ResourceLoader.exists(weapon_path):
        var weapon_scene: PackedScene = load(weapon_path)
        var weapon := weapon_scene.instantiate()
        weapon.scale = Vector3.ONE * 0.43
        weapon.rotation_degrees = Vector3(0, 180, 0)
        weapon.position = Vector3(0.02, 0.04, 0.0)
        weapon_root.add_child(weapon)
    else:
        _make_fallback_rifle()

func _make_fallback_hands() -> void:
    var skin := _material(Color("#b98269"))
    _add_view_box(Vector3(-0.12, -0.02, 0.12), Vector3(0.12, 0.12, 0.28), skin)
    _add_view_box(Vector3(0.12, -0.02, 0.12), Vector3(0.12, 0.12, 0.28), skin)

func _make_fallback_rifle() -> void:
    var metal := _material(Color("#252b36"))
    var dark := _material(Color("#11151d"))
    _add_view_box(Vector3(0.0, 0.02, 0.02), Vector3(0.13, 0.14, 0.50), metal)
    _add_view_box(Vector3(0.0, -0.11, 0.10), Vector3(0.09, 0.18, 0.13), dark)
    _add_view_box(Vector3(0.0, 0.02, -0.32), Vector3(0.055, 0.055, 0.28), dark)
    _add_view_box(Vector3(0.0, 0.12, 0.0), Vector3(0.07, 0.025, 0.38), dark)
    _add_view_box(Vector3(0.0, -0.02, 0.25), Vector3(0.10, 0.08, 0.12), dark)

func _add_view_box(pos: Vector3, size: Vector3, material: Material) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = material
    mesh_instance.position = pos
    weapon_root.add_child(mesh_instance)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    return material

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity += get_gravity() * delta

    var input_vector: Vector2 = arena.get_move_vector()
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * MOVE_SPEED, MOVE_ACCELERATION * delta)
        velocity.z = move_toward(velocity.z, direction.z * MOVE_SPEED, MOVE_ACCELERATION * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, MOVE_ACCELERATION * delta)
        velocity.z = move_toward(velocity.z, 0.0, MOVE_ACCELERATION * delta)

    if Input.is_key_pressed(KEY_SPACE):
        jump_now()

    footstep_timer = maxf(0.0, footstep_timer - delta)
    if is_on_floor() and Vector2(velocity.x, velocity.z).length() > 1.2 and footstep_timer <= 0.0:
        footstep_timer = 0.42
        Sfx.play_sfx("footstep")

    fire_cooldown = maxf(0.0, fire_cooldown - delta)
    recoil_offset = move_toward(recoil_offset, 0.0, delta * 1.8)
    camera.rotation.x = pitch + recoil_offset
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    if is_on_floor() and horizontal_speed > 0.2:
        bob_time += delta * minf(horizontal_speed, MOVE_SPEED) * 1.6
    var bob := Vector3(0.0, sin(bob_time) * 0.012, absf(cos(bob_time)) * 0.008) if is_on_floor() else Vector3.ZERO
    weapon_root.position = weapon_root.position.lerp(weapon_base_position + bob, minf(1.0, delta * 10.0))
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
        Sfx.play_sfx("jump")

func fire() -> void:
    if is_reloading or ammo_in_magazine <= 0:
        return
    ammo_in_magazine -= 1
    arena.update_ammo(ammo_in_magazine, reserve_ammo)
    fire_cooldown = 0.105
    recoil_offset = minf(recoil_offset + deg_to_rad(randf_range(0.55, 0.9)), deg_to_rad(6.0))
    camera.rotation.x = pitch + recoil_offset
    weapon_root.position.z += 0.025
    Sfx.play_sfx("gun")
    arena.shoot_from_player(camera.global_position, -camera.global_transform.basis.z)

func reload_weapon() -> void:
    if is_reloading or ammo_in_magazine >= 30 or reserve_ammo <= 0:
        return
    is_reloading = true
    arena.fire_held = false
    Sfx.play_sfx("reload")
    await get_tree().create_timer(1.65).timeout
    if not is_inside_tree():
        return
    var needed := 30 - ammo_in_magazine
    var loaded := mini(needed, reserve_ammo)
    ammo_in_magazine += loaded
    reserve_ammo -= loaded
    is_reloading = false
    arena.update_ammo(ammo_in_magazine, reserve_ammo)
