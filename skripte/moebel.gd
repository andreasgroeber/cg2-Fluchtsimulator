extends Node3D
var material = preload("res://skripte/material_base.gd").new() # material skript

#------------------------Tisch-------------------------------------#

func _ready() -> void:
	material.material_anlegen()
	
func create_table(parent: Node3D, position: Vector3) -> Node3D:
	var tisch := Node3D.new()
	tisch.name = "Tisch"
	
	# Tischplatte
	var platte := MeshInstance3D.new()
	platte.name = "Platte"
	platte.mesh = BoxMesh.new()
	platte.mesh.size = Vector3(0.9, 0.04, 0.6)
	platte.material_override = material.tischplatte
	platte.position.y = 0.74
	tisch.add_child(platte)
	
	# Vier Tischbeine
	for ecke in [
		Vector3(-1, 0, -1),
		Vector3(1, 0, -1),
		Vector3(-1, 0, 1),
		Vector3(1, 0, 1)]:
		var bein := MeshInstance3D.new()
		bein.name = "Bein"
		bein.mesh = CylinderMesh.new()
		bein.mesh.top_radius = 0.025
		bein.mesh.bottom_radius = 0.025
		bein.mesh.height = 0.72
		bein.material_override = material.tischbein
		bein.position = Vector3(0.4 * ecke.x, 0.36, 0.25 * ecke.z)
		tisch.add_child(bein, true)
	
	# Tisch positionieren und dem Parent hinzufügen
	tisch.position = position
	parent.add_child(tisch)
	
	return tisch

#------------------------Tisch-------------------------------------#
#------------------------Stuhl-------------------------------------#
func create_chair(parent: Node3D, position: Vector3) -> Node3D:
	var stuhl := Node3D.new()
	stuhl.name = "Stuhl"
	
	# Sitzfläche
	var sitzflaeche := MeshInstance3D.new()
	sitzflaeche.name = "Sitzflaeche"
	sitzflaeche.mesh = BoxMesh.new()
	sitzflaeche.mesh.size = Vector3(0.42, 0.04, 0.42)
	sitzflaeche.material_override = material.stuhl_sitz
	sitzflaeche.position.y = 0.45
	stuhl.add_child(sitzflaeche)
	
	# Vier Stuhlbeine
	for ecke in [
		Vector3(-1, 0, -1),
		Vector3(1, 0, -1),
		Vector3(-1, 0, 1),
		Vector3(1, 0, 1)]:
		var bein := MeshInstance3D.new()
		bein.name = "Bein"
		bein.mesh = CylinderMesh.new()
		bein.mesh.top_radius = 0.02
		bein.mesh.bottom_radius = 0.02
		bein.mesh.height = 0.43
		bein.material_override = material.stuhl_bein
		bein.position = Vector3(0.13 * ecke.x, 0.215, 0.18 * ecke.z)
		stuhl.add_child(bein, true)
	
	# Rückenlehne
	var rueckenlehne := MeshInstance3D.new()
	rueckenlehne.name = "Rueckenlehne"
	rueckenlehne.mesh = BoxMesh.new()
	rueckenlehne.mesh.size = Vector3(0.42, 0.45, 0.04)
	rueckenlehne.material_override = material.stuhl_sitz # ?änderbar
	rueckenlehne.position = Vector3(0, 0.695, 0.19)
	stuhl.add_child(rueckenlehne)
	
	# Stuhl positionieren und dem Parent hinzufügen
	stuhl.position = position
	parent.add_child(stuhl)
	return stuhl
#------------------------Stuhl-------------------------------------#
