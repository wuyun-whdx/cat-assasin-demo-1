extends CharacterBody2D

# --- 1. 定义状态与变量 ---
enum State { NORMAL, DASH, ATTACK }
var current_state = State.NORMAL

# 基础跳跃
var jump_count = 0
const MAX_JUMPS = 2
const SPEED = 300.0
const JUMP_VELOCITY = -300.0
const MIN_JUMP_VELOCITY = -100.0

# 冲刺
const DASH_SPEED = 800.0
const DASH_DURATION = 0.25
var can_dash = true
var has_dashed_in_air = false

# 攻击逻辑
var next_attack_is_two = false 

@onready var sprite = $AnimatedSprite2D
# 获取两个不同的多边形碰撞盒
@onready var poly1 = $AttackArea/attack1
@onready var poly2 = $AttackArea/attack2

# --- 2. 核心调度 ---
func _physics_process(delta: float) -> void:
	match current_state:
		State.NORMAL:
			process_normal(delta)
		State.DASH:
			process_dash(delta)
		State.ATTACK:
			process_attack(delta)

# --- 3. 正常状态逻辑 ---
func process_normal(delta: float):
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0
		has_dashed_in_air = false

	# 攻击触发
	if Input.is_action_just_pressed("attack"):
		change_state(State.ATTACK)
		return

	# 冲刺触发
	if Input.is_action_just_pressed("dash") and can_dash:
		if is_on_floor() or not has_dashed_in_air:
			change_state(State.DASH)
			return

	# 跳跃逻辑 (支持二段跳)
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jump_count = 1
			sprite.play("jump")
		elif jump_count < MAX_JUMPS:
			velocity.y = JUMP_VELOCITY
			jump_count += 1
			sprite.play("double_jump")

	if Input.is_action_just_released("jump") and velocity.y < MIN_JUMP_VELOCITY:
		velocity.y = MIN_JUMP_VELOCITY

	# 左右移动
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		sprite.flip_h = direction < 0
		# 让整个攻击区域跟随转身
		$AttackArea.scale.x = -1 if sprite.flip_h else 1
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	update_animations(direction)
	move_and_slide()

# --- 4. 冲刺逻辑 ---
func process_dash(_delta: float):
	move_and_slide()

# --- 5. 攻击逻辑 ---
func process_attack(_delta: float):
	velocity.x = move_toward(velocity.x, 0, 10)
	move_and_slide()

# --- 6. 状态切换核心 ---
func change_state(new_state: State):
	current_state = new_state
	match new_state:
		State.NORMAL:
			# 回到正常状态，关闭所有伤害多边形
			poly1.disabled = true
			poly2.disabled = true
		
		State.DASH:
			can_dash = false
			if not is_on_floor(): has_dashed_in_air = true
			var dash_dir = -1 if sprite.flip_h else 1
			velocity.x = dash_dir * DASH_SPEED
			velocity.y = 0
			sprite.play("dash")
			start_dash_timer()
			
		State.ATTACK:
			# 每次攻击前先确保多边形是关着的
			poly1.disabled = true
			poly2.disabled = true
			
			if next_attack_is_two:
				sprite.play("attack2")
			else:
				sprite.play("attack1")
			
			next_attack_is_two = !next_attack_is_two
			var atk_dir = -1 if sprite.flip_h else 1
			velocity.x = atk_dir * 100

# --- 7. 核心信号关联 (精准帧判定) ---

# 当换帧时触发
func _on_animated_sprite_2d_frame_changed() -> void:
	if current_state == State.ATTACK:
		# 情况 A：正在播放第一式
		if sprite.animation == "attack1":
			# 第 1 帧开始伤害，第 2 帧保持，第 3 帧（播完前）关闭
			if sprite.frame == 1:
				poly1.disabled = false
			elif sprite.frame == 3: # 只有3帧的话，这行是保险
				poly1.disabled = true
				
		# 情况 B：正在播放第二式
		elif sprite.animation == "attack2":
			if sprite.frame == 1:
				poly2.disabled = false
			elif sprite.frame == 3:
				poly2.disabled = true

# 当动画播放结束
func _on_animated_sprite_2d_animation_finished() -> void:
	if current_state == State.ATTACK:
		change_state(State.NORMAL)

# --- 8. 辅助 ---
func start_dash_timer():
	await get_tree().create_timer(DASH_DURATION).timeout
	if current_state == State.DASH:
		change_state(State.NORMAL)
	await get_tree().create_timer(0.25).timeout
	can_dash = true

func update_animations(direction):
	if current_state != State.NORMAL: return
	if sprite.animation == "double_jump" and sprite.is_playing(): return

	if is_on_floor():
		if direction == 0: sprite.play("icon")
		else: sprite.play("move")
	else:
		if velocity.y < 0:
			if sprite.animation != "double_jump": sprite.play("jump")
		else:
			sprite.play("fall")
			
# 当你的刀光（Area2D）碰到了任何“物理实体（Body）”时触发
func _on_attack_area_body_entered(body: Node2D) -> void:
	# 检查这个实体是不是我们要打的敌人
	# 只要这个实体上有 take_damage 这个函数，我们就调用它
	if body.has_method("take_damage"):
		body.take_damage(50) # 每一刀扣 50 血
