class_name Pickup
extends Area2D

var item: ItemData
var quantite := 1
var ramasse := false

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# court délai avant de pouvoir le ramasser
	monitoring = false
	await get_tree().create_timer(0.3).timeout
	monitoring = true

func init(p_item: ItemData, p_quantite: int = 1) -> void:
	item = p_item
	quantite = p_quantite
	sprite.texture = item.icone

func _on_body_entered(body: Node2D) -> void:
	if ramasse or not body.is_in_group("joueur"):
		return
	var monde := get_tree().current_scene
	if monde.get("inventaire") == null:
		return
	ramasse = true
	monde.inventaire.ajouter(item, quantite)
	queue_free()
