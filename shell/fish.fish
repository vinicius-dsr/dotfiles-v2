# Extras do fish (ligado pelo install.sh em ~/.config/fish/conf.d/, então não mexe no config.fish).
# Aliases: a linha mostra só o que você digitou (ls, cat...), sem expandir o comando.
if status is-interactive
    set -g fish_greeting
    set -gx EDITOR nvim

    if type -q eza
        alias ls 'eza --icons --group-directories-first'
        alias ll 'eza -l --icons --git --group-directories-first'
        alias la 'eza -la --icons --git --group-directories-first'
        alias lt 'eza --tree --level=2 --icons'
    end
    if type -q bat
        set -gx BAT_THEME ansi          # cores do terminal, ou seja, do wallpaper
        # cat deve só imprimir: sem paginação (aqui não há less instalado).
        alias cat 'bat --plain --paging=never'
    end
    alias v nvim
    alias g git

    # cd aprende os diretórios que você usa (cd proj -> ~/algum/lugar/proj); cdi abre a busca.
    type -q zoxide; and zoxide init fish --cmd cd | source
    # CTRL+R: histórico; CTRL+T: arquivos; ALT+C: entrar numa pasta.
    type -q fzf; and fzf --fish | source
end
