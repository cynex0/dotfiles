#!/bin/bash
# Seamless navigation between tmux panes and AeroSpace windows.
# Called by AeroSpace on alt+hjkl. If in a tmux pane that isn't at
# the border, moves within tmux; otherwise falls through to AeroSpace.

direction=$1

case $direction in
  left)  tmux_dir=L; at_edge=pane_at_left ;;
  down)  tmux_dir=D; at_edge=pane_at_bottom ;;
  up)    tmux_dir=U; at_edge=pane_at_top ;;
  right) tmux_dir=R; at_edge=pane_at_right ;;
  *)     aerospace focus "$direction"; exit ;;
esac

app=$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)

case "$app" in
  iTerm2|Terminal|kitty|Alacritty|WezTerm|Ghostty)
    if [ "$(tmux display-message -p "#{$at_edge}" 2>/dev/null)" = "0" ]; then
      tmux select-pane -"$tmux_dir"
      exit 0
    fi
    ;;
esac

aerospace focus --boundaries all-monitors-outer-frame "$direction"
