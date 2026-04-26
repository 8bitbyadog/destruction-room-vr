extends Node
class_name MaterialType

## Enum and constants for material types used throughout the destruction room

enum Type {
	METAL,
	GLASS,
	CERAMIC,
	WOOD,
	PLASTIC,
	STONE,
	RUBBER,
	FABRIC
}

## Material properties for physics and audio
class MaterialProperties:
	var type: Type
	var density: float  # kg/m³
	var hardness: float  # 0.0 - 1.0
	var brittleness: float  # 0.0 - 1.0 (higher = shatters easier)
	var elasticity: float  # 0.0 - 1.0 (bounce factor)
	var break_threshold: float  # Force required to break
	
	func _init(p_type: Type, p_density: float, p_hardness: float, p_brittleness: float, p_elasticity: float, p_break_threshold: float):
		type = p_type
		density = p_density
		hardness = p_hardness
		brittleness = p_brittleness
		elasticity = p_elasticity
		break_threshold = p_break_threshold

## Predefined material properties
static var MATERIALS = {
	Type.METAL: MaterialProperties.new(Type.METAL, 7850.0, 0.9, 0.1, 0.3, 500.0),
	Type.GLASS: MaterialProperties.new(Type.GLASS, 2500.0, 0.7, 0.95, 0.1, 50.0),
	Type.CERAMIC: MaterialProperties.new(Type.CERAMIC, 2400.0, 0.8, 0.9, 0.05, 80.0),
	Type.WOOD: MaterialProperties.new(Type.WOOD, 600.0, 0.5, 0.6, 0.2, 150.0),
	Type.PLASTIC: MaterialProperties.new(Type.PLASTIC, 950.0, 0.4, 0.7, 0.4, 100.0),
	Type.STONE: MaterialProperties.new(Type.STONE, 2700.0, 0.95, 0.8, 0.1, 400.0),
	Type.RUBBER: MaterialProperties.new(Type.RUBBER, 1100.0, 0.3, 0.1, 0.9, 200.0),
	Type.FABRIC: MaterialProperties.new(Type.FABRIC, 300.0, 0.1, 0.2, 0.5, 50.0)
}

static func get_properties(type: Type) -> MaterialProperties:
	"""Get material properties for a given type"""
	return MATERIALS.get(type, MATERIALS[Type.WOOD])

static func get_type_name(type: Type) -> String:
	"""Get human-readable name for material type"""
	match type:
		Type.METAL:
			return "Metal"
		Type.GLASS:
			return "Glass"
		Type.CERAMIC:
			return "Ceramic"
		Type.WOOD:
			return "Wood"
		Type.PLASTIC:
			return "Plastic"
		Type.STONE:
			return "Stone"
		Type.RUBBER:
			return "Rubber"
		Type.FABRIC:
			return "Fabric"
		_:
			return "Unknown"

static func calculate_impact_damage(material_type: Type, impact_velocity: float) -> float:
	"""Calculate damage based on material properties and impact velocity"""
	var props = get_properties(material_type)
	var kinetic_energy = 0.5 * props.density * impact_velocity * impact_velocity
	return kinetic_energy / props.break_threshold

static func should_break(material_type: Type, accumulated_damage: float) -> bool:
	"""Determine if object should break based on accumulated damage"""
	var props = get_properties(material_type)
	# Brittle materials break at lower damage thresholds
	var break_point = 1.0 - (props.brittleness * 0.3)
	return accumulated_damage >= break_point
