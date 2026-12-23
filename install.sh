#!/bin/bash
# Instala SpotFish en ~/.local: el lanzador, su .desktop y las traducciones.

set -e

cd "$(dirname "$0")"

BIN="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
AUTOSTART="$HOME/.config/autostart"
LOCALE="$HOME/.local/share/locale"

mkdir -p "$BIN" "$APPS" "$AUTOSTART" "$LOCALE"

# Eliminate any daemon autostart created by a previous installation.
# SpotFish is on-demand by default: it starts when invoked and exits on close.
rm -f "$AUTOSTART/spotfish-daemon.desktop"
rm -f "$AUTOSTART/spotfish-hotkey.desktop" "$AUTOSTART/spotfish-shortcut.desktop"
rm -f "$BIN/spotfish-hotkey" "$BIN/spotfish-setup-shortcut" "$BIN/spotfish-shortcut.py"

echo "Compilando SpotFish..."
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build build -j"$(nproc)"

echo "Instalando binarios en $BIN"
install -m 755 build/spotfish "$BIN/spotfish"
install -m 755 build/cutefish-spotfish "$BIN/cutefish-spotfish" 2>/dev/null || true
# Script de toggle vía D-Bus
cat > "$BIN/spotfish-toggle" <<'TOGGLE_EOF'
#!/bin/sh
dbus-send --session --dest=org.cutefish.Spotlight /Spotlight org.cutefish.Spotlight.Toggle >/dev/null 2>&1
TOGGLE_EOF
chmod +x "$BIN/spotfish-toggle"

# Instalar traducciones (i18n): todos los idiomas de po/*.po
echo ""
echo "Instalando traducciones..."
for po in po/*.po; do
    lang=$(basename "$po" .po)
    mkdir -p "$LOCALE/$lang/LC_MESSAGES"
    if command -v msgfmt >/dev/null 2>&1; then
        msgfmt -o "$LOCALE/$lang/LC_MESSAGES/spotlight.mo" "$po" 2>/dev/null || continue
        echo "   $lang instalado"
    elif [ -f "po/locale/$lang/LC_MESSAGES/spotlight.mo" ]; then
        install -m 644 "po/locale/$lang/LC_MESSAGES/spotlight.mo" "$LOCALE/$lang/LC_MESSAGES/"
        echo "   $lang instalado (precompilado)"
    fi
done

# El .desktop de SpotFish
sed "s|^Exec=spotfish |Exec=$BIN/spotfish |" data/spotfish.desktop > "$APPS/spotfish.desktop"

# Icono de la aplicación (lupa de cristal)
ICONSDIR="$HOME/.local/share/icons/hicolor/scalable/apps"
mkdir -p "$ICONSDIR"
install -m 644 data/icons/spotfish.svg "$ICONSDIR/spotfish.svg"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true

echo
echo "=============================================="
echo "  SpotFish instalado en ~/.local"
echo "=============================================="
echo ""
echo "Para usarlo ahora, sin reiniciar la sesión:"
echo "  $BIN/spotfish --daemon &"
echo "  $BIN/spotfish-toggle        # Abrir/cerrar SpotFish"
echo ""
echo "Idiomas soportados: inglés, francés, español, turco"
echo "  (el idioma se detecta automáticamente de LANG/LC_MESSAGES)"
echo ""
echo "Abre el lanzador ejecutando: $BIN/spotfish"
