extends Node

const SWINGS := ["swing_1", "swing_2", "swing_3"]
var next_swing := 0

const CUES := {
	"swing_1": preload("res://assets/audio/swing_1.wav"),
	"swing_2": preload("res://assets/audio/swing_2.wav"),
	"swing_3": preload("res://assets/audio/swing_3.wav"),
	"blaster": preload("res://assets/audio/pulse_blaster.wav"),
	"step": preload("res://assets/audio/step.wav"),
	"switch": preload("res://assets/audio/switch.wav"),
	"thrust": preload("res://assets/audio/thrust.wav"),
	"spring": preload("res://assets/audio/spring.wav"),
	"contact": preload("res://assets/audio/contact.wav"),
	"ratchet": preload("res://assets/audio/ratchet.wav"),
	"alert": preload("res://assets/audio/alert.wav"),
}
const MIX := {"Music": 0.65, "Ambience": 0.7, "SFX": 0.85, "UI": 0.7}
var voices: Array[AudioStreamPlayer] = []
const CALM := preload("res://assets/audio/night_shift.wav")
const ACTIVE := preload("res://assets/audio/drive.wav")
const SIEGE := preload("res://assets/audio/broken_seal.wav")
const EPIC := preload("res://assets/audio/last_order.wav")
const SCORE_GAIN := 0.44
var music: AudioStreamPlayer
var requested: AudioStreamWAV
var transition: Tween

func _ready() -> void:
	var settings := ConfigFile.new()
	settings.load("user://menu_settings.cfg")
	for channel in MIX:
		if AudioServer.get_bus_index(channel) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, channel)
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(channel), settings.get_value("sound", channel, MIX[channel]))
	if DisplayServer.get_name() == "headless":
		return
	var limiter := AudioEffectLimiter.new()
	limiter.ceiling_db = -1.5
	AudioServer.add_bus_effect(0,limiter)
	for i in 8:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	music = AudioStreamPlayer.new()
	music.name = "Score"
	music.bus = "Music"
	add_child(music)
	play_music(CALM)

func shutdown() -> void:
	if not get_child_count(): return
	if transition:
		transition.kill()
	voices.clear()
	var fade := create_tween().set_parallel(true)
	for track in get_children():
		fade.tween_property(track, "volume_db", -70.0, 0.12)
	await fade.finished
	_stop_tracks()
	# Allow the audio server to release streaming playbacks before teardown.
	await get_tree().create_timer(0.10).timeout

func _exit_tree() -> void:
	_stop_tracks()

func _stop_tracks() -> void:
	for track in get_children():
		track.stop()
		track.stream = null

func play_music(track: AudioStreamWAV) -> void:
	if music == null or voices.is_empty() or requested == track:
		return
	requested = track
	if transition:
		transition.kill()
	transition = create_tween().set_trans(Tween.TRANS_SINE)
	# A quick restart can reverse a pending fade without restarting the current song.
	if music.stream != track:
		if music.playing:
			transition.tween_property(music, "volume_linear", 0.0, 0.2 if track == EPIC else 0.36)
		transition.tween_callback(_start_track.bind(track))
	var attack := 0.025 if track == EPIC else (0.08 if track == SIEGE else 0.65)
	transition.tween_property(music, "volume_linear", SCORE_GAIN, attack)

func _start_track(track: AudioStreamWAV) -> void:
	music.stop()
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_end = roundi(track.get_length() * track.mix_rate)
	music.stream = track
	music.volume_linear = 0.0
	music.play()

func swing() -> void:
	cue(SWINGS[next_swing], -9.0)
	next_swing = (next_swing + 1) % SWINGS.size()

func cue(id: String, gain := -8.0, pitch := 1.0) -> void:
	for voice in voices:
		if not voice.playing:
			voice.bus = "UI" if id == "switch" else "SFX"
			voice.stream = CUES[id]
			voice.volume_db = gain
			voice.pitch_scale = pitch
			voice.play()
			return

func spatial(at: Node2D, id: String, pitch: float) -> void:
	if voices.is_empty(): return
	var voice := AudioStreamPlayer2D.new()
	voice.stream = CUES[id]
	voice.bus = "SFX"
	voice.volume_db = -6
	voice.max_distance = 880
	voice.pitch_scale = pitch
	at.get_parent().add_child(voice)
	voice.global_position = at.global_position
	voice.finished.connect(voice.queue_free)
	voice.play()
