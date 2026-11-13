# RAP-LAB (Repo: NEW-LAB)

Soziales Netzwerk für Musiker und Kreative: Kontakt-, Präsentations- und Vermittlungsplattform mit Vernetzung, globalem Feed für Anzeigen, Suche und Text-Messenger. Keine Produktionssoftware, kein Lyrics-Editor.

Stand: Sauberer Neubau, noch kein Code. Gearbeitet wird ausschließlich in diesem Repo.

## Festgelegt

- Zuerst Web-App, Handy-App erst später bei Erfolg.
- Eine einzige `main.go`, bis weitere Dateien nachweislich nötig sind.
- Erster Ablauf: Anzeige posten und im globalen Feed sehen. Anmeldung und Konten erst danach.
- Ohne die alten JS-, CSS- und HTML-Dateien.
- Start mit Go und `anzeigen.jsonl`, PostgreSQL erst bei belegtem Bedarf.

## Offen

- `README.md` ist veraltet: Zeile 9 (`LABv1`), Zeile 36 (Lyrics-Editor) und der Stack-Abschnitt (PostgreSQL). Ändern nur nach Freigabe.

## Session-Start

`user-ops.json` vollständig einlesen und als Arbeitskontext verwenden. Nichts daran eigenmächtig ändern oder hineininterpretieren. Bestätigtes von Annahmen trennen, bei Lücken oder Widersprüchen gezielt nachfragen.

## Daueranweisungen

- Antworten maximal in einem Absatz, außer Roman sagt etwas anderes. Kernel-Update-Vorschläge behalten ihr mehrzeiliges Format.
- Ab jetzt in jeder Antwort auf mögliche Kernel-Update-Vorschläge achten (siehe „Kernel-Updates“).

## Arbeitsregeln

Verbindlich ist ZG-1, Version 1.0 (`docs/working/zusammenarbeit-gesetze.md`), ergänzt durch `docs/working/ARBEITSWEISE.md`; bei Konflikten gilt `docs/working/entwicklungsphilo.txt`. Kernpunkte:

- Roman bestimmt Ziel, Umfang, Freigaben und was als „fertig“ gilt. Die KI schlägt vor und beweist, startet nichts ohne Freigabe.
- Unklar: nachfragen, nicht raten. Folgeaufgaben notieren und vorlegen, nicht ungefragt erledigen.
- Vor jedem Schritt schriftlich: Ziel, Mindestkriterien, Qualitätskriterien, erlaubte Mittel, erwartetes Ergebnis, Prüfverfahren, Fehlerbedingungen, Verbote.
- Genau eine Änderung pro Schritt. Vor dem Eingriff sichern.
- Erfolg nur mit ausgeführtem Nachweis, dazu den genauen Befehl zum Selbstprüfen.
- Keine Struktur auf Vorrat. Neuer Baustein nur mit Protokollzeile:
  `BAUSTEIN: <name> | AUSLÖSER: <a/b/c aus § 6.3> | BELEG: <Zahl oder Datei:Zeile> | INVARIANTE: <Prädikat>`
- Bei UX- und Produktentscheidungen sagen, dass die Methode dort nicht passt.
- Sitzungsende: `handoff.md` mit Stand, durchgeführten Tests, Messwerten, offenen Fragen und Wiedereinstiegspunkt.

## Kernel-Updates

Bei neuen, relevanten Informationen über Roman (Identität, Ziele, Ressourcen, Fähigkeiten, Projekte, Fortschritte, Blockaden, Prioritäten, Zielgruppe) einen Vorschlag machen, nur bei echtem Informationsgewinn, Ähnliches zusammengefasst, ohne Doppelungen. Ausschließlich dieses Format:

```
Kernel-Update-Vorschlag:
Ziel-Datei: [user-ops.json oder agent-ops.json]
Bereich: [genauer Speicherpfad]
Bisheriger Stand: [bisheriger Inhalt]
Neuer Eintrag: [vorgeschlagener Inhalt]
Begründung: [warum diese Information relevant ist]
```

Nie behaupten, etwas sei gespeichert, solange es nicht geschrieben und geprüft ist. Bestätigung gibt den Vorschlag frei, Ablehnung verwirft ihn.
