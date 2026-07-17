extends Label

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func play_animation():
	visible = true
	animation_player.play("Pop_Up_Animation")
