extends PanelContainer
class_name Slot

@onready var icon: TextureRect = %Icon
@onready var amount: Label = %Amount

func afficher(item: ItemData, quantite: int, _recoltes: int = 0) -> void:
	icon.texture = item.icone if item else null
	amount.text = str(quantite)
	modulate = Color(3, 3, 3, 1.0 if quantite > 0 else 0.4)

func vider() -> void:
	icon.texture = null
	amount.text = ""
	modulate = Color(1, 1, 1, 0.2)

func set_selected(valeur: bool) -> void:
	self_modulate = Color.LAWN_GREEN if valeur else Color.WHITE
