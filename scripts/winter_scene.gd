extends Control

var window_fixed := false
var stove_lit := false
var tea_ready := false

const NIGHT := Color("#17272c")
const WALL := Color("#304348")
const FLOOR := Color("#493d35")
const SNOW := Color("#dce8e7")
const GOLD := Color("#e8b96e")

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	# Icy blue light from the broken / repaired window.
	draw_rect(Rect2(Vector2(w * 0.045, h * 0.08), Vector2(w * 0.43, h * 0.52)), Color("#17252d"))
	draw_rect(Rect2(Vector2(w * 0.065, h * 0.10), Vector2(w * 0.39, h * 0.48)), Color("#78929a"))
	draw_rect(Rect2(Vector2(w * 0.08, h * 0.12), Vector2(w * 0.36, h * 0.44)), Color("#9eb8bc"))
	# Night sky and snow outside.
	draw_rect(Rect2(Vector2(w * 0.09, h * 0.13), Vector2(w * 0.34, h * 0.42)), Color("#536d79"))
	for i in range(15):
		var sx := w * (0.10 + float((i * 37) % 31) / 100.0)
		var sy := h * (0.16 + float((i * 19) % 34) / 100.0)
		draw_line(Vector2(sx, sy), Vector2(sx - w * 0.025, sy + h * 0.035), SNOW, 2.0)
	draw_rect(Rect2(Vector2(w * 0.245, h * 0.12), Vector2(w * 0.012, h * 0.44)), Color("#263b40"))
	draw_rect(Rect2(Vector2(w * 0.08, h * 0.32), Vector2(w * 0.36, h * 0.014)), Color("#263b40"))
	if window_fixed:
		draw_line(Vector2(w * 0.10, h * 0.18), Vector2(w * 0.41, h * 0.48), Color("#98734e"), 7.0)
		draw_line(Vector2(w * 0.10, h * 0.48), Vector2(w * 0.40, h * 0.18), Color("#98734e"), 7.0)
		draw_line(Vector2(w * 0.12, h * 0.29), Vector2(w * 0.40, h * 0.29), Color("#98734e"), 5.0)
	else:
		draw_line(Vector2(w * 0.27, h * 0.14), Vector2(w * 0.22, h * 0.30), Color("#d8e3df"), 2.0)
	# Interior wall and floor.
	draw_rect(Rect2(Vector2(0, h * 0.61), Vector2(w, h * 0.39)), WALL)
	draw_rect(Rect2(Vector2(0, h * 0.83), Vector2(w, h * 0.17)), FLOOR)
	draw_line(Vector2(0, h * 0.83), Vector2(w, h * 0.83), Color("#806d58"), 4.0)
	# Stove and fire.
	draw_rect(Rect2(Vector2(w * 0.70, h * 0.38), Vector2(w * 0.21, h * 0.43)), Color("#263236"))
	draw_rect(Rect2(Vector2(w * 0.73, h * 0.42), Vector2(w * 0.15, h * 0.08)), Color("#657174"))
	draw_rect(Rect2(Vector2(w * 0.74, h * 0.55), Vector2(w * 0.13, h * 0.19)), Color("#101719"))
	if stove_lit:
		draw_circle(Vector2(w * 0.805, h * 0.66), w * 0.052, Color("#e66b35"))
		draw_colored_polygon(PackedVector2Array([Vector2(w*0.78,h*0.70),Vector2(w*0.80,h*0.59),Vector2(w*0.82,h*0.70)]), GOLD)
		draw_circle(Vector2(w * 0.805, h * 0.66), w * 0.022, Color("#ffe2a0"))
	else:
		draw_circle(Vector2(w * 0.805, h * 0.66), w * 0.027, Color("#354247"))
	draw_rect(Rect2(Vector2(w * 0.78, h * 0.28), Vector2(w * 0.055, h * 0.10)), Color("#202b2e"))
	# Warm light on the wall.
	if stove_lit:
		draw_circle(Vector2(w * 0.79, h * 0.65), w * 0.18, Color(1.0, 0.55, 0.22, 0.10))
	# Mother: dark skirt, warm sweater, head and hair.
	draw_colored_polygon(PackedVector2Array([Vector2(w*.43,h*.82),Vector2(w*.63,h*.82),Vector2(w*.60,h*.59),Vector2(w*.47,h*.59)]), Color("#8a6253"))
	draw_circle(Vector2(w * 0.535, h * 0.51), w * 0.064, Color("#d6a17e"))
	draw_circle(Vector2(w * 0.535, h * 0.475), w * 0.067, Color("#4a302c"))
	draw_rect(Rect2(Vector2(w*.47,h*.53),Vector2(w*.13,h*.17)), Color("#9b6d59"))
	# Daughter tucked against her mother.
	draw_colored_polygon(PackedVector2Array([Vector2(w*.54,h*.81),Vector2(w*.70,h*.81),Vector2(w*.67,h*.68),Vector2(w*.57,h*.66)]), Color("#657f82"))
	draw_circle(Vector2(w * 0.625, h * 0.62), w * 0.045, Color("#e5b48d"))
	draw_circle(Vector2(w * 0.625, h * 0.595), w * 0.047, Color("#765044"))
	draw_rect(Rect2(Vector2(w*.585,h*.65),Vector2(w*.085,h*.12)), Color("#b8c4b5"))
	# Table and kettle.
	draw_rect(Rect2(Vector2(w * 0.10, h * 0.73), Vector2(w * 0.23, h * 0.045)), Color("#795b43"))
	draw_rect(Rect2(Vector2(w * 0.12, h * 0.77), Vector2(w * 0.025, h * 0.15)), Color("#594332"))
	draw_rect(Rect2(Vector2(w * 0.285, h * 0.77), Vector2(w * 0.025, h * 0.15)), Color("#594332"))
	draw_circle(Vector2(w * 0.215, h * 0.70), w * 0.035, Color("#b9c5bf"))
	draw_rect(Rect2(Vector2(w*.19,h*.68),Vector2(w*.05,h*.035)), Color("#b9c5bf"))
	if tea_ready:
		draw_circle(Vector2(w * 0.215, h * 0.70), w * 0.022, Color("#9a6038"))
	# Subtle snow drift at the window sill.
	draw_rect(Rect2(Vector2(w * 0.055, h * 0.57), Vector2(w * 0.42, h * 0.025)), SNOW)
