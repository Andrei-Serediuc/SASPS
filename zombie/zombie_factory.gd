# zombie_factory.gd
class_name ZombieFactory

const ZombieScene = preload("res://zombie/zombie.tscn")

enum ZombieType {
	STANDARD,
	FAST,
	TANK
}

static func create_zombie(type: ZombieType = ZombieType.STANDARD) -> CharacterBody3D: 
	match type:
		ZombieType.STANDARD: 
			return create_standard_zombie()
		ZombieType. FAST: 
			return create_fast_zombie()
		ZombieType.TANK:
			return create_tank_zombie()
		_:
			return create_standard_zombie()

static func create_standard_zombie() -> CharacterBody3D:
	var zombie = ZombieScene.instantiate()
	zombie.speed = 2.0
	return zombie

static func create_fast_zombie() -> CharacterBody3D:
	var zombie = ZombieScene.instantiate()
	
	zombie.speed = 4.0
	
	var zombie_model = zombie.get_node_or_null("zombie")
	if zombie_model:
		zombie_model.scale = Vector3(0.8, 0.8, 0.8)
	
	var collision = zombie.get_node_or_null("CollisionShape3D")
	if collision and collision.shape:
		collision. shape.radius = 0.4
		collision.shape.height = 1.8
	
	return zombie

static func create_tank_zombie() -> CharacterBody3D: 
	var zombie = ZombieScene.instantiate()
	
	zombie.speed = 1.0
	
	var zombie_model = zombie.get_node_or_null("zombie")
	if zombie_model:
		zombie_model.scale = Vector3(1.5, 1.5, 1.5)
	
	var collision = zombie.get_node_or_null("CollisionShape3D")
	if collision and collision.shape:
		collision.shape.radius = 0.7
		collision.shape.height = 2.5
	
	return zombie