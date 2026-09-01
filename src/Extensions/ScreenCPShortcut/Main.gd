extends Node

@onready var extension_api: Node  ## A variable for easy reference to the Api
var color_picker_button: Button
var picker_was_activated := false
var was_native_picker_used := false

## This script acts as a setup for the extension
func _enter_tree() -> void:
	# NOTE: Use get_node_or_null("/root/ExtensionsApi") to access api.
	# NOTE: See https://www.oramainteractive.com/Pixelorama-Docs/extension_system/extension_api for
	# detailed documentation.
	extension_api = get_node_or_null("/root/ExtensionsApi")
	# |==== Your code goes here ====|
	extension_api.tools.autoload().color_changed.connect(color_changed)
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


func _exit_tree() -> void:
	extension_api.tools.autoload().color_changed.disconnect(color_changed)


func color_changed(_color_info: Dictionary, _button: int):
	was_native_picker_used = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return
	if not extension_api.general.get_global().can_draw:
		return
	if get_viewport().gui_get_focus_owner() is LineEdit:
		return
	if get_tree().current_scene.is_writing_text:
		return
	var tool_activated: bool = extension_api.tools.autoload().active_multi_state_tools > 0
	if event.is_action_pressed(&"quick_colorpicker_tool", false, true) and not tool_activated:
		picker_was_activated = true
		was_native_picker_used = false
	if Input.is_action_just_released(&"quick_colorpicker_tool", true) and picker_was_activated:
		picker_was_activated = false
		if not was_native_picker_used:
			color_picker_button.pressed.emit()
		was_native_picker_used = false
