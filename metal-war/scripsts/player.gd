extends CharacterBody2D

# --- CONFIGURAÇÕES E REFERÊNCIAS ---
# Caminho da bala (Baseado na sua pasta 'Entites')
const BALA_CENA = preload("res://Entites/bala_player.tscn")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: TextureProgressBar = $CanvasLayer/HealthBar
@onready var label_vida: Label = $CanvasLayer/HealthBar/Label
@onready var invencibilidade_timer: Timer = $Timer
@onready var hitbox: Area2D = $Hitbox
@onready var muzzle: Node2D = $BalaPosicaoInicialPlayer

const SPEED = 80.0
const JUMP_VELOCITY = -250.0

var max_health := 5
var current_health := 5
var pode_tomar_dano := true # Controla a invencibilidade

func _ready():
	# Configuração inicial da Barra de Vida
	health_bar.visible = true
	health_bar.max_value = max_health
	health_bar.value = current_health
	
	# Configuração inicial do Texto da Vida
	if label_vida:
		label_vida.text = str(current_health) + " ❤️"
	
	# Conecta o sinal do Timer via código
	if invencibilidade_timer:
		invencibilidade_timer.timeout.connect(_on_invencibilidade_timeout)

func _physics_process(delta: float) -> void:
	# --- GRAVIDADE ---
	if not is_on_floor():
		velocity += get_gravity() * delta

	# --- PULO ---
	if Input.is_action_just_pressed("up") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# --- MOVIMENTO ---
	var direction := Input.get_axis("left", "right")
	if direction != 0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# --- ANIMAÇÕES ---
	if is_on_floor():
		if direction > 0:
			anim.flip_h = false
			anim.play("Andar")
		elif direction < 0:
			anim.flip_h = true
			anim.play("Andar")
		else:
			anim.play("Parado")
	else:
		anim.play("Pulo")

	# --- TIRO (Ação configurada como 'click_shoot') ---
	if Input.is_action_just_pressed("click_shoot"):
		shoot()

	move_and_slide()
	
	# --- DANO CONTÍNUO ---
	if pode_tomar_dano:
		check_enemy_collision()

# --- FUNÇÃO DE ATIRAR ---
func shoot():
	if not BALA_CENA:
		print("Erro: Cena da bala não carregada!")
		return
		
	var bullet = BALA_CENA.instantiate()
	
	# Define a direção da bala baseado no lado que o player olha
	if anim.flip_h: 
		bullet.set_direction(-1)
		# Ajuste para a bala sair da ponta da arma quando virado p/ esquerda
		bullet.position = muzzle.global_position + Vector2(-10, 0) 
	else:
		bullet.set_direction(1)
		bullet.position = muzzle.global_position
		
	# Adiciona a bala na cena do jogo
	get_parent().add_child(bullet)

# --- FUNÇÕES DE DANO E VIDA ---
func check_enemy_collision():
	# Verifica se ainda tem algum inimigo tocando na Hitbox
	var areas = hitbox.get_overlapping_areas()
	for area in areas:
		if area.is_in_group("enemy") or area.is_in_group("enemy_bullet"):
			take_hit()
			return 

func take_hit():
	if not pode_tomar_dano: return # Se estiver invencível, não faz nada
	
	current_health -= 1
	current_health = clamp(current_health, 0, max_health)
	
	# Atualiza Barra e Texto
	health_bar.value = current_health
	if label_vida:
		label_vida.text = str(current_health) + " ❤️"

	print("Vida:", current_health)
	
	if current_health <= 0:
		die()
	else:
		start_invincibility()

func start_invincibility():
	pode_tomar_dano = false
	if invencibilidade_timer:
		invencibilidade_timer.start()
	anim.modulate.a = 0.5 # Deixa o personagem meio transparente

func _on_invencibilidade_timeout():
	pode_tomar_dano = true
	anim.modulate.a = 1.0 # Volta a cor normal

func die():
	print("Player morreu")
	get_tree().quit()

# Sinal original (para o primeiro impacto)
func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy") or area.is_in_group("enemy_bullet"):
		take_hit()
