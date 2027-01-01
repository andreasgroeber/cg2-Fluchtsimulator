extends Node

var tischplatte: StandardMaterial3D
var tischbein: StandardMaterial3D

var stuhl_sitz: StandardMaterial3D
var stuhl_bein: StandardMaterial3D



func material_anlegen() -> void:
	# Tisch
	tischplatte = StandardMaterial3D.new()
	tischplatte.albedo_color = Color(0.72, 0.53, 0.34)

	tischbein = StandardMaterial3D.new()
	tischbein.albedo_color = Color(0.55, 0.35, 0.20)

	# Stuhl
	stuhl_sitz = StandardMaterial3D.new()
	stuhl_sitz.albedo_color = Color(0.1, 0.25, 0.65)

	stuhl_bein = StandardMaterial3D.new()
	stuhl_bein.albedo_color = Color(0.7, 0.7, 0.7)
	stuhl_bein.metallic = 0.8
