extends CharacterBody2D

enum SkeletonState{
	walk,
	attack,
	damage
}

const BALA = preload("uid://cwq43j7tqqtlv") # Confira se esse caminho existe

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_detector: RayCast2D = $WallDetector
@onready var player_detector: RayCast2D = $PlayerDetector
@onready var bala_posicao_inicial: Node2D = $BalaPosicaoInicial

const SPEED = 20.0
const JUMP_VELOCITY = -400.0

var status: SkeletonState
var direction = 1
var prev_anim_frame := -1
var vida_inimigo := 3 # Vida do Inimigo

func _ready() -> void:
	go_to_walk_state()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	match status:
		SkeletonState.walk:
			walk_state(delta)
		SkeletonState.attack:
			attack_state(delta)
		SkeletonState.damage:
			damage_state(delta)
	
	move_and_slide()
	prev_anim_frame = anim.frame

func go_to_attacks_state():
	status = SkeletonState.attack
	anim.play("Ataque")
	velocity = Vector2.ZERO
	throw_bone()

func go_to_walk_state():
	status = SkeletonState.walk
	anim.play("Andar")
	
func go_to_damage_state():
	status = SkeletonState.damage
	anim.play("Dano")
	
func walk_state(_delta):
	velocity.x = SPEED * direction
	
	if wall_detector.is_colliding():
		scale.x *= -1
		direction *= -1
		
	if player_detector.is_colliding():
		go_to_attacks_state()
		return
	
func attack_state(_delta):
	if not player_detector.is_colliding():
		go_to_walk_state()
		return

	if anim.animation == "Ataque" and anim.frame == 0 and prev_anim_frame != 0:
		throw_bone()
	
func damage_state(_delta):
	pass

# --- FUNÇÃO DE RECEBER DANO ---
func take_damage():
	vida_inimigo -= 1
	print("Inimigo atingido! Vida restante: ", vida_inimigo)
	
	modulate = Color(1, 0, 0) # Pisca vermelho
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1)
	
	if vida_inimigo <= 0:
		queue_free() # Morre
	
func throw_bone():
	# Verifica se a bala existe antes de instanciar
	if BALA:
		var new_bala = BALA.instantiate()
		add_sibling(new_bala)
		new_bala.position = bala_posicao_inicial.global_position
		new_bala.set_direction(self.direction)

func _on_animated_sprite_2d_animation_finished() -> void:
	pass
