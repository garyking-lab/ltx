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
# Spotlight: emulate_aux overwrites the PDF in place (same inode), and inside
# Google Drive folders Spotlight misses in-place overwrites — the Finder
# "Recently Modified" smart folder shows the PDF stale or not at all. A plain
# mdimport here is not enough: Drive's upload cycle re-touches the file seconds
# later and the fresh record is lost again (observed repeatedly). New-inode
# files (aux, out, synctex) always index correctly, so give the PDF a new inode
# too — copy to a dot-temp (cp -p keeps the mtime) and rename over — then
# mdimport. Even that record dies when Drive finishes uploading (observed:
# fresh at +3s, gone by +150s), so a detached loop re-imports at +30s, +2min,
# +5min, bracketing the invalidation window; the spotlight-freshen LaunchAgent
# (gk-mac-setup) remains the backstop. stdout/stderr/stdin are detached so the
# loop never holds open LaTeX Workshop's build pipe. On non-macOS (no
# mdimport) this whole branch is a no-op.
$success_cmd = 'test ! -f %R.fls || (mkdir -p %Y && mv -f %R.fls %Y); if [ -f %R.pdf ] && command -v mdimport >/dev/null 2>&1; then cp -p %R.pdf .%R.pdf.gktmp && mv -f .%R.pdf.gktmp %R.pdf; mdimport %R.pdf %R.synctex.gz >/dev/null 2>&1; ( for d in 30 90 180; do sleep $d; mdimport %R.pdf; done ) >/dev/null 2>&1 </dev/null & fi; true';
