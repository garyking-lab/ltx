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
$success_cmd = 'test ! -f %R.fls || (mkdir -p %Y && mv -f %R.fls %Y)';
