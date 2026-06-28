#!/usr/bin/env bash
# Install ltx into a directory on your PATH (default: ~/bin).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
SRC="$ROOT/ltx"
INSTALL_DIR="${INSTALL_DIR:-$HOME/bin}"
DEST="$INSTALL_DIR/ltx"

if [ ! -f "$SRC" ]; then
  echo "install.sh: $SRC not found (run from the unix-tricks repo)." >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
install -m 0755 "$SRC" "$DEST"

echo "Installed $DEST"

case ":${PATH}:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo
    echo "Note: $INSTALL_DIR is not on your PATH yet."
    echo "Add this to ~/.zshrc (or ~/.bash_profile), then restart the terminal:"
    echo
    echo "  export PATH=\"\$HOME/bin:\$PATH\""
    echo
    echo "Or run once in this shell:"
    echo
    echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
