extends Control

const LEVEL_CONFIG_PATH := "res://data/levels.json"
const SAVE_PATH := "user://igrai_adelya_save.cfg"
const BG := Color("#101820")
const PANEL := Color("#202d36")
const GOLD := Color("#f2bd69")
const CREAM := Color("#fff3df")
const MUTED := Color("#c4cbd0")

var level_data: Dictionary = {}
var steps: Array = []
var step_index := 0
var warmth := 42
var actions_taken := 0
var is_failed := false
var is_won := false
var best_stars := 0
var completed_count := 0

var screen_root: Control
var scene_image: TextureRect
var heat_bar: ProgressBar
var heat_value: Label
var action_counter: Label
var situation_label: Label
var feedback_label: Label
var choices_box: VBoxContainer
var image_caption: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_progress()
	_show_home()

func _load_level_config() -> bool:
	if not FileAccess.file_exists(LEVEL_CONFIG_PATH):
		push_error("Missing level config: " + LEVEL_CONFIG_PATH)
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(LEVEL_CONFIG_PATH))
	if not parsed is Dictionary or not parsed.has("levels") or parsed.levels.is_empty():
		push_error("Invalid levels.json")
		return false
	level_data = parsed.levels[0]
	steps = level_data.get("steps", [])
	return steps.size() > 0

func _clear_screen() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _new_root() -> VBoxContainer:
	_clear_screen()
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	screen_root = Control.new()
	screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(screen_root)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	screen_root.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(margin)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	return root

func _show_home() -> void:
	var root := _new_root()
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 95
	root.add_child(spacer)
	var title := Label.new()
	title.text = "ИГРАЙ АДЕЛЯ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", CREAM)
	root.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "ИСТОРИЯ ТВОИХ РЕШЕНИЙ"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", GOLD)
	root.add_child(subtitle)
	var gap := Control.new()
	gap.custom_minimum_size.y = 80
	root.add_child(gap)
	_add_button(root, "ПРОДОЛЖИТЬ ИСТОРИЮ", _start_level, true)
	_add_button(root, "ВЫБРАТЬ УРОВЕНЬ", _start_level)
	var progress := Label.new()
	progress.text = "ПРОЙДЕНО: %d    ЛУЧШИЙ РЕЗУЛЬТАТ: %s" % [completed_count, _stars(best_stars)]
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress.add_theme_color_override("font_color", MUTED)
	progress.add_theme_font_size_override("font_size", 12)
	root.add_child(progress)

func _start_level() -> void:
	if not _load_level_config():
		return
	step_index = 0
	warmth = int(level_data.get("starting_warmth", 42))
	actions_taken = 0
	is_failed = false
	is_won = false
	_show_game()

func _show_game() -> void:
	var root := _new_root()
	var top := HBoxContainer.new()
	root.add_child(top)
	var chapter := Label.new()
	chapter.text = "ГЛАВА 1  •  ПОСЛЕДНИЙ ТЁПЛЫЙ ДОМ"
	chapter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chapter.add_theme_color_override("font_color", GOLD)
	chapter.add_theme_font_size_override("font_size", 11)
	top.add_child(chapter)
	action_counter = Label.new()
	action_counter.add_theme_color_override("font_color", MUTED)
	action_counter.add_theme_font_size_override("font_size", 11)
	top.add_child(action_counter)

	var heat_row := HBoxContainer.new()
	root.add_child(heat_row)
	var heat_title := Label.new()
	heat_title.text = "ТЕПЛО В ДОМЕ"
	heat_title.add_theme_color_override("font_color", CREAM)
	heat_title.add_theme_font_size_override("font_size", 13)
	heat_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heat_row.add_child(heat_title)
	heat_value = Label.new()
	heat_value.add_theme_color_override("font_color", GOLD)
	heat_value.add_theme_font_size_override("font_size", 16)
	heat_row.add_child(heat_value)
	heat_bar = ProgressBar.new()
	heat_bar.max_value = 100
	heat_bar.show_percentage = false
	heat_bar.custom_minimum_size.y = 14
	heat_bar.add_theme_stylebox_override("background", _bar_style(Color("#35414a")))
	heat_bar.add_theme_stylebox_override("fill", _bar_style(GOLD))
	root.add_child(heat_bar)

	var image_frame := PanelContainer.new()
	image_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image_frame.custom_minimum_size = Vector2(0, 440)
	image_frame.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(image_frame)
	var image_stack := Control.new()
	image_stack.custom_minimum_size = Vector2(0, 430)
	image_frame.add_child(image_stack)
	scene_image = TextureRect.new()
	scene_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scene_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image_stack.add_child(scene_image)
	image_caption = Label.new()
	image_caption.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	image_caption.offset_top = -34
	image_caption.offset_bottom = -8
	image_caption.offset_left = 12
	image_caption.offset_right = -12
	image_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	image_caption.add_theme_color_override("font_color", CREAM)
	image_caption.add_theme_font_size_override("font_size", 11)
	image_stack.add_child(image_caption)

	# Snow is a particle overlay, not a hand-drawn scene.
	var snow := CPUParticles2D.new()
	snow.name = "SnowOverlay"
	snow.position = Vector2(350, 205)
	snow.amount = 42
	snow.lifetime = 5.5
	snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2(320, 190)
	snow.direction = Vector2(-0.12, 1.0)
	snow.spread = 18.0
	snow.gravity = Vector2(8, 34)
	snow.initial_velocity_min = 18.0
	snow.initial_velocity_max = 42.0
	snow.scale_amount_min = 1.2
	snow.scale_amount_max = 2.6
	snow.color = Color(0.92, 0.97, 1.0, 0.78)
	# CPUParticles2D renders its particles from a texture, not a Mesh.
	# A tiny soft alpha sprite keeps the snow overlay lightweight.
	var snow_image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	for y in range(8):
		for x in range(8):
			var distance := Vector2(x - 3.5, y - 3.5).length()
			var alpha := clampf(1.0 - distance / 4.0, 0.0, 1.0)
			snow_image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	snow.texture = ImageTexture.create_from_image(snow_image)
	image_stack.add_child(snow)

	situation_label = Label.new()
	situation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	situation_label.add_theme_color_override("font_color", CREAM)
	situation_label.add_theme_font_size_override("font_size", 18)
	root.add_child(situation_label)
	feedback_label = Label.new()
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.custom_minimum_size.y = 40
	feedback_label.add_theme_color_override("font_color", MUTED)
	feedback_label.add_theme_font_size_override("font_size", 13)
	root.add_child(feedback_label)
	var prompt := Label.new()
	prompt.text = "ЧТО БУДЕШЬ ДЕЛАТЬ?"
	prompt.add_theme_color_override("font_color", GOLD)
	prompt.add_theme_font_size_override("font_size", 12)
	root.add_child(prompt)
	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 8)
	root.add_child(choices_box)
	_refresh_step()

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(8)
	return style

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(18)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _refresh_step() -> void:
	var step: Dictionary = steps[step_index]
	var image_path: String = str(step.get("image", ""))
	_show_state_image(image_path)
	situation_label.text = str(step.get("situation", ""))
	feedback_label.text = str(step.get("hint", ""))
	heat_value.text = "%d%%" % warmth
	heat_bar.value = warmth
	action_counter.text = "ДЕЙСТВИЙ  %d / %d" % [actions_taken, steps.size()]
	for child in choices_box.get_children():
		child.queue_free()
	var options: Array = step.get("options", [])
	for i in range(options.size()):
		var option_text := str(options[i])
		_add_button(choices_box, option_text, _choose.bind(i), i == int(step.get("correct_option", -1)))

func _show_state_image(path: String) -> void:
	if path.is_empty():
		scene_image.texture = null
		image_caption.text = "ИЗОБРАЖЕНИЕ СОСТОЯНИЯ НЕ УКАЗАНО"
		return
	var texture := load(path) as Texture2D
	scene_image.texture = texture
	image_caption.text = path.get_file().get_basename().replace("_", " ").to_upper() if texture else "ФАЙЛ ИЗОБРАЖЕНИЯ НЕ НАЙДЕН: " + path

func _choose(option_index: int) -> void:
	if is_failed or is_won or step_index >= steps.size():
		return
	var step: Dictionary = steps[step_index]
	actions_taken += 1
	if option_index != int(step.get("correct_option", -1)):
		warmth = clampi(warmth + int(step.get("warmth_error", -25)), 0, 100)
		is_failed = true
		_show_outcome(false, str(step.get("error_reaction", "Неверный выбор. Дом теряет тепло.")), str(step.get("error_image", "res://public/images/levels/level1/state_fail.jpg")))
		return
	warmth = clampi(warmth + int(step.get("warmth_success", 20)), 0, 100)
	feedback_label.text = str(step.get("success_reaction", "Верное решение."))
	step_index += 1
	if step_index >= steps.size():
		var threshold := int(level_data.get("win_threshold", 70))
		if warmth >= threshold:
			is_won = true
			completed_count += 1
			var stars := 3 if warmth >= 90 else 2
			best_stars = max(best_stars, stars)
			_save_progress()
			_show_outcome(true, str(level_data.get("win_text", "Вы пережили эту ночь.")), str(level_data.get("win_image", "res://public/images/levels/level1/state_win.jpg")))
		else:
			is_failed = true
			_show_outcome(false, "Тепла оказалось недостаточно. Попробуй другой порядок решений.", str(level_data.get("fail_image", "res://public/images/levels/level1/state_fail.jpg")))
	else:
		_refresh_step()
		feedback_label.text = str(step.get("success_reaction", "Верное решение."))

func _show_outcome(won: bool, message: String, image_path: String) -> void:
	_show_state_image(image_path)
	situation_label.text = "НОЧЬ СПАСЕНА" if won else "ДОМ ОСТЫВАЕТ"
	feedback_label.text = message + "\nТепло в доме: %d%%" % warmth
	for child in choices_box.get_children():
		child.queue_free()
	if won:
		_add_button(choices_box, "СЛЕДУЮЩИЙ УРОВЕНЬ", _start_level, true)
	else:
		_add_button(choices_box, "ПОПРОБОВАТЬ СНОВА", _start_level, true)
	_add_button(choices_box, "В МЕНЮ", _show_home)

func _add_button(parent: VBoxContainer, caption: String, callback: Callable, primary := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", CREAM)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#9b6939") if primary else Color("#354955")
	style.set_corner_radius_all(15)
	style.content_margin_left = 12
	style.content_margin_right = 12
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color("#b47b43")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	parent.add_child(button)

func _stars(count: int) -> String:
	return "★".repeat(count) + "☆".repeat(3 - count)

func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best_stars", best_stars)
	cfg.set_value("progress", "completed_count", completed_count)
	cfg.save(SAVE_PATH)

func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best_stars = int(cfg.get_value("progress", "best_stars", 0))
		completed_count = int(cfg.get_value("progress", "completed_count", 0))
