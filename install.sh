#!/usr/bin/env bash
# One-line installer:
#   curl -fsSL https://raw.githubusercontent.com/Trevor-crypto243/claude-acct/main/install.sh | bash
set -euo pipefail

REPO="Trevor-crypto243/claude-acct"
DEST="${PREFIX:-$HOME/.local/bin}"
SRC="https://raw.githubusercontent.com/$REPO/main/bin/claude-acct"

command -v curl >/dev/null || { echo "claude-acct: curl is required" >&2; exit 1; }
command -v python3 >/dev/null || echo "claude-acct: warning, python3 not found (used to read account labels)" >&2

mkdir -p "$DEST"
curl -fsSL "$SRC" -o "$DEST/claude-acct"
chmod +x "$DEST/claude-acct"

echo "installed to $DEST/claude-acct"
case ":$PATH:" in
  *":$DEST:"*) ;;
  *) echo "note: $DEST is not on your PATH. Add this to your shell rc:"
     echo "      export PATH=\"$DEST:\$PATH\"" ;;
esac
echo "next: claude-acct save <name-for-your-current-account>"
