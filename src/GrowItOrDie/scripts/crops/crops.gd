extends Node2D
class_name Crops

@onready var sprite: Sprite2D = $CropSprite

var data: CropData
var nb_stades: int
var duree_stade: float
var stade: int = 0
var temps: float = 0.0

func init(p_data: CropData) -> void:
	data = p_data
	sprite.texture = data.spritesheet
	nb_stades = data.nb_stades
	duree_stade = randf_range(data.duree_min, data.duree_max)
	_actualiser_sprite()
	print("texture : ", sprite.texture)
	if sprite.texture:
		print("taille image : ", sprite.texture.get_size())
	print("region : ", sprite.region_rect)
	print("offset : ", sprite.offset, " | visible : ", sprite.visible)
	print("position globale : ", global_position)

func _actualiser_sprite() -> void:
	var t = data.cell_size
	var h = data.height_of_plant
	sprite.region_rect = Rect2(
		(data.start_column + stade) * t.x,
		data.ligne * t.y,
		t.x,
		t.y * h
	)
	sprite.offset = Vector2(0, -(h - 1) * t.y / 2.0)

func _process(delta: float) -> void:
	if data == null or est_mature():
		return
	temps += delta
	if temps >= duree_stade:
		temps = 0.0
		duree_stade = randf_range(data.duree_min, data.duree_max)
		stade += 1
		_actualiser_sprite()

func est_mature() -> bool:
	return stade >= nb_stades - 1
