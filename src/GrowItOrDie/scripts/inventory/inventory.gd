class_name Inventory
extends Resource

signal contenu_change

var items: Dictionary = {}  # ItemData -> int

func ajouter(item: ItemData, quantite: int = 1) -> void:
	if item == null:
		push_warning("ajouter() appelé avec un item nul")
		return
	items[item] = items.get(item, 0) + quantite
	contenu_change.emit()

func retirer(item: ItemData, quantite: int = 1) -> bool:
	if compter(item) < quantite:
		return false
	items[item] -= quantite
	if items[item] <= 0:
		items.erase(item)
	contenu_change.emit()
	return true

func compter(item: ItemData) -> int:
	return items.get(item, 0)
