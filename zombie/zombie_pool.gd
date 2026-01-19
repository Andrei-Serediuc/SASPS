# zombie_pool.gd
class_name ZombiePool
extends Node

# pool-ul de zombii 
var available_zombies:  Array[CharacterBody3D] = []

# entitati active 
var active_zombies:  Array[CharacterBody3D] = []

const ZombieScene = preload("res://zombie/zombie.tscn")

@export var initial_pool_size: int = 100

@export var max_pool_size: int = 1000

var zombie_parent: Node

func _init():
	pass

func initialize(parent: Node):
	zombie_parent = parent
	preallocate_pool()

# prealocare
func preallocate_pool():
	print("[POOL] Pre-alocare %d zombii..." % initial_pool_size)
	var start_time = Time.get_ticks_msec()
	
	for i in range(initial_pool_size):
		var zombie = ZombieScene.instantiate()
		zombie_parent.add_child(zombie)
		zombie.visible = false
		zombie.process_mode = Node.PROCESS_MODE_DISABLED
		available_zombies.append(zombie)
	
	var elapsed = Time.get_ticks_msec() - start_time
	print("[POOL] Pre-alocare realizata in %d ms" % elapsed)

# extragere entitate pool
func get_zombie() -> CharacterBody3D: 
	var zombie:  CharacterBody3D
	
	if available_zombies.is_empty():
		if active_zombies.size() < max_pool_size:
			print("[POOL] Pool gol")
			zombie = ZombieScene.instantiate()
			zombie_parent.add_child(zombie)
		else:
			print("[POOL] Max pool size")
			return null
	else:
		zombie = available_zombies.pop_back()
	
	# activarea entitate
	zombie.visible = true
	zombie.process_mode = Node.PROCESS_MODE_INHERIT
	zombie.velocity = Vector3.ZERO
	
	#resetare stare
	if zombie.has_method("reset"):
		zombie.reset()
	
	active_zombies.append(zombie)
	return zombie

# returnare in pool
func return_zombie(zombie: CharacterBody3D):
	if zombie == null:
		return
	
	# scoatere din lista activa
	var idx = active_zombies.find(zombie)
	if idx != -1:
		active_zombies.remove_at(idx)
	

	zombie.visible = false
	zombie. process_mode = Node.PROCESS_MODE_DISABLED
	zombie.velocity = Vector3.ZERO
	
	available_zombies. append(zombie)


func return_all_zombies():
	var zombies_to_return = active_zombies.duplicate()
	for zombie in zombies_to_return:
		return_zombie(zombie)
	print("[POOL] Toate entitatile returnate.  Disponibili: %d" % available_zombies.size())

func get_pool_stats() -> Dictionary:
	return {
		"available":  available_zombies.size(),
		"active": active_zombies.size(),
		"total": available_zombies.size() + active_zombies.size()
	}