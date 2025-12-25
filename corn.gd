#extends Node2D
#
#var corn_harvest_scene = preload("res://corn.tscn")
#
#@onready var sprite_2d: Sprite2D = $Sprite2D
#@onready var watering_particles: GPUParticles2D = $WateringParticles
#@onready var flowering_particles: GPUParticles2D = $FloweringParticles
#@onready var growth_cycle_component: GrowthCycleComponent = $GrowthCycleComponent
#@onready var hurt_component: HurtComponent = $HurtComponent
#
#
#var growth_state: DataTypes.GrowthStates = DataTypes.GrowthStates.Seed
#
#
#func _ready() -> void:
	#watering_particles.emitting = false
	#flowering_particles.emitting = false 
	#
	#hurt_component.hurt.connect(on_hurt)
	#growth_cycle_component.crop_maturity.connect(on_crop_maturity)
	#growth_cycle_component.crop_harvesting.connect(on_crop_harvesting)
#
	#
#func _process(delta: float) -> void:
	#growth_state = growth_cycle_component.get_current_growth_state()
	#sprite_2d.frame = growth_state
	#
	#if growth_state == DataTypes.GrowthStates.Maturity:
		#flowering_particles.emitting = true
	#
	#
#func on_hurt(hit_damage: int) -> void:
	#if !growth_cycle_component.is_watered:
		#watering_particles.emitting = true
		#await get_tree().create_timer(5.0).timeout
		#watering_particles.emitting = false
		#growth_cycle_component.is_watered = true 
#
#func on_crop_maturity() -> void: 
	#flowering_particles.emitting = true
	#
#
#func on_crop_harvesting() -> void:
	#var corn_harvest_instance = corn_harvest_scene.instantiate() as Node2D
	#corn_harvest_instance.global_position = global_position
	#get_parent().add_child(corn_harvest_instance)
	#queue_free()


extends Node2D

# ✅ FIXED: preload SCENE, not script
var final_corn_scene = preload("res://corn_harvesting.tscn")

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var watering_particles: GPUParticles2D = $WateringParticles
@onready var flowering_particles: GPUParticles2D = $FloweringParticles
@onready var growth_cycle: GrowthCycleComponent = $GrowthCycleComponent
@onready var hurt_component: HurtComponent = $HurtComponent

func _ready() -> void:
	watering_particles.emitting = false
	flowering_particles.emitting = false

	hurt_component.hurt.connect(_on_hurt)
	growth_cycle.crop_maturity.connect(_on_crop_maturity)
	growth_cycle.crop_harvesting.connect(_on_crop_harvesting)

func _process(delta: float) -> void:
	sprite_2d.frame = growth_cycle.get_current_growth_state()

func _on_hurt(damage: int) -> void:
	if growth_cycle.is_watered:
		return

	watering_particles.emitting = true
	await get_tree().create_timer(2.0).timeout
	watering_particles.emitting = false
	growth_cycle.is_watered = true

func _on_crop_maturity() -> void:
	flowering_particles.emitting = true

func _on_crop_harvesting() -> void:
	# ✅ FIXED instantiation
	var corn_harvest_instance = final_corn_scene.instantiate() as Node2D
	corn_harvest_instance.global_position = global_position
	get_parent().add_child(corn_harvest_instance)

	queue_free()

func _spawn_final_corn() -> void:
	var final_corn := final_corn_scene.instantiate() as Node2D
	final_corn.global_position = global_position
	get_parent().add_child(final_corn)
