shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform float wave_amplitude : hint_range(0.0, 0.5) = 0.0;
uniform float wave_frequency = 20.0;

void fragment() {
    vec2 uv = SCREEN_UV;
    
    // Logika talasa
    uv.x += sin(uv.y * wave_frequency + TIME * 10.0) * wave_amplitude;
    uv.y += cos(uv.x * wave_frequency + TIME * 10.0) * wave_amplitude;
    
    // Koristimo uniformu 'screen_texture' umesto 'SCREEN_TEXTURE'
    COLOR = texture(screen_texture, uv);
}