extends Node3D

var etage: Node3D
var moebel = preload("res://skripte/moebel.gd").new()
var freie_felder := 0


func initialisieren(etage_node: Node3D) -> void:
	etage = etage_node
	moebel.material.material_anlegen()
	

func gang_erkennen(x: int, z: int) -> bool:
	var links := false
	var rechts := false
	for i in range(1, 3):
		if etage.zeichen_bei(x - i, z) in ["#", "T"]:
			links = true
		if etage.zeichen_bei(x + i, z) in ["#", "T"]:
			rechts = true
	if links and rechts:
		return true
		
	# Senkrecht nach Wänden suchen
	var oben := false
	var unten := false
	for i in range(1, 3):
		if etage.zeichen_bei(x, z - i) in ["#", "T"]:
			oben = true
		if etage.zeichen_bei(x, z + i) in ["#", "T"]:
			unten = true
	if oben and unten:
		return true
	return false
	# hat noch probleme mit ecken, ist aber erstmal gut genug


func platzierung_erlaubt(x: int, z: int) -> bool:
	#1: Feld muss ein freies Bodenfeld sein
	if etage.zeichen_bei(x, z) != ".":
		return false
	#2: Keine Möbel direkt neben Tür
	var nachbarn = [
		Vector2i(0, -1), # O
		Vector2i(0, 1),  # U
		Vector2i(-1, 0), # Li
		Vector2i(1, 0)   # Re
		]
	for richtung in nachbarn:
		var nachbar_x = x + richtung.x
		var nachbar_z = z + richtung.y

		if etage.zeichen_bei(nachbar_x, nachbar_z) == "T":
			return false
	# eigene Regeln
	#3: Kein Möbel im Gang
	if gang_erkennen(x,z):
		return false
	return true
	
	#4: Tische und Stühle nur erlaubt in einem 2x2 gültigen Raster
func raster_2x2(x: int, z: int) -> bool:
	for dx in range(2):
		for dz in range(2):
			if not platzierung_erlaubt(x + dx, z + dz):
				return false
	return true

# Dynamisches erstellen der Möbel
func moebel_spawnen() -> void:
	var belegte_felder := {}
	for z in range(etage.tiefe - 1):
		for x in range(etage.breite - 1):
			# 2x2 Grid überprüfen
			if not raster_2x2(x, z):
				continue
			# Bereits verwendete Felder überspringen
			if belegte_felder.has(Vector2i(x, z)):
				continue
			var position_tisch: Vector3
			var position_stuhl: Vector3

			# Tisch  oben, stuhl darunter 
			position_tisch = etage.zelle_zu_welt(x, z)
			position_stuhl = etage.zelle_zu_welt(x, z+1)

			# Möbel erstellen 
			var tisch = moebel.create_table(etage, position_tisch)
			tisch.name = "Tisch_%d_%d" % [x, z]
			
			var stuhl = moebel.create_chair(etage, position_stuhl)
			stuhl.name = "Stuhl_%d_%d" % [x, z + 1]


			# Gesamtes 2x2 Grid reservieren
			for dx in range(2):
				for dz in range(2):
					belegte_felder[Vector2i(x + dx, z + dz)] = true





###### Test Debug funktion von Chatgpt
# färbt felder wo stühle/tische spawnen können grün den rest rot
func debug_platzierung_anzeigen():

	var debug_ordner := Node3D.new()
	debug_ordner.name = "DebugPlatzierung"
	etage.add_child(debug_ordner)	
	for z in range(etage.tiefe):
		for x in range(etage.breite):
			var erlaubt = platzierung_erlaubt(x, z)
			# Markierung erstellen
			var feld := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.8, 0.02, 0.8)
			feld.mesh = mesh
			# Material erstellen
			var mat := StandardMaterial3D.new()
			if erlaubt:
				mat.albedo_color = Color.GREEN
			else:
				mat.albedo_color = Color.RED
			feld.material_override = mat
			# Position bestimmen
			feld.position = etage.zelle_zu_welt(x, z) + Vector3(0, 0.03, 0)
			debug_ordner.add_child(feld)
