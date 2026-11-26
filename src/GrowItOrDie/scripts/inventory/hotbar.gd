extends Control

signal culture_changee(data: CropData)

@onready var boite: HBoxContainer = $HBoxContainer

var inventaire: Inventory
var cultures: Array[CropData] = []
var slots: Array[Slot] = []
var index_courant := 0


func _ready() -> void:
	for enfant in boite.get_children():
		if enfant is Slot:
			slots.append(enfant)

func setup(p_inventaire: Inventory, p_cultures: Array[CropData]) -> void:
	inventaire = p_inventaire
	cultures = p_cultures
	if cultures.size() * 2 > slots.size():
		push_warning("Il faut %d slots (graines + récoltes), il y en a %d" % [cultures.size() * 2, slots.size()])
	inventaire.contenu_change.connect(rafraichir)
	rafraichir()
	selectionner(0)

func rafraichir() -> void:
	var n := cultures.size()
	for i in slots.size():
		if i < n:
		
			var graine := cultures[i].graine
			slots[i].afficher(graine, inventaire.compter(graine))
		elif i < n * 2:
		
			var recolte := cultures[i - n].recolte
			slots[i].afficher(recolte, inventaire.compter(recolte))
		else:
			slots[i].vider()


func selectionner(index: int) -> void:
	if index < 0 or index >= cultures.size() or index >= slots.size():
		return
	index_courant = index
	for i in slots.size():
		slots[i].set_selected(i == index)
	culture_changee.emit(cultures[index])

func suivant() -> void:
	selectionner(wrapi(index_courant + 1, 0, cultures.size()))

func precedent() -> void:
	selectionner(wrapi(index_courant - 1, 0, cultures.size()))
