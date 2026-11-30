# Prompt starship (config em ~/.config/starship/starship.toml). Ligado pelo install.sh em
# ~/.config/fish/conf.d/, então não mexe no config.fish.
if status is-interactive; and type -q starship
    set -gx STARSHIP_CONFIG ~/.config/starship/starship.toml
    starship init fish | source
end
