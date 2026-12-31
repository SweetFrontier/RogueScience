extends baseTrigger
class_name invisibleBlock

# Exported variable for controlling the opacity when the block is invisible.
@export var translucent_opacity = 0.3
@export var body : StaticBody2D
@export var implodeable_polygon: explodeablePolygon
@export var sound_child : AudioStreamPlayer2D

func _ready():
	super._ready()
	reset()

# Override the baseTrigger's react method to toggle visibility and collision.
func react():
	super.react()
	if !activated:
		activated = true
		# Implode the Block
		implodeable_polygon.implode()
		# Enable collision.
		body.enable()
		#play the boom sound
		sound_child.play()

func reset(state : int = 0):
	super.reset(state)
	
	var shouldReset : bool = true
	
	# failsafe for boss state (activated)
	if (state >= activeState+activeLength):
		react()
		return
	
	# boss state (dont show yet)
	if (state < activeState):
		hide()
		body.disable()
		return
	
	show()
	
	implodeable_polygon.reset()
	# Make the block translucent
	implodeable_polygon.color.a = translucent_opacity
	# Make sure there will be no collisions
	body.disable()
	if startActivated:
		react()
		if show_button:
			button_fade_timer = 0
			TriggerKeySprite.modulate.a = 0

func phase_start(state : int):
	super.phase_start(state)
	if (state >= activeState and state < activeState+activeLength):
		reset(state)

func phase_end(state : int):
	if (state >= activeState and state < activeState+activeLength):
		if (!activated and state+1 >= activeState+activeLength):
			if (optional):
				hide()
				body.disable()
				activated = true
			else:
				TriggerKeySprite.hide()
				react()

func destroy():
	activated = true
	implodeable_polygon.reset()
	# Make the block translucent
	implodeable_polygon.color.a = translucent_opacity
	body.disable()
	button_fade_timer = 0
	if show_button:
		TriggerKeySprite.modulate.a = 0
