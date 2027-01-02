extends "res://scripts/main.gd"
var played: Array[AudioStream] = []
func play_sfx(stream: AudioStream) -> void:
    played.append(stream)
