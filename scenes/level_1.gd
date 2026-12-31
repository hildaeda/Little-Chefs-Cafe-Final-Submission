extends Control
var hint_tween: Tween

@onready var ingredient_tray = $IngredientTray/GridContainer
@onready var preparation_area = $PreparationArea/SelectedIngredients

var selected_ingredients = []
var burger_textures = {}
var required_ingredients = {
	"TopBun": 1,
	"BottomBun": 1,
	"BeefPatty": 2,
	"Cheese": 2,
	"Lettuce": 1,
	"Tomato": 1,
	"Onion": 1,
	"IceCream": 0
}
var score = 0
var lives = 3
var level_finished = false
var time_left = 20
var order_passed = false
var current_food = "Burger"

func _ready():
	for button in ingredient_tray.get_children():
		button.set_meta("ingredient", str(button.name))
		burger_textures[str(button.name)] = button.texture_normal
		button.pressed.connect(select_ingredient.bind(button))
	$RemoveButton.pressed.connect(remove_ingredient)
	$ServeButton.pressed.connect(validate_order)
	$GameTimer.timeout.connect(update_timer)
	$FoodCompletion/AngryBear.hide()
	$BurgerDisplay.hide()
	$IceCreamDisplay.hide()
	$FoodCompletion.hide()
	$ResultPanel.hide()
	$HintPanel.hide()
	$HintOverlay.hide()
	$BiscuitDisplay.hide()
	$HintPanel/ReadyButton.pressed.connect(close_hint)
	$HintButton.pressed.connect(toggle_hint)
	$ResultPanel/PlayAgainButton.pressed.connect(restart_game)
	$ResultPanel/MainMenuButton.pressed.connect(return_to_menu)
	$FoodCompletion/ContinueButton.pressed.connect(continue_to_result)
	$FoodCompletion/ContinueButton.disabled = true
	$ExitButton.pressed.connect(return_to_menu)
	load_ice_cream_tray()
	current_food = "Ice Cream"
	required_ingredients = {
		"WaferCone": 1,
		"CottonCandy": 1,
		"Strawberry": 0,
		"Chocolate": 0,
		"PinkSprinkles": 1,
		"YellowSprinkles": 0,
		"Cheese": 0,
		"Tomato": 0
	}
	$OrderLabel.text = "Cotton Candy\nIce Cream with \nPink Sprinkles"
	$OrderImage.texture = preload("res://assets/sprites/cotton_candy_order.png")
	start_hint_pulse()
	update_action_buttons()
	
func select_ingredient(button):
	if selected_ingredients.size() >= 9:
		return
		
	$SelectSound.play()
	selected_ingredients.append(button.get_meta("ingredient"))
	
	var ingredient = TextureRect.new()
	ingredient.texture = button.texture_normal
	ingredient.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ingredient.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ingredient.custom_minimum_size = Vector2(75, 50)
	
	preparation_area.add_child(ingredient)
	
	print(selected_ingredients)
	update_action_buttons()
		
func remove_ingredient():
	if selected_ingredients.is_empty():
		return
	$SelectSound.play()
	selected_ingredients.pop_back()

	var last_ingredient = preparation_area.get_child(
		preparation_area.get_child_count() - 1
	)

	preparation_area.remove_child(last_ingredient)
	last_ingredient.queue_free()

	print(selected_ingredients)
	update_action_buttons()
	
func validate_order():
	if level_finished:
		return
	
	level_finished = true
	$GameTimer.stop()
	disable_gameplay()
	
	for ingredient in required_ingredients:
		if selected_ingredients.count(ingredient) != required_ingredients[ingredient]:
			$IncorrectSound.play()
			lives -= 1
			$LivesLabel.text = "Lives: " + str(lives)
			update_hearts()
			$Customer.texture = preload("res://assets/sprites/bear_unhappy.png")
			$OrderLabel.text = "That's not\nmy order!"
			$ChefAssistant.texture = preload("res://assets/sprites/mouse_chef_talk.png")
			$AssistantDialogue.text = "Oops! That's not the right order."
			print("Incorrect Order!")
			await get_tree().create_timer(1.5).timeout
			show_incorrect("Incorrect!")
			return
			
	order_passed = true
	$CorrectSound.play()
	score += 100
	$ScoreLabel.text = "Score: " + str(score)
	$Customer.texture = preload("res://assets/sprites/bear_happy.png")
	$OrderLabel.text = "Yay! My favourite\n" + current_food + "!"
	$ChefAssistant.texture = preload("res://assets/sprites/mouse_chef_happy.png")
	$AssistantDialogue.text = "Great job, Chef!"
	await get_tree().create_timer(1.5).timeout
	$ResultLabel.text = "+100"
	$ResultLabel.show()
	$ResultLabel.modulate =  Color("66be7bff")	
	$ChefDisplay.hide()
	$FoodCompletion.show()

	if current_food == "Ice Cream":
		$BurgerDisplay.hide()
		$BiscuitDisplay.hide()
		$IceCreamDisplay.show()

	elif current_food == "Burger":
		$IceCreamDisplay.hide()
		$BiscuitDisplay.hide()
		$BurgerDisplay.show()

	elif current_food == "Biscuit":
		$IceCreamDisplay.hide()
		$BurgerDisplay.hide()
		$BiscuitDisplay.show()
		
	print("Burger animation completed!")
	$FoodCompletion/ContinueButton.disabled = false
	print("Correct Order!")


func update_timer():
	if level_finished:
		return
	
	time_left -= 1
	if current_food == "Burger" and time_left == 25:
		start_hint_pulse()	
	if current_food == "Biscuit" and time_left == 10:
		start_hint_pulse()	
		
	$TimerLabel.text = "Time: " + str(time_left) + "s"
	if time_left == 10:
		$Customer.texture = preload("res://assets/sprites/bear_impatient.png")
		$OrderLabel.text = "Is my " + current_food + "\nready yet?"
	
	if time_left == 5:
		$WarningSound.play()
		$Customer.texture = preload("res://assets/sprites/bear_angry.png")
		$OrderLabel.text = "I'm getting hangry!"
		$ChefAssistant.texture = preload("res://assets/sprites/mouse_chef_warning.png")
		$AssistantDialogue.text = "Hurry up, Chef! Only 5 seconds left!"
	
	if time_left <= 0:
		level_finished = true
		$GameTimer.stop()
		disable_gameplay()
		
		$Customer.texture = preload("res://assets/sprites/bear_sad.png")
		$OrderLabel.text = "Aww... No " + current_food + "\nfor me."
		
		$IncorrectSound.play()
		lives -= 1
		$LivesLabel.text = "Lives: " + str(lives)
		update_hearts()
		$ChefAssistant.texture = preload("res://assets/sprites/mouse_chef_talk.png")
		$AssistantDialogue.text = "Time's up! Let's try again."
		print("Time's Up!")
		await get_tree().create_timer(1.5).timeout
		show_incorrect("Time's Up!")

func disable_gameplay():
	for button in ingredient_tray.get_children():
		button.disabled = true

	$RemoveButton.disabled = true
	$ServeButton.disabled = true
	$HintButton.disabled = true
	stop_hint_pulse()

func show_result(passed: bool):
	for i in range(3):
		var heart = $ResultPanel/MainMenuButton/ResultLivesContainer.get_child(i)

		if i < lives:
			heart.texture = preload("res://Frank/ui/heart_full.png")
		else:
			heart.texture = preload("res://Frank/ui/heart_empty.png")
	$ResultPanel/ScoreValue.text = str(score)
	$ResultPanel/ResultLives.text = "Lives: " + str(lives)
	
	if passed:
		$ResultPanel/ResultTitle.text = "Passed!"
		$ResultPanel/ResultIcon.texture = preload("res://Frank/ui/icon_correct.png")
		$ResultPanel/ResultExperssion.text = "Great Job!"
		$ResultPanel/ResultExperssion.modulate = Color("66be7bff")
		$ResultPanel/RewardItem.texture = preload("res://Frank/chibi/moon_bear.png")
		$ResultPanel/RewardItem.hide()
		
		if current_food == "Ice Cream":
			$ResultPanel/ResultTitle.text = "Stage 1 Completed!"
			$ResultPanel/RewardDisplay.hide()
			$ResultPanel/RewardItem.texture = preload("res://Frank/chibi/burger_order.png")
			$ResultPanel/RewardItem.show()
			$ResultPanel/RewardLabel.text = "Next Challenge"
			$ResultPanel/RewardType.text = "Double Cheese Burger"
			$ResultPanel/PlayAgainButton.text = "Next Stage"
		elif current_food == "Burger":
			$ResultPanel/ResultTitle.text = "Stage 2 Completed!"
			$ResultPanel/RewardDisplay.hide()
			$ResultPanel/RewardItem.texture = preload("res://assets/sprites/seal_biscuit.png")
			$ResultPanel/RewardItem.show()
			$ResultPanel/RewardLabel.text = "Next Challenge"
			$ResultPanel/RewardType.text = "Seal Biscuit"
			$ResultPanel/PlayAgainButton.text = "Next Stage"
		else:
			$ResultPanel/ResultTitle.text = "Level 1 Completed!"
			$ResultPanel/RewardDisplay.show()
			$ResultPanel/RewardItem.hide()
			$ResultPanel/RewardDisplay/SubViewport/Reward3D.play_reward()
			$RewardSound.play()
			$ResultPanel/RewardLabel.text = "Reward Unlocked"
			$ResultPanel/RewardType.text = "Moon and Rabbit"
			$ResultPanel/PlayAgainButton.text = "Go to Next Level"
	else:
		$ResultPanel/ResultTitle.text = "Failed"
		$ResultPanel/ResultIcon.texture = preload("res://Frank/ui/icon_incorrect.png")
		$ResultPanel/ResultExperssion.text = "Try Again!"
		$ResultPanel/ResultExperssion.modulate =  Color("ef927fff")
		$ResultPanel/RewardItem.texture = preload("res://Frank/chibi/mouse_chef_sad.png")
		$ResultPanel/RewardItem.show()
		$ResultPanel/RewardDisplay.hide()
		$ResultPanel/RewardType.text = "You can do it!"
		if lives > 0:
			$ResultPanel/ResultTitle.text = "Try Again!"
			$ResultPanel/RewardLabel.text = "Keep Going!"
			$ResultPanel/PlayAgainButton.text = "Retry"
		else:
			$ResultPanel/ResultTitle.text = "Game Over!"
			$ResultPanel/RewardLabel.text = "No Lives Left"
			$ResultPanel/PlayAgainButton.text = "Play Again"
	
	$ResultPanel.show()

func restart_game():
	GlobalClick.play()

	if order_passed and current_food == "Ice Cream":
		start_burger_stage()
	elif order_passed and current_food == "Burger":
		start_biscuit_stage()
	elif not order_passed and lives > 0:
		retry_current_stage()
	elif order_passed and current_food == "Biscuit":
		get_tree().change_scene_to_file("res://scenes/level_2_preview.tscn")		
	else:
		get_tree().reload_current_scene()

func return_to_menu():
	GlobalClick.play()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func update_hearts():
	for i in range(3):
		var heart = $LivesContainer.get_child(i)
		if i < lives:
			heart.texture = preload("res://Frank/ui/heart_full.png")
		else:
			heart.texture = preload("res://Frank/ui/heart_empty.png")

func continue_to_result():
	GlobalClick.play()
	$FoodCompletion.hide()
	$BurgerDisplay.hide()
	$IceCreamDisplay.hide()
	$ResultLabel.hide()
	$BiscuitDisplay.hide()
	show_result(order_passed)

func show_incorrect(message: String):
	order_passed = false

	$FoodCompletion/CorrectLabel.text = message
	$FoodCompletion/CorrectIcon.texture = preload("res://Frank/ui/icon_incorrect.png")
	$FoodCompletion/AngryBear.show()
	$FoodCompletion/ServingPlate.hide()
	$FoodCompletion/Sparkling.hide()
	$FoodCompletion/Sparkling2.hide()
	$FoodCompletion/Sparkling3.hide()
	$FoodCompletion/Sparkling4.hide()
	$"FoodCompletion/3DBurger".hide()
	$BiscuitDisplay.hide()
	$BurgerDisplay.hide()
	$IceCreamDisplay.hide()

	#$ResultLabel.text = "0 points"
	$ResultLabel.text = "I'm Hangry!"
	$ResultLabel.show()
	$ResultLabel.modulate = Color("#EF927F")
	$ChefDisplay.hide()
	$FoodCompletion.show()
	$FoodCompletion/ContinueButton.disabled = false
	
func load_ice_cream_tray():
	var ingredients = {
		"WaferCone": preload("res://assets/sprites/wafer_cone.png"),
		"CottonCandy": preload("res://assets/sprites/cottoncany_swirl.png"),
		"Strawberry": preload("res://assets/sprites/strawberry_swirl.png"),
		"Chocolate": preload("res://assets/sprites/chocolate_swirl.png"),
		"PinkSprinkles": preload("res://assets/sprites/pink_sprinkles.png"),
		"YellowSprinkles": preload("res://assets/sprites/yellow_sprinkles.png"),
		"Cheese": burger_textures["Cheese"],
		"Tomato": burger_textures["Tomato"]
	}

	var buttons = ingredient_tray.get_children()
	var ingredient_names = ingredients.keys()

	for i in range(buttons.size()):
		var ingredient_name = ingredient_names[i]
		buttons[i].texture_normal = ingredients[ingredient_name]
		buttons[i].set_meta("ingredient", ingredient_name)
		
func load_burger_tray():
	for button in ingredient_tray.get_children():
		var ingredient_name = str(button.name)
		button.texture_normal = burger_textures[ingredient_name]
		button.set_meta("ingredient", ingredient_name)

func start_burger_stage():
	current_food = "Burger"
	load_burger_tray()

	required_ingredients = {
		"TopBun": 1,
		"BottomBun": 1,
		"BeefPatty": 2,
		"Cheese": 2,
		"Lettuce": 1,
		"Tomato": 1,
		"Onion": 1,
		"IceCream": 0
	}

	$OrderLabel.text = "Double Cheese\nBurger"
	$OrderImage.texture = preload("res://Frank/chibi/burger_order.png")		
	$ResultPanel.hide()
	$FoodCompletion.hide()
	$ResultLabel.hide()

	selected_ingredients.clear()

	for ingredient in preparation_area.get_children():
		preparation_area.remove_child(ingredient)
		ingredient.queue_free()

	level_finished = false
	order_passed = false

	time_left = 30
	$TimerLabel.text = "Time: " + str(time_left) + "s"

	for button in ingredient_tray.get_children():
		button.disabled = false

	$RemoveButton.disabled = false
	$ServeButton.disabled = false

	$Customer.texture = preload("res://assets/sprites/bear_waiting.png")
	$AssistantDialogue.text = "Let's cook, Chef!"

	$ChefDisplay.show()
	$IceCreamDisplay.hide()
	$BurgerDisplay.hide()
	stop_hint_pulse()
	$HintButton.disabled = true
	$HintPanel.hide()
	$HintOverlay.hide()
	$GameTimer.paused = false	
	$GameTimer.start()
	update_action_buttons()
	
func toggle_hint():
	if level_finished:
		return

	GlobalClick.play()
	$GameTimer.paused = true
	disable_gameplay()
	$HintButton.disabled = true
	$HintOverlay.show()
	update_hint()
	$HintPanel.show()
	
func close_hint():
	GlobalClick.play()
	$HintPanel.hide()
	$HintOverlay.hide()
	update_action_buttons()	

	for button in ingredient_tray.get_children():
		button.disabled = false

	$RemoveButton.disabled = false
	$ServeButton.disabled = false
	$GameTimer.paused = false	
	
func update_hint():
	var recipe_text = ""

	for ingredient in required_ingredients:
		var quantity = required_ingredients[ingredient]

		if quantity > 0:
			var ingredient_name = ingredient.capitalize()
			recipe_text += ingredient_name + " × " + str(quantity) + "\n"

	$HintPanel/RecipeList.text = recipe_text.strip_edges()

func retry_current_stage():
	$ResultPanel.hide()
	$FoodCompletion.hide()
	$BurgerDisplay.hide()
	$IceCreamDisplay.hide()
	$ResultLabel.hide()
	$BiscuitDisplay.hide()

	selected_ingredients.clear()

	for ingredient in preparation_area.get_children():
		preparation_area.remove_child(ingredient)
		ingredient.queue_free()

	level_finished = false
	order_passed = false

	if current_food == "Ice Cream":
		time_left = 20
		$OrderLabel.text = "Cotton Candy\nIce Cream with\nPink Sprinkles"

	elif current_food == "Burger":
		time_left = 30
		$OrderLabel.text = "Double Cheese\nBurger"

	elif current_food == "Biscuit":
		time_left = 20
		$OrderLabel.text = "Seal Biscuit"
		
	$TimerLabel.text = "Time: " + str(time_left) + "s"

	for button in ingredient_tray.get_children():
		button.disabled = false

	$RemoveButton.disabled = false
	$ServeButton.disabled = false
	stop_hint_pulse()

	if current_food == "Ice Cream":
		start_hint_pulse()
	else:
		$HintButton.disabled = true
	$HintPanel.hide()
	$HintOverlay.hide()

	$Customer.texture = preload("res://assets/sprites/bear_waiting.png")
	$AssistantDialogue.text = "Let's try again, Chef!"
	$ChefDisplay.show()

	$FoodCompletion/CorrectLabel.text = "Correct!"
	$FoodCompletion/CorrectIcon.texture = preload("res://Frank/ui/icon_correct.png")
	$FoodCompletion/AngryBear.hide()
	$FoodCompletion/ServingPlate.show()
	$FoodCompletion/Sparkling.show()
	$FoodCompletion/Sparkling2.show()
	$FoodCompletion/Sparkling3.show()
	$FoodCompletion/Sparkling4.show()
	$FoodCompletion/ContinueButton.disabled = true

	$GameTimer.paused = false
	$GameTimer.start()
	update_action_buttons()
	
func start_hint_pulse():
	stop_hint_pulse()
	$HintButton.disabled = false
	hint_tween = create_tween().set_loops()
	hint_tween.tween_property(
		$HintButton, "modulate:a", 0.45, 0.6
	)
	hint_tween.tween_property(
		$HintButton, "modulate:a", 1.0, 0.6
	)

func stop_hint_pulse():
	if hint_tween and hint_tween.is_valid():
		hint_tween.kill()

	$HintButton.modulate.a = 1.0	

func load_biscuit_tray():
	var ingredients = {
		"Biscuit": preload("res://assets/sprites/biscuit.png"),
		"SealCream": preload("res://assets/sprites/seal_cream.png"),
		"Strawberry": preload("res://assets/sprites/strawberry.png"),
		"WhippedCream": preload("res://assets/sprites/whipped_cream.png"),
		"CottonCandy": preload("res://assets/sprites/cottoncany_swirl.png"),
		"Chocolate": preload("res://assets/sprites/chocolate_swirl.png"),
		"PinkSprinkles": preload("res://assets/sprites/pink_sprinkles.png"),
		"YellowSprinkles": preload("res://assets/sprites/yellow_sprinkles.png")
	}

	var buttons = ingredient_tray.get_children()
	var ingredient_names = ingredients.keys()

	for i in range(buttons.size()):
		var ingredient_name = ingredient_names[i]
		buttons[i].texture_normal = ingredients[ingredient_name]
		buttons[i].set_meta("ingredient", ingredient_name)

func start_biscuit_stage():
	current_food = "Biscuit"

	required_ingredients = {
		"Biscuit": 2,
		"SealCream": 1,
		"Strawberry": 1,
		"WhippedCream": 1,
		"CottonCandy": 0,
		"Chocolate": 0,
		"PinkSprinkles": 0,
		"YellowSprinkles": 0
	}

	load_biscuit_tray()
	retry_current_stage()

	time_left = 20
	$TimerLabel.text = "Time: 20s"
	$OrderLabel.text = "I want a\nSeal Biscuit!"
	$OrderImage.texture = preload("res://assets/sprites/seal_biscuit.png")
	$AssistantDialogue.text = "Let's bake, Chef!"

	stop_hint_pulse()
	$HintButton.disabled = true			
	
func update_action_buttons():
	var has_ingredients = not selected_ingredients.is_empty()

	$ServeButton.disabled = not has_ingredients or level_finished
	$RemoveButton.disabled = not has_ingredients or level_finished
