@tool
extends Node2D



@export var currentState : int = 0
var actualState : int = 0
@export var resetSafetyTick : bool = false
@export var applySafetyTick : bool = false
@export var testBlock : Node2D
@export var bossAnimator : AnimationPlayer
@export var root : Node2D

@export_category("Editor Colors")
@export var latentColor = Color(0.5, 1, 1, 0.35)
@export var fulfilledColor = Color(1, 0.5, 0.5, 0.35)

var triggerBlocks : Array[Node]
var movingObjects : Array[Node]


func _add_inspector_buttons() -> Array:
	var buttons = []
	buttons.push_back({
		"name": "Reset to State",
		"icon": preload("res://icon144x144.png"),
		"pressed": _reset_to_state
	})
	buttons.push_back({
		"name": "Apply State Status",
		"pressed": _apply_state
	})
	return buttons


func _reset_to_state() -> void:
	# clamp the state
	if (actualState < 0): actualState = 0
	
	get_all_triggers()
	if (resetSafetyTick):
		# set the label
		labelState()
		resetSafetyTick = false
		applySafetyTick = false
		
		# reset all triggerBlocks and movingObjects
		for block in triggerBlocks:
			reset_trigger(block, actualState)
		for object in movingObjects:
			reset_trigger(object, actualState)
		
		# set as animation for falling blocks
		var anim = str(actualState)+"-"+str(actualState+1)
		if (bossAnimator.has_animation(anim)):
			bossAnimator.play(anim, -1, -1.0, false)
		else:
			anim = str(actualState-1)+"-"+str(actualState)
			bossAnimator.play(anim, -1, 1.0, true)
		
		print("SUCESSFULLY RESET TO STATE ", actualState)
	else:
		currentState = actualState


func _apply_state() -> void:
	# clamp the state
	if (currentState < 0): currentState = 0
	
	# verify safety
	if (!applySafetyTick):
		print("ERROR - Safety Checkbox Not Checked")
		currentState = actualState
		return
	
	# set the label
	labelState()
	
	resetSafetyTick = false
	applySafetyTick = false
	
	# TODO: edit the movingObject but do that later
	for index in triggerBlocks.size():
		editBossState(triggerBlocks[index])
	for object in movingObjects:
		editBossState(object)
	# reset all blocks to current state
	_reset_to_state()


func get_all_triggers():
	var index = 0
	triggerBlocks = root.find_children("*", "baseTrigger")
	movingObjects = root.find_children("*", "movingObject")
	print("TRIGGER BLOCKS: ", triggerBlocks)
	print("MOVING OBJECTS: ", movingObjects)



# BOSS STATE GETTERS
func editBossState(block : Node2D):
	# verify exists, if not return new index
	if (actualState < 0):
		actualState = 0
	
	# REMOVED - didnt make sense - copy the boss states
	#var bossStates = block.get("bossStates").duplicate(true)
	
	# create empty dummy states if not long enough
	while actualState > block.bossStates.size():
		var newState : BossState = createState(block, block.bossStates.size()-1)
		block.bossStates.push_back(newState)
	# create new
	if (actualState == block.bossStates.size()):
		block.bossStates.push_back(null)
	
	block.bossStates[currentState] = createState(block, actualState)

	# REMOVED - didnt make sense - set as property for block
	#block.set("bossStates", bossStates)

func createState(node : Node2D, state : int) -> BossState:
	var newState = BossState.new()
	if (node is baseTrigger):
		newState.state_number = state
		newState.position = node.position
		newState.active = node.show_button
		newState.activated = node.startActivated
	elif (node is movingObject):
		newState.state_number = state
		newState.position = node.position
		newState.active = node.currentlyEnabled
	return newState


func reset_trigger(trigger : Node2D, state : int):
	# clamp and grab state
	state = clamp(state, 0, trigger.bossStates.size()-1)
	var currState = trigger.bossStates[state]

	# set to saved state
	if (trigger is baseTrigger):
		trigger.startActivated = currState.activated
		trigger.position = currState.position
		trigger.show_button = currState.active
	elif (trigger is movingObject):
		trigger.position = currState.position
		trigger.currentlyEnabled = currState.active
	
	
	trigger.modulate = Color(1, 1, 1, 1)
	
	if (!currState.active):
		trigger.modulate = latentColor
	if (currState.activated):
		trigger.modulate = fulfilledColor

func labelState():
	$Label.text = "BOSS STATE: "+str(currentState)
	actualState = currentState
