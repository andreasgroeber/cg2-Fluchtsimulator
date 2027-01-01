# =============================================================================
#  main.gd – Hauptszene des Fluchtsimulators
# =============================================================================
#
#  Hält die Teile zusammen: Etage, Kamera und Bildschirmanzeige (HUD).
#  Lesereihenfolge für den Einstieg: main.gd, etage.gd, shader/boden.gdshader,
#  orbit_kamera.gd, debug_anzeige.gd.
#
#  Tasten:  H  Hilfe aus/an    F3  Debug-Anzeige aus/an    R  Etage neu bauen
# =============================================================================

extends Node3D

# $Name holt einen Kindknoten über seinen Namen im Szenenbaum (wie in Tutorial 1).

#bestehende @onready
@onready var etage := $Etage
@onready var kamera := $Kamera
@onready var hilfe := $HUD/Hilfe
@onready var debug := $HUD/Debug
#eigene @onready
var moebel = preload("res://skripte/moebel.gd").new()
var regeln = preload("res://skripte/moebel_regeln.gd").new()



func _ready() -> void:
	# Signal aus etage.gd: Sobald die Etage steht, Kamera auf ihre Mitte richten.
	# (Signale verbinden: siehe Tutorial-Projekt 2.)
	etage.gebaut.connect(_on_etage_gebaut)
	moebel.material.material_anlegen()
	# tisch und stuhl test
	#var tisch = moebel.create_table(self, Vector3(0, 0, 0))
	#moebel.create_chair(self, tisch.position + Vector3(0, 0, +0.4))


func _on_etage_gebaut(mitte: Vector3, groesse: Vector3) -> void:
	kamera.ausrichten(mitte, max(groesse.x, groesse.z) * 0.8)
	
	regeln.initialisieren(etage)
	# Färbt gültige Spawns grün ungültige Rot wenn nicht gewollt auskommentieren
	#regeln.debug_platzierung_anzeigen()
	regeln.moebel_spawnen()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_H:
				hilfe.visible = not hilfe.visible
			KEY_F3:
				debug.visible = not debug.visible
			KEY_R:
				etage.bauen()   # z. B. nachdem Sie die Grundriss-Datei geändert haben
