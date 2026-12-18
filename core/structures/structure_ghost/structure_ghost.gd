class_name StructureGhost extends Node2D

static var scene: PackedScene = preload("res://core/structures/structure_ghost/structure_ghost.tscn")

const GRID_OFFSET: Vector2 = Vector2(1, 1)

signal placement_confirmed(type: Structure, positions: Array[Vector2])
signal error_occurred(message: String)

var type: Structure
var origin: Vector2
var click_count: int = 0
var positions: Array[Vector2] = []
var cells: Array[GhostCell] = []

static func create(structure_type: Structure) -> StructureGhost:
	var instance: StructureGhost = scene.instantiate()
	instance.type = structure_type
	return instance

func _enter_tree() -> void:
	Context.ghost_on = true

func _exit_tree() -> void:
	Context.ghost_on = false

func _ready() -> void:
	_update_cells()

func _process(_delta: float) -> void:
	_update_cells()

func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton:
		return
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if !mouse_event.pressed:
		return
	if mouse_event.button_index == MOUSE_BUTTON_LEFT:
		_register_click()
	elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
		destroy()

func destroy() -> void:
	queue_free()

func has_origin() -> bool:
	return click_count > 0

func get_pos_in_grid() -> Vector2:
	var offset: Vector2 = type.get_pixel_size() / 2.0
	return (get_global_mouse_position() - offset).snapped(Structure.GRID_SIZE) + offset + GRID_OFFSET

func get_first_pos() -> Vector2:
	if positions.is_empty():
		return get_pos_in_grid()
	return positions[0]

func get_last_pos() -> Vector2:
	if positions.is_empty():
		return get_pos_in_grid()
	return positions[-1]

func _register_click() -> void:
	if !has_origin():
		origin = get_pos_in_grid()
	click_count += 1
	if click_count < type.get_placement().get_required_clicks():
		return
	_confirm_placement()

func _confirm_placement() -> void:
	_update_cells()
	var total_price: int = type.get_price() * positions.size()
	if !_are_all_cells_free():
		error_occurred.emit("L'objet ne peut pas être placé ici, l'espace n'est pas libre.")
		return
	if !Save.check_money(total_price):
		error_occurred.emit("Vous n'avez pas assez d'argent, cela coûte " + str(total_price) + " $")
		return
	placement_confirmed.emit(type, positions.duplicate())
	destroy()

func _update_cells() -> void:
	positions = type.get_placement().get_positions(self)
	while cells.size() < positions.size():
		var cell: GhostCell = GhostCell.create(type)
		add_child(cell)
		cells.append(cell)
	while cells.size() > positions.size():
		var removed_cell: GhostCell = cells.pop_back()
		removed_cell.queue_free()
	for i: int in range(positions.size()):
		cells[i].global_position = positions[i]

func _are_all_cells_free() -> bool:
	for cell: GhostCell in cells:
		if !cell.is_free():
			return false
	return true
