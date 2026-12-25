extends AudioStreamPlayer2D

const BACKGROUND_SOUND_1 = preload("uid://bgck7owvu15u0")
const GDE_SMO_MOJE_MILO = preload("uid://r55kgblh3nfv")
const KADA_SU_TE_VIDELE = preload("uid://cexal16ouqp0y")
const KUCA_STRAVE = preload("uid://cwxn4mbysrfj7")
const NE_ODLAZI = preload("uid://22ury762appg")


var music_array = []
var index: int = 0

func _ready() -> void:
	finished.connect(_on_finished)
	music_array = [
		BACKGROUND_SOUND_1,
		KADA_SU_TE_VIDELE,
		KUCA_STRAVE,
		GDE_SMO_MOJE_MILO,
		NE_ODLAZI
	]

func play_background_sound():
	bus = "Background"
	stream = music_array[index]
	if stream == KADA_SU_TE_VIDELE:
		volume_db = 10.0
	else:
		volume_db = 5.0
	if not playing:
		play()

func _on_finished():
	index = (index + 1) % len(music_array)
	play_background_sound()
