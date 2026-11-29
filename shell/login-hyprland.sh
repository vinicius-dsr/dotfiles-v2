# >>> dotfiles: iniciar Hyprland no tty1 >>>
if [ -z "${WAYLAND_DISPLAY:-}" ] && [ "${XDG_VTNR:-}" = 1 ]; then
  exec start-hyprland
fi
# <<< dotfiles <<<
