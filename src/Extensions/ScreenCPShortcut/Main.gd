extends Node

@onready var extension_api: Node  ## A variable for easy reference to the Api
var color_picker_button: Button
var was_native_picker_used := false

## This script acts as a setup for the extension
func _enter_tree() -> void:
	# NOTE: Use get_node_or_null("/root/ExtensionsApi") to access api.
	# NOTE: See https://www.oramainteractive.com/Pixelorama-Docs/extension_system/extension_api for
	# detailed documentation.
	extension_api = get_node_or_null("/root/ExtensionsApi")

	# |==== Your code goes here ====|
	var control_node: Control = extension_api.general.get_global().control
	if control_node:
		if control_node.main_ui:
			var color_picker_cotainer: Container = control_node.find_child("Color Picker")
			if color_picker_cotainer:
				if color_picker_cotainer.color_picker:
					var picker_margin_container := color_picker_cotainer.color_picker.get_child(0, true) as MarginContainer
					var picker_vbox_container := picker_margin_container.get_child(0, true) as VBoxContainer
					# The HBoxContainer of the screen color picker, the color preview rectangle and the
					# button that lets users change the picker shape. It is visible because
					# color_picker.sampler_visible is set to true.
					# We are hiding the color preview rectangle, adding the hex LineEdit, the
					# left/right color buttons and the color switch, default and average buttons.
					var sampler_cont := picker_vbox_container.get_child(1, true) as HBoxContainer
					color_picker_button = sampler_cont.get_child(1)
	# |=============================|


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed(&"draw_color_picker", true):
		was_native_picker_used = false

	if extension_api.tools.autoload().active_button != -1:
		was_native_picker_used = true

	if Input.is_action_just_released(&"draw_color_picker", true):
		if not was_native_picker_used:
			color_picker_button.pressed.emit()
		was_native_picker_used = false
