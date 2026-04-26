extends Node
class_name CustomerJourneyManager

## Manages the complete customer journey from package selection to destruction session

signal journey_stage_changed(new_stage: JourneyStage)
signal package_selected(package_tier: PackageTier)
signal session_started
signal session_ended
signal time_warning(seconds_remaining: int)

enum JourneyStage {
	WELCOME,
	PACKAGE_SELECTION,
	SAFETY_BRIEFING,
	GEAR_UP,
	TRANSITION_TO_ROOM,
	ACTIVE_SESSION,
	SESSION_COMPLETE
}

enum PackageTier {
	BRONZE,
	SILVER,
	GOLD
}

class PackageDetails:
	var tier: PackageTier
	var duration_minutes: int
	var item_count: int
	var available_tools: Array[String]
	var includes_skeet_shooting: bool
	
	func _init(p_tier: PackageTier, p_duration: int, p_items: int, p_tools: Array[String], p_skeet: bool):
		tier = p_tier
		duration_minutes = p_duration
		item_count = p_items
		available_tools = p_tools
		includes_skeet_shooting = p_skeet

# Package definitions
static var PACKAGES = {
	PackageTier.BRONZE: PackageDetails.new(
		PackageTier.BRONZE,
		15,
		25,
		["Baseball Bat", "Small Sledgehammer"],
		false
	),
	PackageTier.SILVER: PackageDetails.new(
		PackageTier.SILVER,
		30,
		50,
		["Baseball Bat", "Sledgehammer", "Axe", "Throwing Knives", "Shuriken"],
		false
	),
	PackageTier.GOLD: PackageDetails.new(
		PackageTier.GOLD,
		60,
		100,
		["All Tools", "All Throwing Weapons"],
		true
	)
}

var current_stage: JourneyStage = JourneyStage.WELCOME
var selected_package: PackageDetails
var session_time_remaining: float = 0.0
var items_destroyed: int = 0
var items_remaining: int = 0
var session_active: bool = false
var has_completed_briefing_before: bool = false

@onready var environment_manager = get_node_or_null("../EnvironmentManager")
@onready var safety_briefing_manager = get_node_or_null("../SafetyBriefingArea/SafetyBriefingManager")

func _ready():
	# Connect to safety briefing signals if available
	if safety_briefing_manager:
		safety_briefing_manager.briefing_completed.connect(_on_briefing_completed)
		safety_briefing_manager.briefing_skipped.connect(_on_briefing_skipped)

func _process(delta):
	if session_active and session_time_remaining > 0:
		session_time_remaining -= delta
		
		# Emit warnings at specific intervals
		if session_time_remaining <= 300 and int(session_time_remaining) % 60 == 0:  # Every minute in last 5 min
			time_warning.emit(int(session_time_remaining))
		elif session_time_remaining <= 60 and int(session_time_remaining) % 10 == 0:  # Every 10 sec in last minute
			time_warning.emit(int(session_time_remaining))
		
		# End session when time runs out
		if session_time_remaining <= 0:
			end_session()

func start_journey():
	"""Begin the customer journey"""
	change_stage(JourneyStage.WELCOME)
	print("Welcome to Destruction Room VR!")

func change_stage(new_stage: JourneyStage):
	"""Transition to a new journey stage"""
	current_stage = new_stage
	journey_stage_changed.emit(new_stage)
	
	match new_stage:
		JourneyStage.WELCOME:
			handle_welcome()
		JourneyStage.PACKAGE_SELECTION:
			handle_package_selection()
		JourneyStage.SAFETY_BRIEFING:
			handle_safety_briefing()
		JourneyStage.GEAR_UP:
			handle_gear_up()
		JourneyStage.TRANSITION_TO_ROOM:
			handle_transition()
		JourneyStage.ACTIVE_SESSION:
			handle_active_session()
		JourneyStage.SESSION_COMPLETE:
			handle_session_complete()

func handle_welcome():
	"""Welcome stage - show intro"""
	if environment_manager:
		environment_manager.change_zone(environment_manager.Zone.LOBBY)
	print("Welcome! Please select your package.")
	# Auto-advance to package selection after brief delay
	await get_tree().create_timer(2.0).timeout
	change_stage(JourneyStage.PACKAGE_SELECTION)

func handle_package_selection():
	"""Package selection stage"""
	# Package selection UI would be shown here
	print("Select your package: Bronze, Silver, or Gold")

func select_package(tier: PackageTier):
	"""Player selects a package"""
	selected_package = PACKAGES[tier]
	items_remaining = selected_package.item_count
	package_selected.emit(tier)
	
	print("Package selected: ", get_tier_name(tier))
	print("Duration: ", selected_package.duration_minutes, " minutes")
	print("Items: ", selected_package.item_count)
	print("Tools: ", selected_package.available_tools)
	
	# Move to safety briefing
	change_stage(JourneyStage.SAFETY_BRIEFING)

func handle_safety_briefing():
	"""Safety briefing stage"""
	if environment_manager:
		environment_manager.change_zone(environment_manager.Zone.SAFETY_BRIEFING)
	
	if safety_briefing_manager:
		if has_completed_briefing_before:
			# Offer to skip for returning users
			print("You've completed the briefing before. Press [SKIP] or wait...")
			# In full implementation, show skip button
		safety_briefing_manager.start_briefing()

func _on_briefing_completed():
	"""Called when safety briefing finishes"""
	has_completed_briefing_before = true
	change_stage(JourneyStage.GEAR_UP)

func _on_briefing_skipped():
	"""Called when user skips briefing"""
	change_stage(JourneyStage.GEAR_UP)

func handle_gear_up():
	"""Virtual gear-up stage"""
	print("Equipping virtual protective gear...")
	# Show visual confirmation of gear
	await get_tree().create_timer(2.0).timeout
	change_stage(JourneyStage.TRANSITION_TO_ROOM)

func handle_transition():
	"""Transition to destruction room"""
	print("Opening door to destruction room...")
	if environment_manager:
		environment_manager.change_zone(environment_manager.Zone.DESTRUCTION_BAY)
	await get_tree().create_timer(1.5).timeout
	change_stage(JourneyStage.ACTIVE_SESSION)

func handle_active_session():
	"""Active destruction session"""
	session_active = true
	session_time_remaining = selected_package.duration_minutes * 60.0
	session_started.emit()
	print("Session started! Time: ", selected_package.duration_minutes, " minutes")
	print("Destroy ", items_remaining, " items!")

func end_session():
	"""End the destruction session"""
	session_active = false
	change_stage(JourneyStage.SESSION_COMPLETE)
	session_ended.emit()

func handle_session_complete():
	"""Session complete - show stats"""
	print("Session complete!")
	print("Items destroyed: ", items_destroyed, " / ", selected_package.item_count)
	print("Time used: ", selected_package.duration_minutes, " minutes")
	# Show stats UI and option to extend or exit

func on_item_destroyed():
	"""Called when player destroys an item"""
	items_destroyed += 1
	items_remaining = max(0, selected_package.item_count - items_destroyed)
	
	if items_remaining == 0:
		print("All items destroyed! Session complete.")
		end_session()

func get_tier_name(tier: PackageTier) -> String:
	"""Get human-readable tier name"""
	match tier:
		PackageTier.BRONZE:
			return "Bronze"
		PackageTier.SILVER:
			return "Silver"
		PackageTier.GOLD:
			return "Gold"
		_:
			return "Unknown"

func get_time_remaining_formatted() -> String:
	"""Get formatted time remaining (MM:SS)"""
	var minutes = int(session_time_remaining) / 60
	var seconds = int(session_time_remaining) % 60
	return "%02d:%02d" % [minutes, seconds]

func get_progress_percentage() -> float:
	"""Get session progress (0.0 - 1.0)"""
	if selected_package:
		return float(items_destroyed) / float(selected_package.item_count)
	return 0.0
