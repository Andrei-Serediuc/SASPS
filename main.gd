extends Node

const ZombieScene = preload("res://zombie/zombie.tscn")

# parametri de test
@export_enum("Prototype", "Direct", "Factory", "Pool", "Flyweight") var spawn_method = "Prototype"
@export var zombie_count = 50
@export var spawn_radius = 20.0
@export_enum("Standard", "Mixed", "Fast", "Tank") var factory_zombie_type = "Standard"
@export var run_pool_reuse_test = false

var zombie_pool: Node

func _ready():
	# initializare pool
	if spawn_method == "Pool":
		var ZombiePoolScript = load("res://zombie/zombie_pool.gd")
		zombie_pool = ZombiePoolScript.new()
		zombie_pool.initial_pool_size = zombie_count
		add_child(zombie_pool)
		zombie_pool.initialize(self)
	
	await get_tree().create_timer(0.1).timeout
	
	match spawn_method:
		"Prototype":
			spawn_zombies_prototype()
		"Direct":
			spawn_zombies_direct()
		"Factory":
			spawn_zombies_factory()
		"Pool":
			spawn_zombies_pool()
			
			if run_pool_reuse_test:
				await get_tree().create_timer(2.0).timeout
				test_pool_reuse()
		"Flyweight":
			spawn_zombies_flyweight()

# Prototype
func spawn_zombies_prototype():
	print("[PROTOTYPE] Se genereaza %d zombii..." % zombie_count)
	var start_time = Time.get_ticks_msec()
	
	for i in range(zombie_count):
		var zombie_instance = ZombieScene.instantiate()
		add_child(zombie_instance)
		zombie_instance.global_position = get_random_spawn_position()
	
	var elapsed = Time.get_ticks_msec() - start_time
	print("[PROTOTYPE] Generare finalizata in %d ms" % elapsed)

# Direct
func spawn_zombies_direct():
	print("[DIRECT] Se genereaza %d zombii..." % zombie_count)
	var start_time = Time.get_ticks_msec()
	
	for i in range(zombie_count):
		var zombie_instance = create_zombie_from_code()
		add_child(zombie_instance)
		zombie_instance.global_position = get_random_spawn_position()
	
	var elapsed = Time.get_ticks_msec() - start_time
	print("[DIRECT] Generare finalizata in %d ms" % elapsed)

# Factory
func spawn_zombies_factory():
	print("[FACTORY] Se genereaza %d zombii (tip: %s)..." % [zombie_count, factory_zombie_type])
	var start_time = Time.get_ticks_msec()
	
	for i in range(zombie_count):
		var zombie_instance:  CharacterBody3D
		
		match factory_zombie_type:
			"Standard":
				zombie_instance = ZombieFactory.create_zombie(ZombieFactory.ZombieType.STANDARD)
			"Fast":
				zombie_instance = ZombieFactory.create_zombie(ZombieFactory.ZombieType.FAST)
			"Tank":
				zombie_instance = ZombieFactory.create_zombie(ZombieFactory.ZombieType.TANK)
			"Mixed":
				var random_type = randi() % 3
				zombie_instance = ZombieFactory.create_zombie(random_type)
		
		add_child(zombie_instance)
		zombie_instance.global_position = get_random_spawn_position()
	
	var elapsed = Time.get_ticks_msec() - start_time
	print("[FACTORY] Generare finalizata in %d ms" % elapsed)

# Pool
func spawn_zombies_pool():
	print("[POOL] Se activeaza %d zombii din pool..." % zombie_count)
	var start_time = Time.get_ticks_msec()
	
	for i in range(zombie_count):
		var zombie = zombie_pool.get_zombie()
		if zombie:
			zombie.global_position = get_random_spawn_position()
	
	var elapsed = Time.get_ticks_msec() - start_time
	var stats = zombie_pool.get_pool_stats()
	print("[POOL] Activare finalizata in %d ms" % elapsed)
	print("[POOL] Statistici:  Activi=%d, Disponibili=%d, Total=%d" % [stats.active, stats.available, stats.total])

# Flyweight
func spawn_zombies_flyweight():
	print("[FLYWEIGHT] Se genereaza %d zombii cu resurse partajate..." % zombie_count)
	
	#pre incarcare
	ZombieFlyweight.load_shared_resources()
	
	var start_time = Time. get_ticks_msec()
	
	for i in range(zombie_count):
		var zombie_instance = ZombieFlyweight.create_flyweight_zombie()
		if zombie_instance:
			add_child(zombie_instance)
			zombie_instance.global_position = get_random_spawn_position()
	
	var elapsed = Time.get_ticks_msec() - start_time
	print("[FLYWEIGHT] Generare finalizata in %d ms" % elapsed)

# test refolosire pool
func test_pool_reuse():
	if spawn_method != "Pool":
		return
	
	print("\n" + "=".repeat(50))
	print("    test refolosire")
	print("=".repeat(50))
	
	print("\n[TEST] Returnare zombii activi in pool")
	zombie_pool.return_all_zombies()
	var stats_initial = zombie_pool.get_pool_stats()
	print("[TEST] Pool finalizat:  Activi=%d, Disponibili=%d" % [stats_initial.active, stats_initial.available])
	
	print("\n[TEST] Faza 1: Activare 50 zombii")
	var start = Time.get_ticks_usec()
	var spawned_zombies = []
	for i in range(50):
		var zombie = zombie_pool.get_zombie()
		if zombie:
			zombie.global_position = get_random_spawn_position()
			spawned_zombies.append(zombie)
	var elapsed_spawn = Time.get_ticks_usec() - start
	print("[TEST] Activare completa in %d us (%.2f ms)" % [elapsed_spawn, elapsed_spawn / 1000.0])
	
	await get_tree().create_timer(1.5).timeout
	
	print("\n[TEST] Faza 2: Returnare %d zombii in pol" % spawned_zombies.size())
	start = Time.get_ticks_usec()
	for zombie in spawned_zombies: 
		zombie_pool.return_zombie(zombie)
	var elapsed_return = Time.get_ticks_usec() - start
	print("[TEST] Returnare completa in %d us (%.2f ms)" % [elapsed_return, elapsed_return / 1000.0])
	
	var stats = zombie_pool.get_pool_stats()
	print("[TEST] Pool stats: Activi=%d, Disponibili=%d" % [stats.active, stats.available])
	
	await get_tree().create_timer(1.5).timeout
	
	print("\n[TEST] Faza 3: reactivare 50 zombii")
	start = Time.get_ticks_usec()
	for i in range(50):
		var zombie = zombie_pool.get_zombie()
		if zombie:
			zombie.global_position = get_random_spawn_position()
	var elapsed_respawn = Time.get_ticks_usec() - start
	print("[TEST] reactivare completa in %d us (%.2f ms)" % [elapsed_respawn, elapsed_respawn / 1000.0])
	
	print("\n" + "=".repeat(50))
	print("    REZULTATE FINALE")
	print("=".repeat(50))
	print("Prima activare:    %.3f ms" % (elapsed_spawn / 1000.0))
	print("Returnare:        %.3f ms" % (elapsed_return / 1000.0))
	print("Re-activare:      %.3f ms" % (elapsed_respawn / 1000.0))
	
	var speedup:  float = 1.0
	if elapsed_respawn > 0:
		speedup = float(elapsed_spawn) / float(elapsed_respawn)
	
	print("\nreactivarea din pool e %.1f mai rapid" % speedup)
	print("=".repeat(50) + "\n")

func create_zombie_from_code() -> CharacterBody3D:
	var zombie = CharacterBody3D.new()
	zombie.set_script(load("res://zombie/zombie.gd"))
	
	var model_scene = load("res://zombie/zombie.glb")
	var model_instance = model_scene.instantiate()
	model_instance.name = "zombie"
	model_instance.rotation_degrees. y = 180
	zombie. add_child(model_instance)
	
	var collision_shape = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.5
	capsule.height = 2.0
	collision_shape.shape = capsule
	zombie.add_child(collision_shape)
	
	return zombie

func get_random_spawn_position() -> Vector3:
	var random_angle = randf_range(0, TAU)
	var random_distance = randf_range(0, spawn_radius)
	return Vector3(
		cos(random_angle) * random_distance,
		1.0,
		sin(random_angle) * random_distance
	)
