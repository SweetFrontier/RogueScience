@tool
extends Node2D



@export var currentState : int = 0
var actualState : int = 0
@export var resetSafetyTick : bool = false
@export var testBlock : Node2D
@export var bossAnimator : AnimationPlayer
@export var root : Node2D

@export_category("Editor Colors")
@export var latentColor = Color(0.5, 1, 1, 0.35)
@export var fulfilledColor = Color(1, 0.5, 0.5, 0.35)

var triggerBlocks : Array[Node]
var movingObjects : Array[Node]
var stateTriggers : Array[Node]


func _add_inspector_buttons() -> Array:
	var buttons = []
	buttons.push_back({
		"name": "Reset to State",
		"icon": preload("res://icon144x144.png"),
		"pressed": _reset_to_state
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
		
		# reset all triggerBlocks and movingObjects
		for block in triggerBlocks:
			reset_trigger(block, actualState)
		for object in movingObjects:
			reset_trigger(object, actualState)
		for trig in stateTriggers:
			if (trig.state_number == actualState+1):
				trig.find_children("*", "AnimationPlayer")[0].play("RESET")
			else:
				trig.find_children("*", "AnimationPlayer")[0].play("activated")
		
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




func get_all_triggers():
	var index = 0
	triggerBlocks = root.find_children("*", "baseTrigger")
	movingObjects = root.find_children("*", "movingObject")
	stateTriggers = root.find_children("*", "bossStateTrigger")
	print("TRIGGER BLOCKS: ", triggerBlocks)
	print("MOVING OBJECTS: ", movingObjects)
	print("STATE TRIGGERS: ", stateTriggers)

func reset_trigger(trigger : Node2D, state : int):
	# clamp and grab state
	var active = (state >= trigger.activeState)
	var activated = (trigger.activeState+trigger.activeLength <= state)

	# set to saved state
	if (trigger is baseTrigger):
		trigger.startActivated = activated
		trigger.show_button = active
	elif (trigger is movingObject):
		trigger.currentlyEnabled = active
		# GET NEAREST POSITION STATE
		if (trigger.bossStates.size() > 0):
			var validStateIndex = 0
			var bestStateNum = trigger.bossStates[0].state_number
			for i in range(trigger.bossStates.size()):
				var currStateNum = trigger.bossStates[i].state_number
				if (currStateNum == state):
					validStateIndex = i
					break
				if (abs(currStateNum-state) < abs(bestStateNum-state)):
					validStateIndex = i
					bestStateNum = currStateNum
			trigger.position = trigger.bossStates[validStateIndex].position
	
	trigger.modulate = Color(1, 1, 1, 1)
	
	if (!active):
		trigger.modulate = latentColor
	if (activated):
		trigger.modulate = fulfilledColor

func labelState():
	$Label.text = "BOSS STATE: "+str(currentState)
	actualState = currentState
