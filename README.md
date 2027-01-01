# Fluchtsimulator: Startprojekt

Das durchgehende Praktikumsprojekt in Computergrafik 2. Eine Etage eines Gebäudes, in der ein Brand entsteht; die Menschen darin müssen die Ausgänge erreichen. Am Ende misst der Simulator die Evakuierungszeit und zeigt Engstellen. Woche für Woche kommt ein Baustein aus der Vorlesung dazu (Meilensteine M0 bis M6, siehe unten).

Das Startprojekt enthält schon:
- eine Etage, die aus einer Textdatei gebaut wird (`daten/grundriss_beispiel.txt`),
- eine Kamera, die um die Etage kreist (aus Tutorial-Projekt 3, erweitert ums Verschieben),
- eine Debug-Anzeige mit Bildrate, Frame-Time und Draw Calls,
- einen eigenen Boden-Shader mit Meterraster (`shader/boden.gdshader`).

## Start

1. Godot 4.4 (Standard-Version, nicht .NET) starten, im Projektmanager „Importieren“ und `project.godot` wählen.
2. **F5** startet. Standard ist der Renderer Forward+ (Vulkan). Läuft er nicht, oben rechts im Editor auf „Compatibility“ umschalten.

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
