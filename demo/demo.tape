# demo/demo.tape — the README recording, for https://github.com/charmbracelet/vhs
#
#   vhs demo/demo.tape        (run from the repo root)
#
# Needs: vhs, ttyd, ffmpeg, and a Nerd Font for the powerline glyphs. Without a
# patched font the agnoster frames come out as tofu — swap FontFamily below for
# whatever you have, and drop the agnoster beat if you'd rather not install one.

Output demo/demo.gif

Require zsh

Set Shell        zsh
Set FontFamily   "JetBrainsMonoNL Nerd Font Mono"
Set FontSize     19
Set Width        1120
Set Height       720
Set Padding      22
Set Framerate    24
Set WindowBar    Colorful
Set TypingSpeed  55ms

# ---------------------------------------------------------------------------
# Setup, off camera.
#
# The demo applies a theme for real, so $HOME is redirected to a throwaway dir —
# recording this never rewrites the .zshrc of whoever runs it, and the "applied"
# frame still reads ~/.zshrc the way a viewer expects. $ZSH is already exported
# by then, so the picker still finds the real themes.
#
# DEMO_HOST/DEMO_USER keep the recordist's machine name out of the previews.
# Previews are rendered up front so the take opens on a warm cache rather than
# four seconds of progress text, and the recording shell gets a plain prompt of
# its own so the frames show the picker and nothing else.
# ---------------------------------------------------------------------------
Hide
Type "export PATH=$PWD:$PATH"                             Enter
Type "export OMZ_THEME_DEMO_HOST=omz"                     Enter
Type "export OMZ_THEME_DEMO_USER=demo"                    Enter
Type "export HOME=$(mktemp -d)"                           Enter
Type "print 'ZSH_THEME=robbyrussell' > $HOME/.zshrc"      Enter
Type "omz-theme --preview robbyrussell >/dev/null 2>&1"   Enter
Type "PROMPT='%F{44}❯%f '"                                Enter
Type "clear"                                              Enter
Sleep 500ms
Show

# ---------------------------------------------------------------------------
# 1. Open it.
# ---------------------------------------------------------------------------
Type "omz-theme"
Sleep 700ms
Enter
Sleep 2s

# ---------------------------------------------------------------------------
# 2. Walk the list — the preview pane redraws on every move.
# ---------------------------------------------------------------------------
Down    Sleep 900ms
Down    Sleep 900ms
Down    Sleep 900ms
Down    Sleep 1200ms

# ---------------------------------------------------------------------------
# 3. Filter by name. fino is a good two-line prompt.
#    Escape backs out of the filter without leaving the picker.
# ---------------------------------------------------------------------------
Type "/"
Sleep 400ms
Type "fino"
Sleep 2s
Escape
Sleep 800ms

# ---------------------------------------------------------------------------
# 4. Now a powerline one, and take it.
#    First Enter accepts the filter, second applies the theme.
# ---------------------------------------------------------------------------
Type "/"
Sleep 300ms
Type "agnoster"
Sleep 1800ms
Enter
Sleep 900ms
Enter
Sleep 3s
