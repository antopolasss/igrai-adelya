extends Control

const BG := Color("#10191c")
const PANEL := Color("#1c292c")
const PANEL_LIGHT := Color("#293a3d")
const GOLD := Color("#e6bd79")
const CREAM := Color("#f4ead8")
const MUTED := Color("#b8c1bc")
const SAVE_PATH := "user://igrai_adelya_save.cfg"
const LEVELS := ["Холодная ночь", "Последняя охапка дров", "Тихий стук в дверь", "Дорога сквозь метель", "Утро после бури"]

var window_fixed := false
var repair_started := false
var nails_driven := 0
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
var screen_root: Control

func _ready() -> void:
	# Paint a visible boot screen immediately. The actual menu is built on
	# the next idle frame so Android has time to finish creating the root view.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var boot_bg := ColorRect.new()
	boot_bg.name = "BootBackground"
	boot_bg.color = BG
	boot_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boot_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(boot_bg)
	var boot_label := Label.new()
	boot_label.name = "BootLabel"
	boot_label.text = "ИГРАЙ АДЕЛЯ"
	boot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	boot_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boot_label.add_theme_font_size_override("font_size", 28)
	boot_label.add_theme_color_override("font_color", CREAM)
	add_child(boot_label)
	call_deferred("_finish_boot")

func _finish_boot() -> void:
	_load_progress()
	_show_home()
	var boot_bg := get_node_or_null("BootBackground")
	var boot_label := get_node_or_null("BootLabel")
	if boot_bg:
		boot_bg.queue_free()
	if boot_label:
		boot_label.queue_free()

func _make_root() -> VBoxContainer:
	_clear_screen()
	screen_root = Control.new()
	screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(screen_root)
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_root.add_child(bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	screen_root.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(margin)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)
	return root

func _clear_screen() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _show_home() -> void:
	var root := _make_root()
	var top := Control.new()
	top.custom_minimum_size.y = 55
	root.add_child(top)
	var emblem := Label.new()
	emblem.text = "✦"
	emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emblem.add_theme_font_size_override("font_size", 46)
	emblem.add_theme_color_override("font_color", GOLD)
	root.add_child(emblem)
	var title := Label.new()
	title.text = "ИГРАЙ АДЕЛЯ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", CREAM)
	root.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "ИСТОРИЯ, КОТОРУЮ СОЗДАЮТ ТВОИ РЕШЕНИЯ"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", GOLD)
	root.add_child(subtitle)
	var gap := Control.new()
	gap.custom_minimum_size.y = 26
	root.add_child(gap)
	var chapter := _tag("ГЛАВА 1  •  ПОСЛЕДНИЙ ТЁПЛЫЙ ДОМ")
	chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(chapter)
	_add_menu_button(root, "ПРОДОЛЖИТЬ ИСТОРИЮ", _start_level_one, true)
	_add_menu_button(root, "ВЫБРАТЬ УРОВЕНЬ", _show_level_select)
	var progress := Label.new()
	progress.text = "ПРОЙДЕНО: " + str(completed_count) + "  •  ЛУЧШИЙ РЕЗУЛЬТАТ: " + _stars_string(best_stars)
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress.add_theme_font_size_override("font_size", 12)
	progress.add_theme_color_override("font_color", MUTED)
	root.add_child(progress)
	var note := Label.new()
	note.text = "5 ГЛАВ  •  50 ИСТОРИЙ  •  ТВОЙ ВЫБОР МЕНЯЕТ ВСЁ"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 10)
	note.add_theme_color_override("font_color", MUTED)
	root.add_child(note)
	_animate_screen_in()

func _show_level_select() -> void:
	var root := _make_root()
	_add_heading(root, "Выбор уровня", "ГЛАВА 1  •  ПОСЛЕДНИЙ ТЁПЛЫЙ ДОМ")
	for i in range(LEVELS.size()):
		var caption: String = str(i + 1).pad_zeros(2) + "   " + LEVELS[i]
		if i == 0:
			caption += "     " + _stars_string(best_stars)
			_add_menu_button(root, caption, _start_level_one, true)
		else:
			_add_menu_button(root, caption + "     •  СКОРО", Callable(), false, true)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 20
	root.add_child(spacer)
	_add_menu_button(root, "НАЗАД", _show_home)
	_animate_screen_in()

func _add_heading(root: VBoxContainer, heading: String, kicker: String) -> void:
	root.add_child(_tag(kicker))
	var title := Label.new()
	title.text = heading
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", CREAM)
	root.add_child(title)

func _add_menu_button(root: VBoxContainer, caption: String, callback: Callable, primary := false, disabled := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.disabled = disabled
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", CREAM if not disabled else MUTED)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#344749") if primary else PANEL_LIGHT
	if disabled:
		style.bg_color = Color("#202b2d")
	style.set_corner_radius_all(14)
	style.content_margin_left = 12
	style.content_margin_right = 12
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color("#465d5d")
	button.add_theme_stylebox_override("hover", hover)
	if callback.is_valid():
		button.pressed.connect(callback)
	root.add_child(button)

func _animate_screen_in() -> void:
	if screen_root == null:
		return
	screen_root.modulate.a = 1.0

func _start_level_one() -> void:
	_build_ui()
	_animate_screen_in()

func _build_ui() -> void:
	var root := _make_root()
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
	stats.add_child(_tag("УРОВЕНЬ 1 / 5"))
	stats.add_child(_tag("ЛУЧШИЙ: " + _stars_string(best_stars)))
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
	warmth_label.text = "ТЕПЛО В ДОМЕ  •  " + str(warmth) + "%"
	warmth_label.add_theme_font_size_override("font_size", 12)
	warmth_label.add_theme_color_override("font_color", GOLD)
	warmth_row.add_child(warmth_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warmth_row.add_child(spacer)
	var turns_label := Label.new()
	turns_label.name = "TurnsLabel"
	turns_label.text = "ДЕЙСТВИЙ: " + str(turns) + " / 3"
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
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	root.add_child(footer)
	var home_button := Button.new()
	home_button.text = "В МЕНЮ"
	home_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_button.custom_minimum_size.y = 42
	home_button.pressed.connect(_show_home)
	footer.add_child(home_button)
	var levels_button := Button.new()
	levels_button.text = "УРОВНИ"
	levels_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_button.custom_minimum_size.y = 42
	levels_button.pressed.connect(_show_level_select)
	footer.add_child(levels_button)
	_refresh()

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
		if not repair_started:
			_add_choice("Начать ремонт разбитого окна", _begin_repair)
		else:
			_add_choice("Забить гвоздь  " + str(nails_driven + 1) + " / 3", _hammer_nail)
			_add_choice("Отложить молоток", _cancel_repair)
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
	if repair_started:
		return "РЕМОНТ ОКНА  •  " + str(nails_driven) + " / 3 ГВОЗДЯ. Закрепи доску тремя точными ударами."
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

func _begin_repair() -> void:
	if window_fixed or finished: return
	repair_started = true
	nails_driven = 0
	status_label.text = "Доску нужно закрепить в трёх местах. Каждый удар приближает конец метели."
	_refresh()

func _hammer_nail() -> void:
	if not repair_started or window_fixed or finished: return
	nails_driven += 1
	if illustration and illustration.has_method("play_repair_hit"):
		illustration.play_repair_hit()
	if nails_driven >= 3:
		_fix_window()
	else:
		status_label.text = "Гвоздь " + str(nails_driven) + " из 3 забит. Ещё немного, доска держится крепче."
	_refresh()

func _cancel_repair() -> void:
	repair_started = false
	nails_driven = 0
	status_label.text = "Ремонт можно продолжить, когда будешь готова."
	_refresh()

func _fix_window() -> void:
	if window_fixed or finished: return
	repair_started = false
	window_fixed = true
	turns += 1
	action_order.append("window")
	status_label.text = "Ты заколотила окно. Метель больше не проникает в комнату."
	_finish_if_ready()
	_refresh()

func _light_stove() -> void:
	if stove_lit or finished: return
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
	if tea_ready or finished: return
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
	if not (window_fixed and stove_lit and tea_ready): return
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
	repair_started = false
	nails_driven = 0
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
