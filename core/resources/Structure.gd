class_name Structure
extends Resource

const GRID_SIZE: Vector2 = Vector2(32, 32)
const FOLDER_URL: String = "res://resources/structures/"

## the id of the structure (have to be the same as the file name)
@export var id: String
## the display name of the structure
@export var name: String
## the price of the tank
@export var price: int
## the color of the tank (will be replaced with a sprite in the future)
@export var color: Color = Color.WHITE
@export var texture: Texture2D = preload("res://icon.svg")
@export var size_in_cells: Vector2i = Vector2i.ONE
@export var placement: StructurePlacement
@export var interaction: StructureInteraction
@export var visitable: bool = false

func get_label() -> String:
	return name

func get_price() -> int:
	return price

func get_id() -> String:
	return id

func get_color() -> Color:
	return color

func get_pixel_size() -> Vector2:
	return Vector2(size_in_cells) * GRID_SIZE

func get_placement() -> StructurePlacement:
	if placement == null:
		placement = SinglePlacement.new()
	return placement

func get_interaction() -> StructureInteraction:
	return interaction

func is_visitable() -> bool:
	return visitable

func apply_texture(sprite: Sprite2D) -> void:
	sprite.texture = texture
	if texture == null:
		return
	sprite.scale = get_pixel_size() / texture.get_size()
