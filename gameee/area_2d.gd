extends Area2D

signal hit

@export var speed = 400.0 # Seberapa cepat pemain akan bergerak (piksel/detik).
var screen_size

func _ready():
	screen_size = get_viewport_rect().size

func _process(delta):
	var velocity = Vector2.ZERO # Vektor gerakan pemain.
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()

		# --- LOGIKA ANIMASI DAN FLIP YANG LEBIH AMAN ---
		if velocity.x != 0:
			$AnimatedSprite2D.animation = "walk"
			$AnimatedSprite2D.flip_v = false  # EKSPLISIT: Pastikan tidak terbalik vertikal
			$AnimatedSprite2D.flip_h = velocity.x < 0
		elif velocity.y != 0:
			$AnimatedSprite2D.animation = "up"
			$AnimatedSprite2D.flip_v = false  # EKSPLISIT: Pastikan tidak terbalik vertikal
			$AnimatedSprite2D.flip_h = false  # EKSPLISIT: Pastikan tidak terbalik horizontal
	else:
		$AnimatedSprite2D.stop()

	# Perbarui posisi pemain
	position += velocity * delta
	# Batasi posisi pemain agar tidak keluar layar
	position = position.clamp(Vector2.ZERO, screen_size)

	# --- BAGIAN LOGIKA ANIMASI YANG DIPERBAIKI ---
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walk"
		# Karakter akan menghadap ke kiri jika bergerak ke kiri (velocity.x < 0)
		$AnimatedSprite2D.flip_h = velocity.x < 0
	#elif velocity.y != 0:
		#$AnimatedSprite2D.animation = "up"
		# BARIS YANG MENYEBABKAN FLIP VERTIKAL TELAH DIHAPUS
		# $AnimatedSprite2D.flip_v = velocity.y > 0 <--- Baris ini dihapus

func _on_body_entered(body: Node2D) -> void:
	hide() # Pemain menghilang setelah tertabrak.
	hit.emit()
	# Harus di-defer karena kita tidak bisa mengubah properti fisika saat callback fisika.
	$CollisionShape2D.set_deferred("disabled", true)

func start(pos):
	position = pos
	show()
	$CollisionShape2D.disabled = false
