extends Node

var resultado_correto: int = 0
@onready var label_operacao = $VBoxContainer/Label
@onready var button_1 = $VBoxContainer/HBoxContainer/Button
@onready var button_2 = $VBoxContainer/HBoxContainer/Button2
@onready var button_3 = $VBoxContainer/HBoxContainer/Button3

func _ready():
	var hud_cena = load("res://Cenas/hud.tscn") 
	
	if get_tree().get_first_node_in_group("hud_group") == null:
		var hud_instance = hud_cena.instantiate()
		add_child(hud_instance)
		hud_instance.add_to_group("hud_group")

	button_1.pressed.connect(func(): _on_resposta_pressionada(button_1.text.strip_edges().to_int()))
	button_2.pressed.connect(func(): _on_resposta_pressionada(button_2.text.strip_edges().to_int()))
	button_3.pressed.connect(func(): _on_resposta_pressionada(button_3.text.strip_edges().to_int()))

	gerar_nova_operacao()

func gerar_nova_operacao():
	_set_botoes_habilitados(true)
	
	var a1: int # Primeiro termo
	var r: int  # Razão
	var n: int  # Posição do termo
	var texto_exibicao: String
	
	match Progresso.dificuldade_atual:
		"facil":
			# Objetivo: Achar a RAZÃO (r)
			a1 = randi_range(1, 10)
			r = randi_range(2, 8)
			var a2 = a1 + r
			var a3 = a2 + r
			resultado_correto = r
			texto_exibicao = "Qual a razão da P.A. (%d, %d, %d, ...)?" % [a1, a2, a3]
		
		"medio":
			# Objetivo: Achar um termo FALTANDO (x)
			a1 = randi_range(1, 20)
			r = randi_range(2, 10)
			var seq = [a1, a1 + r, a1 + 2 * r]
			var indice_omitido = randi() % 3
			resultado_correto = seq[indice_omitido]
			
			# Substitui o número escolhido por um símbolo "?"
			var seq_texto = []
			for i in range(3):
				if i == indice_omitido:
					seq_texto.append("?")
				else:
					seq_texto.append(str(seq[i]))
			
			texto_exibicao = "Qual o número falta na P.A. (%s, %s, %s)?" % [seq_texto[0], seq_texto[1], seq_texto[2]]
			
		"dificil":
			# Objetivo: Achar o TERMO GERAL (an) usando an = a1 + (n-1) * r
			a1 = randi_range(1, 10)
			r = randi_range(2, 6)
			n = randi_range(5, 12) # Pede um termo mais distante
			
			resultado_correto = a1 + (n - 1) * r
			texto_exibicao = "Em uma P.A. onde a1=%d e r=%d, qual o valor do %dº termo?" % [a1, r, n]
			
		_:
			a1 = randi_range(1, 5)
			r = randi_range(1, 5)
			resultado_correto = a1 + r
			texto_exibicao = "Qual o próximo termo: %d, %d, ...?" % [a1, resultado_correto]
	label_operacao.text = texto_exibicao
	var respostas_disponiveis = [
		resultado_correto,
		gerar_resposta_incorreta(resultado_correto),
		gerar_resposta_incorreta(resultado_correto)
	]
	
	# Garante que as respostas incorretas não sejam iguais entre si nem iguais à correta
	while respostas_disponiveis[1] == respostas_disponiveis[0]:
		respostas_disponiveis[1] = gerar_resposta_incorreta(resultado_correto)
	while respostas_disponiveis[2] == respostas_disponiveis[0] or respostas_disponiveis[2] == respostas_disponiveis[1]:
		respostas_disponiveis[2] = gerar_resposta_incorreta(resultado_correto)
		
	respostas_disponiveis.shuffle()
	
	button_1.text = "        " + str(respostas_disponiveis[0]) + "        "
	button_2.text = "        " + str(respostas_disponiveis[1]) + "        "
	button_3.text = "        " + str(respostas_disponiveis[2]) + "        "

func gerar_resposta_incorreta(correta: int) -> int:
	var margem = 3
	if Progresso.dificuldade_atual == "dificil":
		margem = 8 
	
	var incorreta = randi_range(correta - margem, correta + margem)
	
	while incorreta == correta or incorreta < 1:
		incorreta = randi_range(correta - margem, correta + margem)
		
	return incorreta

func _set_botoes_habilitados(habilitado: bool):
	button_1.disabled = !habilitado
	button_2.disabled = !habilitado
	button_3.disabled = !habilitado

func _on_resposta_pressionada(resposta_usuario: int):
	_set_botoes_habilitados(false)
	
	if resposta_usuario == resultado_correto:
		match Progresso.dificuldade_atual:
			"facil":
				get_tree().change_scene_to_file("res://Cenas/facil.tscn")
			"medio":
				get_tree().change_scene_to_file("res://Cenas/medio.tscn")
			"dificil":
				get_tree().change_scene_to_file("res://Cenas/dificil.tscn")
			_:
				get_tree().change_scene_to_file("res://Cenas/facil.tscn")

	else:
		Progresso.perder_vida()
		
		if is_inside_tree():
			await get_tree().create_timer(0.1).timeout
		else:
			return
		
		if Progresso.vidas_restantes > 0:
			gerar_nova_operacao()
