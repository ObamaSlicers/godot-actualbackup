#class_name GrowthCycleComponent 
#extends Node
#
#
#@export var current_growth_state: DataTypes.GrowthStates = DataTypes.GrowthStates.Germination
#@export_range(1, 365) var days_until_harvest: int = 1
#
#signal crop_maturity
#signal crop_harvesting
#
#var is_watered: bool
#var starting_day: int
#var current_day: int
#
#func _ready() -> void:
	#DayAndNightCycleManager.time_tick_day.connect(on_time_tick_day)
	#
#func on_time_tick_day(day: int) -> void: 
	#if is_watered:
		#if starting_day == 0:
			#starting_day = day
			#
			#growth_states(starting_day, day)
			#harvest_state(starting_day, day)
			#
#func growth_states(starting_day: int, current_day: int):
	#if current_growth_state == DataTypes.GrowthStates.Maturity:
		#return
#
	#var num_states = 5
	#
	#var growth_days_passed = (current_day - starting_day) % num_states
	#var state_index = growth_days_passed % num_states + 1 
	#
	#current_growth_state = state_index
	#
	#var name = DataTypes.GrowthStates.keys()[current_growth_state]
	#print("Current growth state: ",name, "State index: ", state_index)
	#
	#if current_growth_state == DataTypes.GrowthStates.Maturity:
		#crop_maturity.emit()
		#
#func harvest_state(starting_day: int, current_day: int) -> void:
	#if current_growth_state == DataTypes.GrowthStates.Harvesting:
		#return
		#
	#var days_passed = (current_day - starting_day) % days_until_harvest
	#
	#if days_passed == days_until_harvest -1: 
		#current_growth_state = DataTypes.GrowthStates.Harvesting
		#crop_harvesting.emit()
		#
		#
		#
#func get_current_growth_state() -> DataTypes.GrowthStates:
	#return current_growth_state
	#
	#
	#
	#
	
class_name GrowthCycleComponent
extends Node

@export var current_growth_state: DataTypes.GrowthStates = DataTypes.GrowthStates.Germination
@export_range(1, 365) var days_until_harvest: int = 1

signal crop_maturity
signal crop_harvesting

var is_watered: bool = false
var is_growing: bool = false
var is_finished: bool = false

var starting_day: int
var last_growth_hour: int = -1
var growth_index: int = 1 # Germination (Seed skipped)

var growth_order: Array[DataTypes.GrowthStates] = [
	DataTypes.GrowthStates.Seed,
	DataTypes.GrowthStates.Germination,
	DataTypes.GrowthStates.Vegetative,
	DataTypes.GrowthStates.Reproduction,
	DataTypes.GrowthStates.Maturity,
	DataTypes.GrowthStates.Harvesting
]

func _ready() -> void:
	DayAndNightCycleManager.time_tick.connect(on_time_tick)
	DayAndNightCycleManager.time_tick_day.connect(on_time_tick_day)

func on_time_tick_day(day: int) -> void:
	if !is_watered or is_growing or is_finished:
		return

	starting_day = day
	is_growing = true
	growth_index = 1
	current_growth_state = growth_order[growth_index]
	last_growth_hour = -1

func on_time_tick(day: int, hour: int, minute: int) -> void:
	if !is_growing or is_finished:
		return

	# Only update on full hours
	if minute != 0:
		return

	if last_growth_hour == -1:
		last_growth_hour = hour
		return

	var hours_passed := (hour - last_growth_hour + 24) % 24

	if hours_passed >= 2:
		last_growth_hour = hour
		advance_growth_state()

func advance_growth_state() -> void:
	if growth_index >= growth_order.size() - 1:
		return

	growth_index += 1
	current_growth_state = growth_order[growth_index]

	print("Growth state:", DataTypes.GrowthStates.keys()[current_growth_state])

	if current_growth_state == DataTypes.GrowthStates.Maturity:
		crop_maturity.emit()

	if current_growth_state == DataTypes.GrowthStates.Harvesting:
		crop_harvesting.emit()
		is_finished = true
		is_growing = false

func get_current_growth_state() -> DataTypes.GrowthStates:
	return current_growth_state
