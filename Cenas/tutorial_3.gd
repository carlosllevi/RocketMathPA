extends CanvasLayer

func _on_but_jogar_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/tutorial_4.tscn")


func _on_but_jogar_2_pressed() -> void:
	get_tree().change_scene_to_file("res://Cenas/tela_inicial.tscn")
