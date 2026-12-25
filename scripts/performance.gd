extends Node

const TARGET_FPS := 90
const MOBILE_PHYSICS_TICKS := 60

func _ready() -> void:
    Engine.max_fps = TARGET_FPS
    Engine.physics_ticks_per_second = MOBILE_PHYSICS_TICKS
    if OS.has_feature("mobile"):
        DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
