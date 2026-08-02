# unix-tricks default latexmkrc — keep project folders tidy.
# Aux/log/fdb go in build/; PDF + SyncTeX stay next to the .tex.
# Installed to ~/.latexmkrc by ./install.sh (also used by plain `latexmk` / Emacs).
$aux_dir = 'build';
$emulate_aux = 1;
