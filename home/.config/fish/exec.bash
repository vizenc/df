if [[ $SHLVL == [12] ]] && read -r < "/proc/$PPID/comm" && [[ $REPLY != fish ]]; then
  if shopt -q login_shell; then
    exec /usr/bin/fish --login
  else
    exec /usr/bin/fish
  fi
fi
