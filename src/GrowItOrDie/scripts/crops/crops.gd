extends Node2D
class_name Crops

@onready var sprite: Sprite2D = $CropSprite
@export var vie_max: int = 5
var vie: int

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

func _ready() -> void:
	add_to_group("plantes")
	vie = vie_max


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
	

func subir_degats(n: int) -> void:
	vie -= n
	modulate = Color(1, 0.5, 0.5)  
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.2)
	if vie <= 0:
		queue_free()
