# Fluchtsimulator: Projekt
## Start: (1.Jan.27)
1. Godot 4.7
2. Startprojekt kopiert und getestet
3. Github repository erstellt

## Meilenstein 1: 1.Jan.27
1. Grundriss angepasst<br>
2. Moebel zusammenbauen<br>
2.1 Materialien,Tisch sowie Stuhl nach Vorlage von Praktikum 5 erstellt und eingefügt<br>
2.2 Material und Moebel aufgeteilt in verschiedene Scripts (moebel.gd,material_base.gd) aufgeteilt.<br>
2.3 testsnips.txt erstellt, Test1 probiert, Stuhl und Tisch wird korrekt erstellt<br>
3. Regeln für Möbel<br>
3.1 moebel_regeln.gd erstellt, enthält das skript enthält die geforderten regeln sowie eigene<br>
3.2 debugger hinzugefügt für das dynamische spawnen/erstellen von Tischen und Stühlen<br>
3.3 Das dynamische erstellen von Tischen sowie Stühlen innerhalb eines Raumes realisiert (kann im Moment noch dazu führen das Personen eingeschlossen werden, bei bestimmten Grundriss Konstellationen)<br>
4. Debug-Ausgaben<br>
4.1 ohne Moebel:  397 Drawcalls  833 Objekte  311 Knoten<br> 
4.2 mit  Moebel: 1962 Drawcalls 2404 Objekte 1000 Knoten<br>

## Meilenstein 2:


| Eingabe | Wirkung |
|---|---|
| linke oder rechte Maustaste ziehen | Kamera drehen |
| Mausrad | Zoom |
| mittlere Maustaste ziehen oder W A S D | Kamera verschieben |
| Pfeiltasten | Kamera drehen (für das Touchpad) |
| R | Etage neu bauen (nach Änderung der Grundriss-Datei) |
| F3 | Debug-Anzeige aus/an |
| H | Hilfetext aus/an |

## Aufbau

```
Simulator      (Node3D)            skripte/main.gd: hält alles zusammen, Tasten H, F3, R
├─ Umgebung    (WorldEnvironment)  Himmel, Umgebungslicht
├─ Sonne       (DirectionalLight3D)
├─ Kamera      (Camera3D)          skripte/orbit_kamera.gd
├─ Etage       (Node3D)            skripte/etage.gd: baut beim Start den Inhalt unten
│  ├─ Boden       Fläche mit shader/boden.gdshader und Kollision
│  ├─ Waende      ein StaticBody3D je Wandstück
│  ├─ Tueren      Stürze über den Türöffnungen
│  ├─ Ausgaenge   grüne Rettungszeichen (Gruppe "ausgaenge")
│  ├─ Personen    Platzhalter-Figuren (Gruppe "personen")
│  └─ Brandherde  glühende Markierung mit Licht (Gruppe "brandherde")
└─ HUD         (CanvasLayer)       Hilfe, Debug (skripte/debug_anzeige.gd)
```

Die Kinder von „Etage“ entstehen erst beim Start. Sie sehen sie im laufenden Spiel links oben unter **Remote**.

Lesereihenfolge: `skripte/main.gd`, `skripte/etage.gd`, `shader/boden.gdshader`, `skripte/orbit_kamera.gd`, `skripte/debug_anzeige.gd`.

## Grundriss-Format

Jedes Zeichen ist ein Feld von 1 m × 1 m. Spalten laufen in x-Richtung, Zeilen in z-Richtung; die linke obere Ecke liegt im Ursprung. Zeilen mit `;` am Anfang sind Kommentare.

| Zeichen | Bedeutung |
|---|---|
| `#` | Wand (3 m hoch) |
| `.` | Boden |
| `T` | Tür: Öffnung mit Sturz ab 2,1 m |
| `A` | Ausgang mit Rettungszeichen |
| `P` | Person (Startposition) |
| `F` | Brandherd (wird ab M4 gebraucht) |
| Leerzeichen | außerhalb des Gebäudes |

Eigene Etage: `daten/grundriss_beispiel.txt` kopieren, ändern, dann den Knoten „Etage“ auswählen und im Inspektor unter „Grundriss Datei“ die neue Datei eintragen. Im laufenden Spiel baut **R** die Etage neu.

`etage.gd` bietet Hilfsfunktionen für die späteren Meilensteine: `zelle_zu_welt(x, z)`, `welt_zu_zelle(position)`, `zeichen_bei(x, z)` und `ist_begehbar(x, z)`.

## Meilensteine

| | Termin | Basis (alle) |
|---|---|---|
| M0 Start | 2 | Godot läuft, Startprojekt geöffnet, erste Shader-Änderung |
| M1 Etage | 3 | Wände und Türen aus dem Grundriss, Möbel als glTF, Szenenbaum gegliedert, Frame-Time gemessen |
| M2 Wege | 4 | Personen laufen per Navigation zum nächsten Ausgang, Fluchtwege als Kurven sichtbar |
| M3 Aussehen | 5, 6 | PBR-Materialien und Texturen, Rettungszeichen, eigener Beleuchtungs-Shader, Antialiasing verglichen |
| M4 Brand | 7, 8 | Feuer, Rauch, Notbeleuchtung |
| M5 Menschenmenge | 9 | Schwarmverhalten an Engstellen, Evakuierungszeit gemessen |
| M6 KI | 10–13 | eigene KI-Textur in der Etage, Präsentation |

Die genauen Aufgaben, auch die Ausbaustufe für den Beleg, stehen auf dem Aufgabenblatt der jeweiligen Woche.

Entwickelt und getestet mit Godot 4.4.1.
