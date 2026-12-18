class_name SinglePlacement extends StructurePlacement

const REQUIRED_CLICKS: int = 1

func get_positions(ghost: StructureGhost) -> Array[Vector2]:
	var positions: Array[Vector2] = [ghost.get_pos_in_grid()]
	return positions

func get_required_clicks() -> int:
	return REQUIRED_CLICKS
