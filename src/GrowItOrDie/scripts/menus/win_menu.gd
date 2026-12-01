class_name WinMenu
extends Control

@onready var start_button : Button = %Reload
@onready var quit_button : Button = %Menu
@onready var temps_label: Label = %TempsLabel
@onready var nom_label: Label = %NomLabel
@onready var classement_label: Label = %ClassementLabel

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()

	var rang := -1
	if Scores.dernier_temps > 0.0:
		var nom := Scores.nom_aleatoire()
		temps_label.text = "Ton temps : " + Scores.formater(Scores.dernier_temps)
		nom_label.text = "Ton nom : " + nom
		rang = Scores.ajouter_score(nom, Scores.dernier_temps)
		if rang == -1:
			nom_label.text += "  (hors du top %d)" % Scores.MAX_ENTREES
		Scores.dernier_temps = 0.0   # évite d'enregistrer deux fois le même score
	else:
		temps_label.hide()
		nom_label.hide()
	_afficher_classement(rang)

func _afficher_classement(rang_nouveau := -1) -> void:
	var lignes: PackedStringArray = ["- Classement -"]
	var i := 1
	for e in Scores.classement.entrees:
		var marque := "  (toi)" if i == rang_nouveau else ""
		lignes.append("%d. %s   %s%s" % [i, e.nom, Scores.formater(e.temps), marque])
		i += 1
	if Scores.classement.entrees.is_empty():
		lignes.append("Aucun score pour l'instant")
	classement_label.text = "\n".join(lignes)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")

func _input(event: InputEvent) -> void:
	var focus := get_viewport().gui_get_focus_owner()
	if focus == null:
		return
	if event.is_action_pressed("down"):
		focus.find_next_valid_focus().grab_focus()
	elif event.is_action_pressed("up"):
		focus.find_prev_valid_focus().grab_focus()
