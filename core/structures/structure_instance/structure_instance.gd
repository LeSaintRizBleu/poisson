class_name StructureInstance extends Node2D

static var scene: PackedScene = preload("res://core/structures/structure_instance/structure_instance.tscn")

var is_mouse_in: bool = false
var id: String
var type: Structure

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var navigation_obstacle: NavigationObstacle2D = $NavigationObstacle2D

static func create(structure_id: String, structure_type: Structure, pos: Vector2) -> StructureInstance:
	var instance: StructureInstance = scene.instantiate()
	instance.id = structure_id
	instance.type = structure_type
	instance.global_position = pos
	return instance

func _ready() -> void:
	type.apply_texture(sprite)
	sprite.modulate = type.get_color()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = type.get_pixel_size()
	collision_shape.shape = shape
	_setup_navigation_obstacle()

func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton:
		return
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if !is_mouse_in || mouse_event.button_index != MOUSE_BUTTON_LEFT || !mouse_event.pressed:
		return
	_interact()

func is_visitable() -> bool:
	return type.is_visitable()

func _interact() -> void:
	if Context.ghost_on || type.get_interaction() == null:
		return
	type.get_interaction().interact(self)

func _setup_navigation_obstacle() -> void:
	var half_size: Vector2 = type.get_pixel_size() / 2.0
	navigation_obstacle.radius = maxf(half_size.x, half_size.y)
	navigation_obstacle.vertices = PackedVector2Array([
		Vector2(-half_size.x, -half_size.y),
		Vector2(half_size.x, -half_size.y),
		Vector2(half_size.x, half_size.y),
		Vector2(-half_size.x, half_size.y),
	])

func _on_area_2d_mouse_entered() -> void:
	is_mouse_in = true

func _on_area_2d_mouse_exited() -> void:
	is_mouse_in = false
