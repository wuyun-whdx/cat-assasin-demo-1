extends KinematicBody2D

enum State{ NORMAL, DASH, ATTACK, ATTACK_UP, ATTACK_DOWN, ATTACK_JUMP,
			HURT, DIE_1, DIE_2, HEAL, HEIBO, SHANGHOU, XIAZA_XULI, 
			XIAZA_GUOCHENG, XIAZA_LUODI, SCARED }

var currentState = State.NORMAL
var isStateNew = true

var velocity = Vector2.ZERO
var gravity = 580
var horizontalAcceleration = 2000
var maxHorizontalSpeed = 110
var jumpSpeed = 280
var jumpSpeed_2 = 250
var jumpHigher = 4
var maxDashSpeed = 400
var canDash = true
var canDoubleJump = true
export var isDoubleJumping = false
var attack_index = 0
var hurt_direction : String

func _ready():
	pass

func _process(delta):
	match currentState:
		State.NORMAL:
			process_normal(delta)
		State.SCARED:
			process_scared(delta)
		State.DASH:
			process_dash(delta)
		State.ATTACK:
			process_attack(delta)
		State.ATTACK_UP:
			process_attack_up(delta)
		State.ATTACK_DOWN:
			process_attack_down(delta)
		State.ATTACK_JUMP:
			process_attack_jump(delta)
		State.HURT:
			process_hurt(delta)
		State.DIE_1:
			process_die_1(delta)
		State.DIE_2:
			process_die_2(delta)
		State.HEAL:
			process_heal(delta)
		State.HEIBO:
			process_heibo(delta)
		State.SHANGHOU:
			process_shanghou(delta)
		State.XIAZA_XULI:
			process_xiaza_xuli(delta)
		State.XIAZA_GUOCHENG:
			process_xiaza_guocheng(delta)
		State.XIAZA_LUODI:
			process_xiaza_luodi(delta)
	isStateNew = false

func change_state(newState):
	currentState = newState
	isStateNew = true

func get_movement_vector():
	var moveVector = Vector2.ZERO
	moveVector.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	moveVector.y = -1 if Input.is_action_just_pressed("jump") else 0
	return moveVector

func update_animation():
	var moveVector = get_movement_vector()
	if !is_on_floor():
		if isDoubleJumping == true:
			$AnimationPlayer.play("二段跳")
		else:
			if velocity.y < 0:
				$AnimationPlayer.play("跳跃")
			if velocity.y > 11:
				$AnimationPlayer.play("下落")
	elif moveVector.x != 0:
		if Input.is_action_pressed("heal"):
			if $"/root/PlayerSoul".PlayerSoul >= 3:
				call_deferred("change_state", State.HEAL)
		$AnimationPlayer.play("移动")
	else:
		if Input.is_action_pressed("heal"):
			if $"/root/PlayerSoul".PlayerSoul >= 3:
				call_deferred("change_state", State.HEAL)
		$AnimationPlayer.play("站立")

func turn_direction():
	var moveVector = get_movement_vector()
	if moveVector.x != 0:
		$SpriteArea.scale.x = 1 if moveVector.x > 0 else -1
		$HurtboxArea.scale.x = 1 if moveVector.x > 0 else -1
		$Attack_1.scale.x = 1 if moveVector.x > 0 else -1
		$Attack_2.scale.x = 1 if moveVector.x > 0 else -1
		$Attack_Up.scale.x = 1 if moveVector.x > 0 else -1
		$Attack_Down.scale.x = 1 if moveVector.x > 0 else -1
		$CollisionPolygon2D.scale.x = 1 if moveVector.x > 0 else -1

func apply_gravity_movement(delta):
	var moveVector = get_movement_vector()
	velocity.x += moveVector.x * horizontalAcceleration * delta
	#clamp(value, minvalue, maxvalue)
	velocity.x = clamp(velocity.x , -maxHorizontalSpeed, maxHorizontalSpeed)
	if moveVector.x == 0:
		#lerp(a,b,t)
		#pow(a,b)
		velocity.x = lerp(0, velocity.x, pow(2, -50 * delta))
	
	velocity.y += gravity * delta
	
	velocity = move_and_slide(velocity, Vector2.UP)

func player_change_state_to_scared():
	call_deferred("change_state", State.SCARED)

func process_scared(delta):
	if isStateNew:
		var boss = get_node("/root/MainScene/Enemy/Boss")
		$AnimationPlayer.play("抬头")
		$SpriteArea.scale.x = 1 if boss.position.x > position.x else -1
		$HurtboxArea.scale.x = 1 if boss.position.x > position.x else -1
		$Attack_1.scale.x = 1 if boss.position.x > position.x else -1
		$Attack_2.scale.x = 1 if boss.position.x > position.x else -1
		$Attack_Up.scale.x = 1 if boss.position.x > position.x else -1
		$Attack_Down.scale.x = 1 if boss.position.x > position.x else -1
		$CollisionPolygon2D.scale.x = 1 if boss.position.x > position.x else -1
		velocity.x = -200 if boss.position.x > position.x else 200
	velocity.x = lerp(0, velocity.x, pow(2, -10 * delta))
	velocity.y += gravity * delta
	velocity = move_and_slide(velocity, Vector2.UP)
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.NORMAL)

func process_normal(delta):
	var moveVector = get_movement_vector()
	velocity.x += moveVector.x * horizontalAcceleration * delta
	#clamp(value, minvalue, maxvalue)
	velocity.x = clamp(velocity.x , -maxHorizontalSpeed, maxHorizontalSpeed)
	if moveVector.x == 0:
		#lerp(a,b,t)
		#pow(a,b)
		velocity.x = lerp(0, velocity.x, pow(2, -50 * delta))
	
	if moveVector.y == -1:
		if is_on_floor():
			velocity.y = jumpSpeed * moveVector.y
		elif canDoubleJump == true:
			velocity.y = jumpSpeed_2 * moveVector.y
			isDoubleJumping = true
			canDoubleJump = false
	if velocity.y < 0 and !Input.is_action_pressed("jump"):
		velocity.y += jumpHigher * delta * gravity
	
	velocity.y += gravity * delta
	
	velocity = move_and_slide(velocity, Vector2.UP)
	
	update_animation()
	turn_direction()
	
	if is_on_floor():
		canDash = true
		canDoubleJump = true
	
	if Input.is_action_just_pressed("dash") and canDash == true:
		call_deferred("change_state", State.DASH)
	if Input.is_action_just_pressed("attack") and $AttackTimer.is_stopped():
		call_deferred("change_state", State.ATTACK)
	if Input.is_action_just_pressed("attack") and Input.get_action_strength("move_up") and $AttackTimer.is_stopped():
		call_deferred("change_state", State.ATTACK_UP)
	if Input.is_action_just_pressed("attack") and Input.get_action_strength("move_down") and $AttackTimer.is_stopped() and !is_on_floor():
		call_deferred("change_state", State.ATTACK_DOWN)
	if Input.is_action_just_pressed("fashu") and $"/root/PlayerSoul".PlayerSoul >= 3:
		call_deferred("change_state", State.HEIBO)
	if Input.is_action_just_pressed("fashu") and Input.get_action_strength("move_up") and $"/root/PlayerSoul".PlayerSoul >= 3:
		call_deferred("change_state", State.SHANGHOU)
	if Input.is_action_just_pressed("fashu") and Input.get_action_strength("move_down") and $"/root/PlayerSoul".PlayerSoul >= 3:
		call_deferred("change_state", State.XIAZA_XULI)

func process_dash(delta):
	if isStateNew:
		var hasBlackDash = $BlackDash.hasBlackDash
		turn_direction()
		canDash = false
		var moveVector = get_movement_vector()
		var velocityMod = 1
		if moveVector.x != 0:
			#sign(x),if x < 0,return -,if x > 0,return +,if x = 0,return 0
			velocityMod = sign(moveVector.x)
		else:
			velocityMod = 1 if $SpriteArea.scale.x == 1 else -1
		velocity.x = velocityMod * maxDashSpeed
		velocity.y = 0
		if hasBlackDash == true:
			$HurtboxArea/Hurtbox.disabled = true
			$BlackDash.spawn_blackdash()
			$AnimationPlayer.play("黑冲")
		else:
			$AnimationPlayer.play("冲刺")
	velocity.x = lerp(0, velocity.x, pow(2, -6 * delta))
	velocity = move_and_slide(velocity, Vector2.UP)
	if !$AnimationPlayer.is_playing():
		if $WudiTimer.is_stopped() and $XiazaWudiTimer.is_stopped():
			$HurtboxArea/Hurtbox.disabled = false
		call_deferred("change_state", State.NORMAL)

func process_attack(delta):
	if isStateNew:
		turn_direction()
		if attack_index == 0:
			$AnimationPlayer.play("横劈1")
		else:
			$AnimationPlayer.play("横劈2")
	if !$AnimationPlayer.is_playing():
		$AttackTimer.start()
		if attack_index == 0:
			attack_index = 1
		else:
			attack_index = 0
		call_deferred("change_state", State.NORMAL)
	if Input.is_action_just_pressed("dash") and canDash == true:
		call_deferred("change_state", State.DASH)
	apply_gravity_movement(delta)

func process_attack_up(delta):
	if isStateNew:
		turn_direction()
		$AnimationPlayer.play("上劈")
	if !$AnimationPlayer.is_playing():
		$AttackTimer.start()
		call_deferred("change_state", State.NORMAL)
	if Input.is_action_just_pressed("dash") and canDash == true:
		call_deferred("change_state", State.DASH)
	apply_gravity_movement(delta)

func process_attack_down(delta):
	if isStateNew:
		turn_direction()
		$AnimationPlayer.play("下劈")
	if !$AnimationPlayer.is_playing():
		$AttackTimer.start()
		call_deferred("change_state", State.NORMAL)
	if Input.is_action_just_pressed("dash") and canDash == true:
		call_deferred("change_state", State.DASH)
	apply_gravity_movement(delta)

func process_attack_jump(delta):
	if isStateNew:
		canDash = true
		canDoubleJump = true
		velocity.x = 0
		velocity.y = -260
		$AnimationPlayer.play("下劈")
	if velocity.y >= -130:
		call_deferred("change_state", State.NORMAL)
	if Input.is_action_just_pressed("dash") and canDash == true:
		call_deferred("change_state", State.DASH)
	apply_gravity_movement(delta)

func _on_HurtboxArea_area_entered(area):
	$"/root/PlayerHealthBar".PlayerHealth -= 5
	$"/root/PlayerHealthBar".refresh_player_health()
	if area.global_position.x > global_position.x:
		hurt_direction = "left"
	else:
		hurt_direction = "right"
	if $"/root/PlayerHealthBar".PlayerHealth <= 0:
		call_deferred("change_state", State.DIE_1)
	else:
		call_deferred("change_state", State.HURT)

func wudi():
	$HurtboxArea/Hurtbox.disabled = true
	$WudiTimer.start()
	while true:
		$SpriteArea/Sprite.visible = false
		yield(get_tree().create_timer(0.06), "timeout")
		$SpriteArea/Sprite.visible = true
		yield(get_tree().create_timer(0.06), "timeout")
		if $WudiTimer.is_stopped() and $XiazaWudiTimer.is_stopped() and $PindaoWudiTimer.is_stopped():
			$HurtboxArea/Hurtbox.disabled = false
			break

func process_hurt(delta):
	if isStateNew:
		wudi()
		velocity.x = -150 if hurt_direction == "left" else 150
		velocity.y = -150
		$SpriteArea.scale.x = 1 if hurt_direction == "left" else -1
		$HurtboxArea.scale.x = 1 if hurt_direction == "left" else -1
		$Attack_1.scale.x = 1 if hurt_direction == "left" else -1
		$Attack_2.scale.x = 1 if hurt_direction == "left" else -1
		$Attack_Up.scale.x = 1 if hurt_direction == "left" else -1
		$Attack_Down.scale.x = 1 if hurt_direction == "left" else -1
		$CollisionPolygon2D.scale.x = 1 if hurt_direction == "left" else -1
		$"/root/MainScene/GameCamera".player_hurt()
		$AnimationPlayer.play("受击")
	velocity.y += gravity * delta
	velocity = move_and_slide(velocity, Vector2.UP)
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.NORMAL)

func process_die_1(delta):
	if isStateNew:
		$"/root/MainScene/GameCamera".player_die()
		$HurtboxArea/Hurtbox.disabled = true
		$AnimationPlayer.play("死亡1")
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.DIE_2)

func process_die_2(delta):
	if isStateNew:
		$AnimationPlayer.play("死亡2")

func process_heal(delta):
	if isStateNew:
		$AnimationPlayer.play("回血")
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.NORMAL)

func heal():
	$"/root/PlayerSoul".PlayerSoul -= 3
	$"/root/PlayerSoul".refresh_player_soul()
	$"/root/PlayerHealthBar".PlayerHealth += 5
	$"/root/PlayerHealthBar".refresh_player_health()

func process_heibo(delta):
	if isStateNew:
		$"/root/PlayerSoul".PlayerSoul -= 3
		$"/root/PlayerSoul".refresh_player_soul()
		turn_direction()
		velocity = Vector2.ZERO
		$AnimationPlayer.play("黑波")
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.NORMAL)

func spawn_heibo():
	$"/root/MainScene/GameCamera".camera_shake_big()
	var fashu_spawner = get_node("/root/MainScene/Player/FashuSpawner")
	if $SpriteArea.scale.x == 1:
		fashu_spawner.spawn_heibo_right()
		position.x -= 5
	else:
		fashu_spawner.spawn_heibo_left()
		position.x += 5

func process_shanghou(delta):
	if isStateNew:
		$"/root/PlayerSoul".PlayerSoul -= 3
		$"/root/PlayerSoul".refresh_player_soul()
		turn_direction()
		velocity = Vector2.ZERO
		$AnimationPlayer.play("上吼")
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.NORMAL)

func spawn_shanghou():
	$"/root/MainScene/GameCamera".camera_shake_big()
	var fashu_spawner = get_node("/root/MainScene/Player/FashuSpawner")
	fashu_spawner.spawn_shanghou()

func process_xiaza_xuli(delta):
	if isStateNew:
		$"/root/MainScene/GameCamera".camera_shake_big()
		$"/root/PlayerSoul".PlayerSoul -= 3
		$"/root/PlayerSoul".refresh_player_soul()
		velocity = Vector2.ZERO
		$AnimationPlayer.play("下砸蓄力")
	if !$AnimationPlayer.is_playing():
		call_deferred("change_state", State.XIAZA_GUOCHENG)

func process_xiaza_guocheng(delta):
	if isStateNew:
		$HurtboxArea/Hurtbox.disabled = true
		$AnimationPlayer.play("下砸下落过程")
		velocity.y = 600
	velocity.y += gravity * delta
	velocity = move_and_slide(velocity, Vector2.UP)
	if is_on_floor():
		$"/root/MainScene/GameCamera".camera_shake_big()
		call_deferred("change_state", State.XIAZA_LUODI)

func process_xiaza_luodi(delta):
	if isStateNew:
		$AnimationPlayer.play("下砸落地")
		velocity = Vector2.ZERO
	if !$AnimationPlayer.is_playing():
		call_deferred("xiaza_wudi")
		call_deferred("change_state", State.NORMAL)

func spawn_xiaza():
	var fashu_spawner = get_node("/root/MainScene/Player/FashuSpawner")
	fashu_spawner.spawn_xiaza()

func xiaza_wudi():
	$HurtboxArea/Hurtbox.disabled = true
	$XiazaWudiTimer.start()

func _on_Attack_1_area_entered(area):
	if area.name == "DaoguangHitboxArea":
		var pos1 = global_position
		var pos2 = area.global_position
		var effect_pos = (pos1 + pos2) / 2
		$"/root/MainScene/TexiaoSpawner".spawn_pindao_texiao(effect_pos)
		$"/root/MainScene/GameCamera".pindao()
		if randf() > 0.5:
			$AudioStreamPlayer_Pindao.play()
		else:
			$AudioStreamPlayer_Pindao2.play()
		call_deferred("pindao_wudi")
	else:
		$"/root/PlayerSoul".PlayerSoul += 1
		$"/root/PlayerSoul".refresh_player_soul()
		if $SpriteArea.scale.x == 1:
			global_position.x -= 5
		else:
			global_position.x += 5


func _on_Attack_2_area_entered(area):
	if area.name == "DaoguangHitboxArea":
		var pos1 = global_position
		var pos2 = area.global_position
		var effect_pos = (pos1 + pos2) / 2
		$"/root/MainScene/TexiaoSpawner".spawn_pindao_texiao(effect_pos)
		$"/root/MainScene/GameCamera".pindao()
		if randf() > 0.5:
			$AudioStreamPlayer_Pindao.play()
		else:
			$AudioStreamPlayer_Pindao2.play()
		call_deferred("pindao_wudi")
	else:
		$"/root/PlayerSoul".PlayerSoul += 1
		$"/root/PlayerSoul".refresh_player_soul()
		if $SpriteArea.scale.x == 1:
			global_position.x -= 5
		else:
			global_position.x += 5


func _on_Attack_Up_area_entered(area):
	if area.name == "DaoguangHitboxArea":
		var pos1 = global_position
		var pos2 = area.global_position
		var effect_pos = (pos1 + pos2) / 2
		$"/root/MainScene/TexiaoSpawner".spawn_pindao_texiao(effect_pos)
		$"/root/MainScene/GameCamera".pindao()
		if randf() > 0.5:
			$AudioStreamPlayer_Pindao.play()
		else:
			$AudioStreamPlayer_Pindao2.play()
		call_deferred("pindao_wudi")
	else:
		$"/root/PlayerSoul".PlayerSoul += 1
		$"/root/PlayerSoul".refresh_player_soul()


func _on_Attack_Down_area_entered(area):
	if area.name == "DaoguangHitboxArea":
		var pos1 = global_position
		var pos2 = area.global_position
		var effect_pos = (pos1 + pos2) / 2
		$"/root/MainScene/TexiaoSpawner".spawn_pindao_texiao(effect_pos)
		$"/root/MainScene/GameCamera".pindao()
		if randf() > 0.5:
			$AudioStreamPlayer_Pindao.play()
		else:
			$AudioStreamPlayer_Pindao2.play()
		call_deferred("pindao_wudi")
	else:
		$"/root/PlayerSoul".PlayerSoul += 1
		$"/root/PlayerSoul".refresh_player_soul()
	call_deferred("change_state", State.ATTACK_JUMP)

func pindao_wudi():
	$HurtboxArea/Hurtbox.disabled = true
	$PindaoWudiTimer.start()

func _on_XiazaWudiTimer_timeout():
	if $WudiTimer.is_stopped() and $XiazaWudiTimer.is_stopped() and $PindaoWudiTimer.is_stopped():
		$HurtboxArea/Hurtbox.disabled = false


func _on_PindaoWudiTimer_timeout():
	if $WudiTimer.is_stopped() and $XiazaWudiTimer.is_stopped() and $PindaoWudiTimer.is_stopped():
		$HurtboxArea/Hurtbox.disabled = false
