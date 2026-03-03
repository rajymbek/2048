extends Node2D

@onready var game_board = $GameBoard

func _ready():
	print("=== MAIN ГОТОВ ===")
	if game_board:
		print("GameBoard найден, можно играть!")
	else:
		print("GameBoard не найден!")

	# Обрабатываем нажатия клавиш
func _input(event):
	# Используем встроенное действие ui_up вместо move_up
	if event.is_action_pressed("ui_up"):
		print("Нажата клавиша вверх!")
		if game_board:
			game_board.process_turn()
		else:
			print("Ошибка: GameBoard не найден!")
