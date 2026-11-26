# Advantage360 Pro mit ZMK

GitHub Actions baut mit der Matrix aus `build.yaml` beide Tastaturhälften und stellt die UF2-Dateien als Artefakt bereit. Die Board-Definitionen kommen direkt aus Upstream-ZMK.

## Keymap

Im [Keymap Editor](https://nickcoutsos.github.io/keymap-editor/) lässt sich `config/adv360pro.keymap` mit dem Layout **Kinesis Advantage360** öffnen.

| Daumen halten | Ctrl | Alt | Zieltasten |
| --- | --- | --- | --- |
| Delete | Z | X | Rechte Hand |
| Enter | . | / | Linke Hand |

Die Modifier können einzeln oder zusammen gehalten und in beliebiger Reihenfolge losgelassen werden. `ctrl_held` und `alt_held` sind transparente Layer. Die vier Conditional-Layer-Regeln aktivieren damit `shortcut_right` oder `shortcut_left`. Pro Hand gibt es eine Belegung für die Zieltasten.

## Beleuchtung

Die Tastenhintergrundbeleuchtung nutzt die Upstream-Board-Konfiguration. Die farbigen Kinesis-Statusanzeigen für Layer, Bluetooth-Profile, Lock-Status und Akkustand sind Teil der Hersteller-Firmware. Das vorhandene RGB-Binding steuert in Upstream-ZMK die normale RGB-Funktion. [Hinweise zum Board](https://github.com/zmkfirmware/zmk/tree/v0.3.0/app/boards/arm/adv360pro)

## ZMK aktualisieren

1. Die [ZMK-Releases](https://github.com/zmkfirmware/zmk/releases) und die zugehörigen Änderungshinweise prüfen.
2. Den neuen stabilen Tag in `config/west.yml` und in `.github/workflows/build.yml` im selben Commit setzen.
3. Beide Builds prüfen und das linke und rechte UF2 aus demselben Build verwenden. Bei größeren ZMK-Updates auch die Board-Ziele in `build.yaml` mit den Versionshinweisen abgleichen.
