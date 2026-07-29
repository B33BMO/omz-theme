# omz-theme

A lite TUI theme selector for [oh-my-zsh](https://ohmyz.sh).

Browse every theme you have installed, see a **real** preview of each prompt —
actual colors, actual git status, actual multi-line layouts — and hit <kbd>⏎</kbd>
to write your pick into `~/.zshrc`.

![omz-theme in action](demo/demo.gif)

One zsh script. No dependencies, no build step, no runtime beyond the shell
you already have.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/B33BMO/omz-theme/main/install.sh | sh
```

Installs to `~/.local/bin/omz-theme`. Override with `PREFIX=/usr/local/bin`.

Or just grab the one file:

```sh
curl -fsSLo ~/.local/bin/omz-theme \
  https://raw.githubusercontent.com/B33BMO/omz-theme/main/omz-theme
chmod +x ~/.local/bin/omz-theme
```

## Use

```sh
omz-theme
```

| key | |
|---|---|
| <kbd>↑</kbd> <kbd>↓</kbd> / <kbd>j</kbd> <kbd>k</kbd> | move |
| <kbd>/</kbd> | filter by name |
| <kbd>⏎</kbd> | apply to `.zshrc` and quit |
| <kbd>s</kbd> | test-drive in a real interactive shell |
| <kbd>r</kbd> | jump to a random theme |
| <kbd>g</kbd> / <kbd>G</kbd> | top / bottom |
| <kbd>ctrl-d</kbd> / <kbd>ctrl-u</kbd> | page down / up |
| <kbd>esc</kbd> | clear filter, or quit |
| <kbd>q</kbd> | quit |

Themes already installed are marked with a green `●` if they're the one
currently set.

### Reload automatically

`omz-theme` exits `0` when you applied a theme and `10` when you quit without
changing anything, so this alias does the right thing either way:

```sh
alias omzt='omz-theme && exec zsh'
```

### Without the TUI

```sh
omz-theme --list             # every installed theme, current one starred
omz-theme --current          # what's in your .zshrc right now
omz-theme --set agnoster     # set it directly
omz-theme --preview fino     # render one prompt to stdout
omz-theme --refresh          # rebuild the preview cache
```

## How the previews work

Sourcing 150 themes into your live shell would be a mess, so `omz-theme` shells
out to a single throwaway `zsh -f` process that:

- sources just the oh-my-zsh libraries themes actually need (`git.zsh`,
  `spectrum.zsh`, `vcs_info`, …)
- points `$HOME` at a scratch directory containing a small git repo with a
  dirty working tree, so themes that show a branch and status have something
  real to report
- sources each theme in its own subshell — a theme that explodes takes nothing
  else with it
- runs the theme's `precmd` hooks, then expands `$PROMPT` and `$RPROMPT` with
  `print -P`

The rendered output is cached under `~/.cache/omz-theme/` and reused until a
theme file changes, so startup after the first run is instant.

Cursor-movement and window-title escapes are stripped from previews (a few
themes nudge the cursor up a line or set the terminal title — great in a real
prompt, chaos inside a list). Colors and charset switches are kept.

## Regenerating the demo

The README GIF is recorded with [vhs](https://github.com/charmbracelet/vhs)
from `demo/demo.tape`:

```sh
vhs demo/demo.tape
```

You'll need `vhs`, `ttyd`, `ffmpeg`, and a Nerd Font for the powerline glyphs —
the tape asks for `JetBrainsMonoNL Nerd Font Mono`, so change `Set FontFamily`
if you have a different one.

The tape redirects `$HOME` to a throwaway directory before it starts, so
recording it applies a theme for real without touching your own `.zshrc`. It
also sets two variables that exist purely for recordings, and that you'd never
want in normal use:

| variable | effect |
|---|---|
| `OMZ_THEME_DEMO_HOST` | passed to the renderer as `$HOST`, so `%m`/`%M` segments show that name instead of your machine's |
| `OMZ_THEME_DEMO_USER` | substituted for your username in rendered previews (`%n` resolves through `getpwuid` and ignores the environment) |

Demo renders are cached separately from real ones, so using these won't leave a
sanitized hostname sitting in the previews you actually browse.

## Notes

- Your `.zshrc` is backed up to `.zshrc.omz-theme.bak` before every write.
- If you have more than one `ZSH_THEME=` line, the first is updated and the
  rest are commented out with a marker, since only the last one was winning
  anyway.
- The picker re-execs itself with `zsh -f`, so nothing in your rc files can
  leak into it — and it doesn't pay your shell's startup cost.
- Themes that need a plugin you don't have loaded (`virtualenv`, `ruby`, …)
  render with those segments empty rather than failing.

## License

MIT
