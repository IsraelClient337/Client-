extends Control

const ACCENT := Color("#e53945")
const PANEL := Color("#121a2a")

func _ready() -> void:
    _build_ui()

func _build_ui() -> void:
    var background := ColorRect.new()
    background.color = Color("#080c16")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var stripe := ColorRect.new()
    stripe.color = Color(0.55, 0.025, 0.075, 0.16)
    stripe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.add_child(stripe)

    var layout := VBoxContainer.new()
    layout.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    layout.position = Vector2(-230, -245)
    layout.size = Vector2(460, 490)
    layout.add_theme_constant_override("separation", 16)
    add_child(layout)

    var title := Label.new()
    title.text = "LUNARIS"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 64)
    title.add_theme_color_override("font_color", Color.WHITE)
    layout.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "MOBILE TACTICAL FPS"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 15)
    subtitle.add_theme_color_override("font_color", Color("#aab5c8"))
    layout.add_child(subtitle)

    var gap := Control.new()
    gap.custom_minimum_size.y = 24
    layout.add_child(gap)

    _add_button(layout, "PLAY  •  BOT MATCH", _start_match)
    _add_button(layout, "SETTINGS", _show_settings)
    _add_button(layout, "ABOUT", _show_about)

    var footer := Label.new()
    footer.text = "GODOT 4  |  PROTOTYPE"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", Color("#71809a"))
    footer.add_theme_font_size_override("font_size", 12)
    layout.add_child(footer)

func _add_button(parent: Control, caption: String, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(440, 64)
    button.add_theme_font_size_override("font_size", 19)
    button.add_theme_color_override("font_color", Color.WHITE)

    var normal := StyleBoxFlat.new()
    normal.bg_color = PANEL
    normal.border_color = ACCENT
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(8)
    button.add_theme_stylebox_override("normal", normal)

    var hover := normal.duplicate()
    hover.bg_color = Color("#242238")
    button.add_theme_stylebox_override("hover", hover)
    button.pressed.connect(func(): Sfx.play_sfx("ui"))
    button.pressed.connect(action)
    parent.add_child(button)

func _start_match() -> void:
    get_tree().change_scene_to_file("res://scenes/Arena.tscn")

func _show_settings() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "SETTINGS"
    dialog.dialog_text = "Mobile controls and graphics options will be expanded in a later update."
    add_child(dialog)
    dialog.popup_centered()

func _show_about() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "LUNARIS FPS"
    dialog.dialog_text = "Standalone Godot 4 FPS prototype. No third-party game files are modified."
    add_child(dialog)
    dialog.popup_centered()
