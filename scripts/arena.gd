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
var hud: CanvasLayer

func _ready() -> void:
    _create_world()
    _create_map_scenery()
    _create_player()
    _create_bots()
    _create_hud()

func _create_world() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("#111a2b")
    environment.ambient_light_source = Environment.SOURCE_COLOR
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
        var path := "res://assets/maps/" + item[0]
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

    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    crosshair.position = Vector2(-10, -22)
    crosshair.add_theme_font_size_override("font_size", 34)
    crosshair.add_theme_color_override("font_color", Color.WHITE)
    hud.add_child(crosshair)

    _add_hud_button("FIRE", Vector2(1.0, 1.0), Vector2(-164, -145), Vector2(130, 110), _fire_down, _fire_up)
    _add_hud_button("JUMP", Vector2(1.0, 1.0), Vector2(-310, -125), Vector2(110, 76), _jump, func(): pass)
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
            var delta_pixels := event.position - last_look_position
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
