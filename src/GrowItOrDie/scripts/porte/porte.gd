class_name Porte
extends Area2D

signal passage_demande(porte: Porte)

@export var exigences: Array[Exigence]
@export var consommer := true         
@export var niveau_destination := -1  
@onready var etiquette: Label = $Label

func _ready() -> void:
	add_to_group("portes")
	body_entered.connect(_on_body_entered)
	var inv := get_tree().current_scene.get("inventaire") as Inventory
	if inv:
		inv.contenu_change.connect(rafraichir_etiquette.bind(inv))
		rafraichir_etiquette(inv)
	etiquette.z_index = 10

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("joueur"):
		passage_demande.emit(self)

func est_remplie(inventaire: Inventory) -> bool:
	for e in exigences:
		if e.item and inventaire.compter(e.item) < e.quantite:
			return false
	return true

func message_manquant(inventaire: Inventory) -> String:
	var morceaux: PackedStringArray = []
	for e in exigences:
		if e.item == null:
			continue
		var manque := e.quantite - inventaire.compter(e.item)
		if manque > 0:
			morceaux.append("%d %s" % [manque, e.item.nom])
	return "Il manque : " + ", ".join(morceaux)


func rafraichir_etiquette(inventaire: Inventory) -> void:
	var lignes: PackedStringArray = []
	for e in exigences:
		if e.item:
			var possede := mini(inventaire.compter(e.item), e.quantite)
			lignes.append("%s %d/%d" % [e.item.nom, possede, e.quantite])
	etiquette.text = "\n".join(lignes)
	etiquette.modulate = Color.LIME_GREEN if est_remplie(inventaire) else Color.WHITE
