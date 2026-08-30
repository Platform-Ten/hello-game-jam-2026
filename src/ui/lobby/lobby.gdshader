shader_type canvas_item;

uniform bool enable_glow = false;
uniform vec4 glow_color : source_color = vec4(1.0, 0.85, 0.2, 1.0); // Złoty/żółty
uniform float outline_width : hint_range(0.0, 5.0) = 1.0;

void fragment() {
    vec4 col = texture(TEXTURE, UV);
    if (enable_glow) {
        vec2 size = TEXTURE_PIXEL_SIZE * outline_width;
        float alpha = col.a;
        alpha += texture(TEXTURE, UV + vec2(-size.x, 0.0)).a;
        alpha += texture(TEXTURE, UV + vec2(size.x, 0.0)).a;
        alpha += texture(TEXTURE, UV + vec2(0.0, -size.y)).a;
        alpha += texture(TEXTURE, UV + vec2(0.0, size.y)).a;

        if (col.a < 0.1 && alpha > 0.0) {
            COLOR = glow_color;
        } else {
            COLOR = col;
        }
    } else {
        COLOR = col;
    }
}