// =============================================================================
//  boden.gdshader – Boden mit Meterraster
// =============================================================================
//
//  Ein Spatial-Shader (3D) mit Vertex- und Fragment-Teil, wie in Termin 2:
//    vertex()    läuft pro Eckpunkt. Hier merken wir uns die Weltposition.
//    fragment()  läuft pro Pixel. Hier entscheiden wir: Linie oder Fläche?
//
//  Die Werte mit "uniform" stellen Sie im Inspektor ein:
//  Knoten „Etage“ > Boden Material > Shader Parameters.
// =============================================================================

shader_type spatial;

uniform vec3 grundfarbe : source_color = vec3(0.62, 0.60, 0.56);
uniform vec3 linienfarbe : source_color = vec3(0.36, 0.36, 0.40);
// Abstand der Rasterlinien in Metern
uniform float rastergroesse = 1.0;
// Breite einer Rasterlinie in Metern
uniform float linienbreite : hint_range(0.0, 0.2) = 0.03;

// "varying": vom Vertex- zum Fragment-Shader weitergereicht und dabei über
// das Dreieck interpoliert (baryzentrisch, Termin 2, Folie 28).
varying vec3 welt_pos;

void vertex() {
	// Objektkoordinaten -> Weltkoordinaten mit der Model-Matrix (w = 1: Punkt)
	welt_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Abstand zur nächsten Rasterlinie in x- und z-Richtung, in Metern
	vec2 p = welt_pos.xz / rastergroesse;
	vec2 abstand = abs(fract(p + 0.5) - 0.5) * rastergroesse;
	float d = min(abstand.x, abstand.y);

	// 1 auf der Linie, 0 daneben. fwidth(d) ist die Änderung von d zum
	// Nachbarpixel; damit wird die Kante weich statt treppig (mehr dazu in
	// Termin 6, Antialiasing).
	float linie = 1.0 - smoothstep(linienbreite * 0.5, linienbreite * 0.5 + fwidth(d), d);

	ALBEDO = mix(grundfarbe, linienfarbe, linie);
	ROUGHNESS = 0.85;
}
