extends Node2D

@onready var score_label: Label = $UIContainer/ScoreLabel
const BLOCK_SCENE = preload("res://scenes/block.tscn")
const BOARD_WIDTH = 4
const BOARD_HEIGHT = 8
const CELL_SIZE = 70

var BOARD_OFFSET_X = 100
var BOARD_OFFSET_Y = 50

var board: Array = []
var blocks: Array = []
var score: int = 0

func _ready():
	print("=== ИНИЦИАЛИЗАЦИЯ ДОСКИ ===")
	center_board()
	init_board()
	spawn_starting_blocks()
	print_board_state()
	draw_grid()
	update_score_display()
	if score_label and score_label.get_parent() == self:  # если Label всё ещё прямой ребёнок Node2D
		var board_center_x = BOARD_OFFSET_X + (BOARD_WIDTH * CELL_SIZE) / 2.0
		var label_half_width = score_label.size.x / 2.0 if score_label.size.x > 0 else 120.0  # запас
		score_label.position = Vector2(
			board_center_x - label_half_width,
			BOARD_OFFSET_Y - 60)
			
func center_board():
	var screen_size = get_viewport().get_visible_rect().size
	var board_width_px = BOARD_WIDTH * CELL_SIZE
	var board_height_px = BOARD_HEIGHT * CELL_SIZE
	
	BOARD_OFFSET_X = max(50, (screen_size.x - board_width_px) / 2)
	BOARD_OFFSET_Y = max(50, (screen_size.y - board_height_px) / 2)
	
	print("Доска позиционирована: X=", BOARD_OFFSET_X, " Y=", BOARD_OFFSET_Y)

func draw_grid():
	# 1. Фон доски (тёмно-серый, чуть светлее твоего)
	var background = ColorRect.new()
	background.color = Color(0.15, 0.15, 0.18, 1.0)  # почти чёрный, но не полностью
	background.position = Vector2(BOARD_OFFSET_X, BOARD_OFFSET_Y)
	background.size = Vector2(BOARD_WIDTH * CELL_SIZE, BOARD_HEIGHT * CELL_SIZE)
	background.z_index = -2
	add_child(background)

	# 2. Сетка (тонкие серые линии между клетками)
	var grid_lines = Line2D.new()
	grid_lines.width = 2
	grid_lines.default_color = Color(0.25, 0.25, 0.30, 0.7)  # тёмно-серый полупрозрачный
	add_child(grid_lines)

	# Горизонтальные линии
	for y in range(BOARD_HEIGHT + 1):
		var py = BOARD_OFFSET_Y + y * CELL_SIZE
		grid_lines.add_point(Vector2(BOARD_OFFSET_X, py))
		grid_lines.add_point(Vector2(BOARD_OFFSET_X + BOARD_WIDTH * CELL_SIZE, py))

	# Вертикальные линии
	for x in range(BOARD_WIDTH + 1):
		var px = BOARD_OFFSET_X + x * CELL_SIZE
		grid_lines.add_point(Vector2(px, BOARD_OFFSET_Y))
		grid_lines.add_point(Vector2(px, BOARD_OFFSET_Y + BOARD_HEIGHT * CELL_SIZE))

	# 3. Внешняя рамка (толще и ярче)
	var border = Line2D.new()
	border.width = 4                # толще
	border.default_color = Color(0.9, 0.9, 1.0, 0.9)  # почти белый с лёгким голубым оттенком
	border.closed = true
	border.add_point(Vector2(BOARD_OFFSET_X, BOARD_OFFSET_Y))
	border.add_point(Vector2(BOARD_OFFSET_X + BOARD_WIDTH * CELL_SIZE, BOARD_OFFSET_Y))
	border.add_point(Vector2(BOARD_OFFSET_X + BOARD_WIDTH * CELL_SIZE, BOARD_OFFSET_Y + BOARD_HEIGHT * CELL_SIZE))
	border.add_point(Vector2(BOARD_OFFSET_X, BOARD_OFFSET_Y + BOARD_HEIGHT * CELL_SIZE))
	add_child(border)

func init_board():
	board = []
	blocks = []
	for y in range(BOARD_HEIGHT):
		board.append([])
		blocks.append([])
		for x in range(BOARD_WIDTH):
			board[y].append(0)
			blocks[y].append(null)

func spawn_starting_blocks():
	print("Создание начальных блоков...")
	for i in range(2):
		spawn_random_block()

func spawn_random_block():
	var empty_cells = []
	for x in range(BOARD_WIDTH):
		for y in range(2):  # Только верхние 2 ряда
			if board[y][x] == 0:
				empty_cells.append(Vector2i(x, y))
	
	if empty_cells.is_empty():
		return false
	
	var cell = empty_cells[randi() % empty_cells.size()]
	var value = 2 if randf() < 0.8 else 4  # Баланс вероятности
	create_block(cell.x, cell.y, value)
	return true

func create_block(x: int, y: int, value: int):
	var block = BLOCK_SCENE.instantiate()
	block.grid_position = Vector2i(x, y)
	block.position = Vector2(
		BOARD_OFFSET_X + x * CELL_SIZE, 
		BOARD_OFFSET_Y + y * CELL_SIZE
	)
	add_child(block)
	block.value = value
	
	board[y][x] = value
	blocks[y][x] = block
	
	print("Блок создан: ", value, " в позиции [", x, ",", y, "]")
	
	block.scale = Vector2(0.1, 0.1)  # Начальный масштаб
	var tween = create_tween()
	tween.tween_property(block, "scale", Vector2(1.0, 1.0), 0.2)

func remove_block(x: int, y: int):
	if blocks[y][x]:
		blocks[y][x].queue_free()
		blocks[y][x] = null
	board[y][x] = 0

func apply_gravity() -> bool:
	var changed = false
	for x in range(BOARD_WIDTH):
		var write_row = BOARD_HEIGHT - 1
		for y in range(BOARD_HEIGHT - 1, -1, -1):
			if board[y][x] != 0:
				if y != write_row:
					# Перемещаем значение и блок
					board[write_row][x] = board[y][x]
					blocks[write_row][x] = blocks[y][x]
					blocks[write_row][x].grid_position = Vector2i(x, write_row)
					
					# Анимация падения
					var tween = create_tween()
					tween.tween_property(blocks[write_row][x], "position", 
						Vector2(BOARD_OFFSET_X + x * CELL_SIZE, BOARD_OFFSET_Y + write_row * CELL_SIZE), 0.2)
					
					board[y][x] = 0
					blocks[y][x] = null
					changed = true
				write_row -= 1
	return changed

func merge_blocks() -> bool:
	var merged = false
	for x in range(BOARD_WIDTH):
		var y = BOARD_HEIGHT - 1
		while y > 0:
			if board[y][x] != 0 and board[y][x] == board[y-1][x] and board[y-1][x] != 0:
				var new_value = board[y][x] * 2
				print("Объединение: ", board[y][x], " + ", board[y-1][x], " = ", new_value)
				
				# Удаляем верхний блок
				remove_block(x, y-1)
				
				# Обновляем нижний
				board[y][x] = new_value
				blocks[y][x].value = new_value
				score += new_value
				blocks[y][x].play_merge_animation()
				merged = true
				# Не уменьшаем y сразу — это позволяет проверить цепочку (например, 2+2=4, затем 4+4=8)
			else:
				y -= 1
	return merged

func process_turn():
	print("\n=== НОВЫЙ ХОД ===")
	var any_change = false
	
	while true:
		var changed_this_loop = false
		
		# Применяем гравитацию до упора
		while apply_gravity():
			changed_this_loop = true
		
		# Слияние (один проход)
		if merge_blocks():
			changed_this_loop = true
		
		if not changed_this_loop:
			break
		
		any_change = true
	
	if any_change:
		print("Изменения произошли, создаем новый блок")
		spawn_random_block()
	else:
		print("Нет изменений")
	if not spawn_random_block():
		if is_game_over():
			print("ИГРА ЗАВЕРШЕНА! Поле заполнено.")
			# Здесь можно добавить UI для конца игры
	print_board_state()

	if any_change:
		print("Изменения произошли, создаем новый блок")
		spawn_random_block()
		update_score_display()   # ← здесь идеально
	else:
		print("Нет изменений")
	
	print_board_state()

func print_board_state():
	print("\nСостояние доски:")
	for y in range(BOARD_HEIGHT):
		var row = ""
		for x in range(BOARD_WIDTH):
			if board[y][x] == 0:
				row += "[  ] "
			else:
				row += "[" + str(board[y][x]) + "] "
		print(row)
	print("")

func is_game_over() -> bool:
	for y in range(BOARD_HEIGHT):
		for x in range(BOARD_WIDTH):
			if board[y][x] == 0:
				return false
	return true

func update_score_display():
	if score_label:
		score_label.text = "Score: " + str(score)
	else:
		print("ОШИБКА: ScoreLabel не найден!")
