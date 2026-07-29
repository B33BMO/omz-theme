#!/bin/sh
#
# omz-theme installer
#
#   curl -fsSL https://raw.githubusercontent.com/B33BMO/omz-theme/main/install.sh | sh
#
# Overridable:
#   REPO=owner/name   BRANCH=main   PREFIX=$HOME/.local/bin

set -eu

REPO="${REPO:-B33BMO/omz-theme}"
BRANCH="${BRANCH:-main}"
PREFIX="${PREFIX:-$HOME/.local/bin}"
RAW="https://raw.githubusercontent.com/$REPO/$BRANCH/omz-theme"

# ---- pretty ---------------------------------------------------------------
if [ -t 1 ]; then
  B=$(printf '\033[1m'); D=$(printf '\033[38;5;242m')
  G=$(printf '\033[38;5;78m'); R=$(printf '\033[38;5;203m')
  A=$(printf '\033[38;5;44m'); O=$(printf '\033[0m')
else
  B=''; D=''; G=''; R=''; A=''; O=''
fi

say()  { printf '%s\n' "$*"; }
ok()   { printf '  %s✔%s %s\n' "$G" "$O" "$*"; }
warn() { printf '  %s!%s %s\n' "$R" "$O" "$*"; }
die()  { printf '  %s✘%s %s\n' "$R" "$O" "$*" >&2; exit 1; }

say ""
say "  ${B}${A}omz-theme${O} ${D}— a lite TUI theme selector for oh-my-zsh${O}"
say ""

# ---- prerequisites --------------------------------------------------------
command -v zsh >/dev/null 2>&1 || die "zsh is not installed — install it first, then re-run this."
ok "zsh $(zsh -c 'echo $ZSH_VERSION' 2>/dev/null)"

OMZ="${ZSH:-$HOME/.oh-my-zsh}"
if [ -d "$OMZ" ]; then
  ok "oh-my-zsh at ${OMZ}"
else
  warn "oh-my-zsh not found at ${OMZ}"
  warn "install it with:  sh -c \"\$(curl -fsSL https://install.ohmyz.sh)\""
  warn "continuing anyway — omz-theme will just have nothing to show yet."
fi

# ---- fetch ----------------------------------------------------------------
# Running from a local checkout? Use the file that's already here.
# Piped from curl, $0 is just "sh", so require that we were really invoked as a
# file — otherwise a stray ./omz-theme in the user's cwd would get installed.
SRC=""
case "$0" in
  */install.sh|install.sh)
    SELF_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || true)
    if [ -n "$SELF_DIR" ] && [ -f "$SELF_DIR/omz-theme" ]; then
      SRC="$SELF_DIR/omz-theme"
      ok "installing from local checkout"
    fi
    ;;
esac

TMP=$(mktemp) || die "could not create a temp file"
trap 'rm -f "$TMP"' EXIT INT TERM

if [ -n "$SRC" ]; then
  cat -- "$SRC" > "$TMP"
elif command -v curl >/dev/null 2>&1; then
  curl -fsSL "$RAW" -o "$TMP" || die "download failed: $RAW"
  ok "downloaded from $REPO@$BRANCH"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP" "$RAW" || die "download failed: $RAW"
  ok "downloaded from $REPO@$BRANCH"
else
  die "need curl or wget to download omz-theme"
fi

# Make sure we got the script and not a 404 page or a captive-portal login form.
head -n 1 -- "$TMP" | grep -q '^#!.*zsh' || die "that download doesn't look like omz-theme — aborting."
zsh -n "$TMP" 2>/dev/null || die "downloaded script failed a syntax check — aborting."

# ---- install --------------------------------------------------------------
mkdir -p -- "$PREFIX" || die "could not create $PREFIX"
DEST="$PREFIX/omz-theme"
cat -- "$TMP" > "$DEST" || die "could not write $DEST"
chmod +x -- "$DEST"
ok "installed ${B}${DEST}${O}"

# ---- PATH -----------------------------------------------------------------
case ":$PATH:" in
  *":$PREFIX:"*) ON_PATH=1 ;;
  *)             ON_PATH=0 ;;
esac

say ""
if [ "$ON_PATH" -eq 1 ]; then
  say "  Run it:  ${B}omz-theme${O}"
else
  warn "$PREFIX is not on your \$PATH"
  say "  Add this to your ${B}~/.zshrc${O}:"
  say ""
  say "      ${A}export PATH=\"${PREFIX}:\$PATH\"${O}"
  say ""
  say "  Or run it directly:  ${B}${DEST}${O}"
fi

say ""
say "  ${D}Tip — to reload your shell automatically after picking a theme,${O}"
say "  ${D}add this alias to your ~/.zshrc:${O}"
say ""
say "      ${A}alias omzt='omz-theme && exec zsh'${O}"
say ""
