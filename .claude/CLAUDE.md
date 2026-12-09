# Dock Organizer – Hinweise für Claude

macOS-App (SwiftUI, Swift 5.9, macOS 14+), Swift Package ohne Xcode-Projekt. Speichert Dock-Anordnungen als Profile und wechselt per Tastenkürzel, Menüleiste oder Dock-Stapel.

## Bauen und starten
- `./build.sh` baut universell (arm64 + x86_64), installiert nach `/Applications/Dock Organizer.app`, beendet die laufende App und legt `build/DockOrganizer-<Version>.zip` an.
- Danach die App wieder öffnen: `open "/Applications/Dock Organizer.app"`.
- Versionsnummer steht nur in `build.sh` (`CFBundleShortVersionString`, `CFBundleVersion`). Die App liest sie zur Laufzeit (`AppInfo`).

## Aufbau (`Sources/`)
- `Model.swift` – `DockProfile`, `DockPrefs` (liest/schreibt `com.apple.dock`, startet das Dock neu)
- `DockStore.swift` – Profile, Anwenden, Nachprüfung nach dem Wechsel
- `Hotkeys.swift` – globale Tastenkürzel (Carbon), `HUD.swift` – Einblendung beim Wechsel
- `Views.swift` – Hauptfenster und Optionen, `App.swift` – Szenen und Menüs
- `AppBehavior.swift` – Autostart, Hintergrundmodus; `Language.swift` – Sprachwahl; `AppInfo.swift` – Version, GitHub-Links, Hilfe-Menü

## Wichtige Regeln
- **Dock immer per SIGKILL neu starten, nie SIGTERM.** Beim normalen Beenden schreibt das Dock seinen alten Stand zurück und überschreibt das neue Profil (bei schnellen Wechseln scheiterte sonst jeder zweite).
- Nach dem Schreiben prüft `writeAndVerify`, ob das neue Dock den Stand übernommen hat, und schreibt bis zu dreimal neu. `applyGeneration` bricht veraltete Prüfungen ab.

## Texte und Übersetzung
- Ausgangssprache ist Deutsch: Die deutschen Texte im Code sind die Schlüssel.
- Jeder neue sichtbare Text braucht einen Eintrag in `Localization/en.lproj/Localizable.strings`. Platzhalter mit Position schreiben (`%1$@`, `%2$lld`).
- Prüfen: `plutil -lint Localization/en.lproj/Localizable.strings`

## Fehlersuche
- Protokoll: `/usr/bin/log show --last 5m --predicate 'subsystem == "local.dockorganizer"' --style compact` (im zsh `/usr/bin/log` schreiben, `log` ist dort belegt). Kategorien: `hotkeys`, `dock`.
- Profile liegen in `~/Library/Application Support/DockOrganizer/profiles.plist`.

## Git und Veröffentlichen
- Repository: https://github.com/isisasch-art/DockOrganizer (öffentlich), Branch `main`.
- Commits mit der lokal gesetzten `user.email` des Repositorys.
- Releases als Vorabversion mit Tag `v<Version>-test` und der ZIP aus `build/` als Asset.
- Committen, pushen und veröffentlichen nur auf Anweisung.
