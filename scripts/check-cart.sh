#!/bin/bash
# Prüft die Cartridge-Dateien und ob die Versionen im README zu den Bau-Skripten passen.
# Läuft ohne root und ohne Downloads: scripts/check-cart.sh
set -euo pipefail
cd "$(dirname "$0")/.."

errors=0
fail() { echo "FEHLER: $*"; errors=$((errors + 1)); }
value() { sed -n "s/^$1=//p" "$2" | head -1; }

KZI=cart/cart.kzi
for key in Name Id Exec Icon Runtime; do
  [ -n "$(value "$key" "$KZI")" ] || fail "$KZI: $key fehlt oder ist leer"
done

icon="cart/$(value Icon "$KZI")"
if [ ! -f "$icon" ]; then
  fail "Icon $icon fehlt"
elif [ "$(head -c 8 "$icon" | od -An -tx1 | tr -d ' \n')" != 89504e470d0a1a0a ]; then
  fail "$icon ist keine PNG-Datei"
fi

# build-cart.sh legt die Runtime als <Runtime>-<Version>.kzr auf die Cartridge
runtime=$(value Runtime "$KZI")
grep -qE "^RUNTIME_URL=.*/${runtime}-[0-9.]+\.kzr\"" scripts/build-cart.sh \
  || fail "Runtime '$runtime' passt nicht zu RUNTIME_URL in build-cart.sh"

gcompris=$(value GCOMPRIS_VERSION scripts/build-cart.sh)
grep -F '| [GCompris]' README.md | grep -qF "| $gcompris |" \
  || fail "README nennt nicht GCompris $gcompris"

kazeta=$(value KAZETA_RELEASE scripts/build-image.sh)   # z. B. 2026-0_c282968
kazeta=${kazeta%%_*}; kazeta=${kazeta/-/.}
grep -F '| [KazetaOS]' README.md | grep -qF "| $kazeta |" \
  || fail "README nennt nicht KazetaOS $kazeta"

[ "$errors" -eq 0 ] || exit 1
echo "Cartridge und Versionen in Ordnung (GCompris $gcompris, KazetaOS $kazeta)"
