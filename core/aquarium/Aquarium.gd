extends Node2D
class_name Aquarium

var visitor: PackedScene = preload("res://core/visitor/Visitor.tscn")

@onready var ghosts: Node2D = $Ghosts
@onready var structures: Node2D = $NavigationRegion2D/Structures
@onready var visitors: Node2D = $NavigationRegion2D/Visitors
@onready var hud: AquariumHUD = $AquariumHud
@onready var grid: Sprite2D = $Grid
@onready var navigation_region: NavigationRegion2D = $NavigationRegion2D

func _ready() -> void:
	init()
	for i in range (20):
		add_visitor()

func _process(_delta: float) -> void:
	var show_grid: bool = Context.ghost_on
	var shader_material: ShaderMaterial = grid.material as ShaderMaterial
	shader_material.set_shader_parameter("show_sprite", show_grid)
	if show_grid:
		var ghost: StructureGhost = ghosts.get_child(0)
		shader_material.set_shader_parameter("position_a", ghost.get_first_pos())
		shader_material.set_shader_parameter("position_b", ghost.get_last_pos())

func init() -> void:
	place_structures()
	rebake()

func place_structures() -> void:
	var data: Dictionary = Save.get_structures()
	for id: String in data.keys():
		var structure: Dictionary = data[id]
		if !structure.is_empty():
			var url: String = Structure.FOLDER_URL + structure["type"] + ".tres"
			var type: Structure = load(url)
			var x: float = structure["x"]
			var y: float = structure["y"]
			add_structure(id, type, Vector2(x, y))

func add_structure(id: String, type: Structure, pos: Vector2) -> void:
	if type == null:
		return
	structures.add_child(StructureInstance.create(id, type, pos))

func create_ghost(type: Structure) -> void:
	if Save.get_money() < type.get_price():
		add_error_popup("Vous n'avez pas assez d'argent, l'aquarium coute %s " + str(type.get_price()) + " $")
	elif ghosts.get_child_count() == 0:
		var instance: StructureGhost = StructureGhost.create(type)
		ghosts.add_child(instance)
		instance.placement_confirmed.connect(create_structure)
		instance.error_occurred.connect(add_error_popup)

func rebake() -> void:
	if !navigation_region.is_baking():
		navigation_region.bake_navigation_polygon()

func add_visitor() -> void:
	var instance: Visitor = visitor.instantiate()
	instance.targets = get_visitable_structures()
	visitors.add_child(instance)

func get_visitable_structures() -> Array[Node]:
	var visitable_structures: Array[Node] = []
	for child: StructureInstance in structures.get_children():
		if child.is_visitable():
			visitable_structures.append(child)
	return visitable_structures

func create_structure(type: Structure, positions: Array[Vector2]) -> void:
	Save.sub_money(type.get_price() * positions.size())
	for pos: Vector2 in positions:
		var id: String = Save.add_structure(pos, type.get_id())
		add_structure(id, type, pos)
	Save.save_data()
	rebake()

func add_error_popup(content: String) -> void:
	hud.add_error_popup(content)

func _on_aquarium_hud_create_structure(type: Structure) -> void:
	create_ghost(type)
