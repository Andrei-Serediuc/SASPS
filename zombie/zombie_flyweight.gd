# zombie_flyweight.gd
class_name ZombieFlyweight
extends Node

# partajare scena zombie
static var shared_zombie_scene: PackedScene
static var shared_collision_shape: Shape3D

static var resources_loaded:  bool = false

# incarcare resurse
static func load_shared_resources():
	if resources_loaded:
		return
	
	var start_time = Time.get_ticks_msec()
	
	shared_zombie_scene = load("res://zombie/zombie.tscn")
	
	var temp_instance = shared_zombie_scene.instantiate()
	var collision_node = temp_instance.get_node_or_null("CollisionShape3D")
	if collision_node and collision_node. shape:
		shared_collision_shape = collision_node.shape
		print("[FLYWEIGHT] CollisionShape ")
	else:
		shared_collision_shape = CapsuleShape3D.new()
		shared_collision_shape.radius = 0.5
		shared_collision_shape.height = 2.0
		print("[FLYWEIGHT] CollisionShape creat manual")
	
	temp_instance. queue_free()
	
	resources_loaded = true
	var elapsed = Time.get_ticks_msec() - start_time
	print("[FLYWEIGHT] Resurse incarcate in %d ms" % elapsed)

static func create_flyweight_zombie() -> CharacterBody3D: 
	if not resources_loaded: 
		load_shared_resources()
	
	# instantiere din scena 
	var zombie = shared_zombie_scene.instantiate()
	
	# inlocuire collision cu cel partajat
	var collision_node = zombie. get_node_or_null("CollisionShape3D")
	if collision_node:
		collision_node.shape = shared_collision_shape
	
	return zombie
# info
static func get_memory_info() -> Dictionary:
	return {
		"resources_loaded": resources_loaded,
		"shared_scene": shared_zombie_scene != null,
		"shared_collision": shared_collision_shape != null,
		"note": "Godot shares mesh/textures automatically via ResourceLoader cache"
	}
