# =============================================================================
#  etage.gd – baut die Etage aus einer Grundriss-Textdatei
# =============================================================================
#
#  Die Etage wird beim Start vollständig im Code zusammengesetzt (wie die
#  fallenden Würfel in Tutorial-Projekt 3). Grundlage ist eine Textdatei, in der
#  jedes Zeichen ein Feld von 1 m × 1 m beschreibt (siehe daten/grundriss_beispiel.txt).
#
#  Entstehender Szenenbaum (im laufenden Spiel unter „Remote“ sichtbar):
#
#    Etage
#    ├─ Boden        (StaticBody3D: Fläche mit Raster-Shader und Kollision)
#    ├─ Waende       (Node3D: eine StaticBody3D je Wandstück)
#    ├─ Tueren       (Node3D: Stürze über den Türöffnungen)
#    ├─ Ausgaenge    (Node3D: grüne Rettungszeichen)
#    ├─ Personen     (Node3D: Platzhalter-Figuren, Gruppe "personen")
#    └─ Brandherde   (Node3D: Markierungen mit Licht, Gruppe "brandherde")
#
#  Koordinaten: Spalte x des Grundrisses -> x in Metern, Zeile z -> z in Metern,
#  y zeigt nach oben. Die linke obere Ecke des Grundrisses liegt im Ursprung.
#
#  Später im Semester (Meilensteine M1 bis M5) wird dieses Skript erweitert:
#  Möbel, Navigation für die Personen, Materialien, Feuer und Rauch.
# =============================================================================

extends Node3D

## Wird gesendet, sobald die Etage fertig gebaut ist. main.gd richtet damit die
## Kamera aus. mitte: Mittelpunkt der Etage, groesse: Ausdehnung in Metern.
signal gebaut(mitte: Vector3, groesse: Vector3)

## Die Grundriss-Datei. Eigene Etage: Datei kopieren, ändern, hier auswählen.
@export_file("*.txt") var grundriss_datei := "res://daten/grundriss_beispiel.txt"

## Kantenlänge eines Feldes in Metern.
@export var zellgroesse := 1.0

## Höhe der Wände und Höhe der Türöffnungen in Metern.
@export var wandhoehe := 3.0
@export var tuerhoehe := 2.1

## Material des Bodens. Im Startprojekt ein ShaderMaterial mit shader/boden.gdshader;
## seine Parameter lassen sich im Inspektor des Knotens „Etage“ ändern.
@export var boden_material: Material

## Material der Wände (ab Meilenstein M3 ein PBR-Material mit Texturen).
@export var wand_material: Material

# Der eingelesene Grundriss: eine Zeichenkette pro Zeile.
var raster: Array[String] = []
var breite := 0   # Anzahl Spalten
var tiefe := 0    # Anzahl Zeilen


func _ready() -> void:
	# call_deferred: erst bauen, wenn alle Knoten der Szene bereit sind. So hat
	# main.gd das Signal "gebaut" schon verbunden, wenn es gesendet wird.
	bauen.call_deferred()


# -----------------------------------------------------------------------------
#  Öffentliche Funktionen (auch von anderen Skripten nutzbar)
# -----------------------------------------------------------------------------

## Baut die Etage (neu). Vorhandene Kinder werden vorher entfernt.
func bauen() -> void:
	for kind in get_children():
		remove_child(kind)   # sofort aus dem Baum nehmen, damit Namen frei werden
		kind.queue_free()    # und am Ende des Bildes löschen

	raster = grundriss_lesen(grundriss_datei)
	if raster.is_empty():
		return
	tiefe = raster.size()
	breite = 0
	for zeile in raster:
		breite = maxi(breite, zeile.length())

	# Gruppen-Knoten: halten den Szenenbaum übersichtlich.
	var waende := _gruppe("Waende")
	var tueren := _gruppe("Tueren")
	var ausgaenge := _gruppe("Ausgaenge")
	var personen := _gruppe("Personen")
	var brandherde := _gruppe("Brandherde")

	_boden_bauen()

	for z in tiefe:
		var zeile := raster[z]
		var x := 0
		while x < zeile.length():
			var zeichen := zeile[x]
			if zeichen == "#":
				# Waagerecht zusammenhängende Wandfelder werden zu EINEM Quader
				# zusammengefasst. Das spart Knoten und Draw Calls.
				var ende := x
				while ende + 1 < zeile.length() and zeile[ende + 1] == "#":
					ende += 1
				waende.add_child(_wand(x, ende, z))
				x = ende + 1
				continue
			match zeichen:
				"T":
					tueren.add_child(_sturz(x, z))
				"A":
					ausgaenge.add_child(_ausgang(x, z))
				"P":
					personen.add_child(_person(x, z))
				"F":
					brandherde.add_child(_brandherd(x, z))
			x += 1

	var groesse := Vector3(breite, wandhoehe, tiefe) * zellgroesse
	print("Etage gebaut: %d × %d Felder · Wandstücke: %d · Personen: %d · Ausgangsfelder: %d" % [
		breite, tiefe, waende.get_child_count(), personen.get_child_count(), ausgaenge.get_child_count()])
	gebaut.emit(to_global(Vector3(groesse.x / 2.0, 0.0, groesse.z / 2.0)), groesse)


## Liest eine Grundriss-Datei. Kommentarzeilen (beginnen mit ";") und leere
## Zeilen werden übersprungen.
func grundriss_lesen(pfad: String) -> Array[String]:
	var text := FileAccess.get_file_as_string(pfad)
	if text.is_empty():
		push_error("Grundriss nicht gefunden oder leer: " + pfad)
		return []
	var zeilen: Array[String] = []
	for zeile in text.split("\n"):
		zeile = zeile.strip_edges(false, true)   # \r und Leerzeichen am Zeilenende entfernen
		if zeile.is_empty() or zeile.begins_with(";"):
			continue
		zeilen.append(zeile)
	return zeilen


## Weltposition der Feldmitte (auf dem Boden) für Spalte x und Zeile z.
func zelle_zu_welt(x: int, z: int) -> Vector3:
	return Vector3((x + 0.5) * zellgroesse, 0.0, (z + 0.5) * zellgroesse)


## Feld (Spalte, Zeile), in dem eine Weltposition liegt.
func welt_zu_zelle(position_welt: Vector3) -> Vector2i:
	var lokal := to_local(position_welt)
	return Vector2i(floori(lokal.x / zellgroesse), floori(lokal.z / zellgroesse))


## Zeichen des Grundrisses an Spalte x, Zeile z (" " außerhalb).
func zeichen_bei(x: int, z: int) -> String:
	if z < 0 or z >= tiefe or x < 0 or x >= raster[z].length():
		return " "
	return raster[z][x]


## Kann man das Feld betreten? (Boden, Tür, Ausgang, Person, Brandherd)
func ist_begehbar(x: int, z: int) -> bool:
	return zeichen_bei(x, z) in [".", "T", "A", "P", "F"]


# -----------------------------------------------------------------------------
#  Bausteine
# -----------------------------------------------------------------------------

func _gruppe(name_: String) -> Node3D:
	var knoten := Node3D.new()
	knoten.name = name_
	add_child(knoten)
	return knoten


func _boden_bauen() -> void:
	var groesse := Vector3(breite * zellgroesse, 0.2, tiefe * zellgroesse)
	var koerper := StaticBody3D.new()   # Physik-Körper: später für Navigation und Raycasts
	koerper.name = "Boden"
	koerper.position = Vector3(groesse.x / 2.0, 0.0, groesse.z / 2.0)
	add_child(koerper)

	var flaeche := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(groesse.x, groesse.z)
	flaeche.mesh = mesh
	flaeche.material_override = boden_material
	koerper.add_child(flaeche)

	var form := CollisionShape3D.new()
	var quader := BoxShape3D.new()
	quader.size = groesse
	form.shape = quader
	form.position.y = -groesse.y / 2.0   # Oberkante der Kollision = Bodenhöhe 0
	koerper.add_child(form)


## Ein Wandstück von Spalte x0 bis x1 (einschließlich) in Zeile z.
func _wand(x0: int, x1: int, z: int) -> StaticBody3D:
	var laenge := (x1 - x0 + 1) * zellgroesse
	var groesse := Vector3(laenge, wandhoehe, zellgroesse)
	var koerper := StaticBody3D.new()
	koerper.name = "Wand_%d_%d" % [z, x0]
	koerper.position = Vector3(x0 * zellgroesse + laenge / 2.0, wandhoehe / 2.0, (z + 0.5) * zellgroesse)

	var teil := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = groesse
	teil.mesh = mesh
	teil.material_override = wand_material
	koerper.add_child(teil)

	var form := CollisionShape3D.new()
	var quader := BoxShape3D.new()
	quader.size = groesse
	form.shape = quader
	koerper.add_child(form)
	return koerper


## Sturz über einer Tür: das Wandstück zwischen Türhöhe und Decke.
func _sturz(x: int, z: int) -> MeshInstance3D:
	var teil := MeshInstance3D.new()
	teil.name = "Sturz_%d_%d" % [z, x]
	var mesh := BoxMesh.new()
	mesh.size = Vector3(zellgroesse, wandhoehe - tuerhoehe, zellgroesse)
	teil.mesh = mesh
	teil.material_override = wand_material
	teil.position = zelle_zu_welt(x, z) + Vector3(0.0, (wandhoehe + tuerhoehe) / 2.0, 0.0)
	return teil


## Ausgang: Sturz wie bei einer Tür und ein leuchtendes grünes Rettungszeichen.
func _ausgang(x: int, z: int) -> Node3D:
	var ausgang := Node3D.new()
	ausgang.name = "Ausgang_%d_%d" % [z, x]
	ausgang.position = zelle_zu_welt(x, z)
	ausgang.add_to_group("ausgaenge")

	var sturz := _sturz(x, z)
	sturz.position = Vector3(0.0, (wandhoehe + tuerhoehe) / 2.0, 0.0)   # relativ zum Ausgang
	ausgang.add_child(sturz)

	var zeichen := MeshInstance3D.new()
	zeichen.name = "Rettungszeichen"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.45, 0.25, 0.45)
	zeichen.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.65, 0.3)
	material.emission_enabled = true            # leuchtet selbst, auch ohne Licht
	material.emission = Color(0.1, 0.9, 0.35)
	material.emission_energy_multiplier = 2.0
	zeichen.material_override = material
	zeichen.position.y = tuerhoehe - 0.15
	ausgang.add_child(zeichen)
	return ausgang


## Platzhalter für eine Person: eine Kapsel von 1,7 m Höhe.
func _person(x: int, z: int) -> MeshInstance3D:
	var person := MeshInstance3D.new()
	person.name = "Person_%d_%d" % [z, x]
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.25
	mesh.height = 1.7
	person.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.2, 0.45, 0.85)
	person.material_override = material
	person.position = zelle_zu_welt(x, z) + Vector3(0.0, mesh.height / 2.0, 0.0)
	person.add_to_group("personen")
	return person


## Brandherd: glühende Scheibe mit orangem Punktlicht (Feuer folgt in M4).
func _brandherd(x: int, z: int) -> Node3D:
	var herd := Node3D.new()
	herd.name = "Brandherd_%d_%d" % [z, x]
	herd.position = zelle_zu_welt(x, z)
	herd.add_to_group("brandherde")

	var scheibe := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.35
	mesh.bottom_radius = 0.35
	mesh.height = 0.06
	scheibe.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.9, 0.3, 0.05)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.35, 0.05)
	material.emission_energy_multiplier = 3.0
	scheibe.material_override = material
	scheibe.position.y = 0.03
	herd.add_child(scheibe)

	var licht := OmniLight3D.new()
	licht.light_color = Color(1.0, 0.5, 0.2)
	licht.light_energy = 2.0
	licht.omni_range = 4.0
	licht.position.y = 0.6
	herd.add_child(licht)
	return herd
