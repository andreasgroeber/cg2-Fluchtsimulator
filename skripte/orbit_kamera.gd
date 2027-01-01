# =============================================================================
#  orbit_kamera.gd – Kamera, die um einen Punkt kreist (aus Tutorial-Projekt 3)
# =============================================================================
#
#  Bedienung:
#    linke oder rechte Maustaste ziehen   -> drehen
#    Mausrad                              -> näher/weiter
#    mittlere Maustaste ziehen            -> Zielpunkt verschieben
#    W A S D                              -> Zielpunkt verschieben
#    Pfeiltasten                          -> drehen (für das Touchpad)
#
#  Neu gegenüber Tutorial-Projekt 3: Der Zielpunkt lässt sich verschieben,
#  damit man in größeren Etagen herumkommt. Die Kameraposition entsteht wie
#  dort aus Kugelkoordinaten (gier, neigung, abstand) um den Zielpunkt;
#  look_at() baut daraus die View-Transformation aus der Vorlesung (Termin 2).
# =============================================================================

extends Camera3D


## Der Punkt, um den die Kamera kreist (in Weltkoordinaten).
@export var ziel := Vector3.ZERO

## Abstand zum Ziel in Metern.
@export var abstand := 25.0

## Drehung pro Pixel Mausbewegung in Grad.
@export var empfindlichkeit := 0.3

## Geschwindigkeit beim Verschieben mit W A S D in Metern pro Sekunde.
@export var tempo := 10.0

var gier := 20.0       # Drehung um die y-Achse in Grad
var neigung := 50.0    # Höhe über dem Boden in Grad


func _ready() -> void:
	_kamera_setzen()


## Richtet die Kamera auf einen neuen Zielpunkt aus (z. B. die Mitte der Etage).
func ausrichten(neues_ziel: Vector3, neuer_abstand: float) -> void:
	ziel = neues_ziel
	abstand = neuer_abstand
	_kamera_setzen()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_LEFT):
			gier -= event.relative.x * empfindlichkeit
			neigung += event.relative.y * empfindlichkeit
			_kamera_setzen()
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			# Verschieben in der Bodenebene: je weiter weg, desto schneller.
			var faktor := abstand * 0.0015
			ziel += (-_rechts() * event.relative.x + _vorn() * event.relative.y) * faktor
			_kamera_setzen()

	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			abstand *= 0.9
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			abstand *= 1.1
		_kamera_setzen()


func _process(delta: float) -> void:
	var drehen := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if drehen != Vector2.ZERO:
		gier -= drehen.x * 90.0 * delta
		neigung += drehen.y * 60.0 * delta
		_kamera_setzen()

	# W A S D: direkte Tastenabfrage (Tutorial-Projekt 1 zeigt die Alternative
	# mit Aktionen aus der Eingabezuordnung).
	var schieben := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A): schieben.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): schieben.x += 1.0
	if Input.is_physical_key_pressed(KEY_W): schieben.y += 1.0
	if Input.is_physical_key_pressed(KEY_S): schieben.y -= 1.0
	if schieben != Vector2.ZERO:
		ziel += (_rechts() * schieben.x + _vorn() * schieben.y) * tempo * delta
		_kamera_setzen()


# Rechts- und Vorwärtsrichtung der Kamera, flach auf den Boden projiziert.
func _rechts() -> Vector3:
	return Vector3(cos(deg_to_rad(gier)), 0.0, -sin(deg_to_rad(gier)))

func _vorn() -> Vector3:
	return Vector3(-sin(deg_to_rad(gier)), 0.0, -cos(deg_to_rad(gier)))


func _kamera_setzen() -> void:
	neigung = clamp(neigung, 5.0, 89.0)
	abstand = clamp(abstand, 2.0, 120.0)
	var g := deg_to_rad(gier)
	var n := deg_to_rad(neigung)
	# Kugelkoordinaten -> kartesische Koordinaten (wie in Tutorial-Projekt 3)
	var versatz := Vector3(cos(n) * sin(g), sin(n), cos(n) * cos(g)) * abstand
	position = ziel + versatz
	look_at(ziel, Vector3.UP)
