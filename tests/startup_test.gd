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
	if game == null:
		push_error("STARTUP_TEST_FAILED: Main scene failed to instantiate")
		quit(1)
		return
	root.add_child(game)
	await process_frame
	await process_frame
	if not game.has_node("screen_root"):
		push_error("STARTUP_TEST_FAILED: Startup did not create screen_root")
		quit(1)
		return
	var screen := game.get_node("screen_root")
	var buttons := screen.find_children("*", "Button", true, false)
	var has_continue := false
	for node in buttons:
		if node is Button and node.text == "ПРОДОЛЖИТЬ ИСТОРИЮ":
			has_continue = true
	if not has_continue:
		push_error("STARTUP_TEST_FAILED: Continue button is missing from home menu")
		quit(1)
		return
	print("STARTUP_TEST_OK: home menu and continue button are present")
	quit(0)
