extends Node3D

const PlayerController = preload("res://scripts/player.gd")
const BotController = preload("res://scripts/bot.gd")

var player: CharacterBody3D
var score := 0
var health := 100
var fire_held := false
var joystick_vector := Vector2.ZERO
var joystick_origin := Vector2.ZERO
var joystick_touch := -1
var look_touch := -1
var last_look_position := Vector2.ZERO

var score_label: Label
var health_label: Label
var ammo_label: Label
var hud: CanvasLayer

func _ready() -> void:
    _create_world()
    _create_map_scenery()
    _create_tactical_layout()
    _create_player()
    _create_bots()
    _create_hud()

func _create_world() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("#111a2b")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#9aabc9")
    environment.ambient_light_energy = 0.7
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 1.2
    sun.shadow_enabled = false
    add_child(sun)

    _add_box(Vector3(0, -0.5, 0), Vector3(42, 1, 42), Color("#343b4b"))
    _add_box(Vector3(0, 2, -21), Vector3(42, 4, 1), Color("#252d40"))
    _add_box(Vector3(0, 2, 21), Vector3(42, 4, 1), Color("#252d40"))
    _add_box(Vector3(-21, 2, 0), Vector3(1, 4, 42), Color("#252d40"))
    _add_box(Vector3(21, 2, 0), Vector3(1, 4, 42), Color("#252d40"))

    var cover_positions: Array[Vector3] = [
        Vector3(-8, 1, -6), Vector3(7, 1, -8),
        Vector3(-7, 1, 8), Vector3(8, 1, 7), Vector3(0, 1, 0)
    ]
    for position in cover_positions:
        _add_box(position, Vector3(3, 2, 3), Color("#596176"))


func _create_map_scenery() -> void:
    # CC0 Kenney suburban environment models are optional until the asset
    # downloader has run. The arena remains playable without them.
    var placements := [
        ["building-type-a.glb", Vector3(-16.0, 0.0, -15.0), 0.72, 0.0],
        ["building-type-d.glb", Vector3(16.0, 0.0, -15.0), 0.72, 90.0],
        ["building-type-g.glb", Vector3(-16.0, 0.0, 15.0), 0.72, -90.0],
        ["building-type-j.glb", Vector3(16.0, 0.0, 15.0), 0.72, 180.0]
    ]
    for item in placements:
        var path: String = "res://assets/maps/" + str(item[0])
        if ResourceLoader.exists(path):
            var packed := load(path) as PackedScene
            if packed:
                var model := packed.instantiate() as Node3D
                model.position = item[1]
                model.scale = Vector3.ONE * item[2]
                model.rotation_degrees.y = item[3]
                add_child(model)

    var tree_positions := [
        Vector3(-19.0, 0.0, -8.0), Vector3(19.0, 0.0, -8.0),
        Vector3(-19.0, 0.0, 8.0), Vector3(19.0, 0.0, 8.0),
        Vector3(-8.0, 0.0, -19.0), Vector3(8.0, 0.0, 19.0)
    ]
    for i in range(tree_positions.size()):
        var tree_path := "res://assets/maps/tree-%s.glb" % ("large" if i % 2 == 0 else "small")
        if ResourceLoader.exists(tree_path):
            var tree_scene := load(tree_path) as PackedScene
            if tree_scene:
                var tree := tree_scene.instantiate() as Node3D
                tree.position = tree_positions[i]
                tree.scale = Vector3.ONE * 1.7
                add_child(tree)

    # Downloaded road barriers and street lights add readable cover landmarks.
    var prop_positions := [Vector3(-10.0, 0.0, -10.0), Vector3(10.0, 0.0, 10.0)]
    for i in range(prop_positions.size()):
        var prop_path := "res://assets/maps/construction-barrier.glb"
        if ResourceLoader.exists(prop_path):
            var prop_scene := load(prop_path) as PackedScene
            if prop_scene:
                var prop := prop_scene.instantiate() as Node3D
                prop.position = prop_positions[i]
                prop.rotation_degrees.y = 90.0 * i
                prop.scale = Vector3.ONE * 1.8
                add_child(prop)


func _create_tactical_layout() -> void:
    # Low-cost visual dressing for a compact competitive urban training map.
    var asphalt := _visual_material(Color("#252b34"), 0.96)
    var concrete := _visual_material(Color("#68717b"), 0.92)
    var yellow := _visual_material(Color("#c5a64a"), 0.82)
    var white := _visual_material(Color("#c4c8cc"), 0.85)
    var dark_metal := _visual_material(Color("#252b30"), 0.72, 0.35)

    # Main lane, sidewalks and lane markings.
    _add_visual_box(Vector3(0, 0.012, 0), Vector3(8.0, 0.025, 39.0), asphalt)
    _add_visual_box(Vector3(-5.2, 0.025, 0), Vector3(1.6, 0.05, 39.0), concrete)
    _add_visual_box(Vector3(5.2, 0.025, 0), Vector3(1.6, 0.05, 39.0), concrete)
    for z in [-15.0, -10.0, -5.0, 0.0, 5.0, 10.0, 15.0]:
        _add_visual_box(Vector3(0, 0.035, z), Vector3(0.12, 0.012, 1.8), yellow)

    # Industrial cargo crates create varied, readable cover silhouettes.
    var crate_positions := [
        Vector3(-4.0, 0.9, -11.0), Vector3(4.0, 0.9, -11.0),
        Vector3(-4.5, 0.65, 2.0), Vector3(4.5, 0.65, 2.0),
        Vector3(-10.0, 0.8, 0.0), Vector3(10.0, 0.8, 0.0),
        Vector3(-2.0, 0.75, 12.0), Vector3(2.0, 0.75, -15.0)
    ]
    for i in range(crate_positions.size()):
        var crate_size := Vector3(1.8, 1.5, 1.8) if i % 2 == 0 else Vector3(1.35, 1.2, 1.35)
        _add_box(crate_positions[i], crate_size, Color("#4b555d"))
        _add_visual_box(crate_positions[i] + Vector3(0, crate_size.y * 0.5 + 0.012, 0),
            Vector3(crate_size.x * 0.88, 0.025, 0.055), yellow)

    # Low concrete dividers and steel bollards.
    for side in [-1.0, 1.0]:
        for z in [-7.0, 8.0]:
            _add_box(Vector3(side * 8.0, 0.55, z), Vector3(2.8, 1.1, 0.45), Color("#73777a"))
        for z in [-17.0, 17.0]:
            _add_visual_cylinder(Vector3(side * 5.7, 0.48, z), 0.13, 0.96, dark_metal)

    # Simple painted site labels / zone markers as high-contrast floor panels.
    _add_visual_box(Vector3(-13.0, 0.04, -13.0), Vector3(2.0, 0.025, 2.0), yellow)
    _add_visual_box(Vector3(13.0, 0.04, 13.0), Vector3(2.0, 0.025, 2.0), white)

func _visual_material(color: Color, roughness: float = 0.85, metallic: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    return material

func _add_visual_box(position: Vector3, size: Vector3, material: Material) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.material_override = material
    add_child(mesh_instance)

func _add_visual_cylinder(position: Vector3, radius: float, height: float, material: Material) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 8
    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.material_override = material
    add_child(mesh_instance)

func _add_box(position: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = position

    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
    mesh_instance.material_override = material
    body.add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _create_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PlayerController)
    player.position = Vector3(0, 1.2, 14)
    player.arena = self
    add_child(player)

func _create_bots() -> void:
    var positions: Array[Vector3] = [
        Vector3(-12, 1, -12), Vector3(12, 1, -12),
        Vector3(-12, 1, 2), Vector3(12, 1, 3), Vector3(0, 1, -15)
    ]
    for i in range(positions.size()):
        var bot := CharacterBody3D.new()
        bot.set_script(BotController)
        bot.position = positions[i]
        bot.arena = self
        bot.bot_name = "BOT-%02d" % (i + 1)
        add_child(bot)

func _create_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)

    var top := HBoxContainer.new()
    top.position = Vector2(24, 18)
    top.add_theme_constant_override("separation", 24)
    hud.add_child(top)

    score_label = Label.new()
    score_label.text = "LUNARIS  |  KILLS: 0"
    score_label.add_theme_font_size_override("font_size", 22)
    score_label.add_theme_color_override("font_color", Color.WHITE)
    top.add_child(score_label)

    health_label = Label.new()
    health_label.text = "HP: 100"
    health_label.add_theme_font_size_override("font_size", 22)
    health_label.add_theme_color_override("font_color", Color("#ff6670"))
    top.add_child(health_label)

    ammo_label = Label.new()
    ammo_label.text = "30 / 90"
    ammo_label.add_theme_font_size_override("font_size", 22)
    ammo_label.add_theme_color_override("font_color", Color("#f0c86a"))
    top.add_child(ammo_label)

    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    crosshair.position = Vector2(-10, -22)
    crosshair.add_theme_font_size_override("font_size", 34)
    crosshair.add_theme_color_override("font_color", Color.WHITE)
    hud.add_child(crosshair)

    _add_hud_button("FIRE", Vector2(1.0, 1.0), Vector2(-164, -145), Vector2(130, 110), _fire_down, _fire_up)
    _add_hud_button("JUMP", Vector2(1.0, 1.0), Vector2(-310, -125), Vector2(110, 76), _jump, func(): pass)
    _add_hud_button("RELOAD", Vector2(1.0, 1.0), Vector2(-445, -105), Vector2(105, 66), _reload, func(): pass)
    _add_hud_button("MENU", Vector2(0.0, 0.0), Vector2(24, 24), Vector2(100, 54), _return_to_menu, func(): pass)

    var hint := Label.new()
    hint.text = "LEFT: MOVE     RIGHT: LOOK     FIRE: SHOOT"
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    hint.position.y = -30
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_color_override("font_color", Color("#c5cde0"))
    hint.add_theme_font_size_override("font_size", 13)
    hud.add_child(hint)

func _add_hud_button(caption: String, anchor: Vector2, offset: Vector2, button_size: Vector2, on_down: Callable, on_up: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.anchor_left = anchor.x
    button.anchor_right = anchor.x
    button.anchor_top = anchor.y
    button.anchor_bottom = anchor.y
    button.offset_left = offset.x
    button.offset_top = offset.y
    button.offset_right = offset.x + button_size.x
    button.offset_bottom = offset.y + button_size.y
    button.add_theme_font_size_override("font_size", 17)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.10, 0.13, 0.20, 0.82)
    style.border_color = Color("#e53945")
    style.set_border_width_all(2)
    style.set_corner_radius_all(15)
    button.add_theme_stylebox_override("normal", style)
    button.add_theme_stylebox_override("pressed", style)
    button.button_down.connect(on_down)
    button.button_up.connect(on_up)
    hud.add_child(button)

func _fire_down() -> void:
    fire_held = true

func _fire_up() -> void:
    fire_held = false

func _jump() -> void:
    if is_instance_valid(player):
        player.jump_now()

func _reload() -> void:
    if is_instance_valid(player):
        player.reload_weapon()

func update_ammo(current: int, reserve: int) -> void:
    if is_instance_valid(ammo_label):
        ammo_label.text = "%02d / %02d" % [current, reserve]

func _return_to_menu() -> void:
    get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            var width := get_viewport().get_visible_rect().size.x
            if event.position.x < width * 0.42 and joystick_touch == -1:
                joystick_touch = event.index
                joystick_origin = event.position
            elif event.position.x >= width * 0.42 and look_touch == -1:
                look_touch = event.index
                last_look_position = event.position
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                joystick_vector = Vector2.ZERO
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            joystick_vector = ((event.position - joystick_origin) / 65.0).limit_length(1.0)
        elif event.index == look_touch and is_instance_valid(player):
            var delta_pixels: Vector2 = event.position - last_look_position
            player.mobile_look(delta_pixels)
            last_look_position = event.position

func get_move_vector() -> Vector2:
    var movement := joystick_vector
    if Input.is_key_pressed(KEY_W):
        movement.y -= 1.0
    if Input.is_key_pressed(KEY_S):
        movement.y += 1.0
    if Input.is_key_pressed(KEY_A):
        movement.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        movement.x += 1.0
    return movement.limit_length(1.0)

func shoot_from_player(origin: Vector3, direction: Vector3) -> void:
    var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 80.0)
    query.exclude = [player.get_rid()]
    var result := get_world_3d().direct_space_state.intersect_ray(query)
    if not result.is_empty() and result.collider.has_method("take_damage"):
        result.collider.take_damage(50)

func bot_killed() -> void:
    score += 1
    score_label.text = "LUNARIS  |  KILLS: %d" % score

func player_hurt(amount: int) -> void:
    health = maxi(0, health - amount)
    health_label.text = "HP: %d" % health
    if health == 0:
        var dialog := AcceptDialog.new()
        dialog.title = "ROUND OVER"
        dialog.dialog_text = "You were eliminated. Kills: %d" % score
        hud.add_child(dialog)
        dialog.confirmed.connect(_return_to_menu)
        dialog.popup_centered()
