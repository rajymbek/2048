extends Area2D

@onready var color_rect = $ColorRect
@onready var label = $Label

var value: int = 2 :
	set(new_value):
		value = new_value
		if color_rect != null and label != null:
			update_display()

var grid_position: Vector2i

func _ready():
	update_display()

func update_display():
	if color_rect == null or label == null:
		return
		
	label.text = str(value)
	
	# Цвета для разных чисел
	match value:
		2: color_rect.color = Color(0.93, 0.89, 0.85)
		4: color_rect.color = Color(0.93, 0.88, 0.78)
		8: color_rect.color = Color(0.95, 0.69, 0.47)
		16: color_rect.color = Color(0.96, 0.58, 0.39)
		32: color_rect.color = Color(0.96, 0.48, 0.37)
		64: color_rect.color = Color(0.96, 0.37, 0.23)
		128: color_rect.color = Color(0.93, 0.81, 0.45)
		256: color_rect.color = Color(0.93, 0.80, 0.38)
		512: color_rect.color = Color(0.93, 0.78, 0.31)
		1024: color_rect.color = Color(0.93, 0.76, 0.25)
		_: color_rect.color = Color(0.93, 0.74, 0.19)

func play_merge_animation():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.15)
