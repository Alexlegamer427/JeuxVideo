class_name Inventory
extends Resource

signal contenu_change

var items: Dictionary = {} 

func ajouter(item: ItemData, quantite: int = 1) -> void:
	if item == null:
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
