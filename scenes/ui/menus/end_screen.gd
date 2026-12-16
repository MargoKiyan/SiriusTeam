extends Control

const UI = preload("res://scenes/ui/shared/menu_layout.gd")

func _ready() -> void:
	var box := UI.screen(self)
	UI.label(box, "S I R I U S    T E A M", 20).modulate = Color("e7a05f")
	UI.heading(box, "End of Chapter 01")
	UI.label(box, "The last broadcast of Dr Morgan", 25).modulate = Color("9bcec2")
	UI.label(box, "Game design & production    /    Maksym Stetyi", 21)
	UI.label(box, "Creative direction    /    Vladyslav Kolchanov", 21)
	UI.label(box, "Art direction & story    /    Artemii Vyhovskyi", 21)
	UI.label(box, "Sound, pixel art & macOS testing    /    Marharyta Kyian", 21)
	box.modulate.a = 0
	create_tween().tween_property(box,"modulate:a",1.0,0.65)
	var replay := UI.button(box, "Play again", _on_replay_pressed)
	UI.button(box, "Main menu", _on_menu_pressed)
	replay.grab_focus.call_deferred()

func _on_replay_pressed() -> void:
	get_tree().current_scene.call("start_new_game")

func _on_menu_pressed() -> void:
	get_tree().current_scene.call("show_menu")
