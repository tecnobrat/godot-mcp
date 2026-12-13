#!/usr/bin/env -S godot --headless --script
extends "diagnostic_scene_tree.gd"


func _initialize() -> void:
	_restore_autoload_settings()
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Expected a report identifier and GDScript resource paths after --")
		quit(1)
		return

	for index in range(1, args.size()):
		var marker := "%s %d" % [args[0], index - 1]
		printerr(marker, " BEGIN")
		var script := ResourceLoader.load(args[index], "GDScript", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as GDScript
		if script == null:
			printerr(marker, " END unloaded")
			break
		elif script.can_instantiate() or _is_compiled_abstract(script):
			printerr(marker, " END valid")
		else:
			printerr(marker, " END invalid")
			break
	quit()


# Godot 4.8 reports abstract scripts as not instantiable even when they compile.
# is_abstract() stays false for a script that failed to compile, and it does not exist before 4.5.
func _is_compiled_abstract(script: GDScript) -> bool:
	return script.has_method("is_abstract") and script.call("is_abstract") == true
