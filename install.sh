#!/usr/bin/env bash
# Install ltx into a directory on your PATH (default: ~/bin), and install the
# shared latexmkrc that puts aux files in build/.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
SRC="$ROOT/ltx"
LATEXMKRC_SRC="$ROOT/latexmkrc"
INSTALL_DIR="${INSTALL_DIR:-$HOME/bin}"
DEST="$INSTALL_DIR/ltx"
LATEXMKRC_DEST="${LATEXMKRC_DEST:-$HOME/.latexmkrc}"

MARKER_BEGIN="# >>> unix-tricks latexmkrc >>>"
MARKER_END="# <<< unix-tricks latexmkrc <<<"

if [ ! -f "$SRC" ]; then
  echo "install.sh: $SRC not found (run from the unix-tricks repo)." >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
install -m 0755 "$SRC" "$DEST"
echo "Installed $DEST"

# Merge (or create) ~/.latexmkrc with our auxdir settings.
if [ -f "$LATEXMKRC_SRC" ]; then
  BLOCK_FILE=$(mktemp)
  {
    printf '%s\n' "$MARKER_BEGIN"
    cat "$LATEXMKRC_SRC"
    printf '%s\n' "$MARKER_END"
  } > "$BLOCK_FILE"
  if [ -f "$LATEXMKRC_DEST" ] && grep -qF "$MARKER_BEGIN" "$LATEXMKRC_DEST" 2>/dev/null; then
    # Replace existing managed block (file-based so multiline is safe)
    awk -v begin="$MARKER_BEGIN" -v end="$MARKER_END" -v bf="$BLOCK_FILE" '
      $0 == begin { while ((getline line < bf) > 0) print line; close(bf); skip=1; next }
      $0 == end { skip=0; next }
      !skip { print }
    ' "$LATEXMKRC_DEST" > "$LATEXMKRC_DEST.tmp"
    mv "$LATEXMKRC_DEST.tmp" "$LATEXMKRC_DEST"
    echo "Updated managed block in $LATEXMKRC_DEST"
  elif [ -f "$LATEXMKRC_DEST" ]; then
    printf '\n' >> "$LATEXMKRC_DEST"
    cat "$BLOCK_FILE" >> "$LATEXMKRC_DEST"
    echo "Appended auxdir settings to $LATEXMKRC_DEST"
  else
    cat "$BLOCK_FILE" > "$LATEXMKRC_DEST"
    echo "Installed $LATEXMKRC_DEST"
  fi
  rm -f "$BLOCK_FILE"
fi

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
