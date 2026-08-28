shader_type canvas_item;

uniform float speed = 3.0;
uniform float strength = 0.02;

void vertex() {
    // Porusza się tylko górna część sprite'a (tam gdzie ujemne współrzędne Y)
    if (VERTEX.y < 0.0) {
        VERTEX.x += sin(TIME * speed + VERTEX.y * 0.1) * strength * 100.0;
    }
}