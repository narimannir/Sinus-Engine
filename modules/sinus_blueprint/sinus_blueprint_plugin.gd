@tool
extends EditorPlugin

const DockScript = preload("res://addons/sinus_blueprint/sinus_blueprint_dock.gd")
var dock: Control

func _enter_tree() -> void:
    dock = DockScript.new()
    dock.name = "Sinus Blueprint"
    add_control_to_bottom_panel(dock, "Sinus Blueprint")

func _exit_tree() -> void:
    if is_instance_valid(dock):
        remove_control_from_bottom_panel(dock)
        dock.queue_free()
