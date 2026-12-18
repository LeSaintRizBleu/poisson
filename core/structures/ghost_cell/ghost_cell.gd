class_name GhostCell extends Node2D

static var scene: PackedScene = preload("res://core/structures/ghost_cell/ghost_cell.tscn")

const COLLISION_MARGIN: float = 2.0
const FREE_COLOR: Vector4 = Vector4(0.0, 1.0, 0.0, 0.5)
const BLOCKED_COLOR: Vector4 = Vector4(1.0, 0.0, 0.0, 0.5)

var overlapping_areas_count: int = 0
var type: Structure

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D

static func create(structure_type: Structure) -> GhostCell:
	var instance: GhostCell = scene.instantiate()
	instance.type = structure_type
	return instance

func _ready() -> void:
	type.apply_texture(sprite)
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = type.get_pixel_size() - Vector2.ONE * COLLISION_MARGIN * 2.0
	collision_shape.shape = shape

func _process(_delta: float) -> void:
	var shader_material: ShaderMaterial = sprite.material as ShaderMaterial
	shader_material.set_shader_parameter("target_color", FREE_COLOR if is_free() else BLOCKED_COLOR)

func is_free() -> bool:
	return overlapping_areas_count == 0

func _on_area_2d_area_entered(_area: Area2D) -> void:
	overlapping_areas_count += 1

func _on_area_2d_area_exited(_area: Area2D) -> void:
	overlapping_areas_count -= 1
