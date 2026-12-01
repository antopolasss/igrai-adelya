extends Control

# Сцена живёт непрерывно: ветер, снег, дыхание, дрожь, огонь и пар
# анимируются независимо от нажатий игрока.
var window_fixed := false
var stove_lit := false
var tea_ready := false

var clock := 0.0
var wind_phase := 0.0
var window_progress := 0.0
var fire_progress := 0.0
var tea_progress := 0.0
var warmth_light := 0.0
var last_window_state := false
var last_stove_state := false
var last_tea_state := false
var impact_flash := 0.0
var repair_action := 0.0
var stove_action := 0.0
var tea_action := 0.0
var blink_phase := 0.0

const NIGHT := Color("#17272c")
const WALL := Color("#304348")
const FLOOR := Color("#493d35")
const SNOW := Color("#dce8e7")
const GOLD := Color("#e8b96e")

func play_repair_hit() -> void:
	repair_action = 1.0
	impact_flash = 0.16
	queue_redraw()

func _ready() -> void:
	last_window_state = window_fixed
	last_stove_state = stove_lit
	last_tea_state = tea_ready
	set_process(true)

func _process(delta: float) -> void:
	clock += delta
	wind_phase += delta * (0.8 if not window_fixed else 0.28)

	if window_fixed != last_window_state:
		last_window_state = window_fixed
		impact_flash = 0.35
		repair_action = 1.0
	if stove_lit != last_stove_state:
		last_stove_state = stove_lit
		stove_action = 1.0
	if tea_ready != last_tea_state:
		last_tea_state = tea_ready
		tea_action = 1.0

	window_progress = move_toward(window_progress, 1.0 if window_fixed else 0.0, delta * 1.35)
	fire_progress = move_toward(fire_progress, 1.0 if stove_lit else 0.0, delta * 0.72)
	tea_progress = move_toward(tea_progress, 1.0 if tea_ready else 0.0, delta * 1.1)
	warmth_light = move_toward(warmth_light, fire_progress, delta * 0.32)
	impact_flash = maxf(0.0, impact_flash - delta)
	repair_action = maxf(0.0, repair_action - delta * 0.72)
	stove_action = maxf(0.0, stove_action - delta * 0.55)
	tea_action = maxf(0.0, tea_action - delta * 0.65)
	blink_phase = fposmod(blink_phase + delta, 4.7)
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return

	var wind := sin(wind_phase * 2.2) * (1.0 - window_progress) * 0.018
	var fire_flicker := 0.82 + 0.18 * sin(clock * 13.0) + 0.08 * sin(clock * 21.0)
	var breath := sin(clock * 1.7) * 0.006
	var shiver := sin(clock * 12.0) * (1.0 - warmth_light) * 0.009
	var child_breath := sin(clock * 1.35 + 0.8) * 0.004
	var eye_closed := blink_phase > 4.48 and blink_phase < 4.58

	# Общая сцена комнаты.
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	draw_rect(Rect2(Vector2(w * 0.045, h * 0.08), Vector2(w * 0.43, h * 0.52)), Color("#17252d"))
	draw_rect(Rect2(Vector2(w * 0.065, h * 0.10), Vector2(w * 0.39, h * 0.48)), Color("#78929a"))
	draw_rect(Rect2(Vector2(w * 0.08, h * 0.12), Vector2(w * 0.36, h * 0.44)), Color("#9eb8bc"))
	draw_rect(Rect2(Vector2(w * 0.09, h * 0.13), Vector2(w * 0.34, h * 0.42)), Color("#536d79"))

	# Снег летит по диагонали, порывы ветра постепенно слабеют после ремонта окна.
	for i in range(28):
		var seed_x := float((i * 37) % 101) / 100.0
		var seed_y := float((i * 61) % 97) / 97.0
		var drift := fposmod(clock * (0.10 + float(i % 4) * 0.025) + seed_y, 1.0)
		var sx := w * (0.095 + seed_x * 0.325) + sin(clock * 2.0 + float(i)) * w * wind
		var sy := h * (0.13 + drift * 0.41)
		var streak := 0.012 + (1.0 - window_progress) * 0.018
		draw_line(Vector2(sx, sy), Vector2(sx - w * streak, sy + h * 0.025), Color(0.91, 0.96, 0.96, 0.72), 1.4)

	# Рама окна.
	draw_rect(Rect2(Vector2(w * 0.245, h * 0.12), Vector2(w * 0.012, h * 0.44)), Color("#263b40"))
	draw_rect(Rect2(Vector2(w * 0.08, h * 0.32), Vector2(w * 0.36, h * 0.014)), Color("#263b40"))
	draw_line(Vector2(w * 0.27, h * 0.14), Vector2(w * 0.22, h * 0.30), Color("#d8e3df"), 2.0)

	# Доски не возникают мгновенно: постепенно задвигаются на окно.
	if window_progress > 0.01:
		var board_color := Color("#98734e")
		var p := window_progress
		draw_line(Vector2(w * (0.10 + 0.10 * (1.0 - p)), h * 0.18), Vector2(w * 0.41, h * 0.48), board_color, 7.0 * p)
		draw_line(Vector2(w * 0.10, h * 0.48), Vector2(w * (0.40 - 0.10 * (1.0 - p)), h * 0.18), board_color, 7.0 * p)
		draw_line(Vector2(w * 0.12, h * 0.29), Vector2(w * (0.12 + 0.28 * p), h * 0.29), board_color, 5.0 * p)
		# Рука и молоток: несколько ударов по доске во время ремонта.
		if repair_action > 0.0:
			var swing := sin((1.0 - repair_action) * 34.0) * repair_action
			var hand := Vector2(w * 0.43, h * 0.48)
			var hammer_head := hand + Vector2(-w * 0.055, -h * (0.10 + absf(swing) * 0.07))
			draw_line(hand, hammer_head, Color("#d6a17e"), 5.0)
			draw_line(hammer_head, hammer_head + Vector2(-w * 0.018, -h * 0.035), Color("#76543b"), 4.0)
			draw_line(hammer_head + Vector2(-w * 0.025, -h * 0.04), hammer_head + Vector2(w * 0.018, -h * 0.04), Color("#aeb9b4"), 5.0)

	# Холодный полумрак комнаты сменяется тёплым светом от печи.
	draw_rect(Rect2(Vector2(0, h * 0.61), Vector2(w, h * 0.39)), WALL.lerp(Color("#554a3d"), warmth_light * 0.32))
	draw_rect(Rect2(Vector2(0, h * 0.83), Vector2(w, h * 0.17)), FLOOR)
	draw_line(Vector2(0, h * 0.83), Vector2(w, h * 0.83), Color("#806d58"), 4.0)

	# Печь и постепенно разгорающийся огонь с живым мерцанием.
	draw_rect(Rect2(Vector2(w * 0.70, h * 0.38), Vector2(w * 0.21, h * 0.43)), Color("#263236"))
	draw_rect(Rect2(Vector2(w * 0.73, h * 0.42), Vector2(w * 0.15, h * 0.08)), Color("#657174"))
	draw_rect(Rect2(Vector2(w * 0.74, h * 0.55), Vector2(w * 0.13, h * 0.19)), Color("#101719"))
	if fire_progress > 0.01:
		var flame_alpha := clampf(fire_progress * fire_flicker, 0.0, 1.0)
		draw_circle(Vector2(w * 0.805, h * 0.66), w * 0.052 * fire_progress, Color(0.90, 0.30, 0.12, flame_alpha))
		var flame_height := h * (0.055 + 0.055 * fire_flicker) * fire_progress
		draw_colored_polygon(PackedVector2Array([
			Vector2(w * 0.78, h * 0.71),
			Vector2(w * 0.795, h * 0.71 - flame_height),
			Vector2(w * 0.81, h * 0.71),
			Vector2(w * 0.822, h * 0.71 - flame_height * 0.72),
			Vector2(w * 0.835, h * 0.71)
		]), Color(1.0, 0.57 + 0.12 * sin(clock * 17.0), 0.20, flame_alpha))
		draw_circle(Vector2(w * 0.805, h * 0.675), w * 0.018 * fire_progress, Color(1.0, 0.88, 0.56, flame_alpha))
		# Искры поднимаются из топки и гаснут в воздухе.
		for spark in range(5):
			var spark_t := fposmod(clock * (0.45 + float(spark) * 0.07) + float(spark) * 0.19, 0.65)
			var spark_x := w * (0.78 + float(spark % 3) * 0.018 + sin(clock * 4.0 + float(spark)) * 0.008)
			var spark_y := h * (0.69 - spark_t * 0.18)
			var spark_alpha := fire_progress * (1.0 - spark_t / 0.65)
			draw_circle(Vector2(spark_x, spark_y), 1.5 + fire_progress, Color(1.0, 0.72, 0.35, spark_alpha))
		# Дрова постепенно укладываются в топку при растапливании.
		var log_alpha := clampf(stove_action * 2.2, 0.0, 1.0)
		if log_alpha > 0.0:
			draw_line(Vector2(w * 0.76, h * 0.715), Vector2(w * 0.84, h * 0.685), Color(0.48, 0.30, 0.18, log_alpha), 5.0)
	else:
		draw_circle(Vector2(w * 0.805, h * 0.66), w * 0.027, Color("#354247"))
	draw_rect(Rect2(Vector2(w * 0.78, h * 0.28), Vector2(w * 0.055, h * 0.10)), Color("#202b2e"))

	# Мягкое пульсирующее освещение от огня.
	if warmth_light > 0.01:
		var glow_alpha := 0.035 + 0.035 * (0.5 + 0.5 * sin(clock * 3.0))
		draw_circle(Vector2(w * 0.79, h * 0.65), w * (0.12 + warmth_light * 0.13), Color(1.0, 0.48, 0.18, glow_alpha * warmth_light))
		draw_circle(Vector2(w * 0.59, h * 0.73), w * 0.18, Color(1.0, 0.62, 0.31, 0.035 * warmth_light))

	# Мама: едва заметное дыхание и успокаивающее покачивание.
	var mother_y := breath * h
	draw_colored_polygon(PackedVector2Array([
		Vector2(w*.43,h*.82), Vector2(w*.63,h*.82),
		Vector2(w*.60,h*(.59) + mother_y), Vector2(w*.47,h*(.59) + mother_y)
	]), Color("#8a6253"))
	draw_circle(Vector2(w * 0.535, h * 0.51 + mother_y), w * 0.064, Color("#d6a17e"))
	draw_circle(Vector2(w * 0.535, h * 0.475 + mother_y), w * 0.067, Color("#4a302c"))
	draw_rect(Rect2(Vector2(w*.47,h*.53 + mother_y),Vector2(w*.13,h*.17)), Color("#9b6d59"))
	# Рука мамы лежит вокруг плеча дочери.
	draw_line(Vector2(w * 0.49, h * 0.61 + mother_y), Vector2(w * 0.625, h * 0.69 + mother_y), Color("#d6a17e"), 7.0)

	# Дочка дрожит от холода, затем постепенно успокаивается в тепле.
	var child_x := shiver * w
	draw_colored_polygon(PackedVector2Array([
		Vector2(w*.54 + child_x,h*.81), Vector2(w*.70 + child_x,h*.81),
		Vector2(w*.67 + child_x,h*.68), Vector2(w*.57 + child_x,h*.66)
	]), Color("#657f82"))
	draw_circle(Vector2(w * 0.625 + child_x, h * 0.62 + child_breath * h), w * 0.045, Color("#e5b48d"))
	# Лицо: редкое моргание, чтобы персонаж не выглядел манекеном.
	if not eye_closed:
		draw_circle(Vector2(w * 0.612 + child_x, h * 0.622 + child_breath * h), 1.5, Color("#49352f"))
		draw_circle(Vector2(w * 0.638 + child_x, h * 0.622 + child_breath * h), 1.5, Color("#49352f"))
	else:
		draw_line(Vector2(w * 0.605 + child_x, h * 0.622), Vector2(w * 0.618 + child_x, h * 0.622), Color("#49352f"), 1.5)
		draw_line(Vector2(w * 0.631 + child_x, h * 0.622), Vector2(w * 0.644 + child_x, h * 0.622), Color("#49352f"), 1.5)
	draw_circle(Vector2(w * 0.625 + child_x, h * 0.595), w * 0.047, Color("#765044"))
	draw_rect(Rect2(Vector2(w*.585 + child_x,h*.65),Vector2(w*.085,h*.12)), Color("#b8c4b5"))

	# Стол, чайник и появляющийся пар после приготовления чая.
	draw_rect(Rect2(Vector2(w * 0.10, h * 0.73), Vector2(w * 0.23, h * 0.045)), Color("#795b43"))
	draw_rect(Rect2(Vector2(w * 0.12, h * 0.77), Vector2(w * 0.025, h * 0.15)), Color("#594332"))
	draw_rect(Rect2(Vector2(w * 0.285, h * 0.77), Vector2(w * 0.025, h * 0.15)), Color("#594332"))
	draw_circle(Vector2(w * 0.215, h * 0.70), w * 0.035, Color("#b9c5bf"))
	# Рука мамы тянется к чайнику, затем возвращается к дочке.
	if tea_action > 0.0:
		var reach := sin((1.0 - tea_action) * PI) * tea_action
		draw_line(Vector2(w * 0.50, h * 0.62 + mother_y), Vector2(w * (0.31 - 0.08 * reach), h * (0.69 - 0.045 * reach)), Color("#d6a17e"), 6.0)
		# Небольшой наклон чайника во время наливания.
		if tea_action > 0.22:
			draw_line(Vector2(w * 0.215, h * 0.69), Vector2(w * 0.255, h * 0.66), Color("#b9c5bf"), 3.0)
			draw_line(Vector2(w * 0.255, h * 0.66), Vector2(w * 0.27, h * 0.70), Color("#d6c7a8"), 2.0)
	draw_rect(Rect2(Vector2(w*.19,h*.68),Vector2(w*.05,h*.035)), Color("#b9c5bf"))
	if tea_progress > 0.01:
		draw_circle(Vector2(w * 0.215, h * 0.70), w * 0.022, Color("#9a6038"))
		for i in range(3):
			var steam_t := clock * 0.48 + float(i) * 0.34
			var steam_y := h * (0.665 - fposmod(steam_t, 0.22))
			var steam_x := w * (0.195 + float(i) * 0.018 + sin(clock * 2.0 + float(i)) * 0.008)
			var steam_alpha := tea_progress * (1.0 - fposmod(steam_t, 0.22) / 0.22) * 0.55
			draw_line(Vector2(steam_x, steam_y), Vector2(steam_x + sin(clock * 3.0 + float(i)) * w * 0.012, steam_y - h * 0.045), Color(0.92, 0.96, 0.94, steam_alpha), 2.0)

	# Снег на подоконнике.
	draw_rect(Rect2(Vector2(w * 0.055, h * 0.57), Vector2(w * 0.42, h * 0.025)), SNOW)
