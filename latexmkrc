# unix-tricks default latexmkrc — keep project folders tidy.
# Aux/log/fdb go in build/; PDF + SyncTeX stay next to the .tex.
# Installed to ~/.latexmkrc by ./install.sh (also used by plain `latexmk` / Emacs).
$aux_dir = 'build';
$emulate_aux = 1;

# SyncTeX for Skim ↔ Emacs (ltx also passes these; kept here for Emacs/latexmk).
$pdflatex = 'pdflatex -synctex=1 -file-line-error %O %S';
$xelatex  = 'xelatex -synctex=1 -file-line-error %O %S';
$lualatex = 'lualatex -synctex=1 -file-line-error %O %S';

# emulate_aux parks .fls next to the .tex; stow it under aux_dir (same as ltx).
# %R = jobname, %Y = aux dir with trailing slash. Runs after a successful build.
#
# mdimport: emulate_aux overwrites the PDF in place (same inode), and Spotlight
# misses in-place overwrites inside Google Drive's FileProvider folders — the
# Finder "Recently Modified" smart folder then shows the PDF with a stale date
# or not at all. Reimporting the PDF and SyncTeX takes ~0.1s and fixes the
# index; on non-macOS (no mdimport) and on unindexed volumes it is a no-op.
$success_cmd = 'test ! -f %R.fls || (mkdir -p %Y && mv -f %R.fls %Y); ! command -v mdimport >/dev/null 2>&1 || mdimport %R.pdf %R.synctex.gz >/dev/null 2>&1 || true';
