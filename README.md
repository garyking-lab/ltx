# ltx — a smart LaTeX build wrapper

Repository: `https://github.com/garyking-lab/ltx.git` (public, MIT licence).

A single command that compiles a LaTeX document correctly and quietly, then
summarizes the warnings that actually matter. It wraps
[`latexmk`](https://ctan.org/pkg/latexmk) and adds:

- **Minimum number of runs.** `latexmk` figures out how many `pdflatex` /
  `xelatex` / `lualatex` passes are needed (for `\ref`, `\tableofcontents`,
  etc.). For Xe/Lua, `ltx` also re-reads the log (binary-safe) and forces
  extra passes if it still says “Rerun to get…”, which latexmk sometimes
  misses.
- **Right bibliography engine, only when needed.** Runs `biber` *or* `bibtex`
  automatically based on the document.
- **Cross-document references (`xr`).** Detects `\externaldocument{...}` targets,
  compiles the whole set, and re-runs until the cross-document references stop
  changing. The search follows `\include` / `\input` too, so a link hidden in an
  included file (a split-up document) is still found.
- **Stops at the first real error.** Shows you that error and nothing else, so the
  message can't scroll away. Fix it and re-run — `latexmk` resumes.
- **Curated warning summary.** Hides the usual compiler chatter and prints the
  warnings worth acting on: undefined `\ref`/`\cite`, multiply-defined labels
  (ignoring harmless xr/bibliography anchor collisions), and bibliography
  problems (each tagged with the `.bib` file the entry lives in).
- **Incremental xr builds.** Cross-document partners rebuild only when latexmk
  detects a change — not a forced full rebuild every time.
- **Skim integration (macOS).** On success, opens the PDF you asked for in Skim,
  or reloads it if already open, and brings that window to the front on the
  same Space as the terminal that ran `ltx`. `ltx --noskim` (or `LTX_NOSKIM=1`)
  skips that raise — VS Code on-save uses it so the editor keeps focus.
- **Tidy `build/` folder.** Aux/log/fdb/fls (and ltx caches) go in a shared
  `build/` subfolder for every `.tex` in the project. The PDF and SyncTeX file
  stay next to the `.tex` (Skim ↔ Emacs line sync unchanged). Override with
  `LTX_AUXDIR=…`.
- **Foreign aux from Emacs/VS Code.** If those editors left a different
  layout (aux beside the `.tex`, PDF in `build/`, or another engine), `ltx`
  clears **that document's** aux before building. It does not wipe aux on
  every run. If a compile still fails, it clears that document once and
  retries, so leftover aux is not reported as a source error. A real `.tex`
  error is shown after that one retry.

## Requirements

- A TeX distribution providing `latexmk`, `pdflatex`, and `biber`/`bibtex`
  (e.g. MacTeX / TeX Live; the script adds `/Library/TeX/texbin` to `PATH`).
- `perl` (ships with macOS) — used to locate offending `.bib` entries.
- [Skim](https://skim-app.sourceforge.io/) (optional, macOS) — for automatic PDF viewing after a successful build.

## Usage

```sh
ltx file        # build file.tex (the .tex is optional); also builds any
                #   \externaldocument / \include / \input targets it finds
ltx -v file     # verbose: also show full latexmk/pdflatex output
ltx -c file     # clean aux/log files (keep the PDF), then stop
ltx -C file     # clean everything including the PDF, then stop
ltx -h          # help
```

## Install

```sh
git clone https://github.com/garyking-lab/ltx.git
cd ltx
./install.sh
```

This installs `ltx` to `~/bin/ltx` (creating `~/bin` if needed) and merges the
auxdir settings into `~/.latexmkrc` (so plain `latexmk` and Emacs agree with
`ltx`). To use another directory, set `INSTALL_DIR`:

```sh
INSTALL_DIR=/usr/local/bin ./install.sh
```

If `~/bin` is not already on your `PATH`, add to `~/.zshrc`:

```sh
export PATH="$HOME/bin:$PATH"
```

Manual install (same result):

```sh
mkdir -p ~/bin
install -m 0755 ltx ~/bin/ltx
# optional: copy or merge latexmkrc into ~/.latexmkrc
```

Add `build/` to your project `.gitignore` if you track LaTeX sources in git.
