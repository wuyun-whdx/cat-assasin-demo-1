extends CanvasLayer

var PlayerHealth = 45

func _ready():
	PlayerHealth = 45
	refresh_player_health()

func refresh_player_health():
	if PlayerHealth == 0:
		$AnimationPlayer.play("0")
	if PlayerHealth == 5:
		$AnimationPlayer.play("1")
	if PlayerHealth == 10:
		$AnimationPlayer.play("2")
	if PlayerHealth == 15:
		$AnimationPlayer.play("3")
	if PlayerHealth == 20:
		$AnimationPlayer.play("4")
	if PlayerHealth == 25:
		$AnimationPlayer.play("5")
	if PlayerHealth == 30:
		$AnimationPlayer.play("6")
	if PlayerHealth == 35:
		$AnimationPlayer.play("7")
	if PlayerHealth == 40:
		$AnimationPlayer.play("8")
	if PlayerHealth == 45:
		$AnimationPlayer.play("9")
	if PlayerHealth < 0:
		PlayerHealth = 0
		$AnimationPlayer.play("0")
	if PlayerHealth > 45:
		PlayerHealth = 45
		$AnimationPlayer.play("9")
