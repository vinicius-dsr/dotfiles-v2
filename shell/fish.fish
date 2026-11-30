# Extras do fish (ligado pelo install.sh em ~/.config/fish/conf.d/, então não mexe no config.fish).
# Abreviações expandem ao apertar espaço, então dá para ver/editar o comando de verdade.
if status is-interactive
    set -g fish_greeting
    set -gx EDITOR nvim

    if type -q eza
        abbr -a ls eza --icons --group-directories-first
        abbr -a ll eza -l --icons --git --group-directories-first
        abbr -a la eza -la --icons --git --group-directories-first
        abbr -a lt eza --tree --level=2 --icons
    end
    if type -q bat
        set -gx BAT_THEME ansi          # cores do terminal, ou seja, do wallpaper
        abbr -a cat bat --plain
    end
    abbr -a v nvim
    abbr -a g git

    # cd aprende os diretórios que você usa (cd proj -> ~/algum/lugar/proj); cdi abre a busca.
    type -q zoxide; and zoxide init fish --cmd cd | source
    # CTRL+R: histórico; CTRL+T: arquivos; ALT+C: entrar numa pasta.
    type -q fzf; and fzf --fish | source
end
