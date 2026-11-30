extends Control

const BG := Color("#10191c")
const PANEL := Color("#1c292c")
const PANEL_LIGHT := Color("#263639")
const GOLD := Color("#e6bd79")
const CREAM := Color("#f4ead8")
const MUTED := Color("#b8c1bc")

var turn := 0
var action_order: Array[String] = []
var window_fixed := false
var stove_lit := false
var tea_ready := false
var finished := false
var stars := 0
var status_text := "В доме холодно. За окном метель. Нужно помочь маме и дочке пережить ночь."

var story_label: Label
var status_label: Label
var choices_box: VBoxContainer

func _ready() -> void:
	_build_ui()
	_refresh()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 15)
	margin.add_child(root)

	var chapter := Label.new()
	chapter.text = "ГЛАВА 1  •  ПОСЛЕДНИЙ ТЁПЛЫЙ ДОМ"
	chapter.add_theme_font_size_override("font_size", 14)
	chapter.add_theme_color_override("font_color", GOLD)
	root.add_child(chapter)

	var title := Label.new()
	title.text = "Холодная ночь"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", CREAM)
	root.add_child(title)

	var card := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = PANEL
	card_style.set_corner_radius_all(22)
	card_style.content_margin_left = 20
	card_style.content_margin_right = 20
	card_style.content_margin_top = 20
	card_style.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", card_style)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(card)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	card.add_child(content)

	var illustration := ColorRect.new()
	illustration.custom_minimum_size = Vector2(0, 220)
	illustration.color = Color("#344347")
	content.add_child(illustration)

	var art_caption := Label.new()
	art_caption.text = "ЗИМНИЙ ДОМ  •  НОЧЬ"
	art_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	art_caption.add_theme_color_override("font_color", GOLD)
	art_caption.add_theme_font_size_override("font_size", 12)
	content.add_child(art_caption)

	story_label = Label.new()
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story_label.add_theme_font_size_override("font_size", 20)
	story_label.add_theme_color_override("font_color", CREAM)
	content.add_child(story_label)

	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.add_theme_color_override("font_color", MUTED)
	root.add_child(status_label)

	var prompt := Label.new()
	prompt.text = "ЧТО БУДЕШЬ ДЕЛАТЬ?"
	prompt.add_theme_color_override("font_color", GOLD)
	prompt.add_theme_font_size_override("font_size", 13)
	root.add_child(prompt)

	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 9)
	root.add_child(choices_box)

	var footer := Label.new()
	footer.text = "ИГРАЙ АДЕЛЯ  •  ТВОИ РЕШЕНИЯ МЕНЯЮТ ИСТОРИЮ"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", MUTED)
	root.add_child(footer)

func _refresh() -> void:
	story_label.text = _story_text()
	status_label.text = status_text
	for child in choices_box.get_children():
		child.queue_free()
	if finished:
		_add_choice("СЫГРАТЬ ЕЩЁ РАЗ", _restart)
		return
	_add_choice("Заколотить разбитое окно", _fix_window)
	_add_choice("Растопить печь", _light_stove)
	_add_choice("Приготовить горячий чай", _make_tea)

func _story_text() -> String:
	if finished:
		if stars == 3:
			return "Ты всё сделала в правильном порядке. Сначала остановила ледяной ветер, затем растопила печь и только после этого приготовила чай. Мама и дочка в тепле."
		return "Дом удалось сохранить, и семья в безопасности. Но часть тепла ушла через разбитое окно, а чай пришлось готовить в спешке. Утром всё будет хорошо."
	if not window_fixed and stove_lit:
		return "Печь разгорается, но ледяной ветер всё ещё врывается через разбитое окно."
	if window_fixed and not stove_lit:
		return "Сквозняк остановлен. Но в доме по-прежнему холодно, а дочка начинает мёрзнуть."
	if tea_ready and not stove_lit:
		return "Чай приготовлен, но без тепла печи он быстро остывает. Девочка кутается в плед."
	if window_fixed and stove_lit:
		return "Окно закрыто, печь горит. В комнате постепенно становится тепло. Осталось позаботиться о маме и дочке."
	return "Мама обнимает дочку. В комнате холодно: окно разбито, печь погасла. На столе пустой чайник."

func _add_choice(caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 60)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", CREAM)
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL_LIGHT
	normal.set_corner_radius_all(15)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#35494b")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	choices_box.add_child(button)

func _fix_window() -> void:
	if window_fixed:
		status_text = "Окно уже заколочено."
	else:
		window_fixed = true
		turn += 1
		action_order.append("window")
		status_text = "Ты закрыла окно досками. Сквозняк больше не проникает в комнату."
		_check_finish()
	_refresh()

func _light_stove() -> void:
	if stove_lit:
		status_text = "Печь уже горит и прогревает дом."
	else:
		stove_lit = true
		turn += 1
		action_order.append("stove")
		if not window_fixed:
			status_text = "Печь разгорелась, но тепло уходит через разбитое окно."
		else:
			status_text = "Печь разгорелась. В комнате становится теплее."
		_check_finish()
	_refresh()

func _make_tea() -> void:
	if tea_ready:
		status_text = "Чай уже готов."
	else:
		tea_ready = true
		turn += 1
		action_order.append("tea")
		if not stove_lit:
			status_text = "Чай приготовлен, но быстро остывает. Сначала нужно растопить печь."
		else:
			status_text = "Горячий чай готов. Мама укрывает дочку и даёт ей согреться."
		_check_finish()
	_refresh()

func _check_finish() -> void:
	if window_fixed and stove_lit and tea_ready:
		finished = true
		stars = 3 if action_order == ["window", "stove", "tea"] else 2
		status_text = "Задание выполнено. Получено звёзд: " + str(stars) + " из 3."

func _restart() -> void:
	turn = 0
	action_order.clear()
	window_fixed = false
	stove_lit = false
	tea_ready = false
	finished = false
	stars = 0
	status_text = "В доме холодно. За окном метель. Нужно помочь маме и дочке пережить ночь."
	_refresh()
