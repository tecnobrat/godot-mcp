extends SceneTree

var _autoload_settings: Dictionary = {}
var _placeholder := GDScript.new()


func _init() -> void:
	# Godot registers autoload identifiers between _init and _initialize.
	# Give it inert instances during that phase so game startup callbacks stay idle.
	_placeholder.source_code = "extends Node\n"
	if _placeholder.reload() != OK:
		return
	var stub_path := "res://.godot/mcp_diagnostics_%s.gd" % get_instance_id()
	_placeholder.take_over_path(stub_path)
	for property: Dictionary in ProjectSettings.get_property_list():
		var key := str(property["name"])
		if key.begins_with("autoload/"):
			var setting := str(ProjectSettings.get_setting(key))
			_autoload_settings[key] = setting
			ProjectSettings.set_setting(key, "*" + stub_path if setting.begins_with("*") else stub_path)


func _restore_autoload_settings() -> void:
	# The analyzer uses the original paths to resolve singleton member types.
	for key: String in _autoload_settings:
		ProjectSettings.set_setting(key, _autoload_settings[key])
