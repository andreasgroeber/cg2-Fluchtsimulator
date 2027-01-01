# =============================================================================
#  debug_anzeige.gd – Bildrate, Frame-Time und Renderer-Statistik
# =============================================================================
#
#  Zeigt rechts oben, was die Grafikkarte gerade leistet. Diese Zahlen
#  brauchen Sie ab Meilenstein M1 für Ihre Messungen:
#    Frame-Time   Zeit für ein Bild in Millisekunden (16,7 ms = 60 Bilder/s)
#    Draw Calls   Zeichenaufträge an die Grafikkarte pro Bild
#    Objekte      sichtbare Objekte pro Bild (nach Frustum Culling)
#
#  Taste F3 blendet die Anzeige aus und ein. Genauere Werte und Verläufe
#  zeigt der Godot-Editor unter Debugger > Monitore.
# =============================================================================

extends Label

## Wie oft die Anzeige aktualisiert wird (Sekunden).
@export var intervall := 0.25

var _zeit := 0.0
var _summe := 0.0      # aufsummierte Frame-Times seit der letzten Anzeige
var _bilder := 0


func _process(delta: float) -> void:
	# delta ist die Zeit seit dem letzten Bild, also genau die Frame-Time.
	# Wir mitteln über das Intervall, damit die Zahl nicht flackert.
	_summe += delta
	_bilder += 1
	_zeit += delta
	if _zeit < intervall:
		return

	var frame_ms := 1000.0 * _summe / _bilder
	text = "%d Bilder/s · Frame-Time %.1f ms\n%d Draw Calls · %d Objekte\n%d Knoten · %d Personen\nRenderer: %s" % [
		Engine.get_frames_per_second(),
		frame_ms,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		get_tree().get_node_count_in_group("personen"),
		RenderingServer.get_current_rendering_method(),
	]
	_zeit = 0.0
	_summe = 0.0
	_bilder = 0
