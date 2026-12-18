class_name LinePlacement extends StructurePlacement

const REQUIRED_CLICKS: int = 2

func get_required_clicks() -> int:
	return REQUIRED_CLICKS

func get_positions(ghost: StructureGhost) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	if !ghost.has_origin():
		positions.append(ghost.get_pos_in_grid())
		return positions

	var step: Vector2 = _get_step(ghost)
	var steps: int = _get_steps_count(ghost)
	for i: int in range(steps + 1):
		positions.append(ghost.origin + step * i)
	return positions

func _get_step(ghost: StructureGhost) -> Vector2:
	var cell_size: Vector2 = ghost.type.get_pixel_size()
	var delta: Vector2 = ghost.get_pos_in_grid() - ghost.origin
	if _is_horizontal(delta):
		return Vector2(signf(delta.x) * cell_size.x, 0)
	return Vector2(0, signf(delta.y) * cell_size.y)

func _get_steps_count(ghost: StructureGhost) -> int:
	var cell_size: Vector2 = ghost.type.get_pixel_size()
	var delta: Vector2 = ghost.get_pos_in_grid() - ghost.origin
	if _is_horizontal(delta):
		return absi(roundi(delta.x / cell_size.x))
	return absi(roundi(delta.y / cell_size.y))

func _is_horizontal(delta: Vector2) -> bool:
	return absf(delta.x) >= absf(delta.y)
