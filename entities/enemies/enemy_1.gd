extends CharacterBody2D

@export var health = 100
@export var speed = 100.0 # 巡逻速度

func _physics_process(delta: float) -> void:
	# 1. 施加重力
	if not is_on_floor():
		# Godot 4.4 推荐写法：获取项目设置的全局重力
		velocity += get_gravity() * delta

	# 2. 简单的巡逻 AI (可选)
	# 如果你想让它动，就给 velocity.x 赋值
	# velocity.x = speed 

	# 3. 执行移动和碰撞检测
	move_and_slide()

# 被玩家砍中时调用的函数
func take_damage(amount: int):
	health -= amount
	print("敌人受伤，剩余：", health)
	
	# 受击反馈（小跳一下或红光）
	velocity.y = -200 # 受击时往上弹一下，更有打击感
	
	if health <= 0:
		queue_free()
