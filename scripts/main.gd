extends Control

const BG := Color("#10191c")
const PANEL := Color("#1c292c")
const PANEL_LIGHT := Color("#293a3d")
const GOLD := Color("#e6bd79")
const CREAM := Color("#f4ead8")
const MUTED := Color("#b8c1bc")
const SAVE_PATH := "user://igrai_adelya_save.cfg"

var window_fixed := false
var stove_lit := false
var tea_ready := false
var finished := false
var warmth := 42
var turns := 0
var action_order: Array[String] = []
var best_stars := 0
var completed_count := 0
var result_stars := 0
var result_text := ""

var story_label: Label
var status_label: Label
var warmth_label: Label
var warmth_bar: ProgressBar
var choices_box: VBoxContainer
var illustration: Control

func _ready() -> void:
	_load_progress()
	_build_ui()
	_refresh()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 22)
	scroll.add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var chapter := Label.new()
	chapter.text = "ГЛАВА 1  •  ПОСЛЕДНИЙ ТЁПЛЫЙ ДОМ"
	chapter.add_theme_font_size_override("font_size", 13)
	chapter.add_theme_color_override("font_color", GOLD)
	root.add_child(chapter)

	var title := Label.new()
	title.text = "Холодная ночь"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", CREAM)
	root.add_child(title)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	root.add_child(stats)
	var level_tag := _tag("УРОВЕНЬ 1 / 5")
	stats.add_child(level_tag)
	var stars_tag := _tag("ЛУЧШИЙ РЕЗУЛЬТАТ: " + _stars_string(best_stars))
	stats.add_child(stars_tag)

	var art_panel := PanelContainer.new()
	var art_style := StyleBoxFlat.new()
	art_style.bg_color = PANEL
	art_style.set_corner_radius_all(18)
	art_style.content_margin_left = 8
	art_style.content_margin_right = 8
	art_style.content_margin_top = 8
	art_style.content_margin_bottom = 8
	art_panel.add_theme_stylebox_override("panel", art_style)
	art_panel.custom_minimum_size = Vector2(0, 310)
	root.add_child(art_panel)

	illustration = Control.new()
	illustration.set_script(load("res://scripts/winter_scene.gd"))
	illustration.custom_minimum_size = Vector2(0, 294)
	art_panel.add_child(illustration)

	var warmth_row := HBoxContainer.new()
	root.add_child(warmth_row)
	warmth_label = Label.new()
	warmth_label.text = "ТЕПЛО В ДОМЕ  •  42%"
	warmth_label.add_theme_font_size_override("font_size", 12)
	warmth_label.add_theme_color_override("font_color", GOLD)
	warmth_row.add_child(warmth_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warmth_row.add_child(spacer)
	var turns_label := Label.new()
	turns_label.name = "TurnsLabel"
	turns_label.text = "ДЕЙСТВИЙ: 0 / 3"
	turns_label.add_theme_font_size_override("font_size", 12)
	turns_label.add_theme_color_override("font_color", MUTED)
	warmth_row.add_child(turns_label)

	warmth_bar = ProgressBar.new()
	warmth_bar.custom_minimum_size = Vector2(0, 12)
	warmth_bar.max_value = 100
	warmth_bar.show_percentage = false
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("#293638")
	bar_bg.set_corner_radius_all(6)
	warmth_bar.add_theme_stylebox_override("background", bar_bg)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = GOLD
	bar_fill.set_corner_radius_all(6)
	warmth_bar.add_theme_stylebox_override("fill", bar_fill)
	root.add_child(warmth_bar)

	story_label = Label.new()
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.add_theme_font_size_override("font_size", 18)
	story_label.add_theme_color_override("font_color", CREAM)
	root.add_child(story_label)

	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", MUTED)
	root.add_child(status_label)

	var prompt := Label.new()
	prompt.text = "ВЫБЕРИ СЛЕДУЮЩЕЕ ДЕЙСТВИЕ"
	prompt.add_theme_color_override("font_color", GOLD)
	prompt.add_theme_font_size_override("font_size", 12)
	root.add_child(prompt)

	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 8)
	root.add_child(choices_box)

	var footer := Label.new()
	footer.text = "ИГРАЙ АДЕЛЯ  •  ТВОИ РЕШЕНИЯ МЕНЯЮТ ИСТОРИЮ"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", MUTED)
	root.add_child(footer)

func _tag(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", MUTED)
	return label

func _refresh() -> void:
	story_label.text = _story_text()
	status_label.text = result_text if finished else _status_text()
	warmth_label.text = "ТЕПЛО В ДОМЕ  •  " + str(warmth) + "%"
	warmth_bar.value = warmth
	var turns_label := find_child("TurnsLabel", true, false) as Label
	if turns_label:
		turns_label.text = "ДЕЙСТВИЙ: " + str(turns) + " / 3"
	illustration.set("window_fixed", window_fixed)
	illustration.set("stove_lit", stove_lit)
	illustration.set("tea_ready", tea_ready)
	illustration.queue_redraw()

	for child in choices_box.get_children():
		child.queue_free()
	if finished:
		_add_choice("ПРОЙТИ ЕЩЁ РАЗ", _restart)
		return
	if not window_fixed:
		_add_choice("Заколотить разбитое окно", _fix_window)
	if not stove_lit:
		_add_choice("Растопить печь", _light_stove)
	if not tea_ready:
		_add_choice("Приготовить горячий чай", _make_tea)

func _story_text() -> String:
	if finished:
		if result_stars == 3:
			return "Метель осталась за окном. Печь согрела комнату, а горячий чай вернул маме и дочке силы. Эта ночь закончилась хорошо."
		if result_stars == 2:
			return "Семья пережила ночь, но несколько поспешных решений стоили дому тепла. Утром можно будет всё исправить."
		return "Ночь выдалась тяжёлой. Мама и дочка дождались рассвета, но дом едва удалось сохранить. Попробуй другой порядок действий."
	if not window_fixed and stove_lit:
		return "Печь разгорается, но ледяной ветер всё ещё врывается через разбитое окно. Тепло уходит слишком быстро."
	if window_fixed and not stove_lit:
		return "Сквозняк остановлен. Теперь можно спокойно растопить печь и согреть комнату."
	if tea_ready and not stove_lit:
		return "Чай уже на столе, но без огня в печи он быстро остывает. Девочка кутается в плед."
	if window_fixed and stove_lit:
		return "Окно закрыто, печь горит. В комнате постепенно становится тепло. Осталось приготовить чай."
	return "Мама обнимает дочку. В комнате холодно: окно разбито, печь погасла. На столе пустой чайник. За окном усиливается метель."

func _status_text() -> String:
	if not window_fixed and not stove_lit and not tea_ready:
		return "Сначала останови ледяной ветер. Каждое действие влияет на тепло в доме."
	if stove_lit and not window_fixed:
		return "Печь горит, но сквозняк забирает драгоценное тепло."
	if tea_ready and not stove_lit:
		return "Чай остывает. Семье всё ещё нужно тепло."
	if window_fixed and stove_lit and not tea_ready:
		return "Самое трудное позади. Остался последний шаг."
	return "Выбирай внимательно: порядок решений влияет на итоговые звёзды."

func _add_choice(caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", CREAM)
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL_LIGHT
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#3a5051")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	choices_box.add_child(button)

func _fix_window() -> void:
	if window_fixed or finished:
		return
	window_fixed = true
	turns += 1
	action_order.append("window")
	status_label.text = "Ты заколотила окно. Метель больше не проникает в комнату."
	_finish_if_ready()
	_refresh()

func _light_stove() -> void:
	if stove_lit or finished:
		return
	stove_lit = true
	turns += 1
	action_order.append("stove")
	if not window_fixed:
		warmth = max(10, warmth - 22)
		status_label.text = "Печь разгорелась, но ветер выдувает тепло через разбитое окно. Потеряно 22 пункта тепла."
	else:
		warmth = min(100, warmth + 38)
		status_label.text = "Печь разгорелась. В доме становится заметно теплее: +38 пунктов."
	_finish_if_ready()
	_refresh()

func _make_tea() -> void:
	if tea_ready or finished:
		return
	tea_ready = true
	turns += 1
	action_order.append("tea")
	if not stove_lit:
		warmth = max(5, warmth - 12)
		status_label.text = "Чай готов, но печь холодная. Он быстро остывает: -12 пунктов тепла."
	else:
		warmth = min(100, warmth + 10)
		status_label.text = "Горячий чай готов. Мама укрывает дочку и помогает ей согреться: +10 пунктов."
	_finish_if_ready()
	_refresh()

func _finish_if_ready() -> void:
	if not (window_fixed and stove_lit and tea_ready):
		return
	finished = true
	completed_count += 1
	var perfect := action_order == ["window", "stove", "tea"]
	if perfect and warmth >= 80:
		result_stars = 3
	elif warmth >= 45:
		result_stars = 2
	else:
		result_stars = 1
	best_stars = max(best_stars, result_stars)
	if result_stars == 3:
		result_text = "ИДЕАЛЬНОЕ ПРОХОЖДЕНИЕ  •  " + _stars_string(result_stars) + "  •  Все решения приняты вовремя."
	elif result_stars == 2:
		result_text = "НОЧЬ ПЕРЕЖИТА  •  " + _stars_string(result_stars) + "  •  Семья в безопасности."
	else:
		result_text = "ТЯЖЁЛАЯ НОЧЬ  •  " + _stars_string(result_stars) + "  •  Попробуй изменить порядок действий."
	_save_progress()

func _stars_string(count: int) -> String:
	var value := ""
	for i in range(3):
		value += "★" if i < count else "☆"
	return value

func _restart() -> void:
	window_fixed = false
	stove_lit = false
	tea_ready = false
	finished = false
	warmth = 42
	turns = 0
	action_order.clear()
	result_stars = 0
	result_text = ""
	_refresh()

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "best_stars", best_stars)
	config.set_value("progress", "completed_count", completed_count)
	config.save(SAVE_PATH)

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_stars = int(config.get_value("progress", "best_stars", 0))
		completed_count = int(config.get_value("progress", "completed_count", 0))
