extends Node

var particle_pool: Array[TileGlowEffect]
const TILE_GLOW = preload("uid://dfs1nhtiboh8r")
const CIRCLE_GLOW = preload("uid://btk5m68r4nyvp")

var circle_glow_pool: Array[CircleGlowEffect]

var active_cell_effects: Dictionary = {}

var cubie_colors: Dictionary = {
	-1: Color.WHITE,
	1: Color("ff3e3eff"),
	2: Color("257dffff"),
	3: Color("e21ef8ff"),
	4: Color("ffff31ff"),
	5: Color("ff9900"),
	6: Color("2afa3fff")	
}
func get_particle_from_pool(current_level) -> TileGlowEffect:
	for p in particle_pool:
		if not p.emitting:
			return p
			
	var new_p = TILE_GLOW.instantiate()
	current_level.add_child(new_p)
	particle_pool.append(new_p)
	return new_p

func get_circle_glow_from_pool(current_level: Level) -> CircleGlowEffect:
	for p in circle_glow_pool:
		if not p.emitting:
			return p
			
	var new_p = CIRCLE_GLOW.instantiate()
	current_level.add_child(new_p)
	particle_pool.append(new_p)
	return new_p

func spawn_paint_particles(pos: Vector2, tile_map_pos: Vector2i, player_tile_id: int, current_level, is_one_shot: bool):
	if active_cell_effects.has(tile_map_pos):
		var existing_effect: TileGlowEffect = active_cell_effects[tile_map_pos]
		existing_effect.process_material.color = cubie_colors[player_tile_id]
		return
	
	var p: TileGlowEffect = get_particle_from_pool(current_level)
	p.global_position = pos
	if p.process_material is ParticleProcessMaterial:
		p.process_material.color = cubie_colors[player_tile_id]
	#p.process_material.set("color", cubie_colors[player_tile_id])
	p.play_effect()
	p.one_shot = is_one_shot
	
	active_cell_effects[tile_map_pos] = p

func spawn_circle_glow_effect(pos: Vector2, current_level: Level):
	var p: CircleGlowEffect = get_circle_glow_from_pool(current_level)
	p.global_position = pos
	p.process_material.set("color", Color.WHITE) #cubie_colors[player_tile_id]
	p.play_effect()

func clear_particle_pool():
	particle_pool.clear()
	active_cell_effects.clear()
func clear_circle_glow_particle_pool():
	circle_glow_pool.clear()

func clear_pool():
	clear_particle_pool()
	clear_circle_glow_particle_pool()

var analyzer: AudioEffectSpectrumAnalyzerInstance

func _ready():
	var bus_idx = AudioServer.get_bus_index("Background") # Ili ime tvog bus-a (npr. "Music")
	
	for i in range(AudioServer.get_bus_effect_count(bus_idx)):
		var effect = AudioServer.get_bus_effect(bus_idx, i)
		if effect is AudioEffectSpectrumAnalyzer:
			analyzer = AudioServer.get_bus_effect_instance(bus_idx, i)
			break
			
func _process(delta):
	if analyzer:
		var magnitude = analyzer.get_magnitude_for_frequency_range(20, 100).length()
		
		if magnitude > 0.05: # Smanji prag za test
			Signals.spawn_circle_glow.emit()
