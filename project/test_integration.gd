extends SceneTree

# Godot 侧集成测试：验证 addon 被加载、类已注册、原生方法可调用。

func _init() -> void:
	if not ClassDB.class_exists("ExampleClass"):
		printerr("ExampleClass is not registered; the addon was not loaded")
		quit(1)
		return

	var example = ClassDB.instantiate("ExampleClass")
	if example == null:
		printerr("ExampleClass could not be instantiated")
		quit(1)
		return

	example.print_type(example)
	print("ExampleClass integration test passed")
	quit(0)
