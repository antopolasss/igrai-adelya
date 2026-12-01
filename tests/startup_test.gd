extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene failed to load")
	var game := packed.instantiate()
	assert(game != null, "Main scene failed to instantiate")
	root.add_child(game)
	await process_frame
	await process_frame
	assert(game.has_node("screen_root"), "Startup did not create screen_root")
	var screen := game.get_node("screen_root")
	var buttons := screen.find_children("*", "Button", true, false)
	assert(buttons.size() >= 2, "Home menu did not create its buttons")
	var has_continue := false
	for button in buttons:
		if button is Button and button.text == "ПРОДОЛЖИТЬ ИСТОРИЮ":
			has_continue = true
	assert(has_continue, "Continue button is missing from home menu")
	print("STARTUP_TEST_OK: home menu and continue button are present")
	quit(0)
