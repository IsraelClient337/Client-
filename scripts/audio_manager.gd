extends Node

var _clips: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _cursor := 0
var _categories := {
    "gun": ["laser", "shoot", "gun", "weapon", "shot", "fire"],
    "footstep": ["footstep", "step", "walk"],
    "jump": ["jump", "whoosh", "hop"],
    "hit": ["impact", "hit", "punch", "thud"],
    "ui": ["click", "confirm", "select", "switch", "button"],
    "reload": ["reload", "magazine", "cock"]
}

func _ready() -> void:
    for i in range(4):
        var player := AudioStreamPlayer.new()
        add_child(player)
        _players.append(player)
    _scan_audio("res://assets/audio")

func _scan_audio(path: String) -> void:
    var dir := DirAccess.open(path)
    if dir == null:
        return
    dir.list_dir_begin()
    var entry := dir.get_next()
    while entry != "":
        var full := path.path_join(entry)
        if dir.current_is_dir():
            if not entry.begins_with("."):
                _scan_audio(full)
        elif entry.get_extension().to_lower() in ["ogg", "wav"]:
            var key := entry.get_basename().to_lower()
            for category in _categories.keys():
                for token in _categories[category]:
                    if key.contains(token):
                        if not _clips.has(category):
                            _clips[category] = []
                        _clips[category].append(full)
                        break
        entry = dir.get_next()
    dir.list_dir_end()

func play_sfx(category: String) -> void:
    if not _clips.has(category) or _clips[category].is_empty():
        return
    var choices: Array = _clips[category]
    var path: String = choices[randi() % choices.size()]
    var stream := load(path) as AudioStream
    if stream == null:
        return
    var player := _players[_cursor]
    _cursor = (_cursor + 1) % _players.size()
    player.stop()
    player.stream = stream
    player.play()
