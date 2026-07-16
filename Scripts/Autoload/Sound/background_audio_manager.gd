extends AudioStreamPlayer2D

const BACKGROUND_SOUND_1 = preload("uid://k8rhbc38775v")
const KADA_SU_TE_VIDELE = preload("uid://cexal16ouqp0y")
const GDE_SMO_MOJE_MILO = preload("uid://r55kgblh3nfv")

func _ready() -> void:
	finished.connect(_on_finished)

func play_background_sound():
	bus = "Background"
	stream = BACKGROUND_SOUND_1
	volume_db = 5.0
	if not playing:
		play()

func _on_finished():
	play_background_sound()
