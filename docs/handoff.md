# Handoff RAP-LAB (Repo: NEW-LAB)

Sitzung bis 2026-11-09. Regeln und Festlegungen stehen in `CLAUDE.md`, der Personenkontext in `user-ops.json`.

## Erreichter Stand

- Noch kein Anwendungscode, kein Entwurf.
- `CLAUDE.md` angelegt und korrigiert.
- `user-ops.json` befüllt: `identity.how_i_think`, `resources.tools` (10), `projects.project_list` (1), `projects.priorities` (5), `projects.blockers` (2).
- Beschlossen: Web zuerst, eine `main.go`, Go mit `anzeigen.jsonl`, PostgreSQL erst bei belegtem Bedarf, erster Ablauf „Anzeige posten und im globalen Feed sehen“ ohne Login, keine alten JS-, CSS- und HTML-Dateien, Plattformname RAP-LAB, Messenger als Text-Chat, kein Lyrics-Editor.
- Nichts committet. Git zeigt: `ttest.tct` gelöscht (nicht gestaged); ungetrackt sind `CLAUDE.md`, `handoff.md`, `LICENSE`, `README.md`, `agent-ops-example.json`, `img/`, `user-ops.json`.

## Durchgeführte Tests

- Jede Änderung an `user-ops.json`: JSON geparst und mit Sicherung verglichen, nur das Zielfeld wich ab.
- `CLAUDE.md`: Zeilenvergleich mit Sicherung.
- `go version` ausgeführt.
- Hardware per `Get-CimInstance` und `nvidia-smi` ausgelesen.
- Bilder aus `img/` angesehen, Farben gemessen (jedes 6. Pixel, Klassen neon, gold, dunkel).
- `go`-Build, Server und Browser wurden nicht getestet, es gibt noch nichts zum Ausführen.

## Messwerte

- `go version go1.27.0 windows/amd64`, Pfad `C:\Program Files\Go\bin\go.exe`.
- Hardware und Editor: siehe `resources.tools` in `user-ops.json`.

| Bild | Maße | Neon | Gold | Dunkel |
|---|---|---|---|---|
| `krone-cover.jpg` | 1376x768 | #83CA67 | #AF8F5A | #0F0F07 |
| `crone-cover-holzback.jpg` | 1024x1024 | #8DCF75 | #A6895C | #2A2720 |
| `leather-manifesto.jpg` | 1672x941 | #52B916 | #C1A955 | #111207 |
| `greenlether-back1.jpg` | 1365x768 | #679F5E | - | #141F0C |
| `bluelether-back2.jpg` | 1365x768 | - | - | #0E191E |
| `unterschrift.jpg` | 1410x752 | - | #A28A61 | #2E251A |

## Offene Fragen

Vorgeschlagen, von Roman noch nicht bestätigt:

- Variablen: `--bg #0F0F07`, `--flaeche #20250E`, `--neon #83CA67`, `--neon-glow #52B916`, `--gold #C1A955`, `--text #F2EBD9` (ohne Bildbeleg).
- Schriften: Barlow Condensed für Überschriften, Barlow für Fließtext, Handschrift nur als Logo.
- Positionen: oben links kleine Krone plus Schriftzug, oben rechts Button „Anzeige posten“, darunter Formular, mittig eine Feed-Spalte von etwa 640 px; Leder nur als Seitenhintergrund, Gold für Namen und Kategorien, Neon nur für Aktionen.

Noch zu klären oder zu tun, jeweils nach Freigabe:

- Schriftzug liest sich eher wie „Rapp-Cab“: so lassen oder klar lesbar als „RAP-LAB“ neu setzen?
- `unterschrift.jpg` hat ein eingebranntes Schachbrettmuster. Krone und Schriftzug werden freigestellt als PNG oder SVG gebraucht.
- `AGENTS.md` für Antigravity CLI und opencode: vorher prüfen, ob beide sie lesen.
- `README.md` veraltet: Zeile 9, Zeile 36, Stack-Abschnitt.
- `agent-ops-example.json` ist während der Sitzung aufgetaucht, Herkunft unbekannt, nicht geöffnet.

## Wiedereinstieg

1. `CLAUDE.md` und `user-ops.json` lesen.
2. Roman fragen: Passen Farben, Schriften und Positionen, und was geschieht mit dem Schriftzug?
3. Danach den statischen Wegwerf-Entwurf bauen (Feed, Formular, Beispielanzeigen, keine Speicherung, außerhalb des Repos).
4. Erst wenn das Aussehen eingefroren ist: acht Punkte für die kleinste `main.go` vorlegen.
