extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("STARTUP_TEST_FAILED: Main scene failed to load")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	for frame in range(10):
		await process_frame
	if game.get("screen_root") == null:
		push_error("STARTUP_TEST_FAILED: home screen root missing")
		quit(1)
		return
	var buttons := game.find_children("*", "Button", true, false)
	var has_continue := false
	for node in buttons:
		if node is Button and node.text == "ПРОДОЛЖИТЬ ИСТОРИЮ":
			has_continue = true
	if not has_continue:
		push_error("STARTUP_TEST_FAILED: continue button missing")
		quit(1)
		return
	game.call("_start_level")
	await process_frame
	if game.get("scene_image") == null or game.get("choices_box") == null:
		push_error("STARTUP_TEST_FAILED: level UI did not initialize")
		quit(1)
		return
	var choices: VBoxContainer = game.get("choices_box")
	if choices.get_child_count() != 3:
		push_error("STARTUP_TEST_FAILED: level must present exactly three choices")
		quit(1)
		return
	print("STARTUP_TEST_OK: menu, data-driven level and three choices are present")
	quit(0)
